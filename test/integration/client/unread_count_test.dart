import 'package:nostr_mail/src/storage/email_repository.dart';
import 'package:nostr_mail/src/storage/label_repository.dart';
import 'package:nostr_mail/src/storage/models/email_record.dart';
import 'package:test/test.dart';

import '../../helpers/allow_sender.dart';
import '../../helpers/test_user.dart';
import '../../mocks/mock_blossom_server.dart';
import '../../mocks/mock_relay.dart';

void main() {
  group('NostrMailClient unread count', () {
    late MockRelay relay;
    late MockBlossomServer blossom;
    late TestUser user;
    late EmailRepository emailRepo;
    late LabelRepository labelRepo;

    setUp(() async {
      relay = MockRelay(name: 'relay', explicitPort: 19010);
      await relay.startServer();

      blossom = MockBlossomServer(port: 3458);
      await blossom.start();

      user = await TestUser(
        'unread-count-${DateTime.now().microsecondsSinceEpoch}',
        defaultDmRelays: [relay.url],
        defaultBlossomServers: ['http://localhost:${blossom.port}'],
      ).create();

      emailRepo = EmailRepository(user.database);
      labelRepo = LabelRepository(user.database);
      await allowSender(
        user.database,
        recipientPubkey: user.keyPair.publicKey,
        senderKey: 'sender-pubkey',
      );
    });

    tearDown(() async {
      await user.destroy();
      await blossom.stop();
      await relay.stopServer();
    });

    Future<void> seed(
      String id, {
      required String folder,
      required bool isRead,
    }) async {
      final ts = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final pubkey = user.keyPair.publicKey;
      await emailRepo.save(
        EmailRecord(
          id: id,
          senderPubkey: 'sender-pubkey',
          recipientPubkey: pubkey,
          lightMimeText: 'From: a@b.com\r\nSubject: T\r\n\r\nBody',
          attachmentRefs: const [],
          isPublic: false,
          createdAt: ts,
          date: ts,
          from: 'a@b.com',
          subject: 'T',
          bodyPlain: 'Body',
          folder: folder,
          isBridged: false,
        ),
      );
      for (final label in [
        if (folder != 'inbox') 'folder:$folder',
        if (isRead) 'state:read',
      ]) {
        await labelRepo.saveLabel(
          emailId: id,
          label: label,
          labelEventId: 'ev-$id-$label',
          timestamp: ts,
          recipientPubkey: pubkey,
        );
      }
    }

    test('getUnreadCount returns total unread per folder', () async {
      await seed('i1', folder: 'inbox', isRead: false);
      await seed('i2', folder: 'inbox', isRead: false);
      await seed('i3', folder: 'inbox', isRead: true);
      await seed('a1', folder: 'archive', isRead: false);

      expect(await user.client.getUnreadCount(folder: 'inbox'), 2);
      expect(await user.client.getUnreadCount(folder: 'archive'), 1);
      expect(await user.client.getUnreadCount(folder: 'trash'), 0);
      expect(await user.client.getUnreadCount(), 3); // all folders
    });

    test(
      'watchUnreadCount emits initial value then updates on markAsRead',
      () async {
        await seed('i1', folder: 'inbox', isRead: false);
        await seed('i2', folder: 'inbox', isRead: false);

        final emissions = <int>[];
        final sub = user.client
            .watchUnreadCount(folder: 'inbox')
            .listen(emissions.add);

        await Future.delayed(const Duration(milliseconds: 100));
        expect(emissions, [2]);

        await user.client.markAsRead('i1');
        await Future.delayed(const Duration(milliseconds: 100));
        expect(emissions, [2, 1]);

        await user.client.markAsUnread('i1');
        await Future.delayed(const Duration(milliseconds: 100));
        expect(emissions, [2, 1, 2]);

        await sub.cancel();
      },
    );

    test('watchUnreadCount supports multiple concurrent subscribers', () async {
      await seed('i1', folder: 'inbox', isRead: false);
      await seed('i2', folder: 'inbox', isRead: false);

      final stream = user.client.watchUnreadCount(folder: 'inbox');
      final emissionsA = <int>[];
      final emissionsB = <int>[];
      final subA = stream.listen(emissionsA.add);
      final subB = stream.listen(emissionsB.add);

      await Future.delayed(const Duration(milliseconds: 100));
      expect(emissionsA, [2]);
      expect(emissionsB, [2]);

      await user.client.markAsRead('i1');
      await Future.delayed(const Duration(milliseconds: 100));
      expect(emissionsA, [2, 1]);
      expect(emissionsB, [2, 1]);

      await subA.cancel();
      await subB.cancel();
    });

    test('watchUnreadCount keeps updating after stopWatching', () async {
      await seed('i1', folder: 'inbox', isRead: false);

      final emissions = <int>[];
      final sub = user.client
          .watchUnreadCount(folder: 'inbox')
          .listen(emissions.add);
      await Future.delayed(const Duration(milliseconds: 100));

      user.client.stopWatching();
      await user.client.markAsRead('i1');
      await Future.delayed(const Duration(milliseconds: 100));
      expect(emissions, [1, 0]);

      await sub.cancel();
    });
  });
}
