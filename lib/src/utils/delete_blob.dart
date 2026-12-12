import 'package:http/http.dart' as http;
import 'package:ndk/ndk.dart';

import '../constants.dart';
import 'blob_fetcher.dart';

/// Hashes one authorization covers, so its header stays well under the 8 KiB
/// many servers accept.
const _hashesPerAuthorization = 40;

/// BUD-12 `DELETE /<sha256>` of each of [sha256s] on each of [servers],
/// authorized by kind 24242 events that [signer] signs (BUD-11), one per
/// [_hashesPerAuthorization] blobs. On a server that pins, this removes the
/// signer's pin alone (Blob pinning BUD). A server that fails is skipped.
Future<void> deleteBlobs({
  required Iterable<String> sha256s,
  required List<String> servers,
  required EventSigner signer,
}) async {
  final hashes = sha256s.toSet().toList();
  if (servers.isEmpty || hashes.isEmpty) return;
  final domains = servers.map((s) => Uri.parse(s).host).toSet();

  final client = http.Client();
  try {
    for (
      var start = 0;
      start < hashes.length;
      start += _hashesPerAuthorization
    ) {
      final chunk = hashes.sublist(
        start,
        (start + _hashesPerAuthorization).clamp(0, hashes.length),
      );
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final authorization = await signer.sign(
        Nip01Event(
          pubKey: signer.getPublicKey(),
          kind: blossomAuthorizationKind,
          createdAt: now,
          content: chunk.length == 1 ? 'Delete blob' : 'Delete blobs',
          tags: [
            ['t', 'delete'],
            for (final sha256 in chunk) ['x', sha256],
            ['expiration', '${now + const Duration(minutes: 5).inSeconds}'],
            for (final domain in domains) ['server', domain],
          ],
        ),
      );
      final header = blossomAuthorizationHeader(authorization);
      await Future.wait(
        servers.map((server) async {
          for (final sha256 in chunk) {
            await client
                .delete(
                  blobUrl(server, sha256),
                  headers: {'Authorization': header},
                )
                .then<void>((_) {}, onError: (_) {});
          }
        }),
      );
    }
  } finally {
    client.close();
  }
}
