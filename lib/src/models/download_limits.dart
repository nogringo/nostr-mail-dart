import 'sender_verdict.dart';

/// How large the Blossom blob of a received email may be, in bytes, for the
/// sync to download it on its own, by the verdict on its sender. Null
/// downloads whatever the size.
///
/// An email under 32 KiB travels inline and is never held back. One held back
/// is stored without its body until `NostrMailClient.downloadEmail`, a higher
/// limit or a new verdict on its sender fetches it.
class DownloadLimits {
  /// Senders with an allow verdict, and the account's own mail.
  final int? allowed;

  /// Senders with no verdict, whose mail lands in requests.
  final int? unknown;

  /// Blocked senders, whose mail lands in spam.
  final int? blocked;

  const DownloadLimits({this.allowed, this.unknown, this.blocked});

  static const unlimited = DownloadLimits();

  int? of(SenderVerdict? verdict) => switch (verdict) {
    SenderVerdict.allow => allowed,
    SenderVerdict.block => blocked,
    null => unknown,
  };
}
