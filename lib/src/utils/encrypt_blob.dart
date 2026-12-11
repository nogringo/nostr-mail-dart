import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:nostr_mail/src/models/encrypted_blob.dart';

/// [bytes] encrypted with AES-256-GCM under a fresh key: the ciphertext
/// followed by its MAC, with the key and nonce in base64.
Future<EncryptedBlob> encryptBlob(Uint8List bytes) async {
  final algorithm = AesGcm.with256bits();
  final secretKey = await algorithm.newSecretKey();
  final secretBox = await algorithm.encrypt(bytes, secretKey: secretKey);
  return EncryptedBlob(
    bytes: Uint8List.fromList([
      ...secretBox.cipherText,
      ...secretBox.mac.bytes,
    ]),
    key: base64Encode(await secretKey.extractBytes()),
    nonce: base64Encode(secretBox.nonce),
  );
}
