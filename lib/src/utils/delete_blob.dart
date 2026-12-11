import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:ndk/ndk.dart';

import '../constants.dart';
import 'blob_fetcher.dart';

/// BUD-02 `DELETE /<sha256>` on each of [servers], all authorized by one kind
/// 24242 that [signer] signs (BUD-11). A server that fails is skipped.
Future<void> deleteBlob({
  required String sha256,
  required List<String> servers,
  required EventSigner signer,
}) async {
  if (servers.isEmpty) return;
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final authorization = await signer.sign(
    Nip01Event(
      pubKey: signer.getPublicKey(),
      kind: blossomAuthorizationKind,
      createdAt: now,
      content: 'Delete blob',
      tags: [
        ['t', 'delete'],
        ['x', sha256],
        ['expiration', '${now + const Duration(minutes: 5).inSeconds}'],
        for (final host in servers.map((s) => Uri.parse(s).host).toSet())
          ['server', host],
      ],
    ),
  );
  final json = jsonEncode(Nip01EventModel.fromEntity(authorization).toJson());
  final header =
      'Nostr ${base64Url.encode(utf8.encode(json)).replaceAll('=', '')}';

  final client = http.Client();
  try {
    await Future.wait(
      servers.map(
        (server) => client
            .delete(blobUrl(server, sha256), headers: {'Authorization': header})
            .then<void>((_) {}, onError: (_) {}),
      ),
    );
  } finally {
    client.close();
  }
}
