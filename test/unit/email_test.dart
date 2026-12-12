import 'package:enough_mail_plus/enough_mail.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:test/test.dart';

void main() {
  group('Email', () {
    final parser = EmailParser();

    test('toJson serializes correctly', () {
      final date = DateTime.utc(2024, 1, 15, 10, 30);
      final lightMimeText = parser.build(
        from: MailAddress(null, 'sender@example.com'),
        to: [MailAddress(null, 'recipient@example.com')],
        subject: 'Test Subject',
        body: 'Test body content',
      );

      final email = Email(
        id: 'test-id',
        senderPubkey: 'abc123pubkey',
        recipientPubkey: 'recipient123pubkey',
        lightMimeText: lightMimeText,
        attachmentRefs: const [],
        createdAt: date,
        isBridged: false,
      );

      final json = email.toJson();

      expect(json['id'], 'test-id');
      expect(json['from'], contains('sender@example.com'));
      expect(json['subject'], 'Test Subject');
      expect(json['body'].trim(), 'Test body content');
      expect(json['senderPubkey'], 'abc123pubkey');
      expect(json['recipientPubkey'], 'recipient123pubkey');
      expect(json['lightMimeText'], lightMimeText);
      expect(json['attachmentRefs'], isEmpty);
    });

    test('fromJson deserializes correctly', () {
      final date = DateTime.utc(2024, 1, 15, 10, 30);
      final json = {
        'id': 'test-id',
        'senderPubkey': 'abc123pubkey',
        'recipientPubkey': 'recipient123pubkey',
        'lightMimeText':
            'From: sender@example.com\r\nSubject: Test Subject\r\n\r\nTest body content',
        'attachmentRefs': const [],
        'createdAt': date.toIso8601String(),
      };

      final email = Email.fromJson(json);

      expect(email.id, 'test-id');
      expect(email.mime.fromEmail, 'sender@example.com');
      expect(email.mime.decodeSubject(), 'Test Subject');
      expect(email.body.trim(), 'Test body content');
      expect(email.createdAt, date);
      expect(email.senderPubkey, 'abc123pubkey');
      expect(email.recipientPubkey, 'recipient123pubkey');
      expect(email.lightMimeText, json['lightMimeText']);
    });

    test('roundtrip serialization preserves data', () {
      final original = Email(
        id: 'roundtrip-id',
        senderPubkey: 'pubkey123',
        recipientPubkey: 'recipient456',
        lightMimeText:
            'From: test@test.com\r\nSubject: Roundtrip Test\r\n\r\nBody content',
        attachmentRefs: const [],
        createdAt: DateTime.utc(2024, 6, 20, 14, 45, 30),
        isBridged: true,
      );

      final restored = Email.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.senderPubkey, original.senderPubkey);
      expect(restored.recipientPubkey, original.recipientPubkey);
      expect(restored.lightMimeText, original.lightMimeText);
      expect(restored.createdAt, original.createdAt);
      expect(restored.isBridged, original.isBridged);
    });

    group('senderKey', () {
      Email email(String mime, {required bool isBridged}) => Email(
        id: 'id',
        senderPubkey: 'pk',
        recipientPubkey: 'rpk',
        lightMimeText: mime,
        attachmentRefs: const [],
        createdAt: DateTime.now(),
        isBridged: isBridged,
      );

      test('is the pubkey of a native sender', () {
        final native = email(
          'From: npub1x@nostr\r\nSubject: s\r\n\r\nbody',
          isBridged: false,
        );
        expect(native.senderKey, 'pk');
      });

      test('adds the lowercased From address behind a bridge', () {
        final bridged = email(
          'Sender: list@relay.example\r\nFrom: Ä <Ä@Example.DE>\r\n'
          'Subject: s\r\n\r\nbody',
          isBridged: true,
        );
        expect(bridged.senderKey, 'pk:ä@example.de');
      });

      test('keeps the separator when a bridged email has no From', () {
        final bridged = email('Subject: s\r\n\r\nbody', isBridged: true);
        expect(bridged.senderKey, 'pk:');
      });
    });

    test('equality is based on id', () {
      final email1 = Email(
        id: 'same-id',
        senderPubkey: 'pk1',
        recipientPubkey: 'rpk1',
        lightMimeText: 'raw1',
        attachmentRefs: const [],
        createdAt: DateTime.now(),
        isBridged: false,
      );

      final email2 = Email(
        id: 'same-id',
        senderPubkey: 'pk2',
        recipientPubkey: 'rpk2',
        lightMimeText: 'raw2',
        attachmentRefs: const [],
        createdAt: DateTime.now(),
        isBridged: false,
      );

      final email3 = Email(
        id: 'different-id',
        senderPubkey: 'pk1',
        recipientPubkey: 'rpk1',
        lightMimeText: 'raw1',
        attachmentRefs: const [],
        createdAt: DateTime.now(),
        isBridged: false,
      );

      expect(email1, equals(email2));
      expect(email1, isNot(equals(email3)));
      expect(email1.hashCode, equals(email2.hashCode));
    });

    test('an email not downloaded is keyed by its envelope sender', () {
      final email = Email(
        id: 'held',
        senderPubkey: 'bridge',
        recipientPubkey: 'me',
        lightMimeText: '',
        attachmentRefs: const [],
        createdAt: DateTime.utc(2024),
        isBridged: true,
        mailFrom: 'Bounce@List.org',
        blobSize: 2048,
        isDownloaded: false,
      );

      expect(email.senderKey, 'bridge:bounce@list.org');
      expect(email.sender?.email, 'Bounce@List.org');
      expect(email.subject, isNull);
      expect(email.body, isEmpty);
      expect(email.date, DateTime.utc(2024));

      final copy = Email.fromJson(email.toJson());
      expect(copy.isDownloaded, isFalse);
      expect(copy.blobSize, 2048);
      expect(copy.mailFrom, 'Bounce@List.org');
    });
  });
}
