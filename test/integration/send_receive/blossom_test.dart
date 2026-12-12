import 'package:blossom_upload_queue_shim_for_ndk/blossom_upload_queue_shim_for_ndk.dart';
import 'package:http/http.dart' as http;
import 'package:ndk/ndk.dart';
import 'package:ndk/shared/nips/nip01/key_pair.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:nostr_mail/src/utils/blob_fetcher.dart' show blobPinHolder;
import 'package:test/test.dart';

import '../../helpers/test_user.dart';
import '../../mocks/mock_blossom_server.dart';
import '../../mocks/mock_relay.dart';

void main() {
  test('send and receive a large email (>32KB) via Blossom', () async {
    final relay = MockRelay(name: 'relay', explicitPort: 19003);
    await relay.startServer();
    addTearDown(() async => await relay.stopServer());

    final blossomServer = MockBlossomServer(port: 3457);
    await blossomServer.start();
    addTearDown(() async => await blossomServer.stop());

    final blossomUrl = 'http://localhost:${blossomServer.port}';

    final sender = await TestUser(
      'sender',
      defaultDmRelays: [relay.url],
      defaultBlossomServers: [blossomUrl],
    ).create();
    addTearDown(() async => await sender.destroy());

    final recipient = await TestUser(
      'recipient',
      defaultDmRelays: [relay.url],
      defaultBlossomServers: [blossomUrl],
    ).create();
    addTearDown(() async => await recipient.destroy());

    // Allow NDK to establish relay connections before sending.
    await Future.delayed(const Duration(seconds: 3));

    final largeBody = 'A' * (100 * 1024); // 100KB of text
    final testSubject =
        'Large Email Test - ${DateTime.now().toIso8601String()}';

    await sender.client.send(
      to: [NostrRecipient.fromPubkey(recipient.keyPair.publicKey)],
      subject: testSubject,
      body: largeBody,
    );

    // The sender's own copy, and the recipient's, pinned for it.
    final uploads = await sender.client.blossomUploadQueue.listAll();
    expect(uploads.map((u) => u.sha256).toSet(), hasLength(1));
    expect(uploads.map((u) => u.pubkey).toSet(), {sender.keyPair.publicKey});
    expect(uploads.map((u) => u.pinFor), [
      isEmpty,
      [recipient.keyPair.publicKey],
    ]);

    // Allow the relay to broadcast and the recipient to receive.
    await Future.delayed(const Duration(seconds: 2));

    await recipient.client.fetchRecent();
    await Future.delayed(const Duration(seconds: 1));

    final received = await recipient.client.getEmails();
    expect(received, isNotEmpty);

    final email = received.firstWhere(
      (e) => e.mime.decodeSubject()?.contains('Large Email Test') ?? false,
    );

    expect(email.mime.decodeSubject(), contains('Large Email Test'));
    expect(email.body, contains('AAAAAAA'));
    expect(email.mime.fromEmail, isNotEmpty);
    expect(email.mime.to?.first.email, isNotEmpty);
    expect(email.senderPubkey, sender.keyPair.publicKey);
    expect(email.recipientPubkey, recipient.keyPair.publicKey);

    final rumor = (await recipient.client.getRumor(email.id))!;
    final blob = await http.get(
      Uri.parse('$blossomUrl/${rumor.getFirstTag('x')}'),
    );
    expect(rumor.getFirstTag('size'), '${blob.bodyBytes.length}');
  }, timeout: const Timeout(Duration(seconds: 300)));

  test('a large email keeps Bcc out of the blob recipients can open', () async {
    final relay = MockRelay(name: 'relay');
    await relay.startServer();
    addTearDown(() async => await relay.stopServer());

    final blossomServer = MockBlossomServer();
    await blossomServer.start();
    addTearDown(() async => await blossomServer.stop());

    Future<TestUser> user(String name) async {
      final u = await TestUser(
        name,
        defaultDmRelays: [relay.url],
        defaultBlossomServers: ['http://localhost:${blossomServer.port}'],
      ).create();
      addTearDown(() async => await u.destroy());
      return u;
    }

    final sender = await user('bcc_leak_sender');
    final toUser = await user('bcc_leak_to');
    final bccUser = await user('bcc_leak_bcc');

    await Future.delayed(const Duration(seconds: 3));

    await sender.client.send(
      to: [NostrRecipient.fromPubkey(toUser.keyPair.publicKey)],
      bcc: [NostrRecipient.fromPubkey(bccUser.keyPair.publicKey)],
      subject: 'Large Bcc',
      body: 'A' * (100 * 1024),
    );

    final uploads = await sender.client.blossomUploadQueue.listAll();
    expect(uploads.map((u) => u.sha256).toSet(), hasLength(2));

    await Future.delayed(const Duration(seconds: 2));
    await toUser.client.fetchRecent();
    await bccUser.client.fetchRecent();
    await Future.delayed(const Duration(seconds: 1));

    final sent = (await sender.client.getSentEmails()).single;
    expect(sent.mime.bcc, isNotEmpty);

    for (final recipient in [toUser, bccUser]) {
      final email = (await recipient.client.getEmails()).single;
      expect(email.body, contains('AAAAAAA'));
      expect(email.mime.bcc ?? const [], isEmpty);
    }
  }, timeout: const Timeout(Duration(seconds: 300)));

  test('a large email reaches the recipient on its private inbox server, '
      'which unpins it once deleted', () async {
    final relay = MockRelay(name: 'relay');
    await relay.startServer();
    addTearDown(() async => await relay.stopServer());

    final inbox = MockBlossomServer(port: 3481, private: true);
    final defaults = MockBlossomServer(port: 3482);
    for (final server in [inbox, defaults]) {
      await server.start();
      addTearDown(() async => await server.stop());
    }
    final inboxUrl = 'http://localhost:${inbox.port}';

    Future<TestUser> user(String name, {KeyPair? keyPair}) async {
      final u = await TestUser(
        name,
        defaultDmRelays: [relay.url],
        defaultBlossomServers: ['http://localhost:${defaults.port}'],
        keyPair: keyPair,
      ).create();
      addTearDown(() async => await u.destroy());
      return u;
    }

    final sender = await user('inbox_sender');
    final recipient = await user('inbox_recipient');
    final phone = await user(
      'inbox_recipient_phone',
      keyPair: recipient.keyPair,
    );
    final senderPubkey = sender.keyPair.publicKey;
    final recipientPubkey = recipient.keyPair.publicKey;

    final inboxList = await recipient.ndk.accounts.sign(
      Nip01Event(
        pubKey: recipientPubkey,
        kind: blossomInboxServerListKind,
        tags: [
          ['server', inboxUrl],
        ],
        content: '',
      ),
    );
    await recipient.ndk.broadcast
        .broadcast(nostrEvent: inboxList, specificRelays: [relay.url])
        .broadcastDoneFuture;

    await Future.delayed(const Duration(seconds: 3));

    await sender.client.send(
      to: [NostrRecipient.fromPubkey(recipientPubkey)],
      subject: 'Inbox server',
      body: 'A' * (100 * 1024),
    );

    late List<QueuedBlobUpload> uploads;
    for (var i = 0; i < 100; i++) {
      uploads = await sender.client.blossomUploadQueue.listAll();
      if (uploads.every((u) => u.status == BlobUploadStatus.delivered)) break;
      await Future.delayed(const Duration(milliseconds: 100));
    }
    final pinned = uploads.singleWhere((u) => u.pinFor.isNotEmpty);
    final sha256 = pinned.sha256;
    expect(pinned.pinFor, [recipientPubkey]);
    expect(pinned.servers, [inboxUrl]);
    expect(pinned.status, BlobUploadStatus.delivered);
    expect(inbox.pinsOf(sha256), {recipientPubkey});
    expect(defaults.pinsOf(sha256), {senderPubkey});

    await recipient.client.fetchRecent();
    await Future.delayed(const Duration(seconds: 1));

    final email = (await recipient.client.getEmails()).single;
    expect(email.body, contains('AAAAAAA'));
    expect(inbox.gets, contains((sha256: sha256, pubkey: recipientPubkey)));
    expect(defaults.gets.where((g) => g.sha256 == sha256), isEmpty);

    await phone.client.fetchRecent();
    await Future.delayed(const Duration(seconds: 1));
    expect(await phone.client.getEmails(), hasLength(1));

    Future<bool> cached(TestUser u) async =>
        (await u.blossomCache.head(
          sha256,
        ))?.pinnedBy.contains(blobPinHolder(u.keyPair.publicKey)) ??
        false;
    for (final u in [sender, recipient, phone]) {
      expect(await cached(u), isTrue, reason: u.id);
    }

    await recipient.client.delete([email.id]);
    expect(await cached(recipient), isFalse);
    for (var i = 0; i < 100 && inbox.pinsOf(sha256).isNotEmpty; i++) {
      await Future.delayed(const Duration(milliseconds: 50));
    }
    expect(inbox.pinsOf(sha256), isEmpty);

    // The other device lets its copy go too, and leaves the servers alone.
    await phone.client.fetchRecent();
    await Future.delayed(const Duration(seconds: 1));
    expect(await phone.client.getEmails(), isEmpty);
    expect(await cached(phone), isFalse);
    expect(inbox.deletes, [(sha256: sha256, pubkey: recipientPubkey)]);

    // A sent copy keeps its pin: a server that does not pin may drop the
    // blob for every recipient.
    final sent = (await sender.client.getSentEmails()).single;
    await sender.client.delete([sent.id]);
    expect(await cached(sender), isFalse);
    await Future.delayed(const Duration(milliseconds: 500));
    expect(defaults.deletes, isEmpty);
    expect(defaults.pinsOf(sha256), {senderPubkey});
  }, timeout: const Timeout(Duration(seconds: 300)));
}
