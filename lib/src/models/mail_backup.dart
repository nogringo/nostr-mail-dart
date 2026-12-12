import 'dart:typed_data';

/// A backup file of one account, in the Nostr mail backup format.
class MailBackup {
  /// The ZIP archive.
  final Uint8List bytes;

  /// Blobs of the account's emails and drafts left out of [bytes]: neither
  /// cached nor downloadable. The blob of an email not downloaded is left out
  /// without counting here.
  final int missingBlobs;

  MailBackup({required this.bytes, required this.missingBlobs});
}

/// The emails of one account as a ZIP archive of mbox files, one per folder.
class MailExport {
  final Uint8List bytes;

  /// Emails left out of [bytes]: their MIME text is neither local nor
  /// downloadable, or was never downloaded.
  final int missingEmails;

  MailExport({required this.bytes, required this.missingEmails});
}

/// What a restore kept from a backup.
class MailBackupRestore {
  final int events;

  /// Events with an invalid id or signature, or outside the backup filters.
  final int rejectedEvents;

  final int blobs;

  /// Blobs whose sha256 does not match their file name.
  final int rejectedBlobs;

  MailBackupRestore({
    required this.events,
    required this.rejectedEvents,
    required this.blobs,
    required this.rejectedBlobs,
  });
}
