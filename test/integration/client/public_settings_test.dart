import 'dart:convert';

import 'package:dostr_nip05/dostr_nip05.dart';
import 'package:ndk/ndk.dart';
import 'package:ndk/shared/nips/nip01/bip340.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:nostr_mail/src/client/filters.dart';
import 'package:test/test.dart';

import '../../helpers/test_user.dart';
import '../../helpers/wait_for_broadcasts.dart';
import '../../mocks/mock_relay.dart';

class _Nip05Of implements Nip05Repository {
  final String pubkey;
  _Nip05Of(this.pubkey);

  @override
  Future<Nip05?> fetchNip05(
    String identifier, {
    Future<void>? abortTrigger,
  }) async => Nip05(identifier: identifier, pubkey: pubkey);
}

void main() {
  late MockRelay senderRelay;
  late MockRelay recipientRelay;
  late MockRelay indexer;

  Future<MockRelay> startRelay(String name) async {
    final relay = MockRelay(name: name);
    await relay.startServer();
    addTearDown(() async => await relay.stopServer());
    return relay;
  }

  setUp(() async {
    senderRelay = await startRelay('sender');
    recipientRelay = await startRelay('recipient');
    indexer = await startRelay('indexer');
  });

  /// An account whose NIP-65 names [writeRelay] alone and is found on the
  /// indexer, which every client looks NIP-65 lists up on.
  Future<TestUser> account(String name, MockRelay writeRelay) async {
    final user = await TestUser(
      '${name}_${DateTime.now().microsecondsSinceEpoch}',
      defaultDmRelays: [indexer.url],
      publishesRelayLists: false,
    ).create();
    addTearDown(user.destroy);
    await user.ndk.broadcast
        .broadcast(
          nostrEvent: Nip01Event(
            pubKey: user.keyPair.publicKey,
            kind: relayListKind,
            tags: [
              ['r', writeRelay.url],
            ],
            content: '',
          ),
          specificRelays: [indexer.url],
        )
        .broadcastDoneFuture;
    return user;
  }

  /// What another client of [user] published.
  Future<void> publishContent(
    TestUser user,
    MockRelay relay,
    String content,
  ) async {
    final ndk = Ndk(
      NdkConfig(
        eventVerifier: Bip340EventVerifier(),
        cache: MemCacheManager(),
        bootstrapRelays: [relay.url],
      ),
    );
    ndk.accounts.loginPrivateKey(
      pubkey: user.keyPair.publicKey,
      privkey: user.keyPair.privateKey!,
    );
    await ndk.broadcast
        .broadcast(
          nostrEvent: Nip01Event(
            pubKey: user.keyPair.publicKey,
            kind: appSettingsKind,
            createdAt: 1700000000,
            tags: [
              ['d', publicSettingsDTag],
            ],
            content: content,
          ),
          specificRelays: [relay.url],
        )
        .broadcastDoneFuture;
    await ndk.destroy();
  }

  Future<Recipient> resolve(TestUser sender, TestUser recipient) {
    final nip05 = Nip05Resolver(
      nip05Repository: _Nip05Of(recipient.keyPair.publicKey),
    );
    addTearDown(nip05.close);
    return resolveRecipient(
      to: 'bob@example.com',
      nip05Resolver: nip05,
      publicSettings: sender.client.fetchPublicSettings,
      receivesEmail: (_) async => true,
    );
  }

  test('an address goes over Nostr once its owner asked for it', () async {
    final alice = await account('alice', senderRelay);
    final bob = await account('bob', recipientRelay);

    expect(await resolve(alice, bob), isA<SmtpRecipient>());

    await bob.client.updatePublicSettings(preferNostr: true);
    await waitForBroadcasts(bob.client.broadcastQueue);

    final published = publicSettingsFilter(bob.keyPair.publicKey);
    expect(recipientRelay.matchingEvents(published), hasLength(1));
    expect(indexer.matchingEvents(published), isEmpty);

    expect(
      await resolve(alice, bob),
      isA<NostrRecipient>().having(
        (r) => r.pubkey,
        'pubkey',
        bob.keyPair.publicKey,
      ),
    );

    await bob.client.updatePublicSettings(preferNostr: false);
    await waitForBroadcasts(bob.client.broadcastQueue);
    expect(await resolve(alice, bob), isA<SmtpRecipient>());
  });

  test('an update keeps the fields other clients wrote', () async {
    final bob = await account('bob', recipientRelay);
    await publishContent(
      bob,
      recipientRelay,
      '{"dm_copy":true,"later":{"a":1}}',
    );

    await bob.client.updatePublicSettings(preferNostr: true);
    await waitForBroadcasts(bob.client.broadcastQueue);

    final event = recipientRelay
        .matchingEvents(publicSettingsFilter(bob.keyPair.publicKey))
        .single;
    expect(jsonDecode(event.content), {
      'dm_copy': true,
      'later': {'a': 1},
      'prefer_nostr': true,
    });
  });

  test('an update is read back before it reaches a relay', () async {
    final bob = await account('bob', recipientRelay);
    final me = bob.keyPair.publicKey;
    await publishContent(bob, recipientRelay, '{"prefer_nostr":false}');

    await bob.client.updatePublicSettings(preferNostr: true);
    expect((await bob.client.fetchPublicSettings(me))!.preferNostr, isTrue);

    await bob.client.updatePublicSettings(preferNostr: false);
    expect((await bob.client.fetchPublicSettings(me))!.preferNostr, isFalse);
  });

  test('settings never read cannot be updated without a relay', () async {
    final bob = await account('bob', recipientRelay);
    final alice = await account('alice', senderRelay);
    await publishContent(bob, recipientRelay, '{"prefer_nostr":true}');
    await recipientRelay.stopServer();

    await expectLater(
      bob.client.updatePublicSettings(preferNostr: false),
      throwsA(isA<NetworkRequiredException>()),
    );
    await expectLater(
      alice.client.fetchPublicSettings(bob.keyPair.publicKey),
      throwsA(isA<NetworkRequiredException>()),
    );
    expect(await resolve(alice, bob), isA<SmtpRecipient>());
  });

  test('settings read once are still known when their relay is down', () async {
    final bob = await account('bob', recipientRelay);
    final alice = await account('alice', senderRelay);
    await publishContent(bob, recipientRelay, '{"prefer_nostr":true}');
    expect(await resolve(alice, bob), isA<NostrRecipient>());

    await recipientRelay.stopServer();

    expect(await resolve(alice, bob), isA<NostrRecipient>());
  });

  test('an account that cannot sign cannot update', () async {
    final bob = await account('bob', recipientRelay);
    bob.ndk.accounts.loginPublicKey(
      pubkey: Bip340.generatePrivateKey().publicKey,
    );

    await expectLater(
      bob.client.updatePublicSettings(preferNostr: true),
      throwsA(isA<NostrMailException>()),
    );
  });
}
