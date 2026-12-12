import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' show Sha256;
import 'package:ndk/ndk.dart';
import 'package:ndk/shared/nips/nip01/bip340.dart';
import 'package:ndk/shared/nips/nip01/key_pair.dart';
import 'package:nostr_mail/src/constants.dart';
import 'package:nostr_mail/src/exceptions.dart';
import 'package:nostr_mail/src/utils/blob_fetcher.dart';
import 'package:nostr_mail/src/utils/delete_blob.dart';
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
      reader: 'alice',
      cache: cache,
      ndk: ndk,
      defaultBlossomServers: [wrong, '$right/'],
    );

    expect(fetched, bytes);
    expect(await cache.get(hash), bytes);
    expect((await cache.head(hash))!.pinnedBy, {blobPinHolder('alice')});
  });

  test('the servers come from the 10063 list in the NDK cache', () async {
    final cache = await openTestBlossomCache('blob_download_lists');
    final server = await _serve((path) => path == '/$hash' ? bytes : null);
    final reader = Bip340.generatePrivateKey().publicKey;
    await _saveServerList(ndk, reader, [server]);

    final fetched = await fetchOrLoadEncryptedBlob(
      blossomHash: hash,
      reader: reader,
      cache: cache,
      ndk: ndk,
    );

    expect(fetched, bytes);
  });

  group('the servers asked', () {
    late String reader;
    late String sender;

    setUp(() async {
      reader = Bip340.generatePrivateKey().publicKey;
      sender = Bip340.generatePrivateKey().publicKey;
      await _saveServerList(ndk, reader, ['https://reader.example']);
      await _saveServerList(ndk, sender, ['https://sender.example']);
    });

    test('are the reader\'s then the defaults, never the sender\'s', () async {
      expect(
        await blobServers(
          ndk: ndk,
          reader: reader,
          defaultBlossomServers: ['https://default.example'],
        ),
        [
          'https://reader.example',
          'https://default.example',
          ...recommendedBlossomServers,
        ],
      );
    });

    test('end with the sender\'s when it is given', () async {
      final servers = await blobServers(
        ndk: ndk,
        reader: reader,
        sender: sender,
      );

      expect(servers.first, 'https://reader.example');
      expect(servers.last, 'https://sender.example');
    });
  });

  group('the reader\'s own servers', () {
    late KeyPair reader;

    setUp(() => reader = Bip340.generatePrivateKey());

    void logIn() => ndk.accounts.loginPrivateKey(
      pubkey: reader.publicKey,
      privkey: reader.privateKey!,
    );

    test('start with its inbox servers, then its Blossom servers', () async {
      await _saveServerList(ndk, reader.publicKey, ['https://blossom.example']);
      await _saveServerList(ndk, reader.publicKey, [
        'https://inbox.example',
      ], kind: blossomInboxServerListKind);

      expect(
        await blobServers(
          ndk: ndk,
          reader: reader.publicKey,
          defaultBlossomServers: ['https://default.example'],
        ),
        [
          'https://inbox.example',
          'https://blossom.example',
          'https://default.example',
          ...recommendedBlossomServers,
        ],
      );
    });

    test('get a get token from the reader, the others none', () async {
      logIn();
      final ownAuthorizations = <String?>[];
      final otherAuthorizations = <String?>[];
      final own = await _serve((_) => null, authorizations: ownAuthorizations);
      final other = await _serve(
        (path) => path == '/$hash' ? bytes : null,
        authorizations: otherAuthorizations,
      );
      await _saveServerList(ndk, reader.publicKey, [
        own,
      ], kind: blossomInboxServerListKind);

      final fetched = await fetchOrLoadEncryptedBlob(
        blossomHash: hash,
        reader: reader.publicKey,
        cache: await openTestBlossomCache('blob_download_get_token'),
        ndk: ndk,
        defaultBlossomServers: [other],
      );

      expect(fetched, bytes);
      expect(otherAuthorizations, [null]);
      final token = _decodeAuthorization(ownAuthorizations.single!);
      expect(token.kind, blossomAuthorizationKind);
      expect(token.pubKey, reader.publicKey);
      expect(token.getFirstTag('t'), 'get');
      expect(token.getFirstTag('server'), 'localhost');
      expect(token.getFirstTag('x'), isNull);
      expect(
        int.parse(token.getFirstTag('expiration')!),
        greaterThan(token.createdAt),
      );
      expect(
        await Bip340EventVerifier(useIsolate: false).verify(token),
        isTrue,
      );
    });

    test('ask anonymously for a reader that cannot sign', () async {
      final authorizations = <String?>[];
      final own = await _serve(
        (path) => path == '/$hash' ? bytes : null,
        authorizations: authorizations,
      );
      await _saveServerList(ndk, reader.publicKey, [own]);

      final fetched = await fetchOrLoadEncryptedBlob(
        blossomHash: hash,
        reader: reader.publicKey,
        cache: await openTestBlossomCache('blob_download_anonymous'),
        ndk: ndk,
      );

      expect(fetched, bytes);
      expect(authorizations, [null]);
    });

    test('reuse one token for every blob of a server', () async {
      logIn();
      final other = Uint8List.fromList([7, 8, 9]);
      final otherHash = (await Sha256().hash(
        other,
      )).bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      final authorizations = <String?>[];
      final own = await _serve(
        (path) => switch (path) {
          final p when p == '/$hash' => bytes,
          final p when p == '/$otherHash' => other,
          _ => null,
        },
        authorizations: authorizations,
      );
      await _saveServerList(ndk, reader.publicKey, [own]);
      final cache = await openTestBlossomCache('blob_download_token_reuse');

      for (final blob in [hash, otherHash]) {
        await fetchOrLoadEncryptedBlob(
          blossomHash: blob,
          reader: reader.publicKey,
          cache: cache,
          ndk: ndk,
        );
      }

      expect(authorizations, hasLength(2));
      expect(authorizations.toSet(), hasLength(1));
      expect(authorizations.first, isNotNull);
    });
  });

  test(
    'deleteBlobs signs one token per 40 blobs, each naming its own',
    () async {
      final keys = Bip340.generatePrivateKey();
      final requests = <String>[];
      final authorizations = <String?>[];
      final server = await _serve(
        (_) => null,
        requests: requests,
        authorizations: authorizations,
      );
      final hashes = [for (var i = 0; i < 45; i++) i.toRadixString(16) * 2];

      await deleteBlobs(
        sha256s: hashes,
        servers: [server],
        signer: Bip340EventSigner(
          privateKey: keys.privateKey,
          publicKey: keys.publicKey,
        ),
      );

      expect(requests, [for (final hash in hashes) '/$hash']);
      expect(authorizations.toSet(), hasLength(2));
      for (final (i, header) in authorizations.indexed) {
        final token = _decodeAuthorization(header!);
        expect(token.getFirstTag('t'), 'delete');
        expect(token.getTags('x'), contains(hashes[i]));
        expect(token.getTags('x'), hasLength(i < 40 ? 40 : 5));
      }
    },
  );

  group('under a size limit', () {
    Future<Uint8List> fetch(
      String cacheName,
      String server, {
      required int maxSize,
      int? declaredSize,
    }) async => fetchOrLoadEncryptedBlob(
      blossomHash: hash,
      reader: 'alice',
      cache: await openTestBlossomCache(cacheName),
      ndk: ndk,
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

    test('of 0 nothing is requested, even with no declared size', () async {
      final requests = <String>[];
      final server = await _serve((_) => bytes, requests: requests);

      await expectLater(
        fetch('blob_limit_zero', server, maxSize: 0),
        tooLarge(null),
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
        reader: 'alice',
        cache: cache,
        ndk: ndk,
        defaultBlossomServers: [server],
        maxSize: 0,
        declaredSize: 3,
      );

      expect(fetched, bytes);
      expect(requests, isEmpty);
    });
  });
}

Future<void> _saveServerList(
  Ndk ndk,
  String pubkey,
  List<String> servers, {
  int kind = blossomServerListKind,
}) => ndk.config.cache.saveEvent(
  Nip01Event(
    pubKey: pubkey,
    kind: kind,
    tags: [
      for (final server in servers) ['server', server],
    ],
    content: '',
  ),
);

/// The kind 24242 event of an `Authorization: Nostr` header (BUD-11).
Nip01Event _decodeAuthorization(String header) => Nip01EventModel.fromJson(
  jsonDecode(
    utf8.decode(
      base64Url.decode(base64Url.normalize(header.substring('Nostr '.length))),
    ),
  ),
);

/// A local HTTP server answering each GET with [body], or 404 when it gives
/// null, in chunks unless it [announceLength]. Each path asked for is added to
/// [requests], and its `Authorization` header to [authorizations]. Returns
/// its base URL.
Future<String> _serve(
  List<int>? Function(String path) body, {
  bool announceLength = false,
  List<String>? requests,
  List<String?>? authorizations,
}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  server.listen((request) async {
    requests?.add(request.uri.path);
    authorizations?.add(request.headers.value('authorization'));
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
