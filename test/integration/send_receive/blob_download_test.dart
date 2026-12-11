import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:ndk/ndk.dart';
import 'package:ndk/shared/nips/nip01/bip340.dart';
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
}

/// A local HTTP server answering each GET with [body], or 404 when it gives
/// null. Returns its base URL.
Future<String> _serve(List<int>? Function(String path) body) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  server.listen((request) async {
    final bytes = body(request.uri.path);
    if (bytes == null) {
      request.response.statusCode = HttpStatus.notFound;
    } else {
      request.response.add(bytes);
    }
    await request.response.close();
  });
  return 'http://localhost:${server.port}';
}
