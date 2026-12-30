import 'dart:convert';

import 'package:enough_mail_plus/enough_mail.dart';
import 'package:ndk/ndk.dart';
import 'package:ndk/shared/nips/nip01/key_pair.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:nostr_mail/src/utils/gift_wrap.dart';
import 'package:test/test.dart';

import '../../helpers/publish_relay_lists.dart';
import '../../helpers/test_user.dart';
import '../../mocks/mock_relay.dart';

/// strfry's default `maxEventSize`.
const _relayMaxEventSize = 65536;

void main() {
  var senders = 0;
  late MockRelay relay;
  late KeyPair recipient;
  late KeyPair bridge;
  late TestUser sender;

  setUp(() async {
    relay = MockRelay(name: 'inline-size');
    await relay.startServer();
    addTearDown(relay.stopServer);
    recipient = await listedKeyPair([relay.url]);
    bridge = await listedKeyPair([relay.url]);
    sender = await TestUser(
      'inline_size_sender_${senders++}',
      defaultDmRelays: [relay.url],
      defaultBlossomServers: [relay.url],
      nip05Overrides: {'_smtp@example.com': bridge.publicKey},
    ).create();
    addTearDown(sender.destroy);
  });

  /// The unsigned rumor a plain send of [message] to [recipient] gives inline.
  int rumorSize(MimeMessage message) => _jsonSize(
    Nip01Event(
      pubKey: sender.keyPair.publicKey,
      kind: emailKind,
      tags: [
        ['p', recipient.publicKey],
      ],
      content: message.renderMessage(),
    ),
  );

  /// A message whose [rumorSize] is [size].
  MimeMessage messageOf(int size) {
    final message = _message('x' * (size - rumorSize(_message(''))));
    expect(rumorSize(message), size);
    return message;
  }

  Future<Nip01Event> openedByRecipient(Nip01Event wrap) async =>
      (await unwrapGiftWrap(
        wrap,
        signer: Bip340EventSigner(
          privateKey: recipient.privateKey,
          publicKey: recipient.publicKey,
        ),
        verifier: Bip340EventVerifier(),
      )).payload;

  for (final (size, inline) in [
    (maxInlineSize, true),
    (maxInlineSize + 1, false),
  ]) {
    test('a rumor of $size bytes gives a gift wrap relays accept', () async {
      final message = messageOf(size);
      final events = <Nip01Event>[];
      await sender.client.sendMime(
        message,
        to: [NostrRecipient.fromPubkey(recipient.publicKey)],
        keepCopy: false,
        beforePublish: (event, _) async => events.add(event),
      );

      expect(_jsonSize(events.single), lessThanOrEqualTo(_relayMaxEventSize));
      final rumor = await openedByRecipient(events.single);
      expect(rumor.content, inline ? message.renderMessage() : isEmpty);
      expect(rumor.getFirstTag('x'), inline ? isNull : isNotNull);
    });
  }

  Future<void> expectAccepted(
    MimeMessage message, {
    List<Recipient> to = const [],
    List<Recipient> bcc = const [],
    bool signRumor = false,
    bool isPublic = false,
  }) async {
    final events = <Nip01Event>[];
    await sender.client.sendMime(
      message,
      to: to,
      bcc: bcc,
      signRumor: signRumor,
      isPublic: isPublic,
      beforePublish: (event, _) async => events.add(event),
    );
    // The recipient's, or the bridge's, and the sender's own copy.
    expect(events.where((e) => e.kind == giftWrapKind), hasLength(2));
    for (final event in events) {
      expect(_jsonSize(event), lessThanOrEqualTo(_relayMaxEventSize));
    }
  }

  test('the signature of the rumor counts', () async {
    await expectAccepted(
      messageOf(maxInlineSize),
      to: [NostrRecipient.fromPubkey(recipient.publicKey)],
      signRumor: true,
    );
  });

  test('the envelope a bridge relays on counts', () async {
    await expectAccepted(
      // Room for the mail-from alone.
      messageOf(maxInlineSize - 200),
      to: [for (var i = 0; i < 50; i++) SmtpRecipient('someone$i@example.org')],
    );
  });

  test('the public-ref of a Bcc copy counts', () async {
    await expectAccepted(
      // Room for the signature alone.
      messageOf(maxInlineSize - 130),
      to: [NostrRecipient.fromPubkey(bridge.publicKey)],
      bcc: [NostrRecipient.fromPubkey(recipient.publicKey)],
      signRumor: true,
      isPublic: true,
    );
  });

  test('an email of short lines, which JSON escapes, can be sent', () async {
    final message = _message('abcde\r\n' * 4600);
    await expectAccepted(
      message,
      to: [NostrRecipient.fromPubkey(recipient.publicKey)],
    );
  });

  test('a draft of short lines can be saved', () async {
    final message = _message('abcde\r\n' * 4600);
    final draft = await sender.client.saveDraft(message);

    final queued = await sender.client.broadcastQueue.listAll();
    expect(_jsonSize(queued.single.event), lessThan(_relayMaxEventSize));
    final reopened = await sender.client.getDraftMime(draft.draftId);
    expect(reopened?.renderMessage(), message.renderMessage());
  });
}

int _jsonSize(Nip01Event event) =>
    utf8.encode(Nip01EventModel.fromEntity(event).toJsonString()).length;

MimeMessage _message(String body) => MimeMessage.parseFromText(
  'From: sender@example.com\r\n'
  'To: recipient@example.com\r\n'
  'Subject: size\r\n'
  '\r\n'
  '$body',
);
