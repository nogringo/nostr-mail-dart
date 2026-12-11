import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Opens a blob made by `encryptBlob`: the ciphertext followed by its MAC,
/// with [key] and [nonce] in base64.
///
/// Throws a [FormatException] for bytes shorter than the MAC.
Future<Uint8List> decryptBlob({
  required Uint8List encryptedBytes,
  required String key,
  required String nonce,
}) async {
  final algorithm = AesGcm.with256bits();
  final macLength = algorithm.macAlgorithm.macLength;
  if (encryptedBytes.length < macLength) {
    throw FormatException(
      'Encrypted blob of ${encryptedBytes.length} bytes, shorter than its '
      '$macLength-byte MAC',
    );
  }
  final macStart = encryptedBytes.length - macLength;
  final decrypted = await algorithm.decrypt(
    SecretBox(
      encryptedBytes.sublist(0, macStart),
      nonce: base64Decode(nonce),
      mac: Mac(encryptedBytes.sublist(macStart)),
    ),
    secretKey: SecretKey(base64Decode(key)),
  );
  return Uint8List.fromList(decrypted);
}
