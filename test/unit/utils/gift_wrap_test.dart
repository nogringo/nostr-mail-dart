import 'package:ndk/ndk.dart';
import 'package:ndk/shared/nips/nip01/bip340.dart';
import 'package:nostr_mail/nostr_mail.dart';
import 'package:nostr_mail/src/utils/gift_wrap.dart';
import 'package:test/test.dart';

void main() {
  const factory = Bip340EventSignerFactory();
  final verifier = Bip340EventVerifier();

  EventSigner newSigner() => factory.createWithNewKeyPair();

  final alice = newSigner();
  final bob = newSigner();
  final rumor = Nip01Event(
    pubKey: alice.getPublicKey(),
    kind: emailKind,
    tags: [
      ['p', bob.getPublicKey()],
    ],
    content: 'Subject: hi\r\n\r\nhello',
    createdAt: 1700000000,
  );

  Future<Nip01Event> wrapTo(String recipient, Nip01Event inner) => wrapEvent(
    inner,
    recipientPubkey: recipient,
    createdAtBefore: rumor.createdAt,
    signerFactory: factory,
  );

  test('a sealed rumor opens back to its seal and rumor', () async {
    final seal = await sealRumor(
      rumor,
      recipientPubkey: bob.getPublicKey(),
      signer: alice,
    );
    final wrap = await wrapTo(bob.getPublicKey(), seal);

    expect(wrap.kind, giftWrapKind);
    expect(wrap.getFirstTag('p'), bob.getPublicKey());
    expect(wrap.pubKey, isNot(alice.getPublicKey()));
    for (final envelope in [seal, wrap]) {
      expect(envelope.createdAt, lessThan(rumor.createdAt));
      expect(
        envelope.createdAt,
        greaterThanOrEqualTo(rumor.createdAt - 2 * 24 * 60 * 60),
      );
    }

    final opened = await unwrapGiftWrap(wrap, signer: bob, verifier: verifier);

    expect(opened.seal?.id, seal.id);
    expect(opened.payload.id, rumor.id);
    expect(opened.payload.content, rumor.content);
  });

  test('an event wrapped without a seal opens as is', () async {
    final label = await alice.sign(
      Nip01Event(
        pubKey: alice.getPublicKey(),
        kind: labelKind,
        tags: [],
        content: '',
        createdAt: rumor.createdAt,
      ),
    );
    final wrap = await wrapTo(alice.getPublicKey(), label);

    final opened = await unwrapGiftWrap(
      wrap,
      signer: alice,
      verifier: verifier,
    );

    expect(opened.seal, isNull);
    expect(opened.payload.id, label.id);
  });

  test('a seal signed by another key is refused for good', () async {
    final seal = await sealRumor(
      rumor,
      recipientPubkey: bob.getPublicKey(),
      signer: alice,
    );
    final stranger = Bip340.generatePrivateKey();
    final forged = seal.copyWith(
      sig: Bip340.sign(seal.id, stranger.privateKey!),
    );
    final wrap = await wrapTo(bob.getPublicKey(), forged);

    expect(
      unwrapGiftWrap(wrap, signer: bob, verifier: verifier),
      throwsFormatException,
    );
  });
}
