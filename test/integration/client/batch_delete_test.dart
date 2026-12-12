import 'package:ndk/ndk.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:nostr_mail/src/storage/email_repository.dart';
import 'package:nostr_mail/src/storage/gift_wrap_repository.dart';
import 'package:nostr_mail/src/storage/label_repository.dart';
import 'package:nostr_mail/src/storage/models/email_record.dart';
import 'package:test/test.dart';

import '../../helpers/test_user.dart';
import '../../helpers/wait_for_broadcasts.dart';
import '../../mocks/mock_relay.dart';

void main() {
  group('NostrMailClient.delete', () {
    late MockRelay relay;
    late TestUser user;
    late EmailRepository emails;
    late LabelRepository labels;

    setUp(() async {
      relay = MockRelay(name: 'relay', explicitPort: 19019);
      await relay.startServer();

      user = await TestUser(
        'batch-delete-${DateTime.now().microsecondsSinceEpoch}',
        defaultDmRelays: [relay.url],
      ).create();
      emails = EmailRepository(user.database);
      labels = LabelRepository(user.database);
    });

    tearDown(() async {
      await user.destroy();
      await relay.stopServer();
    });

    EmailRecord makeRecord(String id, {bool isPublic = false}) {
      return EmailRecord(
        id: id,
        senderPubkey: 'sender-pubkey',
        recipientPubkey: user.keyPair.publicKey,
        lightMimeText:
            'From: from@test.com\r\nSubject: Test $id\r\n\r\nTest Body',
        attachmentRefs: const [],
        isPublic: isPublic,
        createdAt: 1000,
        date: 1000,
        from: 'from@test.com',
        subject: 'Test $id',
        bodyPlain: 'Test Body',
        folder: 'inbox',
        isBridged: false,
      );
    }

    test('removes local state and broadcasts one deletion event', () async {
      await emails.save(makeRecord('email-1'));
      await emails.save(makeRecord('email-2'));
      await emails.save(makeRecord('email-3'));
      await labels.saveLabel(
        emailId: 'email-1',
        label: 'folder:trash',
        labelEventId: 'label-1',
        timestamp: 1000,
        recipientPubkey: user.keyPair.publicKey,
      );
      await labels.saveLabel(
        emailId: 'email-2',
        label: 'state:read',
        labelEventId: 'label-2',
        timestamp: 1000,
        recipientPubkey: user.keyPair.publicKey,
      );

      await user.client.delete(['email-1', 'email-2']);
      await waitForBroadcasts(user.client.broadcastQueue);

      expect(await user.client.getEmail('email-1'), isNull);
      expect(await user.client.getEmail('email-2'), isNull);
      expect(await user.client.getEmail('email-3'), isNotNull);
      expect(
        await labels.getLabelsForEmail(
          'email-1',
          recipientPubkey: user.keyPair.publicKey,
        ),
        isEmpty,
      );
      expect(
        await labels.getLabelsForEmail(
          'email-2',
          recipientPubkey: user.keyPair.publicKey,
        ),
        isEmpty,
      );

      final deletionEvents = await user.ndk.requests
          .query(
            filter: Filter(
              kinds: [deletionRequestKind],
              authors: [user.keyPair.publicKey],
            ),
            explicitRelays: [relay.url],
          )
          .future;

      expect(deletionEvents, hasLength(1));
      expect(deletionEvents.single.getTags('e').toSet(), {
        'label-1',
        'label-2',
      });
      expect(deletionEvents.single.getTags('k'), [labelKind.toString()]);
    });

    test('names a public email by its own id', () async {
      await emails.save(makeRecord('public-1', isPublic: true));

      await user.client.delete(['public-1']);
      await waitForBroadcasts(user.client.broadcastQueue);

      final deletionEvents = await user.ndk.requests
          .query(
            filter: Filter(
              kinds: [deletionRequestKind],
              authors: [user.keyPair.publicKey],
            ),
            explicitRelays: [relay.url],
          )
          .future;

      expect(deletionEvents.single.getTags('e'), ['public-1']);
      expect(deletionEvents.single.getTags('k'), [emailKind.toString()]);
    });

    test('names the gift wrap carrying a label', () async {
      await emails.save(makeRecord('email-1'));
      await labels.saveLabel(
        emailId: 'email-1',
        label: 'state:read',
        labelEventId: 'label-1',
        wrapId: 'label-wrap-1',
        timestamp: 1000,
        recipientPubkey: user.keyPair.publicKey,
      );

      await user.client.delete(['email-1']);
      await waitForBroadcasts(user.client.broadcastQueue);

      final deletionEvents = await user.ndk.requests
          .query(
            filter: Filter(
              kinds: [deletionRequestKind],
              authors: [user.keyPair.publicKey],
            ),
            explicitRelays: [relay.url],
          )
          .future;

      expect(deletionEvents.single.getTags('e'), ['label-wrap-1']);
      expect(deletionEvents.single.getTags('k'), [giftWrapKind.toString()]);
    });

    // A relay holds the wrap and has never seen the rumor inside it, while the
    // sender and the other recipients know the rumor id: naming it would tell
    // them the email was deleted, and delete nothing. NIP-59 has a relay honor
    // a deletion signed by the pubkey in the wrap's p tag.
    test('names the gift wrap carrying the email, not the rumor', () async {
      await emails.save(makeRecord('email-1'));

      final giftWraps = GiftWrapRepository(user.database);
      await giftWraps.save(
        Nip01Event(
          id: 'wrap-1',
          pubKey: 'ephemeral-pubkey',
          createdAt: 1000,
          kind: giftWrapKind,
          tags: [
            ['p', user.keyPair.publicKey],
          ],
          content: 'encrypted',
          sig: 'sig',
        ),
        recipientPubkey: user.keyPair.publicKey,
      );
      await giftWraps.updateUnsealed(
        giftWrapId: 'wrap-1',
        recipientPubkey: user.keyPair.publicKey,
        seal: Nip01Event(
          id: 'seal-1',
          pubKey: 'sender-pubkey',
          createdAt: 1000,
          kind: 13,
          tags: const [],
          content: 'sealed',
        ),
        rumor: Nip01Event(
          id: 'email-1',
          pubKey: 'sender-pubkey',
          createdAt: 1000,
          kind: emailKind,
          tags: const [],
          content: 'mime',
        ),
      );

      await user.client.delete(['email-1']);
      await waitForBroadcasts(user.client.broadcastQueue);

      final deletionEvents = await user.ndk.requests
          .query(
            filter: Filter(
              kinds: [deletionRequestKind],
              authors: [user.keyPair.publicKey],
            ),
            explicitRelays: [relay.url],
          )
          .future;

      expect(deletionEvents.single.getTags('e'), ['wrap-1']);
      expect(deletionEvents.single.getTags('k'), [giftWrapKind.toString()]);
    });

    Nip01Event wrapFor(String id) => Nip01Event(
      id: id,
      pubKey: 'ephemeral-pubkey',
      createdAt: 1000,
      kind: giftWrapKind,
      tags: [
        ['p', user.keyPair.publicKey],
      ],
      content: 'encrypted',
      sig: 'sig',
    );

    test('drops the wraps it deletes from the NDK cache', () async {
      await emails.save(makeRecord('email-1'));
      final cache = user.ndk.config.cache;
      await cache.saveEvents([wrapFor('wrap-1'), wrapFor('label-wrap-1')]);
      await labels.saveLabel(
        emailId: 'email-1',
        label: 'state:read',
        labelEventId: 'label-1',
        wrapId: 'label-wrap-1',
        timestamp: 1000,
        recipientPubkey: user.keyPair.publicKey,
      );
      await GiftWrapRepository(user.database).updateUnsealed(
        giftWrapId: 'wrap-1',
        recipientPubkey: user.keyPair.publicKey,
        seal: Nip01Event(
          pubKey: 'sender-pubkey',
          createdAt: 1000,
          kind: 13,
          tags: const [],
          content: 'sealed',
        ),
        rumor: Nip01Event(
          id: 'email-1',
          pubKey: 'sender-pubkey',
          createdAt: 1000,
          kind: emailKind,
          tags: const [],
          content: 'mime',
        ),
      );

      await user.client.delete(['email-1']);

      expect(await cache.loadEvent('wrap-1'), isNull);
      expect(await cache.loadEvent('label-wrap-1'), isNull);
    });

    test('removing a label drops its wrap from the NDK cache', () async {
      await emails.save(makeRecord('email-1'));
      await user.ndk.config.cache.saveEvent(wrapFor('label-wrap-1'));
      await labels.saveLabel(
        emailId: 'email-1',
        label: 'flag:starred',
        labelEventId: 'label-1',
        wrapId: 'label-wrap-1',
        timestamp: 1000,
        recipientPubkey: user.keyPair.publicKey,
      );

      await user.client.removeLabel('email-1', 'flag:starred');

      expect(await user.ndk.config.cache.loadEvent('label-wrap-1'), isNull);
    });
  });
}
