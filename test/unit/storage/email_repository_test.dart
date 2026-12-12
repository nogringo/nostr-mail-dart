import 'package:enough_mail_plus/enough_mail.dart';
import 'package:nostr_mail/src/models/attachment_ref.dart';
import 'package:nostr_mail/src/models/email.dart';
import 'package:nostr_mail/src/storage/database.dart';
import 'package:nostr_mail/src/storage/email_repository.dart';
import 'package:nostr_mail/src/storage/label_repository.dart';
import 'package:nostr_mail/src/storage/models/email_query.dart';
import 'package:nostr_mail/src/storage/models/email_record.dart';
import 'package:nostr_mail/src/storage/sender_repository.dart';
import 'package:test/test.dart';

import '../../helpers/allow_sender.dart';
import '../../helpers/test_database.dart';

void main() {
  group('EmailRepository', () {
    const rpk = 'rpk';
    late NostrMailDatabase database;
    late EmailRepository repo;
    late LabelRepository labels;

    setUp(() {
      database = testDatabase();
      repo = EmailRepository(database);
      labels = LabelRepository(database);
    });

    EmailRecord makeRecord(
      String id, {
      String folder = 'inbox',
      bool isRead = false,
      bool isStarred = false,
      int attachmentCount = 0,
      DateTime? date,
      String subject = 'sub',
      String from = 'a@b.com',
      String body = 'body',
      String? senderPubkey,
      String? senderKey,
      bool isBridged = false,
    }) {
      final ts = (date ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
      return EmailRecord(
        id: id,
        senderPubkey: senderPubkey ?? 'pk-$id',
        senderKey: senderKey,
        recipientPubkey: rpk,
        lightMimeText: 'From: $from\r\nSubject: $subject\r\n\r\n$body',
        attachmentRefs: [
          for (var i = 0; i < attachmentCount; i++)
            AttachmentRef(contentType: 'text/plain', size: 1, sha256: 'sha-$i'),
        ],
        isPublic: false,
        createdAt: ts,
        date: ts,
        from: from,
        subject: subject,
        bodyPlain: body,
        folder: folder,
        isRead: isRead,
        isStarred: isStarred,
        isBridged: isBridged,
      );
    }

    /// The state fields of a record are derived from labels and from the
    /// verdict on its sender, so seeding one means saving the row, then what
    /// produces its state.
    Future<void> save(EmailRecord record) async {
      await repo.save(record);
      if (record.folder == 'inbox') {
        await allowSender(
          database,
          recipientPubkey: record.recipientPubkey,
          senderKey: record.senderKey,
        );
      }
      final wanted = [
        if (record.folder != 'inbox') 'folder:${record.folder}',
        if (record.isRead) 'state:read',
        if (record.isStarred) 'flag:starred',
      ];
      for (final label in wanted) {
        await labels.saveLabel(
          emailId: record.id,
          label: label,
          labelEventId: 'ev-${record.id}-$label',
          timestamp: record.date,
          recipientPubkey: record.recipientPubkey,
        );
      }
    }

    group('routing by sender verdict', () {
      Future<void> verdict(String senderKey, String verdict) =>
          SenderRepository(database).saveEntries(
            eventId: '$verdict-$senderKey',
            recipientPubkey: rpk,
            isAdd: true,
            createdAt: 1,
            entries: [(key: senderKey, verdict: verdict)],
          );

      Future<String?> folderOf(String id) =>
          repo.folderOf(id, recipientPubkey: rpk);

      test('sends received mail by verdict: none, allow, block', () async {
        await repo.save(makeRecord('stranger', senderPubkey: 'stranger'));
        await repo.save(makeRecord('friend', senderPubkey: 'friend'));
        await repo.save(makeRecord('spammer', senderPubkey: 'spammer'));
        await verdict('friend', 'allow');
        await verdict('spammer', 'block');

        expect(await folderOf('stranger'), 'requests');
        expect(await folderOf('friend'), 'inbox');
        expect(await folderOf('spammer'), 'spam');
      });

      test('keeps the account\'s own mail in sent', () async {
        await repo.save(makeRecord('own', senderPubkey: rpk));
        expect(await folderOf('own'), 'sent');
      });

      test('a folder label wins over the verdict', () async {
        await repo.save(makeRecord('archived', senderPubkey: 'spammer'));
        await verdict('spammer', 'block');
        await labels.saveLabel(
          emailId: 'archived',
          label: 'folder:archive',
          labelEventId: 'archive',
          timestamp: 1,
          recipientPubkey: rpk,
        );
        await repo.save(makeRecord('marked', senderPubkey: 'friend'));
        await verdict('friend', 'allow');
        await labels.saveLabel(
          emailId: 'marked',
          label: 'folder:spam',
          labelEventId: 'spam',
          timestamp: 1,
          recipientPubkey: rpk,
        );

        expect(await folderOf('archived'), 'archive');
        expect(await folderOf('marked'), 'spam');
      });

      test('tells apart the senders behind one bridge', () async {
        await repo.save(
          makeRecord(
            'alice',
            senderPubkey: 'bridge',
            senderKey: 'bridge:alice@example.com',
            isBridged: true,
          ),
        );
        await repo.save(
          makeRecord(
            'bob',
            senderPubkey: 'bridge',
            senderKey: 'bridge:bob@example.com',
            isBridged: true,
          ),
        );
        await verdict('bridge:alice@example.com', 'allow');

        expect(await folderOf('alice'), 'inbox');
        expect(await folderOf('bob'), 'requests');
      });

      test('countSenderKeys counts each sender once', () async {
        await repo.save(makeRecord('a1', senderPubkey: 'alice'));
        await repo.save(makeRecord('a2', senderPubkey: 'alice'));
        await repo.save(makeRecord('b1', senderPubkey: 'bob'));
        await repo.save(makeRecord('c1', senderPubkey: 'carol'));
        await verdict('carol', 'allow');

        expect(
          await repo.countSenderKeys(
            const EmailQuery(recipientPubkey: rpk, folder: 'requests'),
          ),
          2,
        );
      });
    });

    group('save / get', () {
      test('save and getById', () async {
        await save(makeRecord('e1', subject: 'Hello'));
        final found = await repo.getById('e1', recipientPubkey: rpk);

        expect(found, isNotNull);
        expect(found!.id, 'e1');
        expect(found.subject, 'Hello');
      });

      test('getById returns null for non-existent record', () async {
        expect(
          await repo.getById('non-existent', recipientPubkey: rpk),
          isNull,
        );
      });

      test('save updates an existing record with the same id', () async {
        await save(makeRecord('update', subject: 'Original'));
        await save(makeRecord('update', subject: 'Updated'));

        final all = await repo.query(EmailQuery(recipientPubkey: rpk));
        expect(all.items.length, 1);

        final retrieved = await repo.getById('update', recipientPubkey: rpk);
        expect(retrieved!.subject, 'Updated');
      });

      test('a summary carries the preview of the rendered body', () async {
        final mime =
            (MessageBuilder.prepareMultipartAlternativeMessage()
                  ..from = [MailAddress(null, 'a@b.com')]
                  ..subject = 'sub'
                  ..addTextPlain('Hi\n\n\\-\\-\nSent with Nmail')
                  ..addTextHtml('<p>Hi<br/><br/>--<br/>Sent with Nmail</p>'))
                .buildMimeMessage();
        final email = Email(
          id: 'e1',
          senderPubkey: 'pk',
          recipientPubkey: rpk,
          lightMimeText: mime.renderMessage(),
          attachmentRefs: const [],
          createdAt: DateTime.now(),
          isBridged: false,
        );
        await save(EmailRecord.fromEmail(email));

        final page = await repo.querySummaries(
          EmailQuery(recipientPubkey: rpk),
        );
        expect(page.items.single.preview, 'Hi');
      });
    });

    group('held-back bodies', () {
      /// What the sync stores of a Blossom email it did not download.
      EmailRecord heldBack(String id, {String? mailFrom, int? blobSize}) =>
          EmailRecord.fromEmail(
            Email(
              id: id,
              senderPubkey: 'bridge',
              recipientPubkey: rpk,
              lightMimeText: '',
              attachmentRefs: const [],
              blossomHash: 'hash-$id',
              decryptionKey: 'key',
              decryptionNonce: 'nonce',
              createdAt: DateTime.fromMillisecondsSinceEpoch(1000),
              isBridged: mailFrom != null,
              mailFrom: mailFrom,
              blobSize: blobSize,
              isDownloaded: false,
            ),
          );

      test('an email held back keeps its envelope and size', () async {
        await repo.save(heldBack('h1', mailFrom: 'Bob@Mail.com', blobSize: 42));

        final summary = (await repo.getSummary('h1', recipientPubkey: rpk))!;
        expect(summary.isDownloaded, isFalse);
        expect(summary.blobSize, 42);
        expect(summary.from, 'Bob@Mail.com');
        expect(summary.senderKey, 'bridge:bob@mail.com');
        expect(summary.subject, isEmpty);
        expect(summary.folder, 'requests');

        final email = (await repo.getById(
          'h1',
          recipientPubkey: rpk,
        ))!.toEmail();
        expect(email.isDownloaded, isFalse);
        expect(email.senderKey, 'bridge:bob@mail.com');
        expect(email.date, DateTime.fromMillisecondsSinceEpoch(1000));
      });

      test('pendingDownloads lists them, by sender when asked', () async {
        await save(makeRecord('done'));
        await repo.save(heldBack('h1', mailFrom: 'a@x.com'));
        await repo.save(heldBack('h2', mailFrom: 'b@x.com'));

        final all = await repo.pendingDownloads(recipientPubkey: rpk);
        expect(all.map((r) => r.id), unorderedEquals(['h1', 'h2']));

        final one = await repo.pendingDownloads(
          recipientPubkey: rpk,
          senderKeys: ['bridge:b@x.com'],
        );
        expect(one.map((r) => r.id), ['h2']);
      });

      test('referencedBlobs names the given blobs still stored', () async {
        await repo.save(heldBack('h1'));
        await repo.save(heldBack('h2'));

        expect(
          await repo.referencedBlobs([
            'hash-h1',
            'hash-gone',
          ], recipientPubkey: rpk),
          {'hash-h1'},
        );
        expect(
          await repo.referencedBlobs(['hash-h1'], recipientPubkey: 'other'),
          isEmpty,
        );
      });

      test('their blobs stay out of a backup', () async {
        await repo.save(heldBack('h1'));

        expect(await repo.blossomBlobs(recipientPubkey: rpk), isEmpty);
        expect(
          (await repo.exportRows(recipientPubkey: rpk)).single.downloaded,
          isFalse,
        );
      });
    });

    group('query', () {
      test('returns records sorted by date descending', () async {
        await save(
          makeRecord('e1', date: DateTime.utc(2024, 1, 1), subject: 'First'),
        );
        await save(
          makeRecord('e2', date: DateTime.utc(2024, 1, 3), subject: 'Second'),
        );
        await save(
          makeRecord('e3', date: DateTime.utc(2024, 1, 2), subject: 'Third'),
        );

        final result = await repo.query(EmailQuery(recipientPubkey: rpk));
        expect(result.items.map((e) => e.id), ['e2', 'e3', 'e1']);
      });

      test('filters by folder', () async {
        await save(makeRecord('e1', folder: 'inbox'));
        await save(makeRecord('e2', folder: 'sent'));
        await save(makeRecord('e3', folder: 'trash'));

        final result = await repo.query(
          const EmailQuery(recipientPubkey: rpk, folder: 'inbox'),
        );
        expect(result.items.length, 1);
        expect(result.items.first.id, 'e1');
      });

      test('filters by isRead', () async {
        await save(makeRecord('e1', isRead: true));
        await save(makeRecord('e2', isRead: false));

        final result = await repo.query(
          const EmailQuery(recipientPubkey: rpk, isRead: true),
        );
        expect(result.items.length, 1);
        expect(result.items.first.id, 'e1');
      });

      test('filters by hasAttachments', () async {
        await save(makeRecord('e1', attachmentCount: 2));
        await save(makeRecord('e2', attachmentCount: 0));

        final result = await repo.query(
          const EmailQuery(recipientPubkey: rpk, hasAttachments: true),
        );
        expect(result.items.length, 1);
        expect(result.items.first.id, 'e1');
      });

      test('filters by sender, one address behind a shared bridge', () async {
        await save(
          makeRecord(
            'github',
            senderPubkey: 'bridge',
            from: 'notifications@github.com',
            isBridged: true,
          ),
        );
        await save(
          makeRecord(
            'bank',
            senderPubkey: 'bridge',
            from: 'alerts@bank.com',
            isBridged: true,
          ),
        );
        await save(
          makeRecord(
            'spoof',
            senderPubkey: 'native',
            from: 'notifications@github.com',
          ),
        );

        final github = await repo.query(
          const EmailQuery(
            recipientPubkey: rpk,
            senderPubkey: 'bridge',
            fromAddress: 'Notifications@GitHub.com',
          ),
        );
        expect(github.items.map((e) => e.id), ['github']);

        final native = await repo.query(
          const EmailQuery(recipientPubkey: rpk, senderPubkey: 'native'),
        );
        expect(native.items.map((e) => e.id), ['spoof']);
      });

      test('filters by sender key', () async {
        await save(
          makeRecord(
            'github',
            senderPubkey: 'bridge',
            senderKey: 'bridge:notifications@github.com',
            isBridged: true,
          ),
        );
        await save(
          makeRecord(
            'bank',
            senderPubkey: 'bridge',
            senderKey: 'bridge:alerts@bank.com',
            isBridged: true,
          ),
        );

        final github = await repo.querySummaries(
          const EmailQuery(
            recipientPubkey: rpk,
            senderKey: 'bridge:notifications@github.com',
          ),
        );
        expect(github.items.single.id, 'github');
        expect(
          github.items.single.senderKey,
          'bridge:notifications@github.com',
        );
      });

      test('matches a non-ASCII address in another case', () async {
        await save(makeRecord('eric', from: 'Éric@exemple.fr'));

        final result = await repo.query(
          const EmailQuery(
            recipientPubkey: rpk,
            fromAddress: 'Éric@Exemple.fr',
          ),
        );
        expect(result.items.map((e) => e.id), ['eric']);
      });

      test('combines filters', () async {
        await save(
          makeRecord('e1', folder: 'inbox', isRead: false, isStarred: true),
        );
        await save(
          makeRecord('e2', folder: 'inbox', isRead: true, isStarred: true),
        );
        await save(
          makeRecord('e3', folder: 'sent', isRead: false, isStarred: true),
        );

        final result = await repo.query(
          const EmailQuery(
            recipientPubkey: rpk,
            folder: 'inbox',
            isRead: false,
            isStarred: true,
          ),
        );
        expect(result.items.length, 1);
        expect(result.items.first.id, 'e1');
      });

      test('paginates with limit and offset', () async {
        for (var i = 0; i < 5; i++) {
          await save(makeRecord('e$i', date: DateTime.utc(2024, 1, 5 - i)));
        }

        final page1 = await repo.query(
          const EmailQuery(recipientPubkey: rpk, limit: 2, offset: 0),
        );
        expect(page1.items.length, 2);
        expect(page1.total, 5);
        expect(page1.hasMore, true);

        final page2 = await repo.query(
          const EmailQuery(recipientPubkey: rpk, limit: 2, offset: 2),
        );
        expect(page2.items.length, 2);
        expect(page2.hasMore, true);

        final page3 = await repo.query(
          const EmailQuery(recipientPubkey: rpk, limit: 2, offset: 4),
        );
        expect(page3.items.length, 1);
        expect(page3.hasMore, false);
      });
    });

    group('search', () {
      test('finds by subject, body, or from (case insensitive)', () async {
        await save(
          makeRecord(
            's1',
            date: DateTime.utc(2024, 1, 1),
            subject: 'Meeting tomorrow',
            from: 'alice@test.com',
            body: 'Let us discuss the project.',
          ),
        );
        await save(
          makeRecord(
            's2',
            date: DateTime.utc(2024, 1, 2),
            subject: 'Vacation',
            from: 'charlie@test.com',
            body: 'I am going to the beach.',
          ),
        );
        await save(
          makeRecord(
            's3',
            date: DateTime.utc(2024, 1, 3),
            subject: 'Project update',
            from: 'alice@test.com',
            body: 'The Meeting was good.',
          ),
        );

        final bySubject = await repo.search('meeting', recipientPubkey: rpk);
        expect(bySubject.map((e) => e.id), containsAll(['s1', 's3']));

        final byBody = await repo.search('beach', recipientPubkey: rpk);
        expect(byBody.single.id, 's2');

        final byFrom = await repo.search('charlie', recipientPubkey: rpk);
        expect(byFrom.single.id, 's2');

        expect(await repo.search('nonexistent', recipientPubkey: rpk), isEmpty);
      });

      test('respects limit and offset via EmailQuery.search', () async {
        for (var i = 0; i < 5; i++) {
          await save(
            makeRecord(
              'search-$i',
              date: DateTime.utc(2024, 1, 10 - i),
              subject: 'Search match $i',
            ),
          );
        }

        final result = await repo.query(
          const EmailQuery(
            recipientPubkey: rpk,
            search: 'match',
            limit: 2,
            offset: 1,
          ),
        );

        expect(result.items.map((e) => e.id), ['search-1', 'search-2']);
      });
    });

    group('getByIds', () {
      test('returns records sorted by date descending', () async {
        await save(makeRecord('b1', date: DateTime.utc(2024, 1, 1)));
        await save(makeRecord('b2', date: DateTime.utc(2024, 1, 3)));
        await save(makeRecord('b3', date: DateTime.utc(2024, 1, 2)));

        final emails = await repo.getByIds([
          'b1',
          'b3',
          'b2',
        ], recipientPubkey: rpk);

        expect(emails.map((e) => e.id), ['b2', 'b3', 'b1']);
      });

      test('returns empty list for empty input', () async {
        expect(await repo.getByIds([], recipientPubkey: rpk), isEmpty);
      });

      test('ignores non-existent ids', () async {
        await save(makeRecord('exists'));

        final emails = await repo.getByIds([
          'exists',
          'does-not-exist',
        ], recipientPubkey: rpk);

        expect(emails.map((e) => e.id), ['exists']);
      });
    });

    group('mutations', () {
      test('delete removes the record', () async {
        await save(makeRecord('to-delete'));
        await repo.delete('to-delete', recipientPubkey: rpk);
        expect(await repo.getById('to-delete', recipientPubkey: rpk), isNull);
      });

      test('deleteByIds removes only matching account records', () async {
        await save(makeRecord('e1'));
        await save(makeRecord('e2'));
        await save(makeRecord('e3'));
        await save(
          EmailRecord(
            id: 'other-account',
            senderPubkey: 'pk-other',
            recipientPubkey: 'other-rpk',
            lightMimeText: 'From: a@b.com\r\nSubject: sub\r\n\r\nbody',
            attachmentRefs: const [],
            isPublic: false,
            createdAt: 1000,
            date: 1000,
            from: 'a@b.com',
            subject: 'sub',
            bodyPlain: 'body',
            folder: 'inbox',
            isBridged: false,
          ),
        );

        await repo.deleteByIds([
          'e1',
          'e2',
          'e2',
          'other-account',
        ], recipientPubkey: rpk);

        expect(await repo.getById('e1', recipientPubkey: rpk), isNull);
        expect(await repo.getById('e2', recipientPubkey: rpk), isNull);
        expect(await repo.getById('e3', recipientPubkey: rpk), isNotNull);
        expect(
          await repo.getById('other-account', recipientPubkey: 'other-rpk'),
          isNotNull,
        );
      });

      test('clearAll removes every record', () async {
        await save(makeRecord('e1'));
        await save(makeRecord('e2'));
        await save(makeRecord('e3'));

        await repo.clearAll();

        final result = await repo.query(EmailQuery(recipientPubkey: rpk));
        expect(result.items, isEmpty);
      });
    });
  });
}
