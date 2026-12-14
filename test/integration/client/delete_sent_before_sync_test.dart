import 'package:broadcast_queue_shim_for_ndk/broadcast_queue_shim_for_ndk.dart'
    show OfflineBroadcast;
import 'package:ndk/entities.dart' show RelayBroadcastResponse;
import 'package:ndk/ndk.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:sembast/sembast_memory.dart' show databaseFactoryMemory;
import 'package:test/test.dart';

import '../../helpers/publish_relay_lists.dart';
import '../../helpers/test_user.dart';
import '../../helpers/wait_for_broadcasts.dart';
import '../../mocks/mock_relay.dart';

void main() {
  test('deleting a sent email before any sync deletes its own wrap', () async {
    final relay = MockRelay(name: 'delete-sent', explicitPort: 19035);
    await relay.startServer();
    addTearDown(() async => await relay.stopServer());

    final sender = await TestUser(
      'delete_sent_${DateTime.now().microsecondsSinceEpoch}',
      defaultDmRelays: [relay.url],
    ).create();
    addTearDown(() async => await sender.destroy());

    await sender.client.send(
      to: [
        NostrRecipient.fromPubkey((await listedKeyPair([relay.url])).publicKey),
      ],
      subject: 'Deleted right away',
      body: 'Gone before the sync ever brings it back.',
    );

    final sentEmail = (await sender.client.getSentEmails()).single;
    expect(await sender.client.getGiftWrap(sentEmail.id), isNotNull);

    await sender.client.delete([sentEmail.id]);
    await waitForBroadcasts(sender.client.broadcastQueue);

    final selfWraps = relay
        .matchingEvents(Filter(kinds: [GiftWrap.kGiftWrapEventkind]))
        .where((e) => e.getFirstTag('p') == sender.keyPair.publicKey);
    expect(selfWraps, isEmpty);
  });

  test('the sender reads its own wrap before the queue sends it', () async {
    final relay = MockRelay(name: 'held-self-wrap');
    await relay.startServer();
    addTearDown(() async => await relay.stopServer());

    final queueDb = await databaseFactoryMemory.openDatabase(
      'held_queue_${DateTime.now().microsecondsSinceEpoch}',
    );
    addTearDown(queueDb.close);
    // Never reaches ndk, so nothing but the send can put the wrap in its cache.
    final heldQueue = OfflineBroadcast(
      broadcastFn: (event, _) => NdkBroadcastResponse(
        publishEvent: event,
        broadcastDoneStream: Stream.value(<RelayBroadcastResponse>[]),
      ),
      db: queueDb,
    );
    addTearDown(heldQueue.dispose);

    final sender = await TestUser(
      'held_self_wrap_${DateTime.now().microsecondsSinceEpoch}',
      defaultDmRelays: [relay.url],
      broadcastQueue: heldQueue,
    ).create();
    addTearDown(() async => await sender.destroy());

    await sender.client.send(
      to: [
        NostrRecipient.fromPubkey((await listedKeyPair([relay.url])).publicKey),
      ],
      subject: 'Not sent yet',
      body: 'Still waiting in the queue.',
    );

    final sentEmail = (await sender.client.getSentEmails()).single;
    final wrap = await sender.client.getGiftWrap(sentEmail.id);
    expect(wrap, isNotNull);
    expect(wrap!.getFirstTag('p'), sender.keyPair.publicKey);
  });
}
