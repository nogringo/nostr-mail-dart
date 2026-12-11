// The seal's signature is the only proof of who wrote an email: the rumor's
// pubkey proves nothing and may be random, and its id is the email id.

import 'package:ndk/ndk.dart';
import 'package:ndk/shared/nips/nip01/bip340.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:nostr_mail/src/client/event_bus.dart';
import 'package:nostr_mail/src/client/mail_sync.dart';
import 'package:nostr_mail/src/client/relay_resolver.dart';
import 'package:nostr_mail/src/storage/draft_repository.dart';
import 'package:nostr_mail/src/storage/email_repository.dart';
import 'package:nostr_mail/src/storage/gift_wrap_repository.dart';
import 'package:nostr_mail/src/storage/label_repository.dart';
import 'package:nostr_mail/src/storage/sender_repository.dart';
import 'package:nostr_mail/src/storage/tombstone_repository.dart';
import 'package:nostr_mail/src/utils/gift_wrap.dart';
import 'package:sembast/sembast_memory.dart' hide Filter;
import 'package:sync_engine_shim_for_ndk/sync_engine_shim_for_ndk.dart';
import 'package:test/test.dart';

import '../../helpers/test_blossom_cache.dart';
import '../../helpers/test_database.dart';

void main() {
  group('MailSync sealed emails', () {
    late Database db;
    late Ndk ndk;
    late EmailRepository emails;
    late GiftWrapRepository giftWraps;
    late SyncEngine engine;
    late MailSync sync;
    late String alice;

    const signers = Bip340EventSignerFactory();
    final bob = signers.createWithNewKeyPair();
    final mallory = signers.createWithNewKeyPair();

    setUp(() async {
      db = await databaseFactoryMemory.openDatabase(
        'sealed_email_${DateTime.now().microsecondsSinceEpoch}',
      );

      ndk = Ndk(
        NdkConfig(
          eventVerifier: Bip340EventVerifier(),
          cache: MemCacheManager(),
          bootstrapRelays: const [],
        ),
      );

      final aliceKeys = Bip340.generatePrivateKey();
      alice = aliceKeys.publicKey;
      ndk.accounts.loginPrivateKey(
        pubkey: alice,
        privkey: aliceKeys.privateKey!,
      );

      final database = testDatabase();
      emails = EmailRepository(database);
      giftWraps = GiftWrapRepository(database);
      engine = SyncEngine(
        ndk,
        store: SembastSyncStore(db),
        discoveryRelays: ndk.config.bootstrapRelays,
      );
      sync = MailSync(
        ndk,
        engine,
        emails,
        LabelRepository(database),
        giftWraps,
        TombstoneRepository(database),
        SenderRepository(database),
        DraftRepository(database),
        EventBus(),
        RelayResolver(ndk),
        blossomCache: await openTestBlossomCache('sealed_email_test'),
      );
    });

    tearDown(() async {
      await engine.dispose();
      await ndk.destroy();
      await db.close();
    });

    Nip01Event rumor({required String pubkey, String? id, String body = ''}) =>
        Nip01Event(
          id: id,
          pubKey: pubkey,
          kind: emailKind,
          createdAt: 1700000000,
          tags: [
            ['p', alice],
          ],
          content: 'Subject: hi\r\n\r\nhello$body',
        );

    Future<Nip01Event> sealedToAlice(Nip01Event rumor, EventSigner sealer) =>
        sealRumor(rumor, recipientPubkey: alice, signer: sealer).then(
          (seal) => wrapEvent(
            seal,
            recipientPubkey: alice,
            createdAtBefore: rumor.createdAt,
            signerFactory: ndk.config.eventSignerFactory,
          ),
        );

    test('an email is from the signer of its seal, not the pubkey its rumor '
        'names', () async {
      final random = rumor(pubkey: Bip340.generatePrivateKey().publicKey);
      final impersonating = rumor(pubkey: bob.getPublicKey(), body: '!');

      await sync.onGiftWrap(await sealedToAlice(random, bob));
      await sync.onGiftWrap(await sealedToAlice(impersonating, mallory));

      final fromBob = await emails.getById(random.id, recipientPubkey: alice);
      final fromMallory = await emails.getById(
        impersonating.id,
        recipientPubkey: alice,
      );
      expect(fromBob?.senderPubkey, bob.getPublicKey());
      expect(fromMallory?.senderPubkey, mallory.getPublicKey());
    });

    test(
      'a rumor whose id does not match its content replaces nothing',
      () async {
        final genuine = rumor(pubkey: bob.getPublicKey());
        final forged = rumor(
          pubkey: bob.getPublicKey(),
          id: genuine.id,
          body: ', forged',
        );
        final forgedWrap = await sealedToAlice(forged, mallory);

        await sync.onGiftWrap(await sealedToAlice(genuine, bob));
        await sync.onGiftWrap(forgedWrap);

        final stored = await emails.getById(genuine.id, recipientPubkey: alice);
        expect(stored?.senderPubkey, bob.getPublicKey());
        expect(stored?.bodyPlain, 'hello');
        expect((await giftWraps.getById(forgedWrap.id))!['stage'], 'stored');
      },
    );
  });
}
