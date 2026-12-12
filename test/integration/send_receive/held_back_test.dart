import 'dart:async';
import 'dart:io';

import 'package:blossom_upload_queue_shim_for_ndk/blossom_upload_queue_shim_for_ndk.dart';
import 'package:ndk/ndk.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:test/test.dart';

import '../../helpers/test_user.dart';
import '../../helpers/wait_for_broadcasts.dart';
import '../../mocks/mock_blossom_server.dart';
import '../../mocks/mock_relay.dart';

void main() {
  late MockRelay relay;
  late TestUser sender;
  late TestUser recipient;

  setUp(() async {
    relay = MockRelay(name: 'held_back');
    await relay.startServer();
    addTearDown(() async => relay.stopServer());

    final blossom = MockBlossomServer(port: 3474);
    await blossom.start();
    addTearDown(() async => blossom.stop());
    final servers = ['http://localhost:${blossom.port}'];

    final suffix = DateTime.now().microsecondsSinceEpoch;
    sender = await TestUser(
      'held_back_sender_$suffix',
      defaultDmRelays: [relay.url],
      defaultBlossomServers: servers,
    ).create();
    addTearDown(() async => sender.destroy());
    recipient = await TestUser(
      'held_back_recipient_$suffix',
      defaultDmRelays: [relay.url],
      defaultBlossomServers: servers,
      downloadLimits: const DownloadLimits(unknown: 10 * 1024),
    ).create();
    addTearDown(() async => recipient.destroy());
  });

  /// Sends [count] emails of 100 KiB, all through Blossom, and has the
  /// recipient sync them.
  Future<List<EmailSummary>> receiveLarge({int count = 1}) async {
    for (var i = 0; i < count; i++) {
      await sender.client.send(
        to: [NostrRecipient.fromPubkey(recipient.keyPair.publicKey)],
        subject: 'Large $i',
        body: 'A' * (100 * 1024),
      );
    }
    await waitForBroadcasts(sender.client.broadcastQueue);
    await _waitForUploads(sender.client.blossomUploadQueue);
    await recipient.client.fetchRecent();
    return (await recipient.client.getSummaries()).items;
  }

  test('a stranger\'s large email waits in requests until allowed', () async {
    final held = (await receiveLarge()).single;

    expect(held.isDownloaded, isFalse);
    expect(held.folder, 'requests');
    expect(held.subject, 'Large 0');
    expect(held.preview, isEmpty);
    final rumor = (await recipient.client.getRumor(held.id))!;
    expect(held.blobSize, int.parse(rumor.getFirstTag('size')!));

    final downloaded = recipient.client.onDownloaded.firstWhere(
      (email) => email.id == held.id,
    );
    await recipient.client.allowSender(held.senderKey);
    await downloaded.timeout(const Duration(seconds: 20));

    final summary = (await recipient.client.getSummary(held.id))!;
    expect(summary.isDownloaded, isTrue);
    expect(summary.subject, 'Large 0');
    expect(summary.preview, contains('AAAA'));
    expect(summary.folder, 'inbox');
  }, timeout: const Timeout(Duration(seconds: 120)));

  test('held-back bodies come on request, or under higher limits', () async {
    final [asked, other] = await receiveLarge(count: 2);
    expect([asked.isDownloaded, other.isDownloaded], [false, false]);

    final email = await recipient.client.downloadEmail(asked.id);
    expect(email.isDownloaded, isTrue);
    expect(email.body, contains('AAAAAAA'));
    expect((await recipient.client.getSummary(other.id))!.isDownloaded, false);

    await recipient.client.setDownloadLimits(DownloadLimits.unlimited);
    final summary = (await recipient.client.getSummary(other.id))!;
    expect(summary.isDownloaded, isTrue);
    expect({email.subject, summary.subject}, {'Large 0', 'Large 1'});
  }, timeout: const Timeout(Duration(seconds: 120)));

  test('the sync never asks the sender\'s own servers', () async {
    final requests = <String>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      requests.add(request.uri.path);
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
    });
    await recipient.ndk.config.cache.saveEvent(
      Nip01Event(
        pubKey: sender.keyPair.publicKey,
        kind: blossomServerListKind,
        tags: [
          ['server', 'http://localhost:${server.port}'],
        ],
        content: '',
      ),
    );
    await recipient.client.setDownloadLimits(DownloadLimits.unlimited);

    final email = (await receiveLarge()).single;

    expect(email.isDownloaded, isTrue);
    expect(requests, isEmpty);
  }, timeout: const Timeout(Duration(seconds: 120)));
}

/// Waits until [queue] holds no pending upload, retrying what is due: the
/// queue never counts a localhost server as online.
Future<void> _waitForUploads(OfflineBlossomUpload queue) async {
  final deadline = DateTime.now().add(const Duration(seconds: 20));
  while (DateTime.now().isBefore(deadline)) {
    final all = await queue.listAll();
    if (all.every((u) => u.status != BlobUploadStatus.pending)) return;
    await queue.retryNow();
    await Future.delayed(const Duration(milliseconds: 50));
  }
  throw StateError('uploads still pending');
}
