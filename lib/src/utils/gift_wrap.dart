/// NIP-59 gift wraps, sealed and opened with the signer of a named account.
///
/// ndk's `GiftWrap` usecase is not used: it signs with whoever is logged in
/// when the call lands, and keeps the plaintext of every wrap it opens in the
/// ndk cache.
library;

import 'dart:convert';
import 'dart:math';

import 'package:ndk/ndk.dart';

import '../constants.dart';
import '../exceptions.dart';
import '../models/unwrapped_gift_wrap.dart';

const _twoDays = 2 * 24 * 60 * 60;
final _random = Random.secure();

int _randomCreatedAtBefore(int createdAt) =>
    createdAt - _random.nextInt(_twoDays) - 1;

/// [rumor] encrypted by [signer] to [recipientPubkey], in a signed seal dated
/// in the two days before it.
Future<Nip01Event> sealRumor(
  Nip01Event rumor, {
  required String recipientPubkey,
  required EventSigner signer,
}) async {
  final content = await signer.encryptNip44(
    plaintext: Nip01EventModel.fromEntity(rumor).toJsonString(),
    recipientPubKey: recipientPubkey,
  );
  if (content == null) throw NostrMailException('Cannot seal the rumor');
  return signer.sign(
    Nip01Event(
      pubKey: signer.getPublicKey(),
      kind: sealKind,
      tags: [],
      content: content,
      createdAt: _randomCreatedAtBefore(rumor.createdAt),
    ),
  );
}

/// [event] encrypted to [recipientPubkey] in a gift wrap signed by a key used
/// once, dated in the two days before [createdAtBefore].
Future<Nip01Event> wrapEvent(
  Nip01Event event, {
  required String recipientPubkey,
  required int createdAtBefore,
  required LocalEventSignerFactory signerFactory,
}) async {
  final ephemeral = signerFactory.createWithNewKeyPair();
  final content = await ephemeral.encryptNip44(
    plaintext: Nip01EventModel.fromEntity(event).toJsonString(),
    recipientPubKey: recipientPubkey,
  );
  if (content == null) throw NostrMailException('Cannot wrap the event');
  return ephemeral.sign(
    Nip01Event(
      pubKey: ephemeral.getPublicKey(),
      kind: giftWrapKind,
      tags: [
        ['p', recipientPubkey],
      ],
      content: content,
      createdAt: _randomCreatedAtBefore(createdAtBefore),
    ),
  );
}

/// Opens [wrap] with [signer], that of the account it is addressed to. A seal
/// is opened in turn once its signature holds; anything else was wrapped as
/// is, as a label is.
Future<UnwrappedGiftWrap> unwrapGiftWrap(
  Nip01Event wrap, {
  required EventSigner signer,
  required EventVerifier verifier,
}) async {
  final inner = await _decrypt(wrap, signer);
  if (inner.kind != sealKind) return UnwrappedGiftWrap(payload: inner);
  if (!await verifier.verify(inner)) {
    throw const FormatException('Invalid seal signature');
  }
  return UnwrappedGiftWrap(seal: inner, payload: await _decrypt(inner, signer));
}

Future<Nip01Event> _decrypt(Nip01Event event, EventSigner signer) async {
  final plaintext = await signer.decryptNip44(
    ciphertext: event.content,
    senderPubKey: event.pubKey,
  );
  if (plaintext == null) {
    throw NostrMailException('Cannot decrypt kind ${event.kind} ${event.id}');
  }
  return Nip01EventModel.fromJson(jsonDecode(plaintext) as Map);
}
