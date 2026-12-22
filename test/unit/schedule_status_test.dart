import 'package:ndk/entities.dart' show Nip01Event;
import 'package:nostr_event_scheduler/nostr_event_scheduler.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:nostr_mail/src/client/schedule_manager.dart';
import 'package:test/test.dart';

void main() {
  group('ScheduleManager.aggregateStatus', () {
    test('no jobs -> pending', () {
      expect(
        ScheduleManager.aggregateStatus(const []),
        ScheduledEmailStatus.pending,
      );
    });

    test('all published -> published', () {
      expect(
        ScheduleManager.aggregateStatus([
          JobStatus.published,
          JobStatus.published,
        ]),
        ScheduledEmailStatus.published,
      );
    });

    test('error takes precedence over everything', () {
      expect(
        ScheduleManager.aggregateStatus([
          JobStatus.published,
          JobStatus.failed,
          JobStatus.error,
        ]),
        ScheduledEmailStatus.error,
      );
    });

    test('failed when any failed and no error', () {
      expect(
        ScheduleManager.aggregateStatus([
          JobStatus.published,
          JobStatus.failed,
        ]),
        ScheduledEmailStatus.failed,
      );
    });

    test('pending while any job is still pending', () {
      expect(
        ScheduleManager.aggregateStatus([
          JobStatus.scheduled,
          JobStatus.pending,
        ]),
        ScheduledEmailStatus.pending,
      );
    });

    test('all cancelled -> cancelled', () {
      expect(
        ScheduleManager.aggregateStatus([
          JobStatus.cancelled,
          JobStatus.cancelled,
        ]),
        ScheduledEmailStatus.cancelled,
      );
    });

    test('scheduled when queued and none pending', () {
      expect(
        ScheduleManager.aggregateStatus([
          JobStatus.scheduled,
          JobStatus.scheduled,
        ]),
        ScheduledEmailStatus.scheduled,
      );
    });

    test('sending once some jobs are published and others are not', () {
      expect(
        ScheduleManager.aggregateStatus([
          JobStatus.published,
          JobStatus.scheduled,
        ]),
        ScheduledEmailStatus.sending,
      );
      expect(
        ScheduleManager.aggregateStatus([
          JobStatus.published,
          JobStatus.pending,
        ]),
        ScheduledEmailStatus.sending,
      );
    });
  });

  group('ScheduleManager.sortBySendTime', () {
    ScheduledEmail email(String id, DateTime scheduleAt, DateTime createdAt) {
      return ScheduledEmail(
        packageId: id,
        scheduleAt: scheduleAt,
        from: null,
        to: const [],
        cc: const [],
        bcc: const [],
        subject: '',
        bodyPreview: '',
        isPublic: false,
        attachmentNames: const [],
        status: ScheduledEmailStatus.scheduled,
        createdAt: createdAt,
      );
    }

    test('orders by send time, then by creation', () {
      final sorted = ScheduleManager.sortBySendTime([
        email('late', DateTime.utc(2026, 9, 19, 19), DateTime.utc(2026, 9, 1)),
        null,
        email('newer', DateTime.utc(2026, 9, 19, 16), DateTime.utc(2026, 9, 3)),
        email('older', DateTime.utc(2026, 9, 19, 16), DateTime.utc(2026, 9, 2)),
      ]);
      expect(sorted.map((e) => e.packageId), ['older', 'newer', 'late']);
    });
  });

  group('ScheduleManager.statusMessage', () {
    ScheduledJob job(JobStatus status, String? message) {
      return ScheduledJob(
        pubkey: 'client',
        jobId: 'job',
        scheduleAt: 0,
        targetEvent: Nip01Event(
          pubKey: 'client',
          kind: 1,
          tags: [],
          content: '',
        ),
        targetRelays: const [],
        requests: [
          ScheduledJobRequest(
            dvmPubkey: 'dvm',
            requestEventId: 'request',
            status: status,
            lastMessage: message,
            updatedAt: 0,
          ),
        ],
        createdAt: 0,
        updatedAt: 0,
      );
    }

    test('picks the message of a job matching the status', () {
      expect(
        ScheduleManager.statusMessage([
          job(JobStatus.published, 'done'),
          job(JobStatus.failed, ' '),
          job(JobStatus.failed, 'relays unreachable'),
        ], ScheduledEmailStatus.failed),
        'relays unreachable',
      );
    });

    test('is null when no matching job carries a message', () {
      expect(
        ScheduleManager.statusMessage([
          job(JobStatus.failed, null),
        ], ScheduledEmailStatus.failed),
        isNull,
      );
      expect(
        ScheduleManager.statusMessage([
          job(JobStatus.published, 'done'),
        ], ScheduledEmailStatus.sending),
        isNull,
      );
    });
  });

  group('ScheduleManager.dvmsOf', () {
    ScheduledJob job(String id, List<ScheduledJobRequest> requests) {
      return ScheduledJob(
        pubkey: 'client',
        jobId: id,
        scheduleAt: 0,
        targetEvent: Nip01Event(
          pubKey: 'client',
          kind: 1,
          tags: [],
          content: '',
        ),
        targetRelays: const [],
        requests: requests,
        createdAt: 0,
        updatedAt: 0,
      );
    }

    ScheduledJobRequest request(
      String dvm,
      JobStatus status, {
      int? feedbackAt,
    }) {
      return ScheduledJobRequest(
        dvmPubkey: dvm,
        requestEventId: '$dvm request',
        status: status,
        feedbackAt: feedbackAt,
        updatedAt: 0,
      );
    }

    test('keeps a silent DVM apart from the one that published', () {
      final dvms = ScheduleManager.dvmsOf([
        job('one', [
          request('alive', JobStatus.published, feedbackAt: 20),
          request('silent', JobStatus.pending),
        ]),
        job('two', [
          request('alive', JobStatus.published, feedbackAt: 10),
          request('silent', JobStatus.pending),
        ]),
      ]);

      expect(dvms.map((d) => d.pubkey), ['alive', 'silent']);
      expect(dvms.first.status, ScheduledEmailStatus.published);
      expect(dvms.first.hasAnswered, isTrue);
      expect(
        dvms.first.lastFeedbackAt,
        DateTime.fromMillisecondsSinceEpoch(20000),
      );
      expect(dvms.last.status, ScheduledEmailStatus.pending);
      expect(dvms.last.hasAnswered, isFalse);
      expect(dvms.last.lastFeedbackAt, isNull);
    });

    test('a DVM that answered for some jobs only has answered', () {
      final dvm = ScheduleManager.dvmsOf([
        job('one', [request('dvm', JobStatus.scheduled, feedbackAt: 10)]),
        job('two', [request('dvm', JobStatus.pending)]),
      ]).single;

      expect(dvm.status, ScheduledEmailStatus.pending);
      expect(dvm.hasAnswered, isTrue);
    });
  });
}
