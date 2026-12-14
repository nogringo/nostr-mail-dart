import 'dart:convert';

import 'package:enough_mail_plus/enough_mail.dart';
import 'package:nostr_mail/src/utils/attachment_extractor.dart';
import 'package:nostr_mail/src/utils/attachment_names.dart';
import 'package:test/test.dart';

import '../../helpers/test_blossom_cache.dart';

const _attachedEmail =
    'From: a@example.com\r\n'
    'Subject: Inner\r\n'
    'Content-Type: multipart/mixed; boundary="inner"\r\n'
    '\r\n'
    '--inner\r\n'
    'Content-Type: text/plain\r\n'
    '\r\n'
    'Hello\r\n'
    '--inner\r\n'
    'Content-Type: application/pdf; name="x.pdf"\r\n'
    'Content-Disposition: attachment; filename="x.pdf"\r\n'
    'Content-Transfer-Encoding: base64\r\n'
    '\r\n'
    'JVBERg==\r\n'
    '--inner--\r\n';

MimeMessage _emailWithAttachedEmail() => MimeMessage.parseFromText(
  'From: b@example.com\r\n'
  'Content-Type: multipart/mixed; boundary="outer"\r\n'
  '\r\n'
  '--outer\r\n'
  'Content-Type: text/plain\r\n'
  '\r\n'
  'See attached.\r\n'
  '--outer\r\n'
  'Content-Type: message/rfc822; name="inner.eml"\r\n'
  'Content-Disposition: attachment; filename="inner.eml"\r\n'
  'Content-Transfer-Encoding: 7bit\r\n'
  '\r\n'
  '$_attachedEmail\r\n'
  '--outer--\r\n',
);

void main() {
  test('an attached email is one attachment, not its own parts', () async {
    final cache = await openTestBlossomCache('attached_email');

    final extracted = await extractAttachments(
      mime: _emailWithAttachedEmail(),
      cache: cache,
    );

    final ref = extracted.refs.single;
    expect(ref.filename, 'inner.eml');
    expect(ref.contentType, 'message/rfc822');
    expect(await cache.get(ref.sha256), utf8.encode(_attachedEmail));
    expect(extracted.lightMimeText, contains('See attached.'));
    expect(extracted.lightMimeText, isNot(contains('JVBERg==')));
  });

  test('an attached email is listed under its own name', () {
    expect(attachmentNames(_emailWithAttachedEmail()), ['inner.eml']);
  });
}
