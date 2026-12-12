import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:ndk/ndk.dart';
import 'package:ndk/shared/nips/nip01/bip340.dart';
import 'package:nostr_mail/src/exceptions.dart';
import 'package:nostr_mail/src/utils/blob_fetcher.dart';
import 'package:test/test.dart';

import '../../helpers/test_blossom_cache.dart';

void main() {
  final bytes = Uint8List.fromList([4, 5, 6]);
  late String hash;
  late Ndk ndk;

  setUpAll(() async {
    final digest = await Sha256().hash(bytes);
    hash = digest.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  });

  setUp(() {
    ndk = Ndk(
      NdkConfig(
        eventVerifier: Bip340EventVerifier(),
        cache: MemCacheManager(),
        bootstrapRelays: [],
      ),
    );
    addTearDown(ndk.destroy);
  });

  test('a server serving bytes of another hash is skipped', () async {
    final cache = await openTestBlossomCache('blob_download_hash');
    final wrong = await _serve((path) => path == '/$hash' ? [9, 9, 9] : null);
    final right = await _serve((path) => path == '/$hash' ? bytes : null);

    final fetched = await fetchOrLoadEncryptedBlob(
      blossomHash: hash,
      involvedPubkeys: const [],
      cache: cache,
      ndk: ndk,
      pinFor: 'alice',
      defaultBlossomServers: [wrong, '$right/'],
    );

    expect(fetched, bytes);
    expect(await cache.get(hash), bytes);
    expect((await cache.head(hash))!.pinnedBy, {blobPinHolder('alice')});
  });

  test('the servers come from the 10063 lists in the NDK cache', () async {
    final cache = await openTestBlossomCache('blob_download_lists');
    final server = await _serve((path) => path == '/$hash' ? bytes : null);
    final sender = Bip340.generatePrivateKey().publicKey;
    await ndk.config.cache.saveEvent(
      Nip01Event(
        pubKey: sender,
        kind: 10063,
        tags: [
          ['server', server],
        ],
        content: '',
      ),
    );

    final fetched = await fetchOrLoadEncryptedBlob(
      blossomHash: hash,
      involvedPubkeys: [Bip340.generatePrivateKey().publicKey, sender],
      cache: cache,
      ndk: ndk,
      pinFor: 'alice',
    );

    expect(fetched, bytes);
  });

  group('under a size limit', () {
    Future<Uint8List> fetch(
      String cacheName,
      String server, {
      required int maxSize,
      int? declaredSize,
    }) async => fetchOrLoadEncryptedBlob(
      blossomHash: hash,
      involvedPubkeys: const [],
      cache: await openTestBlossomCache(cacheName),
      ndk: ndk,
      pinFor: 'alice',
      defaultBlossomServers: [server],
      maxSize: maxSize,
      declaredSize: declaredSize,
    );

    Matcher tooLarge(int? size) => throwsA(
      isA<BlobTooLargeException>().having((e) => e.size, 'size', size),
    );

    test('a declared size past it is refused without a request', () async {
      final requests = <String>[];
      final server = await _serve((_) => bytes, requests: requests);

      await expectLater(
        fetch('blob_limit_declared', server, maxSize: 2, declaredSize: 3),
        tooLarge(3),
      );
      expect(requests, isEmpty);
    });

    test('a server announcing more than it is not read', () async {
      final server = await _serve((_) => bytes, announceLength: true);

      await expectLater(
        fetch('blob_limit_announced', server, maxSize: 2, declaredSize: 2),
        tooLarge(3),
      );
    });

    test('a body running past it unannounced stops the download', () async {
      final server = await _serve((_) => bytes);

      await expectLater(
        fetch('blob_limit_streamed', server, maxSize: 2, declaredSize: 2),
        tooLarge(null),
      );
    });

    test('a blob within it is downloaded', () async {
      final server = await _serve((_) => bytes, announceLength: true);

      expect(await fetch('blob_limit_within', server, maxSize: 3), bytes);
    });

    test('a cached blob is used whatever its size', () async {
      final cache = await openTestBlossomCache('blob_limit_cached');
      await cache.put(bytes, sha256: hash, type: 'application/octet-stream');
      final requests = <String>[];
      final server = await _serve((_) => bytes, requests: requests);

      final fetched = await fetchOrLoadEncryptedBlob(
        blossomHash: hash,
        involvedPubkeys: const [],
        cache: cache,
        ndk: ndk,
        pinFor: 'alice',
        defaultBlossomServers: [server],
        maxSize: 0,
        declaredSize: 3,
      );

      expect(fetched, bytes);
      expect(requests, isEmpty);
    });
  });
}

/// A local HTTP server answering each GET with [body], or 404 when it gives
/// null, in chunks unless it [announceLength]. Each path asked for is added to
/// [requests]. Returns its base URL.
Future<String> _serve(
  List<int>? Function(String path) body, {
  bool announceLength = false,
  List<String>? requests,
}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  server.listen((request) async {
    requests?.add(request.uri.path);
    final bytes = body(request.uri.path);
    if (bytes == null) {
      request.response.statusCode = HttpStatus.notFound;
    } else {
      if (announceLength) {
        request.response.contentLength = bytes.length;
      } else {
        request.response.headers.chunkedTransferEncoding = true;
      }
      request.response.add(bytes);
    }
    await request.response.close();
  });
  return 'http://localhost:${server.port}';
}
