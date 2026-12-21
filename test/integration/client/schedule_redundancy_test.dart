import 'package:ndk/ndk.dart';
import 'package:ndk/shared/nips/nip01/bip340.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:nostr_scheduler_dvm/nostr_scheduler_dvm.dart';
import 'package:sembast/sembast_memory.dart' hide Filter;
import 'package:sync_engine_shim_for_ndk/sync_engine_shim_for_ndk.dart';
import 'package:test/test.dart';

import '../../helpers/test_user.dart';
import '../../mocks/mock_relay.dart';

/// Runs a real Scheduler DVM against [relay] and returns its pubkey.
Future<String> _startDvm(MockRelay relay, String name) async {
  final key = Bip340.generatePrivateKey();
  final ndk = Ndk(
    NdkConfig(
      eventVerifier: Bip340EventVerifier(),
      cache: MemCacheManager(),
      bootstrapRelays: [relay.url],
    ),
  );
  ndk.accounts.loginPrivateKey(pubkey: key.publicKey, privkey: key.privateKey!);
  final db = await newDatabaseFactoryMemory().openDatabase(name);
  final syncEngine = SyncEngine(
    ndk,
    store: SembastSyncStore(db),
    discoveryRelays: [relay.url],
  )..start();
  final dvm = SchedulerDvm(
    SchedulerDvmConfig(
      ndk: ndk,
      store: SembastDvmJobStore(db),
      syncEngine: syncEngine,
      bootstrapRelays: [relay.url],
      announceNip89: false,
      targetRelayPolicy: RelayUrlPolicy.permissive,
    ),
  );
  await dvm.start();
  addTearDown(() async {
    await dvm.dispose();
    await syncEngine.dispose();
    await ndk.destroy();
    await db.close();
  });
  return key.publicKey;
}

/// Schedules an email a couple of seconds out with [dvmPubkeys], and returns
/// what the recipient got once it has been published and a duplicate has had
/// time to follow.
Future<({List<Email> received, ScheduledEmailStatus status})> _deliver(
  MockRelay relay,
  List<String> dvmPubkeys, {
  required int publications,
}) async {
  final sender = await TestUser(
    '${relay.name} sender',
    defaultDmRelays: [relay.url],
  ).create();
  final recipient = await TestUser(
    '${relay.name} recipient',
    defaultDmRelays: [relay.url],
  ).create();
  addTearDown(() async {
    await sender.destroy();
    await recipient.destroy();
  });
  await sender.client.startScheduling();

  final scheduled = await sender.client.scheduleEmail(
    to: [NostrRecipient.fromPubkey(recipient.keyPair.publicKey)],
    subject: 'redundant',
    body: 'still there',
    at: DateTime.now().add(const Duration(seconds: 2)),
    dvmPubkeys: dvmPubkeys,
    dvmReadRelays: [relay.url],
  );

  bool isRecipientWrap(Nip01Event event) =>
      event.kind == 1059 &&
      event.getFirstTag('p') == recipient.keyPair.publicKey;
  Future<ScheduledEmailStatus> status() async =>
      (await sender.client.getScheduledEmails())
          .singleWhere((e) => e.packageId == scheduled.packageId)
          .status;

  final deadline = DateTime.now().add(const Duration(seconds: 25));
  while (DateTime.now().isBefore(deadline)) {
    await Future.delayed(const Duration(milliseconds: 200));
    if (relay.receivedEvents.where(isRecipientWrap).length >= publications &&
        await status() == ScheduledEmailStatus.published) {
      break;
    }
  }
  expect(relay.receivedEvents.where(isRecipientWrap), hasLength(publications));

  await recipient.client.fetchRecent();
  return (received: await recipient.client.getEmails(), status: await status());
}

void main() {
  test('an email goes out when one of its DVMs is gone', () async {
    final relay = MockRelay(name: 'dvm gone', explicitPort: 19093);
    await relay.startServer();
    addTearDown(relay.stopServer);

    final result = await _deliver(relay, [
      Bip340.generatePrivateKey().publicKey,
      await _startDvm(relay, 'alive'),
    ], publications: 1);

    expect(result.received.single.subject, 'redundant');
    expect(result.status, ScheduledEmailStatus.published);
  });

  test('two DVMs deliver an email once', () async {
    final relay = MockRelay(name: 'dvm pair', explicitPort: 19094);
    await relay.startServer();
    addTearDown(relay.stopServer);

    final result = await _deliver(relay, [
      await _startDvm(relay, 'first'),
      await _startDvm(relay, 'second'),
    ], publications: 2);

    expect(result.received.single.subject, 'redundant');
    expect(result.status, ScheduledEmailStatus.published);
  });
}
