import 'dart:convert';
import 'dart:io';

import 'package:nostr_mail/nostr_mail.dart';
import 'package:test/test.dart';

void main() {
  late HttpServer server;
  late List<Uri> requested;
  late Future<void> Function(HttpResponse response) answer;

  setUp(() async {
    requested = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      requested.add(request.uri);
      await answer(request.response);
    });
    addTearDown(() => server.close(force: true));
  });

  Future<bool> lookup({Duration timeout = const Duration(seconds: 5)}) =>
      domainReceivesEmail(
        'example.com',
        dohServer: 'http://127.0.0.1:${server.port}/dns-query?key=1',
        timeout: timeout,
      );

  void answerWith(Object? json, {int status = 200}) {
    answer = (response) {
      response.statusCode = status;
      response.write(jsonEncode(json));
      return response.close();
    };
  }

  Map<String, Object> record(int type, String data) => {
    'name': 'example.com',
    'type': type,
    'data': data,
  };

  test('asks the server for the MX records of the domain', () async {
    answerWith({
      'Status': 0,
      'Answer': [record(15, '10 mail.example.com.')],
    });
    expect(await lookup(), isTrue);
    expect(requested.single.path, '/dns-query');
    expect(requested.single.queryParameters, {
      'key': '1',
      'name': 'example.com',
      'type': 'MX',
    });
  });

  for (final (name, json) in [
    ('no answer', {'Status': 0}),
    ('an empty answer', {'Status': 0, 'Answer': <Object>[]}),
    ('an unknown domain', {'Status': 3}),
    (
      'a null MX',
      {
        'Status': 0,
        'Answer': [record(15, '0 .')],
      },
    ),
    (
      'an alias alone',
      {
        'Status': 0,
        'Answer': [record(5, 'other.example.')],
      },
    ),
  ]) {
    test('$name means no email', () async {
      answerWith(json);
      expect(await lookup(), isFalse);
    });
  }

  for (final (name, json, status) in [
    ('a DNS failure', {'Status': 2}, 200),
    ('an HTTP error', {'Status': 0}, 500),
    ('another JSON', ['no'], 200),
  ]) {
    test('$name throws', () {
      answerWith(json, status: status);
      expect(lookup(), throwsA(isA<NetworkRequiredException>()));
    });
  }

  test('a server that does not answer in time throws', () {
    answer = (_) async {};
    expect(
      lookup(timeout: const Duration(milliseconds: 100)),
      throwsA(isA<NetworkRequiredException>()),
    );
  });
}
