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
/// Slow path: download from the Blossom servers of [reader], then the
/// defaults, then the servers of [sender] when given, and store the bytes in
/// [cache]. A server learns when and from which address a blob is fetched,
/// and a sender may run its own, so give [sender] only when the reader asked
/// for this blob.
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

  final bytes = await _download(
    blossomHash,
    await blobServers(
      ndk: ndk,
      reader: reader,
      sender: sender,
      defaultBlossomServers: defaultBlossomServers,
    ),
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

/// BUD-01 `GET /<sha256>` on each of [servers] in turn. Bytes that do not
/// hash to [sha256] are skipped, so a wrong server never reaches the cache.
/// A blob past [maxSize] stops the download for good: every server holds the
/// same bytes.
Future<Uint8List> _download(
  String sha256,
  List<String> servers, {
  int? maxSize,
}) async {
  final client = http.Client();
  Object? lastError;
  try {
    for (final server in servers) {
      try {
        final response = await client.send(
          http.Request('GET', blobUrl(server, sha256)),
        );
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
/// 1. BUD-03 published servers of [reader], as the NDK cache holds them. A
///    sender uploads to its recipients' servers (Large MIME Support), or to
///    the defaults for a recipient without a list.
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
    ...await cachedBlossomServers(ndk.config.cache, reader),
    ...?defaultBlossomServers,
    ...recommendedBlossomServers,
    if (sender != null) ...await cachedBlossomServers(ndk.config.cache, sender),
  };
  return ordered.toList();
}

/// The servers of [pubkey]'s latest kind 10063 in [cache], empty when it holds
/// none. Never queries a relay: the sync keeps the account's own list there,
/// and the upload queue's lookups keep the others'.
Future<List<String>> cachedBlossomServers(
  CacheManager cache,
  String pubkey,
) async {
  final events = await cache.loadEvents(
    pubKeys: [pubkey],
    kinds: [blossomServerListKind],
  );
  if (events.isEmpty) return const [];
  final latest = events.reduce((a, b) => a.createdAt >= b.createdAt ? a : b);
  return [
    for (final tag in latest.tags)
      if (tag.length > 1 && tag[0] == 'server') tag[1],
  ];
}
