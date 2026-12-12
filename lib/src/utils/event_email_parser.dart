import 'dart:convert';

import 'package:blossom_cache/blossom_cache.dart';
import 'package:enough_mail_plus/enough_mail.dart';
import 'package:ndk/ndk.dart';

import '../exceptions.dart';
import '../models/email.dart';
import 'attachment_extractor.dart';
import 'blob_fetcher.dart';
import 'decrypt_blob.dart';
import 'summary_tags.dart';

/// Parse a NIP-01 event (kind 1301) into a local [Email] object.
///
/// Handles both inline and Blossom emails automatically:
/// - **Inline emails (< 32KB)**: MIME is in `event.content`
/// - **Blossom emails (≥ 32KB)**: MIME is downloaded from Blossom and decrypted
///
/// ## Usage
/// ```dart
/// final email = await parseEmailEvent(
///   event: rumor,
///   senderPubkey: seal.pubKey,
///   ndk: ndk,
///   recipientPubkey: pubkey,
/// );
/// ```
///
/// ## Parameters
/// - [event]: The unwrapped NIP-01 event (kind 1301)
/// - [senderPubkey]: The author: the seal's pubkey for a gift-wrapped rumor,
///   whose own pubkey proves nothing and may be random; the event's own for a
///   signed public email
/// - [ndk]: NDK instance for Blossom operations
/// - [recipientPubkey]: The recipient's pubkey (for local storage metadata)
/// - [maxBlobSize]: Bytes a Blossom body may weigh, null for no limit. Only
///   what is downloaded counts: a blob already cached is always used
///
/// ## Returns
/// A fully parsed [Email] object ready for local storage and display.
///
/// ## Throws
/// [EmailParseException] if:
/// - Decryption fails
/// - MIME parsing fails
///
/// [BlobTooLargeException] past [maxBlobSize], and [NostrMailException] when
/// no Blossom server serves the body.
Future<Email> parseEmailEvent({
  required Nip01Event event,
  required String senderPubkey,
  required Ndk ndk,
  required String recipientPubkey,
  required BlossomCache blossomCache,
  bool isPublic = false,
  List<String>? defaultBlossomServers,
  int? maxBlobSize,
}) => completeEmail(
  emailEnvelope(
    event: event,
    senderPubkey: senderPubkey,
    recipientPubkey: recipientPubkey,
    isPublic: isPublic,
  ),
  inlineContent: event.content,
  ndk: ndk,
  blossomCache: blossomCache,
  defaultBlossomServers: defaultBlossomServers,
  maxBlobSize: maxBlobSize,
);

/// What [event] tells of its email without downloading anything: who sent it,
/// when, and for a Blossom email the blob holding its body, with the headers
/// its `subject`, `from`, `to` and `date` tags give. The body itself is empty,
/// see [Email.isDownloaded].
Email emailEnvelope({
  required Nip01Event event,
  required String senderPubkey,
  required String recipientPubkey,
  bool isPublic = false,
}) {
  final mailFrom = event.getFirstTag('mail-from');
  final blossomHash = event.getFirstTag('x');
  final createdAt = DateTime.fromMillisecondsSinceEpoch(event.createdAt * 1000);
  return Email(
    id: event.id,
    senderPubkey: senderPubkey,
    recipientPubkey: recipientPubkey,
    lightMimeText: blossomHash == null ? '' : summaryHeaders(event, createdAt),
    attachmentRefs: const [],
    blossomHash: blossomHash,
    decryptionKey: event.getFirstTag('decryption-key'),
    decryptionNonce: event.getFirstTag('decryption-nonce'),
    blobSize: int.tryParse(event.getFirstTag('size') ?? ''),
    createdAt: createdAt,
    isPublic: isPublic,
    // Per nostr-mail-core spec: bridged when the rumor carries mail-from.
    isBridged: mailFrom != null,
    mailFrom: mailFrom,
    isDownloaded: false,
  );
}

/// [envelope] with its body: [inlineContent] when the rumor carries one, else
/// its Blossom blob, downloaded only up to [maxBlobSize] bytes. The servers of
/// its sender are asked last, and only with [trySenderServers]: a sender
/// running one learns when and from where the email is downloaded.
Future<Email> completeEmail(
  Email envelope, {
  String inlineContent = '',
  required Ndk ndk,
  required BlossomCache blossomCache,
  List<String>? defaultBlossomServers,
  int? maxBlobSize,
  bool trySenderServers = false,
}) async {
  final (:mimeString, :blobSize) = await _parseMime(
    ndk: ndk,
    rawContent: inlineContent,
    blossomHash: envelope.blossomHash,
    decryptionKey: envelope.decryptionKey,
    decryptionNonce: envelope.decryptionNonce,
    declaredSize: envelope.blobSize,
    maxSize: maxBlobSize,
    recipientPubkey: envelope.recipientPubkey,
    senderPubkey: trySenderServers ? envelope.senderPubkey : null,
    defaultBlossomServers: defaultBlossomServers,
    blossomCache: blossomCache,
  );

  // Parse RFC 2822 MIME, extract attachments into the blob cache, and keep
  // a light envelope (headers + bodies) for fast querying.
  final mimeMessage = MimeMessage.parseFromText(mimeString);
  final extracted = await extractAttachments(
    mime: mimeMessage,
    cache: blossomCache,
  );

  return Email(
    id: envelope.id,
    senderPubkey: envelope.senderPubkey,
    recipientPubkey: envelope.recipientPubkey,
    lightMimeText: extracted.lightMimeText,
    attachmentRefs: extracted.refs,
    blossomHash: envelope.blossomHash,
    decryptionKey: envelope.decryptionKey,
    decryptionNonce: envelope.decryptionNonce,
    blobSize: blobSize,
    createdAt: envelope.createdAt,
    isPublic: envelope.isPublic,
    isBridged: envelope.isBridged,
    mailFrom: envelope.mailFrom,
    mimeMessage: mimeMessage,
  );
}

/// Internal: Parse MIME from inline content or Blossom, with the size of the
/// blob it came from.
///
/// Returns the unfolded MIME string.
Future<({String mimeString, int? blobSize})> _parseMime({
  required Ndk ndk,
  required String rawContent,
  required String recipientPubkey,
  String? senderPubkey,
  required BlossomCache blossomCache,
  String? blossomHash,
  String? decryptionKey,
  String? decryptionNonce,
  int? declaredSize,
  int? maxSize,
  List<String>? defaultBlossomServers,
}) async {
  if (rawContent.isEmpty && blossomHash != null) {
    if (decryptionKey == null || decryptionNonce == null) {
      throw EmailParseException(
        'Missing decryption key or nonce for Blossom email (hash: $blossomHash)',
      );
    }

    final encryptedBytes = await fetchOrLoadEncryptedBlob(
      blossomHash: blossomHash,
      reader: recipientPubkey,
      sender: senderPubkey,
      defaultBlossomServers: defaultBlossomServers,
      cache: blossomCache,
      ndk: ndk,
      maxSize: maxSize,
      declaredSize: declaredSize,
    );

    // A blob that does not decrypt or is not text is malformed for good,
    // unlike the download above, which is worth another try.
    try {
      return (
        mimeString: utf8.decode(
          await decryptBlob(
            encryptedBytes: encryptedBytes,
            key: decryptionKey,
            nonce: decryptionNonce,
          ),
        ),
        blobSize: encryptedBytes.length,
      );
    } catch (error) {
      throw EmailParseException('Blossom blob $blossomHash: $error');
    }
  }

  return (mimeString: rawContent, blobSize: null);
}
