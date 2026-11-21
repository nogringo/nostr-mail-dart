import 'package:nostr_mail/src/utils/mbox.dart';
import 'package:test/test.dart';

void main() {
  // 2026-01-05 09:07:03 UTC, a Monday.
  const date = 1767604023;

  test('a message gets its From line, LF endings and a blank line', () {
    expect(
      mboxEntry('alice@example.com', date, 'Subject: Hi\r\n\r\nHello\r\n'),
      'From alice@example.com Mon Jan  5 09:07:03 2026\n'
      'Subject: Hi\n'
      '\n'
      'Hello\n'
      '\n',
    );
  });

  test('From lines get one more >', () {
    expect(
      mboxEntry('a@b.c', date, 'Subject: x\n\nFrom here\n>From there\nFromage'),
      'From a@b.c Mon Jan  5 09:07:03 2026\n'
      'Subject: x\n'
      '\n'
      '>From here\n'
      '>>From there\n'
      'Fromage\n'
      '\n',
    );
  });

  test('a sender without address is MAILER-DAEMON', () {
    expect(
      mboxEntry('', date, 'Subject: x\n'),
      startsWith('From MAILER-DAEMON Mon Jan  5 09:07:03 2026\n'),
    );
  });
}
