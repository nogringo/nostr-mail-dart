import 'dart:convert';
import 'dart:typed_data';

import 'package:blossom_cache/blossom_cache.dart';
import 'package:cryptography/cryptography.dart';
import 'package:http/http.dart' as http;
import 'package:ndk/ndk.dart';

import '../constants.dart';
import '../exceptions.dart';

/// The [BlossomCache] pin holder for [pubkey]'s blobs. Prefixed because the
/// cache belongs to the caller and may be shared with other consumers.
String blobPinHolder(String pubkey) => 'nostr_mail:$pubkey';

/// Return the encrypted Blossom blob for [blossomHash], pinned on behalf of
/// the [reader] account so it is exempt from LRU eviction until that account
/// releases it.
///
/// Fast path: read from [cache] if present.
///
/// Slow path: download from the Blossom inbox servers of [reader], then its
/// Blossom servers, then the defaults, then the servers of [sender] when
/// given, and store the bytes in [cache]. A server learns when and from which
/// address a blob is fetched, and a sender may run its own, so give [sender]
/// only when the reader asked for this blob.
///
/// The reader's own servers get a BUD-11 `get` token signed by [reader],
/// since an inbox server may serve a blob only to the pubkeys that pin it
/// (BUD: Inbox servers). The others are asked anonymously.
///
/// [maxSize] bounds what the slow path downloads, never what the cache holds.
/// A [declaredSize] above it, or a [maxSize] of 0, is refused without a
/// request, and a download is abandoned once a server announces or sends more.
///
/// Throws a [BlobTooLargeException] past [maxSize], and a
/// [NostrMailException] when no server serves the blob.
Future<Uint8List> fetchOrLoadEncryptedBlob({
  required String blossomHash,
  required String reader,
  required BlossomCache cache,
  required Ndk ndk,
  String? sender,
  List<String>? defaultBlossomServers,
  int? maxSize,
  int? declaredSize,
}) async {
  final cached = await cache.get(blossomHash);
  if (cached != null) {
    // Another account may hold the only pin and release it on logout.
    await cache.pin(blossomHash, by: blobPinHolder(reader));
    return cached;
  }

  if (maxSize != null &&
      (maxSize == 0 || (declaredSize != null && declaredSize > maxSize))) {
    throw BlobTooLargeException(
      blossomHash,
      maxSize: maxSize,
      size: declaredSize,
    );
  }

  final own = await readerBlossomServers(ndk.config.cache, reader);
  final bytes = await _download(
    blossomHash,
    await blobServers(
      ndk: ndk,
      reader: reader,
      sender: sender,
      defaultBlossomServers: defaultBlossomServers,
    ),
    authorize: (server) =>
        own.contains(server) ? _getAuthorization(ndk, reader, server) : null,
    maxSize: maxSize,
  );

  await cache.put(
    bytes,
    sha256: blossomHash,
    type: 'application/octet-stream',
    pinBy: blobPinHolder(reader),
  );

  return bytes;
}

/// BUD-01 `GET /<sha256>` on each of [servers] in turn, with the
/// `Authorization` header [authorize] gives a server, if any. Bytes that do
/// not hash to [sha256] are skipped, so a wrong server never reaches the
/// cache. A blob past [maxSize] stops the download for good: every server
/// holds the same bytes.
Future<Uint8List> _download(
  String sha256,
  List<String> servers, {
  required Future<String?>? Function(String server) authorize,
  int? maxSize,
}) async {
  final client = http.Client();
  Object? lastError;
  try {
    for (final server in servers) {
      try {
        final request = http.Request('GET', blobUrl(server, sha256));
        if (await authorize(server) case final authorization?) {
          request.headers['Authorization'] = authorization;
        }
        final response = await client.send(request);
        if (response.statusCode != 200) {
          await response.stream.listen(null).cancel();
          lastError = '$server answered HTTP ${response.statusCode}';
          continue;
        }
        final announced = response.contentLength;
        if (maxSize != null && announced != null && announced > maxSize) {
          await response.stream.listen(null).cancel();
          throw BlobTooLargeException(
            sha256,
            maxSize: maxSize,
            size: announced,
          );
        }
        final bytes = await _readUpTo(response.stream, maxSize);
        // What was declared or announced was at most maxSize, so it was wrong.
        if (bytes == null) {
          throw BlobTooLargeException(sha256, maxSize: maxSize!);
        }
        if (await _sha256Hex(bytes) != sha256.toLowerCase()) {
          lastError = '$server served bytes of another hash';
          continue;
        }
        return bytes;
      } on BlobTooLargeException {
        rethrow;
      } catch (error) {
        lastError = error;
      }
    }
  } finally {
    client.close();
  }
  throw NostrMailException(
    'No Blossom server served blob $sha256. Last error: $lastError',
  );
}

/// The bytes of [stream], or null as soon as they exceed [maxSize].
Future<Uint8List?> _readUpTo(Stream<List<int>> stream, int? maxSize) async {
  final builder = BytesBuilder(copy: false);
  await for (final chunk in stream) {
    builder.add(chunk);
    if (maxSize != null && builder.length > maxSize) return null;
  }
  return builder.takeBytes();
}

Future<String> _sha256Hex(List<int> bytes) async {
  final hash = await Sha256().hash(bytes);
  return hash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

/// The BUD-01 URL of blob [sha256] on [server].
Uri blobUrl(String server, String sha256) {
  var trimmed = server.trim();
  while (trimmed.endsWith('/')) {
    trimmed = trimmed.substring(0, trimmed.length - 1);
  }
  return Uri.parse('$trimmed/$sha256');
}

/// Build the ordered, deduplicated list of Blossom servers to query when
/// [reader] downloads a blob.
///
/// Order of priority:
/// 1. [readerBlossomServers]: the Blossom inbox servers of [reader], then its
///    BUD-03 servers, as the NDK cache holds them. A sender uploads to its
///    recipients' inbox servers, or their BUD-03 servers without an inbox
///    list, or the defaults without either.
/// 2. [defaultBlossomServers] supplied by the consumer (typically a test
///    injection point, or an organization's preferred servers).
/// 3. [recommendedBlossomServers] as a public last resort.
/// 4. BUD-03 published servers of [sender], when given.
///
/// Blossom blobs are content-addressed and un-authenticated, so any server
/// holding the bytes can serve them.
Future<List<String>> blobServers({
  required Ndk ndk,
  required String reader,
  String? sender,
  List<String>? defaultBlossomServers,
}) async {
  // LinkedHashSet preserves first-insertion order while deduping.
  final ordered = <String>{
    ...await readerBlossomServers(ndk.config.cache, reader),
    ...?defaultBlossomServers,
    ...recommendedBlossomServers,
    if (sender != null) ...await cachedBlossomServers(ndk.config.cache, sender),
  };
  return ordered.toList();
}

/// Where [pubkey] looks for the blobs sent to it: its Blossom inbox servers,
/// then its Blossom servers (BUD: Inbox servers), as [cache] holds them.
Future<List<String>> readerBlossomServers(
  CacheManager cache,
  String pubkey,
) async => {
  ...await _cachedServerList(cache, pubkey, blossomInboxServerListKind),
  ...await cachedBlossomServers(cache, pubkey),
}.toList();

/// The servers of [pubkey]'s latest kind 10063 in [cache], empty when it holds
/// none. Never queries a relay: the sync keeps the account's own list there,
/// and the upload queue's lookups keep the others'.
Future<List<String>> cachedBlossomServers(CacheManager cache, String pubkey) =>
    _cachedServerList(cache, pubkey, blossomServerListKind);

Future<List<String>> _cachedServerList(
  CacheManager cache,
  String pubkey,
  int kind,
) async {
  final events = await cache.loadEvents(pubKeys: [pubkey], kinds: [kind]);
  if (events.isEmpty) return const [];
  final latest = events.reduce((a, b) => a.createdAt >= b.createdAt ? a : b);
  return [
    for (final tag in latest.tags)
      if (tag.length > 1 && tag[0] == 'server') tag[1],
  ];
}

/// The `Authorization` header carrying [event], in base64url without padding
/// (BUD-11).
String blossomAuthorizationHeader(Nip01Event event) {
  final json = jsonEncode(Nip01EventModel.fromEntity(event).toJson());
  return 'Nostr ${base64Url.encode(utf8.encode(json)).replaceAll('=', '')}';
}

/// Covers a whole sync, so a remote signer is asked once per server rather
/// than once per blob.
const _getAuthorizationValidity = Duration(hours: 1);
const _getAuthorizationRenewal = Duration(minutes: 5);

final _getAuthorizations =
    <String, ({Future<String?> header, int expiresAt})>{};

/// The `get` token (BUD-11) of [reader] for [server], scoped to its domain and
/// reused until shortly before it expires. Null when [reader] cannot sign or
/// its signer fails, so the server is asked anonymously.
Future<String?> _getAuthorization(Ndk ndk, String reader, String server) {
  final domain = Uri.parse(server).host;
  final key = '$reader|$domain';
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final cached = _getAuthorizations[key];
  if (cached != null &&
      cached.expiresAt - now > _getAuthorizationRenewal.inSeconds) {
    return cached.header;
  }
  final signer = ndk.accounts.accounts[reader]?.signer;
  if (signer == null || !signer.canSign()) return Future.value(null);

  final expiresAt = now + _getAuthorizationValidity.inSeconds;
  final header = signer
      .sign(
        Nip01Event(
          pubKey: reader,
          kind: blossomAuthorizationKind,
          createdAt: now,
          content: 'Get blobs',
          tags: [
            ['t', 'get'],
            ['expiration', '$expiresAt'],
            ['server', domain],
          ],
        ),
      )
      .then<String?>(
        (signed) =>
            signed.pubKey == reader ? blossomAuthorizationHeader(signed) : null,
      )
      .catchError((Object _) => null);
  header.then((value) {
    if (value == null && identical(_getAuthorizations[key]?.header, header)) {
      _getAuthorizations.remove(key);
    }
  });
  _getAuthorizations[key] = (header: header, expiresAt: expiresAt);
  return header;
}
