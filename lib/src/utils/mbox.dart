final _fromLine = RegExp(r'^>*From ');

/// One mboxrd message: its `From ` line, [mime] with LF line endings and its
/// `From ` lines quoted, then a blank line. [date] is in unix seconds.
String mboxEntry(String from, int date, String mime) {
  final lines = mime.replaceAll('\r\n', '\n').split('\n');
  if (lines.last.isEmpty) lines.removeLast();
  final buffer = StringBuffer()
    ..write('From ${from.isEmpty ? 'MAILER-DAEMON' : from} ')
    ..write(
      _asctime(DateTime.fromMillisecondsSinceEpoch(date * 1000, isUtc: true)),
    )
    ..write('\n');
  for (final line in lines) {
    if (_fromLine.hasMatch(line)) buffer.write('>');
    buffer
      ..write(line)
      ..write('\n');
  }
  return (buffer..write('\n')).toString();
}

String _asctime(DateTime t) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  String two(int n) => n.toString().padLeft(2, '0');
  return '${days[t.weekday - 1]} ${months[t.month - 1]} '
      '${t.day.toString().padLeft(2)} '
      '${two(t.hour)}:${two(t.minute)}:${two(t.second)} ${t.year}';
}
