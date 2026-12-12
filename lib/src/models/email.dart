import 'package:enough_mail_plus/enough_mail.dart';

import '../utils/html_to_text.dart';
import 'attachment_ref.dart';

/// A parsed email.
///
/// Attachment payloads are not held here; their bytes live in the local
/// blob cache. This object only carries [attachmentRefs] (filename, size,
/// sha256) and a light MIME envelope whose attachment parts have empty
/// bodies, so constructing and using an [Email] never decodes megabytes.
///
/// To load attachment bytes on demand, use
/// `NostrMailClient.getAttachmentBytes(email, ref)`.
class Email {
  final String id;

  /// The author: the seal's signer for a gift-wrapped email, never the pubkey
  /// its rumor names.
  final String senderPubkey;
  final String recipientPubkey;
  final bool isPublic;
  final DateTime createdAt;

  /// MIME with attachment bodies emptied. Parsable by
  /// `MimeMessage.parseFromText`; typically a few KB.
  final String lightMimeText;

  /// One ref per attachment, in original MIME tree order.
  final List<AttachmentRef> attachmentRefs;

  /// sha256 of the encrypted Blossom blob (the source-of-truth full MIME).
  /// `null` for inline emails (their full MIME is the rumor's `content`).
  final String? blossomHash;

  /// AES-GCM key for the blob. `null` for inline emails.
  final String? decryptionKey;

  /// AES-GCM nonce for the blob. `null` for inline emails.
  final String? decryptionNonce;

  /// Whether this email was relayed through a SMTP bridge.
  ///
  /// Per nostr-mail-core spec: a kind 1301 rumor is bridged when it
  /// carries a `mail-from` tag (set by the sender's client when sending
  /// to a non-nostr recipient via a bridge, or by the bridge itself
  /// when relaying an inbound SMTP email to a nostr user).
  final bool isBridged;

  /// The rumor's `mail-from` tag: the envelope sender of a bridged email.
  final String? mailFrom;

  /// Bytes of the encrypted Blossom blob, null for an inline email. For one
  /// not downloaded, what its rumor declares or a server announced, null when
  /// neither did.
  final int? blobSize;

  /// False while the Blossom body waits for a download: the email then holds
  /// only what its rumor and seal tell, and [mime] only the headers the
  /// rumor's tags repeat, when it does. See `NostrMailClient.downloadEmail`.
  final bool isDownloaded;

  final MimeMessage? _providedMime;

  /// Parsing walks the whole part tree and copies every body out of
  /// [lightMimeText], so it waits until something actually reads the MIME.
  late final MimeMessage _mimeMessage =
      _providedMime ?? MimeMessage.parseFromText(lightMimeText);

  /// The parsed MIME message. Attachment parts are present in the tree
  /// (with intact headers including filename, content-type, content-id)
  /// but their bodies are empty. To get the bytes of an attachment, use
  /// the matching [AttachmentRef] from [attachmentRefs] and call
  /// `client.getAttachmentBytes(email, ref)`.
  ///
  /// Reading this parses [lightMimeText] on first access and holds the result
  /// for the lifetime of this object. To list emails without paying for it,
  /// use `client.getSummaries()` instead.
  MimeMessage get mime => _mimeMessage;

  Email({
    required this.id,
    required this.senderPubkey,
    required this.recipientPubkey,
    required this.lightMimeText,
    required this.attachmentRefs,
    required this.createdAt,
    required this.isBridged,
    this.blossomHash,
    this.decryptionKey,
    this.decryptionNonce,
    this.isPublic = false,
    this.mailFrom,
    this.blobSize,
    this.isDownloaded = true,
    MimeMessage? mimeMessage,
  }) : _providedMime = mimeMessage;

  /// Get the email subject.
  String? get subject => _mimeMessage.decodeSubject();

  /// Get the email date from MIME, falling back to Nostr event creation date.
  DateTime get date => _mimeMessage.decodeDate() ?? createdAt;

  /// Get the plain text body, falling back to stripped HTML if empty.
  String get body {
    final text = textBody;
    if (text != null && text.isNotEmpty) return text;

    final html = htmlBody;
    if (html == null || html.isEmpty) return '';

    return htmlToText(html);
  }

  /// Get the HTML body content.
  String? get htmlBody => _mimeMessage.decodeTextHtmlPart();

  /// Get the plain text body content.
  String? get textBody => _mimeMessage.decodeTextPlainPart();

  /// Get the sender's address. Until the body is downloaded, the envelope
  /// sender of a bridged email whose rumor does not repeat its From.
  MailAddress? get sender {
    final from =
        _mimeMessage.sender ??
        (_mimeMessage.from != null && _mimeMessage.from!.isNotEmpty
            ? _mimeMessage.from!.first
            : null);
    final mailFrom = this.mailFrom;
    if (from != null || isDownloaded || mailFrom == null) return from;
    return MailAddress(null, mailFrom);
  }

  /// Who a sender verdict applies to: the pubkey, plus the lowercased From
  /// address when bridged, since every sender behind a bridge shares its
  /// pubkey. Until the body is downloaded, the envelope sender stands in for
  /// a From address the rumor does not repeat.
  String get senderKey {
    if (!isBridged) return senderPubkey;
    final address = isDownloaded
        ? _mimeMessage.fromEmail
        : _mimeMessage.fromEmail ?? mailFrom;
    return '$senderPubkey:${(address ?? '').toLowerCase()}';
  }

  Map<String, dynamic> toJson() {
    final fromAddresses = _mimeMessage.from;
    String? from;

    if (_mimeMessage.sender != null) {
      from = _mimeMessage.sender!.encode();
    } else if (fromAddresses != null && fromAddresses.isNotEmpty) {
      from = fromAddresses.first.encode();
    }

    final subject = _mimeMessage.decodeSubject();

    return {
      'id': id,
      'from': ?from,
      'subject': ?subject,
      'body': body,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'senderPubkey': senderPubkey,
      'recipientPubkey': recipientPubkey,
      'lightMimeText': lightMimeText,
      'attachmentRefs': attachmentRefs.map((r) => r.toJson()).toList(),
      if (blossomHash != null) 'blossomHash': blossomHash,
      if (decryptionKey != null) 'decryptionKey': decryptionKey,
      if (decryptionNonce != null) 'decryptionNonce': decryptionNonce,
      'isPublic': isPublic,
      'isBridged': isBridged,
      'mailFrom': ?mailFrom,
      'blobSize': ?blobSize,
      'isDownloaded': isDownloaded,
    };
  }

  factory Email.fromJson(Map<String, dynamic> json) => Email(
    id: json['id'] as String,
    senderPubkey: json['senderPubkey'] as String,
    recipientPubkey: json['recipientPubkey'] as String? ?? '',
    lightMimeText: json['lightMimeText'] as String,
    attachmentRefs:
        (json['attachmentRefs'] as List<dynamic>?)
            ?.map((e) => AttachmentRef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [],
    blossomHash: json['blossomHash'] as String?,
    decryptionKey: json['decryptionKey'] as String?,
    decryptionNonce: json['decryptionNonce'] as String?,
    createdAt: DateTime.parse(
      json['createdAt'] as String? ?? json['date'] as String,
    ),
    isPublic: json['isPublic'] as bool? ?? false,
    isBridged: json['isBridged'] as bool? ?? false,
    mailFrom: json['mailFrom'] as String?,
    blobSize: json['blobSize'] as int?,
    isDownloaded: json['isDownloaded'] as bool? ?? true,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Email && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
