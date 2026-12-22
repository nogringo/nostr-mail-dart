import 'dart:convert';

import 'package:blossom_cache/blossom_cache.dart';
import 'package:enough_mail_plus/enough_mail.dart';
import 'package:ndk/entities.dart' show Nip01Event, Nip01EventModel;
import 'package:ndk/ndk.dart' show Ndk;
import 'package:nostr_event_scheduler/nostr_event_scheduler.dart';

import '../constants.dart';
import '../exceptions.dart';
import '../models/recipient.dart';
import '../models/scheduled_email.dart';
import '../utils/attachment_names.dart';
import '../utils/body_preview.dart';
import '../utils/rumor_mime_text.dart';
import 'email_sender.dart';

/// Schedules emails for future delivery via a Scheduler DVM (kind:5905 requests
/// grouped in a kind:31234 package) and manages the resulting schedules.
///
/// One email maps to one package: one DVM job per outgoing event (a gift wrap
/// per recipient, the public event, bridge gift wraps, and the sender's own
/// gift wrap when keepCopy). The package content is the sender's self-copy
/// rumor (the full email as a kind:1301 event, dated at the schedule time),
/// stored NIP-44 encrypted, so a scheduled email is read back like any email.
class ScheduleManager {
  final Ndk _ndk;
  final EventScheduler _scheduler;
  final EmailSender _sender;
  final BlossomCache _blossomCache;
  final String? defaultDvm;
  final List<String>? defaultDvmReadRelays;
  final List<String>? defaultBlossomServers;

  ScheduleManager(
    this._ndk,
    this._scheduler,
    this._sender,
    this._blossomCache, {
    this.defaultDvm,
    this.defaultDvmReadRelays,
    this.defaultBlossomServers,
  });

  bool _listening = false;

  String _requirePubkey() {
    final pk = _ndk.accounts.getPublicKey();
    if (pk == null) {
      throw NostrMailException('No account configured in ndk');
    }
    return pk;
  }

  /// Start listening for DVM feedback and multi-device sync. Requires a
  /// logged-in account. Idempotent.
  Future<void> startListening() async {
    if (_listening) return;
    _listening = true;
    await _scheduler.startListening(pubkey: _requirePubkey());
  }

  Future<void> stopListening() async {
    if (!_listening) return;
    _listening = false;
    await _scheduler.stopListening();
  }

  Future<void> dispose() => _scheduler.dispose();

  /// Compose an email from parts and schedule it at [at]. See [scheduleMime].
  Future<ScheduledEmail> scheduleEmail({
    required List<Recipient> to,
    List<Recipient> cc = const [],
    List<Recipient> bcc = const [],
    required String subject,
    required String body,
    MailAddress? from,
    String? htmlBody,
    bool keepCopy = true,
    bool signRumor = false,
    bool isPublic = false,
    required DateTime at,
    List<String>? dvmPubkeys,
    List<String>? dvmReadRelays,
  }) async {
    final message = await _sender.composeMime(
      to: to,
      cc: cc,
      bcc: bcc,
      subject: subject,
      body: body,
      from: from,
      htmlBody: htmlBody,
    );
    return scheduleMime(
      message,
      to: to,
      cc: cc,
      bcc: bcc,
      keepCopy: keepCopy,
      signRumor: signRumor,
      isPublic: isPublic,
      at: at,
      dvmPubkeys: dvmPubkeys,
      dvmReadRelays: dvmReadRelays,
    );
  }

  /// Schedule a pre-built [message] to be sent at [at].
  ///
  /// Mirrors `EmailSender.sendMime` routing: [to]/[cc]/[bcc] drive delivery and
  /// [at] dates the rumors. [at] also overwrites the [message] Date header, so
  /// the recipient sees the send date, not when it was composed. Each of
  /// [dvmPubkeys], or the configured default, gets every job; throws when there
  /// is none.
  ///
  /// [dvmReadRelays], or the configured ones, reach the DVMs whose NIP-65 list
  /// cannot be found.
  Future<ScheduledEmail> scheduleMime(
    MimeMessage message, {
    required List<Recipient> to,
    List<Recipient> cc = const [],
    List<Recipient> bcc = const [],
    bool keepCopy = true,
    bool signRumor = false,
    bool isPublic = false,
    String? mailFrom,
    required DateTime at,
    List<String>? dvmPubkeys,
    List<String>? dvmReadRelays,
  }) async {
    final dvms = dvmPubkeys ?? [?defaultDvm];
    if (dvms.isEmpty) {
      throw NostrMailException('No scheduler DVM configured');
    }

    // The DVM sends at [at], so that is the send date the recipient must see:
    // stamp the MIME Date header regardless of when the message was composed.
    message.setHeader('date', DateCodec.encodeDate(at));

    final build = await _sender.buildOutgoing(
      message,
      to: to,
      cc: cc,
      bcc: bcc,
      keepCopy: keepCopy,
      signRumor: signRumor,
      isPublic: isPublic,
      mailFrom: mailFrom,
      rumorCreatedAt: at.millisecondsSinceEpoch ~/ 1000,
    );
    if (build.events.isEmpty) {
      throw NostrMailException('No events to schedule');
    }

    final items = build.events
        .map(
          (e) => SchedulePackageItem(
            event: e.event,
            dvmPubkeys: dvms,
            at: at,
            relays: e.relays,
            dvmReadRelays: dvmReadRelays ?? defaultDvmReadRelays,
          ),
        )
        .toList();

    final package = await _scheduler.schedulePackage(
      items,
      content: _encodeRumor(build.selfRumor),
      pubkey: _requirePubkey(),
    );
    return _toScheduledEmail(package);
  }

  /// All scheduled emails, soonest send time first.
  Future<List<ScheduledEmail>> list() async {
    final packages = await _scheduler.listPackages(pubkey: _requirePubkey());
    return sortBySendTime(await Future.wait(packages.map(_tryMap)));
  }

  /// Reactive [list]: re-emits whenever a schedule is added, cancelled, or its
  /// DVM feedback changes.
  Stream<List<ScheduledEmail>> watch() {
    return _scheduler
        .schedulesStream(pubkey: _requirePubkey())
        .asyncMap(
          (items) async => sortBySendTime(
            await Future.wait(
              items
                  .where((i) => i.type == ScheduledItemType.package)
                  .map((i) => _tryMap(i.package)),
            ),
          ),
        );
  }

  /// Cancel a scheduled email by its [packageId]: deletes the package and its
  /// DVM jobs (NIP-09), so the DVM never publishes.
  Future<void> cancel(String packageId) =>
      _scheduler.cancelPackage(packageId, pubkey: _requirePubkey());

  /// Force a one-shot network resync of schedule requests, cancellations and
  /// DVM feedback. [watch] re-emits with the refreshed state.
  Future<void> resync() => _scheduler.resync(pubkey: _requirePubkey());

  /// The full MIME text of [packageId]'s self-copy rumor, or null if no such
  /// package exists or its Blossom reference lacks a key or nonce. Throws when
  /// its Blossom blob is neither cached nor downloadable.
  Future<String?> getPackageMimeText(String packageId) async {
    final packages = await _scheduler.listPackages(pubkey: _requirePubkey());
    for (final package in packages) {
      if (package.packageId == packageId) {
        return _rumorMimeText(_decodeRumor(package.content));
      }
    }
    return null;
  }

  Future<String?> _rumorMimeText(Nip01Event rumor) => rumorMimeText(
    rumor,
    ndk: _ndk,
    cache: _blossomCache,
    reader: _requirePubkey(),
    defaultBlossomServers: defaultBlossomServers,
  );

  // ── Mapping ────────────────────────────────────────────────────────────────

  /// Soonest [ScheduledEmail.scheduleAt] first, then oldest schedule first.
  static List<ScheduledEmail> sortBySendTime(Iterable<ScheduledEmail?> emails) {
    final list = emails.whereType<ScheduledEmail>().toList();
    list.sort((a, b) {
      final bySendTime = a.scheduleAt.compareTo(b.scheduleAt);
      return bySendTime != 0 ? bySendTime : a.createdAt.compareTo(b.createdAt);
    });
    return list;
  }

  /// Map a package to a [ScheduledEmail], or null if its content is not ours.
  Future<ScheduledEmail?> _tryMap(ScheduledPackage? package) async {
    if (package == null) return null;
    try {
      return await _toScheduledEmail(package);
    } catch (_) {
      return null;
    }
  }

  /// The package content is the self-copy rumor. Decode it and read the email
  /// straight from its MIME, so nothing about the schedule is stored twice.
  Future<ScheduledEmail> _toScheduledEmail(ScheduledPackage package) async {
    final rumor = _decodeRumor(package.content);
    final message = MimeMessage.parseFromText(await _displayMimeText(rumor));
    List<String> addrs(List<MailAddress>? a) =>
        a?.map((m) => m.email).toList() ?? const [];
    final status = aggregateStatus(package.jobs.map((j) => j.status));
    return ScheduledEmail(
      packageId: package.packageId,
      scheduleAt: DateTime.fromMillisecondsSinceEpoch(rumor.createdAt * 1000),
      from: message.fromEmail,
      to: addrs(message.to),
      cc: addrs(message.cc),
      bcc: addrs(message.bcc),
      subject: message.decodeSubject() ?? '',
      bodyPreview: bodyPreview(message),
      // Only a public email carries a broadcast kind:1301 job; every other job
      // is a gift wrap.
      isPublic: package.jobs.any((j) => j.targetEvent.kind == emailKind),
      attachmentNames: attachmentNames(message),
      status: status,
      statusMessage: statusMessage(package.jobs, status),
      dvms: dvmsOf(package.jobs),
      createdAt: DateTime.fromMillisecondsSinceEpoch(package.createdAt * 1000),
    );
  }

  /// An unreachable blob keeps the schedule listed, with empty fields.
  Future<String> _displayMimeText(Nip01Event rumor) async {
    try {
      return await _rumorMimeText(rumor) ?? rumor.content;
    } catch (_) {
      return rumor.content;
    }
  }

  String _encodeRumor(Nip01Event rumor) =>
      Nip01EventModel.fromEntity(rumor).toJsonString();

  Nip01Event _decodeRumor(String content) =>
      Nip01EventModel.fromJson(jsonDecode(content) as Map<String, dynamic>);

  /// Collapse per-job [statuses] into one [ScheduledEmailStatus].
  static ScheduledEmailStatus aggregateStatus(Iterable<JobStatus> statuses) {
    final list = statuses.toList();
    if (list.isEmpty) return ScheduledEmailStatus.pending;
    bool any(JobStatus s) => list.contains(s);
    bool all(JobStatus s) => list.every((e) => e == s);
    if (any(JobStatus.error)) return ScheduledEmailStatus.error;
    if (any(JobStatus.failed)) return ScheduledEmailStatus.failed;
    if (all(JobStatus.published)) return ScheduledEmailStatus.published;
    if (all(JobStatus.cancelled)) return ScheduledEmailStatus.cancelled;
    if (any(JobStatus.published)) return ScheduledEmailStatus.sending;
    if (any(JobStatus.pending)) return ScheduledEmailStatus.pending;
    return ScheduledEmailStatus.scheduled;
  }

  /// The DVMs of [jobs], each with the status of its own requests.
  static List<ScheduledEmailDvm> dvmsOf(Iterable<ScheduledJob> jobs) {
    final requestsByDvm = <String, List<ScheduledJobRequest>>{};
    for (final request in jobs.expand((job) => job.requests)) {
      (requestsByDvm[request.dvmPubkey] ??= []).add(request);
    }
    return [
      for (final MapEntry(key: pubkey, value: requests)
          in requestsByDvm.entries)
        ScheduledEmailDvm(
          pubkey: pubkey,
          status: aggregateStatus(requests.map((r) => r.status)),
          lastFeedbackAt: _lastFeedbackAt(requests),
        ),
    ];
  }

  static DateTime? _lastFeedbackAt(Iterable<ScheduledJobRequest> requests) {
    final times = requests.map((r) => r.feedbackAt).nonNulls;
    if (times.isEmpty) return null;
    final latest = times.reduce((a, b) => a > b ? a : b);
    return DateTime.fromMillisecondsSinceEpoch(latest * 1000);
  }

  /// First non-empty DVM message among the [jobs] that account for [status].
  static String? statusMessage(
    Iterable<ScheduledJob> jobs,
    ScheduledEmailStatus status,
  ) {
    final jobStatus = JobStatus.values.asNameMap()[status.name];
    if (jobStatus == null) return null;
    for (final job in jobs) {
      final message = job.lastMessage?.trim();
      if (job.status == jobStatus && message != null && message.isNotEmpty) {
        return message;
      }
    }
    return null;
  }
}
