import 'package:enough_mail_plus/enough_mail.dart';
import 'package:ndk/ndk.dart';
import 'package:nostr_mail/nostr_mail.dart' show Email;
import 'package:nostr_mail/src/storage/models/email_record.dart';
import 'package:nostr_mail/src/utils/event_email_parser.dart';
import 'package:nostr_mail/src/utils/summary_tags.dart';
import 'package:test/test.dart';

Nip01Event _rumor(List<List<String>> tags) => Nip01Event(
  pubKey: 'a' * 64,
  kind: 1301,
  createdAt: 1735401600,
  tags: [
    ['p', 'b' * 64],
    ['x', 'c' * 64],
    ['encryption-algorithm', 'aes-gcm'],
    ['decryption-key', 'key'],
    ['decryption-nonce', 'nonce'],
    ...tags,
  ],
  content: '',
);

Email _envelope(List<List<String>> tags) => emailEnvelope(
  event: _rumor(tags),
  senderPubkey: 'd' * 64,
  recipientPubkey: 'b' * 64,
);

void main() {
  group('emailEnvelope of a Blossom email', () {
    test('lists it with the headers its tags repeat', () {
      final email = _envelope([
        ['mail-from', 'bounce@list.org'],
        ['from', 'Alice@Example.org'],
        ['subject', 'Réunion de lundi'],
        ['to', 'bob@example.com, Carol <carol@example.com>'],
        ['date', '1735400000'],
      ]);

      expect(email.isDownloaded, isFalse);
      expect(email.subject, 'Réunion de lundi');
      expect(email.sender?.email, 'Alice@Example.org');
      expect(email.senderKey, '${'d' * 64}:alice@example.org');
      expect(email.mime.to?.map((a) => a.email), [
        'bob@example.com',
        'carol@example.com',
      ]);
      expect(email.date, DateTime.fromMillisecondsSinceEpoch(1735400000000));
      expect(email.body, isEmpty);

      final record = EmailRecord.fromEmail(email);
      expect(record.subject, 'Réunion de lundi');
      expect(record.from, 'Alice@Example.org');
      expect(record.preview, isEmpty);
    });

    test('falls back on the envelope sender and the rumor date', () {
      final email = _envelope([
        ['mail-from', 'Bounce@List.org'],
      ]);

      expect(email.subject, isNull);
      expect(email.sender?.email, 'Bounce@List.org');
      expect(email.senderKey, '${'d' * 64}:bounce@list.org');
      expect(email.date, DateTime.fromMillisecondsSinceEpoch(1735401600000));
    });

    test('a line break in a tag starts no header', () {
      final email = _envelope([
        ['subject', 'Hello\r\nBcc: eve@example.com'],
      ]);

      expect(email.subject, 'Hello Bcc: eve@example.com');
      expect(email.mime.getHeaderValue('bcc'), isNull);
    });
  });

  group('summaryTags', () {
    MimeMessage message({String subject = 'Hello', List<MailAddress>? to}) {
      final builder = MessageBuilder()
        ..from = [MailAddress('Alice', 'alice@example.org')]
        ..to = to ?? [MailAddress('Bob', 'bob@example.com')]
        ..bcc = [MailAddress(null, 'eve@example.com')]
        ..subject = subject
        ..date = DateTime.fromMillisecondsSinceEpoch(1735400000000)
        ..text = 'body';
      return MimeMessage.parseFromText(
        builder.buildMimeMessage().renderMessage(),
      );
    }

    test('repeat the headers a held-back email lists with', () {
      final email = _envelope(
        summaryTags(
          message(
            to: [
              MailAddress('Bob', 'bob@example.com'),
              MailAddress(null, 'carol@example.com'),
            ],
          ),
        ),
      );

      expect(email.subject, 'Hello');
      expect(email.sender?.email, 'alice@example.org');
      expect(email.mime.to?.map((a) => a.email), [
        'bob@example.com',
        'carol@example.com',
      ]);
      expect(email.date, DateTime.fromMillisecondsSinceEpoch(1735400000000));
    });

    test('never name a Bcc recipient', () {
      final tags = summaryTags(message());

      expect(tags.map((tag) => tag.first), ['subject', 'from', 'to', 'date']);
      expect(tags.expand((tag) => tag), isNot(contains(contains('eve'))));
    });

    test('stay short enough for the rumor to be encrypted', () {
      final tags = summaryTags(
        message(
          subject: 'é' * 1000,
          to: [
            for (var i = 0; i < 100; i++)
              MailAddress(null, 'recipient$i@example.com'),
          ],
        ),
      );

      expect(tags.firstWhere((tag) => tag.first == 'subject')[1], 'é' * 300);
      expect(tags.where((tag) => tag.first == 'to'), isEmpty);
    });
  });
}
