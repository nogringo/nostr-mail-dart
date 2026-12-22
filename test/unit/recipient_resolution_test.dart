import 'package:dostr_nip05/dostr_nip05.dart';
import 'package:dostr_nip19/dostr_nip19.dart';
import 'package:ndk/shared/nips/nip01/bip340.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:nostr_mail/src/services/bridge_resolver.dart';
import 'package:test/test.dart';

/// Answers every identifier with [answer]: a [Nip05] is found, null is not
/// found, a [FormatException] is an invalid response, any other exception a
/// network error.
class _FakeNip05Repository implements Nip05Repository {
  final Nip05? Function(String identifier) answer;
  final List<String> requested = [];

  _FakeNip05Repository(this.answer);

  @override
  Future<Nip05?> fetchNip05(
    String identifier, {
    Future<void>? abortTrigger,
  }) async {
    requested.add(identifier);
    return answer(identifier);
  }
}

Nip05 _nip05(String pubkey, String identifier) =>
    Nip05(identifier: identifier, pubkey: pubkey);

void main() {
  const bridgePubkey =
      '1111111111111111111111111111111111111111111111111111111111111111';
  const alicePubkey =
      '2222222222222222222222222222222222222222222222222222222222222222';

  group('BridgeResolver', () {
    late _FakeNip05Repository repository;

    BridgeResolver resolverAnswering(
      Nip05? Function(String identifier) answer, {
      Map<String, String>? nip05Overrides,
    }) {
      repository = _FakeNip05Repository(answer);
      final nip05 = Nip05Resolver(nip05Repository: repository);
      addTearDown(nip05.close);
      return BridgeResolver(nip05, nip05Overrides: nip05Overrides);
    }

    test('resolveBridgePubkey returns pubkey for valid response', () async {
      final resolver = resolverAnswering(
        (identifier) => _nip05(bridgePubkey, identifier),
      );

      final pubkey = await resolver.resolveBridgePubkey('example.com');

      expect(pubkey, bridgePubkey);
      expect(repository.requested, ['_smtp@example.com']);
    });

    test('resolveBridgePubkey throws when bridge is not found', () async {
      final resolver = resolverAnswering((_) => null);

      expect(
        () => resolver.resolveBridgePubkey('example.com'),
        throwsA(isA<BridgeResolutionException>()),
      );
    });

    test(
      'resolveBridgePubkey throws BridgeResolutionException on fetch error',
      () async {
        final resolver = resolverAnswering(
          (_) => throw Exception('socket closed'),
        );

        await expectLater(
          () => resolver.resolveBridgePubkey('example.com'),
          throwsA(isA<BridgeResolutionException>()),
        );
      },
    );

    test('resolveBridgePubkey throws for invalid NIP-05 response', () async {
      final resolver = resolverAnswering(
        (_) => throw const FormatException('bad json'),
      );

      expect(
        () => resolver.resolveBridgePubkey('example.com'),
        throwsA(isA<BridgeResolutionException>()),
      );
    });

    test('resolveNip05 returns pubkey for valid identifier', () async {
      final resolver = resolverAnswering(
        (identifier) => _nip05(alicePubkey, identifier),
      );

      final pubkey = await resolver.resolveNip05('alice@example.com');

      expect(pubkey, alicePubkey);
      expect(repository.requested, ['alice@example.com']);
    });

    test('resolveNip05 returns null for invalid identifier format', () async {
      final resolver = resolverAnswering(
        (identifier) => _nip05(alicePubkey, identifier),
      );

      final result = await resolver.resolveNip05('invalid-no-at-sign');

      expect(result, isNull);
      expect(repository.requested, isEmpty);
    });

    test('resolveNip05 returns null when identifier is not found', () async {
      final resolver = resolverAnswering((_) => null);

      final result = await resolver.resolveNip05('user@example.com');

      expect(result, isNull);
    });

    test('resolveNip05 returns null for invalid NIP-05 response', () async {
      final resolver = resolverAnswering(
        (_) => throw const FormatException('bad json'),
      );

      final result = await resolver.resolveNip05('missing@example.com');

      expect(result, isNull);
    });

    test('resolveNip05 returns null on fetch error', () async {
      final resolver = resolverAnswering(
        (_) => throw Exception('CORS blocked'),
      );

      final result = await resolver.resolveNip05('user@example.com');

      expect(result, isNull);
    });

    test(
      'nip05Overrides short-circuit network calls for bridges and users',
      () async {
        final gmailBridgePubkey =
            '1111111111111111111111111111111111111111111111111111111111111111';
        final primalUserPubkey =
            '2222222222222222222222222222222222222222222222222222222222222222';
        final exampleBridgePubkey =
            '3333333333333333333333333333333333333333333333333333333333333333';

        final resolver = resolverAnswering(
          (_) => throw StateError('override should not reach the network'),
          nip05Overrides: {
            '_smtp@gmail.com': gmailBridgePubkey,
            'bob@primal.net': primalUserPubkey,
            '_smtp@example.com': exampleBridgePubkey,
          },
        );

        expect(
          await resolver.resolveNip05('_smtp@gmail.com'),
          gmailBridgePubkey,
        );
        expect(await resolver.resolveNip05('bob@primal.net'), primalUserPubkey);
        expect(
          await resolver.resolveNip05('_smtp@example.com'),
          exampleBridgePubkey,
        );
        expect(repository.requested, isEmpty);
      },
    );
  });

  group('resolveRecipient', () {
    final keyPair = Bip340.generatePrivateKey();
    final npub = Npub(keyPair.publicKey).encode();
    final nip05Pubkey =
        'b22b06b051fd5232966a9344a634d956c3dc33a7f5ecdcad9ed11ddc4120a7f2';

    Nip05Resolver nip05Answering(Nip05? Function(String identifier) answer) {
      final nip05 = Nip05Resolver(
        nip05Repository: _FakeNip05Repository(answer),
      );
      addTearDown(nip05.close);
      return nip05;
    }

    Future<PublicSettings?> noSettings(String pubkey) =>
        throw StateError('no settings lookup expected');

    late Nip05Resolver offline;

    setUp(() {
      offline = nip05Answering(
        (_) => throw StateError('no NIP-05 lookup expected'),
      );
    });

    group('raw address', () {
      test('npub@domain', () async {
        final result = await resolveRecipient(
          to: '$npub@example.com',
          nip05Resolver: offline,
          publicSettings: noSettings,
        );
        expect((result as NostrRecipient).pubkey, keyPair.publicKey);
      });

      test('npub@nostr', () async {
        final result = await resolveRecipient(
          to: '$npub@nostr',
          nip05Resolver: offline,
          publicSettings: noSettings,
        );
        expect((result as NostrRecipient).pubkey, keyPair.publicKey);
      });

      test('npub', () async {
        final result = await resolveRecipient(
          to: npub,
          nip05Resolver: offline,
          publicSettings: noSettings,
        );
        expect((result as NostrRecipient).pubkey, keyPair.publicKey);
      });

      test('pubkey', () async {
        final result = await resolveRecipient(
          to: keyPair.publicKey,
          nip05Resolver: offline,
          publicSettings: noSettings,
        );
        expect((result as NostrRecipient).pubkey, keyPair.publicKey);
      });

      test('nip05', () async {
        final result = await resolveRecipient(
          to: 'russell@uid.ovh',
          nip05Resolver: offline,
          publicSettings: noSettings,
          nip05Overrides: {'russell@uid.ovh': nip05Pubkey},
        );
        expect((result as NostrRecipient).pubkey, nip05Pubkey);
      });
    });

    group('address with name', () {
      test('npub@domain', () async {
        final result = await resolveRecipient(
          to: 'Bob <$npub@example.com>',
          nip05Resolver: offline,
          publicSettings: noSettings,
        );
        expect((result as NostrRecipient).pubkey, keyPair.publicKey);
      });

      test('npub@nostr', () async {
        final result = await resolveRecipient(
          to: 'Bob <$npub@nostr>',
          nip05Resolver: offline,
          publicSettings: noSettings,
        );
        expect((result as NostrRecipient).pubkey, keyPair.publicKey);
      });

      test('nip05', () async {
        final result = await resolveRecipient(
          to: 'Bob <russell@uid.ovh>',
          nip05Resolver: offline,
          publicSettings: noSettings,
          nip05Overrides: {'russell@uid.ovh': nip05Pubkey},
        );
        expect((result as NostrRecipient).pubkey, nip05Pubkey);
      });
    });

    group('legacy classification', () {
      Future<Recipient> resolveAlice(
        Future<PublicSettings?> Function(String pubkey) publicSettings, {
        Future<bool> Function(String domain)? receivesEmail,
      }) => resolveRecipient(
        to: 'Alice <alice@example.com>',
        nip05Resolver: nip05Answering(
          (identifier) => _nip05(nip05Pubkey, identifier),
        ),
        publicSettings: publicSettings,
        receivesEmail: receivesEmail ?? (_) async => true,
      );

      test('NIP-05 found on a domain without email resolves to a '
          'NostrRecipient, settings unread', () async {
        final asked = <String>[];
        final result = await resolveAlice(
          noSettings,
          receivesEmail: (domain) async {
            asked.add(domain);
            return false;
          },
        );
        expect((result as NostrRecipient).pubkey, nip05Pubkey);
        expect(asked, ['example.com']);
      });

      test('a failed MX lookup leaves the choice to prefer_nostr', () async {
        Future<bool> failing(String domain) async =>
            throw NetworkRequiredException('mx', 'offline');
        expect(
          await resolveAlice((_) async => null, receivesEmail: failing),
          isA<SmtpRecipient>(),
        );
        expect(
          await resolveAlice(
            (_) async => PublicSettings(preferNostr: true),
            receivesEmail: failing,
          ),
          isA<NostrRecipient>(),
        );
      });

      test(
        'NIP-05 found with prefer_nostr resolves to a NostrRecipient',
        () async {
          final asked = <String>[];
          final result = await resolveAlice((pubkey) async {
            asked.add(pubkey);
            return PublicSettings(preferNostr: true);
          });
          expect((result as NostrRecipient).pubkey, nip05Pubkey);
          expect(result.mailAddress.email, 'alice@example.com');
          expect(asked, [nip05Pubkey]);
        },
      );

      for (final (name, settings) in [
        ('no public settings', null),
        ('public settings without prefer_nostr', PublicSettings()),
        ('prefer_nostr false', PublicSettings(preferNostr: false)),
        (
          'a prefer_nostr that is not a boolean',
          PublicSettings.fromJson('{"prefer_nostr": "true"}'),
        ),
        ('unreadable settings', PublicSettings.fromJson('not json')),
      ]) {
        test('NIP-05 found with $name resolves to an SmtpRecipient', () async {
          final result = await resolveAlice((_) async => settings);
          expect((result as SmtpRecipient).email, 'alice@example.com');
        });
      }

      test('a failed settings lookup counts as no prefer_nostr', () async {
        final result = await resolveAlice(
          (_) async =>
              throw NetworkRequiredException('public-settings', 'offline'),
        );
        expect((result as SmtpRecipient).email, 'alice@example.com');
      });

      test('NIP-05 not found resolves to an SmtpRecipient', () async {
        final result = await resolveRecipient(
          to: 'bob@example.com',
          nip05Resolver: nip05Answering((_) => null),
          publicSettings: noSettings,
        );
        expect(result, isA<SmtpRecipient>());
        expect((result as SmtpRecipient).email, 'bob@example.com');
      });

      test('NIP-05 network error throws instead of routing to a bridge', () {
        expect(
          resolveRecipient(
            to: 'bob@example.com',
            nip05Resolver: nip05Answering((_) => throw Exception('offline')),
            publicSettings: noSettings,
          ),
          throwsA(isA<NostrMailException>()),
        );
      });

      test('invalid NIP-05 response throws instead of routing to a bridge', () {
        expect(
          resolveRecipient(
            to: 'bob@example.com',
            nip05Resolver: nip05Answering(
              (_) => throw const FormatException('bad json'),
            ),
            publicSettings: noSettings,
          ),
          throwsA(isA<NostrMailException>()),
        );
      });
    });
  });
}
