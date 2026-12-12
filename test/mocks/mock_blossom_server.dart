import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:ndk/shared/logger/logger.dart';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';

class MockBlossomServer {
  // In-memory storage for blobs
  final Map<String, _BlobEntry> _blobs = {};
  final int port;
  HttpServer? _server;

  /// Status every upload is refused with, when set.
  final int? rejectUploadsWith;

  /// Serves a blob only to the pubkeys that pin it, with a `get` token, as a
  /// private inbox server does (Blob pinning BUD).
  final bool private;

  /// Every `GET /<sha256>`, with the pubkey of its `get` token if any.
  final List<({String sha256, String? pubkey})> gets = [];

  /// Every authorized `DELETE /<sha256>`, with the pubkey of its token.
  final List<({String sha256, String pubkey})> deletes = [];

  /// report kind
  static const int kReport = 1984;

  MockBlossomServer({
    this.port = 3000,
    this.rejectUploadsWith,
    this.private = false,
  });

  /// The pubkeys pinning [sha256], empty when the blob is not stored.
  Set<String> pinsOf(String sha256) => {...?_blobs[sha256]?.pinnedBy};

  Router _createRouter() {
    final router = Router();

    // GET /<sha256> - Get Blob
    router.get('/<sha256>', (Request request, String sha256) {
      final reader = _authEvent(request, 'get')?['pubkey'] as String?;
      gets.add((sha256: sha256, pubkey: reader));
      if (!_blobs.containsKey(sha256) ||
          (private && !_blobs[sha256]!.pinnedBy.contains(reader))) {
        return Response.notFound('Blob not found');
      }
      return Response.ok(
        _blobs[sha256]!.data,
        headers: {'Content-Type': _blobs[sha256]!.contentType},
      );
    });

    // GET /static/test.txt - Static test file endpoint
    router.get('/static/test.txt', (Request request) {
      return Response.ok(
        'Static file content for testing',
        headers: {'Content-Type': 'text/plain'},
      );
    });

    // HEAD /<sha256> - Has Blob
    router.head('/<sha256>', (Request request, String sha256) {
      if (!_blobs.containsKey(sha256)) {
        return Response.notFound('Blob not found');
      }
      return Response(
        200,
        headers: {
          'Content-Length': _blobs[sha256]!.data.length.toString(),
          'Content-Type': _blobs[sha256]!.contentType,
        },
      );
    });

    // PUT /upload - Upload Blob
    router.put('/upload', (Request request) async {
      if (rejectUploadsWith case final status?) {
        return Response(status, body: 'refused by the mock');
      }

      final authEvent = _authEvent(request, 'upload');
      if (authEvent == null) {
        return Response.forbidden('Missing or invalid authorization');
      }
      final uploader = authEvent['pubkey'] as String;

      // Read the request body
      final bytes = await request.read().expand((chunk) => chunk).toList();
      final data = Uint8List.fromList(bytes);

      final sha256 = _computeSha256(data);
      final contentType =
          request.headers['content-type'] ?? 'application/octet-stream';

      final pins = _pinsOf(authEvent);
      final existing = _blobs[sha256];
      if (existing != null) {
        existing.pinnedBy.addAll(pins);
      } else {
        _blobs[sha256] = _BlobEntry(
          data: data,
          contentType: contentType,
          uploader: uploader,
          uploadedAt: DateTime.now(),
          pinnedBy: pins,
        );
      }

      return Response.ok(
        json.encode({
          'url': 'http://localhost:$port/$sha256',
          'sha256': sha256,
          'size': data.length,
          'type': contentType,
          'uploaded': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        }),
        headers: {'Content-Type': 'application/json'},
      );
    });

    // GET /list/<pubkey> - List Blobs
    router.get('/list/<pubkey>', (Request request, String pubkey) {
      if (_authEvent(request, 'list') == null) {
        return Response.forbidden('Missing or invalid authorization');
      }

      final since = int.tryParse(request.url.queryParameters['since'] ?? '');
      final until = int.tryParse(request.url.queryParameters['until'] ?? '');

      final blobs = _blobs.entries
          .where((entry) => entry.value.uploader == pubkey)
          .where((entry) {
            final timestamp =
                entry.value.uploadedAt.millisecondsSinceEpoch ~/ 1000;
            if (since != null && timestamp < since) return false;
            if (until != null && timestamp > until) return false;
            return true;
          })
          .map(
            (entry) => {
              'url': 'http://localhost:$port/${entry.key}',
              'sha256': entry.key,
              'size': entry.value.data.length,
              'type': entry.value.contentType,
              'uploaded': entry.value.uploadedAt.millisecondsSinceEpoch ~/ 1000,
            },
          )
          .toList();

      return Response.ok(
        json.encode(blobs),
        headers: {'Content-Type': 'application/json'},
      );
    });

    // DELETE /<sha256> - Delete Blob
    router.delete('/<sha256>', (Request request, String sha256) {
      final authEvent = _authEvent(request, 'delete');
      if (authEvent == null) {
        return Response.forbidden('Missing or invalid authorization');
      }
      deletes.add((sha256: sha256, pubkey: authEvent['pubkey'] as String));

      if (!_blobs.containsKey(sha256)) {
        return Response.notFound('Blob not found');
      }

      final namesBlob = (authEvent['tags'] as List).any(
        (tag) => tag.length >= 2 && tag[0] == 'x' && tag[1] == sha256,
      );
      // Only the signer's pin goes, and the blob with the last one.
      final pins = _blobs[sha256]!.pinnedBy;
      if (!namesBlob || !pins.remove(authEvent['pubkey'])) {
        return Response.forbidden('Not a pin of this blob');
      }

      if (pins.isEmpty) _blobs.remove(sha256);
      return Response(200);
    });

    router.put('/mirror', (Request request) async {
      final authEvent = _authEvent(request, 'upload');
      if (authEvent == null) {
        return Response.forbidden('Missing or invalid authorization');
      }
      final uploader = authEvent['pubkey'] as String;

      // Parse the request body to get the URL
      final String body = await request.readAsString();
      Map<String, dynamic> requestData;
      try {
        requestData = json.decode(body);
        if (!requestData.containsKey('url')) {
          return Response.badRequest(
            body: 'Request body must contain a "url" field',
          );
        }
      } catch (e) {
        return Response.badRequest(body: 'Invalid JSON body');
      }

      // Download the blob from the provided URL
      try {
        final sourceUrl = requestData['url'];
        final httpClient = HttpClient();
        final request = await httpClient.getUrl(Uri.parse(sourceUrl));
        final response = await request.close();

        if (response.statusCode != 200) {
          await response.drain();
          httpClient.close();
          return Response.internalServerError(
            body: 'Failed to download from source URL: ${response.statusCode}',
          );
        }

        // Read the response data

        final bytes = await response.expand((chunk) => chunk).toList();
        final data = Uint8List.fromList(bytes);

        // compute sha256
        final computedSha256 = _computeSha256(data);

        // Store the blob
        _blobs[computedSha256] = _BlobEntry(
          data: data,
          contentType:
              response.headers.contentType?.toString() ??
              'application/octet-stream',
          uploader: uploader,
          uploadedAt: DateTime.now(),
          pinnedBy: _pinsOf(authEvent),
        );

        httpClient.close();
        // Return the same descriptor format as upload
        return Response.ok(
          json.encode({
            'url': 'http://localhost:$port/$computedSha256',
            'sha256': computedSha256,
            'size': data.length,
            'type': _blobs[computedSha256]!.contentType,
            'uploaded': DateTime.now().millisecondsSinceEpoch ~/ 1000,
          }),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(
          body: 'Failed to mirror blob: ${e.toString()}',
        );
      }
    });

    router.put('/report', (Request request) async {
      final String body = await request.readAsString();
      Map<String, dynamic> requestData;
      try {
        requestData = json.decode(body);
      } catch (e) {
        return Response.badRequest(body: 'Invalid JSON body');
      }
      if (requestData['kind'] != kReport) {
        return Response.badRequest(body: 'Invalid kind');
      }
      return Response.ok(
        '{"status": "ok"}',
        headers: {'Content-Type': 'application/json'},
      );
    });

    return router;
  }

  Future<void> start() async {
    final handler = Pipeline()
        .addMiddleware(logRequests())
        .addHandler(_createRouter().call);

    _server = await serve(handler, 'localhost', port);
    Logger.log.i(() => 'Mock Blossom Server running on port $port');
  }

  Future<void> stop() async {
    await _server?.close();
    _server = null;
  }

  // Helper methods
  String _computeSha256(List<int> data) {
    return sha256.convert(data).toString();
  }

  /// The kind 24242 event of [request]'s `Authorization: Nostr` header when
  /// it authorizes [type], base64url without padding as BUD-11 sends it.
  Map<String, dynamic>? _authEvent(Request request, String type) {
    final header = request.headers['authorization'];
    if (header == null || !header.startsWith('Nostr ')) return null;
    try {
      final event =
          json.decode(
                utf8.decode(
                  base64Url.decode(
                    base64Url.normalize(header.substring('Nostr '.length)),
                  ),
                ),
              )
              as Map<String, dynamic>;
      return _verifyAuthEvent(event, type) ? event : null;
    } catch (_) {
      return null;
    }
  }

  /// Who an upload pins the blob for: its `p` tags, or else its signer.
  static Set<String> _pinsOf(Map<String, dynamic> authEvent) {
    final pins = {
      for (final tag in authEvent['tags'] as List)
        if (tag.length >= 2 && tag[0] == 'p') tag[1] as String,
    };
    return pins.isEmpty ? {authEvent['pubkey'] as String} : pins;
  }

  bool _verifyAuthEvent(Map<String, dynamic> event, String type) {
    // Simple verification for testing purposes
    if (event['kind'] != 24242) return false;

    final tags = List<List<dynamic>>.from(event['tags']);
    final hasTypeTag = tags.any(
      (tag) => tag.length >= 2 && tag[0] == 't' && tag[1] == type,
    );

    return hasTypeTag;
  }
}

class _BlobEntry {
  final Uint8List data;
  final String contentType;
  final String uploader;
  final DateTime uploadedAt;
  final Set<String> pinnedBy;

  _BlobEntry({
    required this.data,
    required this.contentType,
    required this.uploader,
    required this.uploadedAt,
    required this.pinnedBy,
  });
}

// Example usage in tests
void main() async {
  final server = MockBlossomServer(port: 3000);
  await server.start();

  // Run your tests here

  await server.stop();
}
