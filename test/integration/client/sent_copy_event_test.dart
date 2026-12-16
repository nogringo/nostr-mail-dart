import 'package:nostr_mail/nostr_mail.dart';
import 'package:test/test.dart';

import '../../helpers/publish_relay_lists.dart';
import '../../helpers/test_user.dart';
import '../../mocks/mock_relay.dart';

void main() {
  test('a send emits its Sent copy on onEmail', () async {
    final relay = MockRelay(name: 'sent-copy-event');
    await relay.startServer();
    addTearDown(() async => await relay.stopServer());

    final sender = await TestUser(
      'sent_copy_event_${DateTime.now().microsecondsSinceEpoch}',
      defaultDmRelays: [relay.url],
    ).create();
    addTearDown(() async => await sender.destroy());

    // The sync skips the wrap the send recorded as opened, so only the send
    // can emit this.
    final emitted = sender.client.onEmail.first;
    await sender.client.send(
      to: [
        NostrRecipient.fromPubkey((await listedKeyPair([relay.url])).publicKey),
      ],
      subject: 'Shown in Sent',
      body: 'Listed as soon as the send saves it.',
    );

    final email = await emitted.timeout(const Duration(seconds: 5));
    expect(email.id, (await sender.client.getSentEmails()).single.id);
  });
}
