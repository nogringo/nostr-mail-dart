import 'package:enough_mail_plus/enough_mail.dart';
import 'package:ndk/ndk.dart';

// Large MIME Support lets a Blossom email repeat a few headers in its rumor's
// tags, so a client lists it before fetching the blob. The rumor goes through
// NIP-44 twice, so the tags stay short: what does not fit is left out.
// https://github.com/nogringo/protocols/blob/main/nostr-mail-large-mime-support.md

const _maxSubjectChars = 300;
const _maxAddressChars = 254;
const _maxToChars = 1000;

/// The `subject`, `from`, `to` and `date` tags of [message].
List<List<String>> summaryTags(MimeMessage message) {
  final subject = message.decodeSubject()?.trim() ?? '';
  final from = message.fromEmail;
  final to = [
    for (final address in message.to ?? const <MailAddress>[]) address.email,
  ].join(', ');
  final date = message.decodeDate();
  return [
    if (subject.isNotEmpty)
      ['subject', String.fromCharCodes(subject.runes.take(_maxSubjectChars))],
    if (from != null && from.isNotEmpty && from.length <= _maxAddressChars)
      ['from', from],
    if (to.isNotEmpty && to.length <= _maxToChars) ['to', to],
    if (date != null) ['date', '${date.millisecondsSinceEpoch ~/ 1000}'],
  ];
}

/// The MIME headers [summaryTags] gives in [event], dated [createdAt] when it
/// has no `date` tag.
String summaryHeaders(Nip01Event event, DateTime createdAt) {
  String? tag(String name) {
    // A line break would start a header of the tag's choosing.
    final value = event
        .getFirstTag(name)
        ?.replaceAll(RegExp(r'[\r\n]+'), ' ')
        .trim();
    return value == null || value.isEmpty ? null : value;
  }

  final from = tag('from');
  final to = tag('to');
  final seconds = int.tryParse(tag('date') ?? '');
  final builder = MessageBuilder()
    ..subject = tag('subject')
    ..date = seconds == null
        ? createdAt
        : DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
  if (from != null) builder.from = [MailAddress(null, from)];
  if (to != null) {
    builder.to = [
      for (final address in to.split(','))
        if (address.trim().isNotEmpty) ?_parseAddress(address),
    ];
  }
  return (builder.buildMimeMessage()..removeHeader('Message-Id'))
      .renderMessage();
}

MailAddress? _parseAddress(String text) {
  try {
    return MailAddress.parse(text.trim());
  } on FormatException {
    return null;
  }
}
