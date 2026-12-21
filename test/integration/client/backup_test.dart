import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:ndk/ndk.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:test/test.dart';

import '../../helpers/test_user.dart';
import '../../helpers/wait_for_broadcasts.dart';
import '../../mocks/mock_blossom_server.dart';
import '../../mocks/mock_relay.dart';

void main() {
  test(
    'a restore rebuilds the mailbox with the relay and Blossom down',
    () async {
      final relay = MockRelay(name: 'backup_relay');
      await relay.startServer();
      addTearDown(relay.stopServer);

      final blossomServer = MockBlossomServer(port: 3472);
      await blossomServer.start();
      addTearDown(blossomServer.stop);
      final blossomUrl = 'http://localhost:${blossomServer.port}';

      Future<TestUser> user(String name, {TestUser? deviceOf}) async {
        final u = await TestUser(
          name,
          defaultDmRelays: [relay.url],
          defaultBlossomServers: [blossomUrl],
          publishesRelayLists: deviceOf == null,
          keyPair: deviceOf?.keyPair,
        ).create();
        addTearDown(u.destroy);
        return u;
      }

      final sender = await user('backup_sender');
      final recipient = await user('backup_recipient');
      await Future.delayed(const Duration(seconds: 3));

      final to = [NostrRecipient.fromPubkey(recipient.keyPair.publicKey)];
      await sender.client.send(to: to, subject: 'Small', body: 'Hello');
      await sender.client.send(to: to, subject: 'Large', body: 'A' * 100000);
      await Future.delayed(const Duration(seconds: 2));
      await recipient.client.fetchRecent();

      final received = await recipient.client.getEmails();
      expect(received, hasLength(2));
      final small = received.singleWhere((e) => e.subject == 'Small');
      await recipient.client.markAsRead(small.id);
      await waitForBroadcasts(recipient.client.broadcastQueue);

      final backup = await recipient.client.exportBackup();
      expect(backup.missingBlobs, 0);

      await relay.stopServer();
      await blossomServer.stop();

      final restored = await user('backup_restored', deviceOf: recipient);
      final first = await restored.client.restoreBackup(backup.bytes);
      expect(first.rejectedEvents, 0);
      expect(first.blobs, 1);
      expect(first.rejectedBlobs, 0);

      final emails = await restored.client.getEmails();
      expect(emails.map((e) => e.subject), unorderedEquals(['Small', 'Large']));
      expect(
        emails.singleWhere((e) => e.subject == 'Large').body,
        contains('AAAA'),
      );
      expect(await restored.client.isRead(small.id), isTrue);

      final second = await restored.client.restoreBackup(backup.bytes);
      expect(second.events, first.events);
      expect(await restored.client.getEmails(), hasLength(2));
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  test('a mail export puts each folder in its own mbox', () async {
    final relay = MockRelay(name: 'mail_export_relay');
    await relay.startServer();
    addTearDown(relay.stopServer);

    final blossomServer = MockBlossomServer(port: 3473);
    await blossomServer.start();
    addTearDown(blossomServer.stop);

    Future<TestUser> user(String name) async {
      final u = await TestUser(
        name,
        defaultDmRelays: [relay.url],
        defaultBlossomServers: ['http://localhost:${blossomServer.port}'],
      ).create();
      addTearDown(u.destroy);
      return u;
    }

    final sender = await user('mail_export_sender');
    final recipient = await user('mail_export_recipient');
    await Future.delayed(const Duration(seconds: 3));

    final to = [NostrRecipient.fromPubkey(recipient.keyPair.publicKey)];
    await sender.client.send(to: to, subject: 'Small', body: 'Hello');
    await sender.client.send(to: to, subject: 'Large', body: 'A' * 100000);
    await Future.delayed(const Duration(seconds: 2));
    await recipient.client.fetchRecent();

    final large = (await recipient.client.getEmails()).singleWhere(
      (e) => e.subject == 'Large',
    );
    await recipient.client.allowSender(large.senderKey);
    final folder = await recipient.client.createFolder('inbox');
    await recipient.client.moveToFolder(large.id, folder.id);

    final export = await recipient.client.exportMail();
    expect(export.missingEmails, 0);
    final archive = ZipDecoder().decodeBytes(export.bytes);
    String mbox(String name) => utf8.decode(archive.find(name)!.readBytes()!);

    expect(
      archive.map((f) => f.name),
      unorderedEquals(['Inbox.mbox', 'inbox (2).mbox']),
    );
    expect(
      mbox('Inbox.mbox'),
      allOf(startsWith('From '), contains('Subject: Small')),
    );
    expect(mbox('inbox (2).mbox'), contains('Subject: Large'));
    expect(mbox('inbox (2).mbox').length, greaterThan(100000));

    final sent = ZipDecoder().decodeBytes(
      (await sender.client.exportMail()).bytes,
    );
    expect(sent.map((f) => f.name), ['Sent.mbox']);
    final messages = RegExp(
      r'^From ',
      multiLine: true,
    ).allMatches(utf8.decode(sent.find('Sent.mbox')!.readBytes()!));
    expect(messages, hasLength(2));
  }, timeout: const Timeout(Duration(seconds: 120)));

  group('a restore', () {
    late TestUser owner;
    late TestUser stranger;

    setUp(() async {
      owner = await TestUser('backup_owner').create();
      stranger = await TestUser('backup_stranger').create();
      addTearDown(owner.destroy);
      addTearDown(stranger.destroy);
    });

    test('refuses the backup of another account', () async {
      final backup = await owner.client.exportBackup();
      expect(
        stranger.client.restoreBackup(backup.bytes),
        throwsA(isA<BackupAccountMismatchException>()),
      );
    });

    test('refuses a file that is not a backup', () {
      expect(
        owner.client.restoreBackup(Uint8List.fromList(utf8.encode('nope'))),
        throwsA(isA<InvalidBackupException>()),
      );
    });

    test('brings back the scheduler DVM list', () async {
      Future<Nip01Event> genericList(String name) async {
        final event = await owner.ndk.accounts.sign(
          Nip01Event(
            pubKey: owner.keyPair.publicKey,
            kind: genericListKind,
            tags: [
              ['d', name],
            ],
            content: '',
          ),
        );
        await owner.ndk.config.cache.saveEvent(event);
        return event;
      }

      final dvms = await genericList(schedulerDvmsListDTag);
      final other = await genericList('trusted-domains');
      final backup = await owner.client.exportBackup();

      final device = await TestUser(
        'backup_owner_device',
        keyPair: owner.keyPair,
      ).create();
      addTearDown(device.destroy);
      await device.client.restoreBackup(backup.bytes);

      final cache = device.ndk.config.cache;
      expect(await cache.loadEvent(dvms.id), isNotNull);
      expect(await cache.loadEvent(other.id), isNull);
    });

    test('drops forged events and blobs', () async {
      final archive = ZipDecoder().decodeBytes(
        (await owner.client.exportBackup()).bytes,
      );

      Future<String> signed(TestUser by, int kind) async {
        final event = await by.ndk.accounts.sign(
          Nip01Event(
            pubKey: by.keyPair.publicKey,
            kind: kind,
            tags: const [],
            content: '',
          ),
        );
        return jsonEncode(Nip01EventModel.fromEntity(event).toJson());
      }

      final profile = await signed(owner, metadataKind);
      final foreign = await signed(stranger, metadataKind);
      final outOfScope = await signed(owner, 1);
      final tampered = (jsonDecode(profile) as Map)..['content'] = 'x';

      final forged = Archive();
      for (final file in archive) {
        if (file.name != 'events.jsonl') forged.addFile(file);
      }
      forged
        ..addFile(
          ArchiveFile.string(
            'events.jsonl',
            [profile, foreign, outOfScope, jsonEncode(tampered)].join('\n'),
          ),
        )
        ..addFile(ArchiveFile.bytes('blobs/${'0' * 64}', [1, 2, 3]));

      final result = await owner.client.restoreBackup(
        ZipEncoder().encodeBytes(forged),
      );
      expect(result.events, 1);
      expect(result.rejectedEvents, 3);
      expect(result.blobs, 0);
      expect(result.rejectedBlobs, 1);
    });
  });
}
