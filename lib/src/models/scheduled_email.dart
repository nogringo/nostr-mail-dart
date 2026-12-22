/// Aggregate delivery status of a [ScheduledEmail], derived from its DVM jobs.
enum ScheduledEmailStatus {
  /// Requests broadcast, no DVM feedback yet.
  pending,

  /// The DVM accepted and queued every job.
  scheduled,

  /// Some jobs are published, the others are still queued or pending.
  sending,

  /// Every job was published to its relays by the DVM.
  published,

  /// At least one job failed (relays unreachable or rejected).
  failed,

  /// Every job was cancelled.
  cancelled,

  /// At least one job request was rejected as invalid.
  error,
}

/// Where one of the DVMs of a [ScheduledEmail] stands with it.
class ScheduledEmailDvm {
  final String pubkey;

  /// Aggregate status across the jobs of the email, for this DVM alone.
  final ScheduledEmailStatus status;

  /// When the DVM sent its latest feedback on the email, null when none is
  /// known.
  final DateTime? lastFeedbackAt;

  const ScheduledEmailDvm({
    required this.pubkey,
    required this.status,
    this.lastFeedbackAt,
  });

  /// Whether the DVM sent any feedback on the email.
  bool get hasAnswered =>
      lastFeedbackAt != null || status != ScheduledEmailStatus.pending;
}

/// An email queued for future delivery through a Scheduler DVM.
///
/// Backed by a scheduled package (one DVM job per outgoing event). This is not a
/// local Sent copy: once the DVM publishes at [scheduleAt], the email lands in
/// Sent through the normal gift-wrap sync.
class ScheduledEmail {
  /// Id of the scheduled package. Pass it to cancel the schedule.
  final String packageId;

  /// When the DVM should send the email.
  final DateTime scheduleAt;

  final String? from;
  final List<String> to;
  final List<String> cc;
  final List<String> bcc;
  final String subject;

  /// Short one-line preview of the body.
  final String bodyPreview;

  final bool isPublic;
  final List<String> attachmentNames;

  /// Aggregate status across the package's DVM jobs.
  final ScheduledEmailStatus status;

  /// The DVM's human-readable message for [status], typically why a job
  /// failed or was rejected.
  final String? statusMessage;

  /// Each DVM asked to send the email. [status] follows the most advanced one,
  /// so a DVM that never answers only shows here.
  final List<ScheduledEmailDvm> dvms;

  /// When the schedule was created locally.
  final DateTime createdAt;

  ScheduledEmail({
    required this.packageId,
    required this.scheduleAt,
    required this.from,
    required this.to,
    required this.cc,
    required this.bcc,
    required this.subject,
    required this.bodyPreview,
    required this.isPublic,
    required this.attachmentNames,
    required this.status,
    this.statusMessage,
    this.dvms = const [],
    required this.createdAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScheduledEmail && packageId == other.packageId;

  @override
  int get hashCode => packageId.hashCode;
}
