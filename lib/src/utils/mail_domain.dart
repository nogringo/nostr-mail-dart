import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants.dart';
import '../exceptions.dart';

const _mxType = 15;
const _nxDomain = 3;

/// Whether [domain] receives email: it has an MX record other than a null MX
/// (RFC 7505).
///
/// Asks [dohServer], a DNS-over-HTTPS server with a JSON API, which learns the
/// domain. Throws [NetworkRequiredException] when it gives no usable answer.
Future<bool> domainReceivesEmail(
  String domain, {
  String dohServer = defaultDohServer,
  Duration timeout = const Duration(seconds: 5),
}) async {
  final server = Uri.parse(dohServer);
  final url = server.replace(
    queryParameters: {...server.queryParameters, 'name': domain, 'type': 'MX'},
  );
  try {
    final response = await http
        .get(url, headers: {'accept': 'application/dns-json'})
        .timeout(timeout);
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', url);
    }
    return switch (jsonDecode(response.body)) {
      {'Status': _nxDomain} => false,
      {'Status': 0, 'Answer': final List answers} => answers.any(_isMailServer),
      {'Status': 0} => false,
      _ => throw const FormatException('not a DNS answer'),
    };
  } on Exception catch (e) {
    throw NetworkRequiredException('mx', '$domain: $e');
  }
}

bool _isMailServer(Object? answer) => switch (answer) {
  {'type': _mxType, 'data': final String data} =>
    data.trim().split(RegExp(r'\s+')).last != '.',
  _ => false,
};
