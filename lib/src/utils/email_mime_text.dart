import 'dart:convert';

import 'package:blossom_cache/blossom_cache.dart';
import 'package:ndk/ndk.dart';

import '../storage/gift_wrap_repository.dart';
import 'blob_fetcher.dart';
import 'decrypt_blob.dart';

/// The original MIME text of email [id], attachments included: decrypted from
/// its Blossom blob, or the content of its rumor or public event.
///
/// Null when that source is not available locally. Throws when the blob is
/// neither cached nor downloadable.
Future<String?> emailMimeText({
  required String id,
  required String senderPubkey,
  required String recipientPubkey,
  required String? blossomHash,
  required String? decryptionKey,
  required String? decryptionNonce,
  required Ndk ndk,
  required BlossomCache cache,
  required GiftWrapRepository giftWraps,
  List<String>? defaultBlossomServers,
}) async {
  if (blossomHash != null) {
    if (decryptionKey == null || decryptionNonce == null) return null;
    final encrypted = await fetchOrLoadEncryptedBlob(
      blossomHash: blossomHash,
      involvedPubkeys: [senderPubkey, recipientPubkey],
      defaultBlossomServers: defaultBlossomServers,
      cache: cache,
      ndk: ndk,
      pinFor: recipientPubkey,
    );
    final decrypted = await decryptBlob(
      encryptedBytes: encrypted,
      key: decryptionKey,
      nonce: decryptionNonce,
    );
    return utf8.decode(decrypted);
  }

  final record = await giftWraps.getByRumorIdForRecipient(
    id,
    recipientPubkey: recipientPubkey,
  );
  final content = record?['rumor'] != null
      ? Nip01EventModel.fromJson(record!['rumor'] as Map).content
      : (await ndk.config.cache.loadEvent(id))?.content;
  return content == null || content.isEmpty ? null : content;
}
