// watch() called while no relay answers the lookup of the account's relay
// lists has to open its subscriptions once one does.

import 'package:nostr_mail/nostr_mail.dart';
import 'package:test/test.dart';

import '../../helpers/test_user.dart';
import '../../mocks/mock_relay.dart';

void main() {
  late MockRelay relay;
  late TestUser sender;
  late TestUser device;

  /// A device whose account is listed on the relay but not in its cache, and
  /// which called watch() while the relay refused every request.
  setUp(() async {
    relay = MockRelay(name: 'watch-offline');
    await relay.startServer();
    addTearDown(() async => relay.stopServer());

    final stamp = DateTime.now().microsecondsSinceEpoch;
    sender = await TestUser(
      'watch_offline_sender_$stamp',
      defaultDmRelays: [relay.url],
    ).create();
    addTearDown(() async => sender.destroy());
    final otherDevice = await TestUser(
      'watch_offline_other_$stamp',
      defaultDmRelays: [relay.url],
    ).create();
    await otherDevice.destroy();

    relay.closeRequestsMessage = 'error: offline';
    device = await TestUser(
      'watch_offline_device_$stamp',
      defaultDmRelays: [relay.url],
      publishesRelayLists: false,
      keyPair: otherDevice.keyPair,
    ).create();
    addTearDown(() async => device.destroy());
  });

  /// Whether the relay came to hold the gift wrap subscription within [limit].
  Future<bool> subscribed(Duration limit) async {
    final deadline = DateTime.now().add(limit);
    while (DateTime.now().isBefore(deadline)) {
      if (relay.hasLiveSubscription(giftWrapKind)) return true;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    return false;
  }

  test(
    'watch() started offline receives emails once a relay answers',
    () async {
      final received = device.client
          .watch()
          .where((e) => e is EmailReceived)
          .cast<EmailReceived>()
          .first;
      expect(await subscribed(const Duration(seconds: 2)), isFalse);

      relay.closeRequestsMessage = null;
      expect(await subscribed(const Duration(seconds: 15)), isTrue);

      await sender.client.send(
        to: [NostrRecipient.fromPubkey(device.keyPair.publicKey)],
        subject: 'Back online',
        body: 'Hello',
      );
      final event = await received.timeout(const Duration(seconds: 10));
      expect(event.email.subject, 'Back online');
    },
  );

  test('stopWatching() gives up on subscriptions not open yet', () async {
    device.client.watch();
    expect(await subscribed(const Duration(seconds: 2)), isFalse);

    device.client.stopWatching();
    relay.closeRequestsMessage = null;
    expect(await subscribed(const Duration(seconds: 8)), isFalse);
  });
}
