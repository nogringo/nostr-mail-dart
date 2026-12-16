import '../models/email.dart';
import 'sender_verdict.dart';

/// Events emitted by the mail client watch stream
sealed class MailEvent {
  final DateTime timestamp;

  MailEvent({DateTime? timestamp}) : timestamp = timestamp ?? DateTime.now();
}

/// A new email was received, or a send saved its Sent copy. Its body may still
/// wait for a download, see [Email.isDownloaded] and [EmailDownloaded].
class EmailReceived extends MailEvent {
  final Email email;

  EmailReceived({required this.email, super.timestamp});

  @override
  String toString() =>
      'EmailReceived(id: ${email.id}, from: ${email.mime.fromEmail})';
}

/// The body of an email received without it was downloaded. [email] replaces
/// the one [EmailReceived] carried.
class EmailDownloaded extends MailEvent {
  final Email email;

  EmailDownloaded({required this.email, super.timestamp});

  @override
  String toString() => 'EmailDownloaded(id: ${email.id})';
}

/// A label was added to an email
class LabelAdded extends MailEvent {
  final String emailId;
  final String label;
  final String labelEventId;

  LabelAdded({
    required this.emailId,
    required this.label,
    required this.labelEventId,
    super.timestamp,
  });

  @override
  String toString() => 'LabelAdded(emailId: $emailId, label: $label)';
}

/// A label was removed from an email
class LabelRemoved extends MailEvent {
  final String emailId;
  final String label;

  LabelRemoved({required this.emailId, required this.label, super.timestamp});

  @override
  String toString() => 'LabelRemoved(emailId: $emailId, label: $label)';
}

/// An email was deleted
class EmailDeleted extends MailEvent {
  final String emailId;

  EmailDeleted({required this.emailId, super.timestamp});

  @override
  String toString() => 'EmailDeleted(emailId: $emailId)';
}

/// The verdict on a sender changed. A null [verdict] means it has none left.
class SenderVerdictChanged extends MailEvent {
  final String senderKey;
  final SenderVerdict? verdict;

  SenderVerdictChanged({
    required this.senderKey,
    this.verdict,
    super.timestamp,
  });

  @override
  String toString() =>
      'SenderVerdictChanged(senderKey: $senderKey, verdict: ${verdict?.name})';
}
