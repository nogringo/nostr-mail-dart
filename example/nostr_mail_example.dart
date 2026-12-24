import 'package:blossom_cache/blossom_cache.dart';
import 'package:dostr_nip05/dostr_nip05.dart';
import 'package:dostr_nip19/dostr_nip19.dart';
import 'package:drift/native.dart';
import 'package:enough_mail_plus/enough_mail.dart';
import 'package:idb_shim/idb_client_memory.dart';
import 'package:ndk/ndk.dart';
import 'package:ndk/shared/nips/nip01/bip340.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:sembast/sembast_memory.dart' hide Filter;
import 'package:sync_engine_shim_for_ndk/sync_engine_shim_for_ndk.dart';

void main() async {
  // Initialize Sembast database (use sembast_io for file-based storage)
  final db = await databaseFactoryMemory.openDatabase('nostr_mail.db');

  // Initialize NDK with your account
  final ndk = Ndk(
    NdkConfig(
      bootstrapRelays: ['wss://relay.damus.io', 'wss://relay.primal.net'],
      eventVerifier: Bip340EventVerifier(),
      cache: MemCacheManager(),
    ),
  );

  // Use an account that already publishes its relay lists: with a key generated
  // here, every `send` would throw `UnreachableRecipientsException`.
  const privateKey = '<your-hex-private-key>';
  final pubkey = Bip340.getPublicKey(privateKey);
  ndk.accounts.loginPrivateKey(pubkey: pubkey, privkey: privateKey);

  // Local store for large-email blobs while they are uploading to Blossom.
  // On web use `idbFactoryBrowser`; on native use `idbFactorySembastIo` so
  // pending uploads survive restarts.
  final BlossomCache blossomCache = await IdbBlossomCache.open(
    factory: newIdbFactoryMemory(),
  );

  // Keeps the ndk cache in sync with the relays. The client starts it, but
  // never stops nor disposes it: share it with your other ndk-based SDKs.
  // It looks the account's relay lists up on its `discoveryRelays`.
  final syncEngine = SyncEngine(
    ndk,
    store: SembastSyncStore(db),
    discoveryRelays: defaultIndexerRelays,
  );

  // The mail store. A real app opens `NativeDatabase(File(...))` on native
  // and `WasmDatabase.open(...)` on web, and closes it after `dispose()`.
  final database = NostrMailDatabase(NativeDatabase.memory());

  // Resolves NIP-05 addresses, and the `_smtp@<domain>` bridge of a send to a
  // legacy address. Share it with the client so both use the same cache.
  final nip05Resolver = Nip05Resolver();

  final client = await NostrMailClient.create(
    ndk: ndk,
    database: database,
    db: db,
    blossomCache: blossomCache,
    syncEngine: syncEngine,
    nip05Resolver: nip05Resolver,
    // Strangers' emails past 1 MiB and spam wait for downloadEmail().
    downloadLimits: const DownloadLimits(unknown: 1024 * 1024, blocked: 0),
  );

  // The sync engine keeps the ndk cache filled and revisits it on its own, so
  // nothing has to be called to stay up to date. This is the pull-to-refresh
  // gesture: go and look now.
  await client.fetchRecent();

  // Get cached emails
  final emails = await client.getEmails(limit: 10);
  for (final email in emails) {
    print('From: ${email.mime.fromEmail}');
    print('Subject: ${email.mime.decodeSubject()}');
    print('---');
  }

  // Watch for all mail events in real-time
  client.watch().listen((event) {
    switch (event) {
      case EmailReceived(:final email) when !email.isDownloaded:
        print('New email of ${email.blobSize ?? '?'} bytes, not downloaded');
      case EmailReceived():
        print(
          'New email from ${event.email.mime.fromEmail}: ${event.email.mime.decodeSubject()}',
        );
      case EmailDownloaded():
        print('Email downloaded: ${event.email.mime.decodeSubject()}');
      case EmailDeleted():
        print('Email deleted: ${event.emailId}');
      case LabelAdded():
        print('Label added: ${event.label} to ${event.emailId}');
      case LabelRemoved():
        print('Label removed: ${event.label} from ${event.emailId}');
      case SenderVerdictChanged():
        print('Sender ${event.senderKey}: ${event.verdict?.name ?? 'none'}');
    }
  });

  // Or use convenience streams
  client.onEmail.listen((email) {
    print('New email: ${email.mime.decodeSubject()}');
  });

  client.onTrash.listen((event) {
    print('Trash event: $event');
  });

  // Send to a Nostr user you already have the pubkey for.
  await client.send(
    to: [NostrRecipient.fromPubkey('<recipient-hex-pubkey>')],
    subject: 'Hello from Nostr!',
    body: 'This is a test email sent via Nostr.',
  );

  // Resolve a raw address (npub / NIP-05) into a Recipient, then send. A NIP-05
  // address goes over Nostr when its domain receives no email or its owner asked
  // for it with `updatePublicSettings(preferNostr: true)`, over SMTP otherwise.
  // This throws if the NIP-05 lookup fails.
  final alice = await resolveRecipient(
    to: 'alice@nostr.directory',
    nip05Resolver: nip05Resolver,
    publicSettings: client.fetchPublicSettings,
  );
  await client.send(
    to: [alice],
    subject: 'Hello Alice!',
    body: 'Sending via your NIP-05 address.',
  );

  // Send to a legacy email, relayed through your own SMTP bridge.
  await client.send(
    from: MailAddress(null, '${Npub(pubkey).encode()}@bridge.example'),
    to: [SmtpRecipient('bob@gmail.com')],
    subject: 'Hello from Nostr!',
    body: 'This email was sent via the Nostr bridge.',
  );
}
