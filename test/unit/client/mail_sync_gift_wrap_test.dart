// A gift wrap can reach onGiftWrap while it is no longer the active
// account's: a live subscription or an in-flight fetch keeps delivering
// after `switchAccount`. Dropping it would lose the wrap for the account it
// belongs to, so it is stored under its own recipient.

import 'package:ndk/ndk.dart';
import 'package:ndk/shared/nips/nip01/bip340.dart';
import 'package:nostr_mail/src/client/event_bus.dart';
import 'package:nostr_mail/src/client/relay_resolver.dart';
import 'package:nostr_mail/src/client/mail_sync.dart';
import 'package:nostr_mail/src/storage/database.dart';
import 'package:nostr_mail/src/storage/draft_repository.dart';
import 'package:nostr_mail/src/storage/email_repository.dart';
import 'package:nostr_mail/src/storage/gift_wrap_repository.dart';
import 'package:nostr_mail/src/storage/label_repository.dart';
import 'package:nostr_mail/src/storage/sender_repository.dart';
import 'package:nostr_mail/src/storage/tombstone_repository.dart';
import 'package:sembast/sembast_memory.dart' hide Filter;
import 'package:sync_engine_shim_for_ndk/sync_engine_shim_for_ndk.dart';
import 'package:test/test.dart';

import '../../helpers/test_blossom_cache.dart';
import '../../helpers/test_database.dart';

void main() {
  group('MailSync.onGiftWrap account attribution', () {
    late NostrMailDatabase database;
    late Database db;
    late Ndk ndk;
    late GiftWrapRepository giftWraps;
    late TombstoneRepository tombstones;
    late SyncEngine engine;
    late MailSync sync;
    late String alice;
    late String bob;

    setUp(() async {
      db = await databaseFactoryMemory.openDatabase(
        'mail_sync_${DateTime.now().microsecondsSinceEpoch}',
      );

      ndk = Ndk(
        NdkConfig(
          eventVerifier: Bip340EventVerifier(),
          cache: MemCacheManager(),
          bootstrapRelays: const [],
        ),
      );

      final aliceKeys = Bip340.generatePrivateKey();
      final bobKeys = Bip340.generatePrivateKey();
      alice = aliceKeys.publicKey;
      bob = bobKeys.publicKey;

      ndk.accounts.loginPrivateKey(
        pubkey: alice,
        privkey: aliceKeys.privateKey!,
      );
      ndk.accounts.loginPrivateKey(pubkey: bob, privkey: bobKeys.privateKey!);

      database = testDatabase();
      giftWraps = GiftWrapRepository(database);
      tombstones = TombstoneRepository(database);
      engine = SyncEngine(
        ndk,
        store: SembastSyncStore(db),
        discoveryRelays: ndk.config.bootstrapRelays,
      );
      sync = MailSync(
        ndk,
        engine,
        EmailRepository(database),
        LabelRepository(database),
        giftWraps,
        tombstones,
        SenderRepository(database),
        DraftRepository(database),
        EventBus(),
        RelayResolver(ndk),
        blossomCache: await openTestBlossomCache('mail_sync_test'),
      );
    });

    tearDown(() async {
      await engine.dispose();
      await ndk.destroy();
      await db.close();
    });

    Nip01Event wrapFor(String recipient, {required String id}) {
      return Nip01Event(
        id: id,
        pubKey: 'sender',
        createdAt: 1000,
        kind: 1059,
        tags: [
          ['p', recipient],
        ],
        content: 'encrypted',
        sig: 'sig',
      );
    }

    test('keeps a wrap addressed to another local account', () async {
      await sync.onGiftWrap(wrapFor(alice, id: 'alice-wrap'));

      expect(
        await giftWraps.getByIdForRecipient(
          'alice-wrap',
          recipientPubkey: alice,
        ),
        isNotNull,
      );
      expect(
        await giftWraps.getByIdForRecipient('alice-wrap', recipientPubkey: bob),
        isNull,
      );
      expect(
        (await giftWraps.getUnfinished(
          recipientPubkey: alice,
        )).map((w) => w.event.id),
        ['alice-wrap'],
      );
      expect(await giftWraps.getUnfinished(recipientPubkey: bob), isEmpty);
    });

    // The wrap of a deleted email is still served by relays that hold it. It
    // carries no readable link to the email, so only a tombstone on its own id
    // can spare the decryption it would otherwise cost on every replay.
    test('ignores a wrap whose own id is tombstoned', () async {
      await tombstones.add('alice-wrap', recipientPubkey: alice);

      await sync.onGiftWrap(wrapFor(alice, id: 'alice-wrap'));

      expect(await giftWraps.getById('alice-wrap'), isNull);
    });

    test('forgets what ndk.giftWrap kept of a wrap already open', () async {
      final wrap = wrapFor(bob, id: 'bob-wrap');
      final seal = Nip01Event(
        pubKey: 'sender',
        createdAt: 1000,
        kind: 13,
        tags: const [],
        content: 'sealed',
      );
      await giftWraps.updateUnsealed(
        giftWrapId: wrap.id,
        recipientPubkey: bob,
        seal: seal,
        rumor: Nip01Event(
          pubKey: 'sender',
          createdAt: 1000,
          kind: 1301,
          tags: const [],
          content: 'mime',
        ),
      );
      final cache = ndk.config.cache;
      for (final id in [wrap.id, seal.id]) {
        await cache.saveDecryptedEventPayloadRecord(
          DecryptedEventPayloadRecord(
            eventId: id,
            viewerPubKey: bob,
            plaintextContent: 'plaintext',
            createdAt: 1000,
            updatedAt: 1000,
          ),
        );
      }

      await sync.onGiftWrap(wrap);

      for (final id in [wrap.id, seal.id]) {
        expect(
          await cache.loadDecryptedEventPayloadRecord(
            eventId: id,
            viewerPubKey: bob,
          ),
          isNull,
        );
      }
    });

    test('ignores a wrap addressed to an unknown pubkey', () async {
      await sync.onGiftWrap(wrapFor('stranger', id: 'stranger-wrap'));

      expect(await giftWraps.getById('stranger-wrap'), isNull);
    });

    test('ignores a wrap without a p tag', () async {
      final untagged = Nip01Event(
        id: 'untagged-wrap',
        pubKey: 'sender',
        createdAt: 1000,
        kind: 1059,
        tags: const [],
        content: 'encrypted',
        sig: 'sig',
      );

      await sync.onGiftWrap(untagged);

      expect(await giftWraps.getById('untagged-wrap'), isNull);
    });
  });
}
