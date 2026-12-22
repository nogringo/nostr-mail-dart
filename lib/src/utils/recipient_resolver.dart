import 'package:dostr_nip05/dostr_nip05.dart';
import 'package:dostr_nip19/dostr_nip19.dart';
import 'package:enough_mail_plus/enough_mail.dart';

import '../exceptions.dart';
import '../models/public_settings.dart';
import '../models/recipient.dart';
import 'mail_domain.dart';

/// Classify a recipient address into an explicit [Recipient].
///
/// Convenience for callers that only have a raw address; the send path itself
/// takes already-resolved [Recipient]s.
///
/// - npub / hex / `npub@domain` -> [NostrRecipient] (no network)
/// - `user@domain`:
///   - NIP-05 found, and `domain` receives no email -> [NostrRecipient]
///   - NIP-05 found, and its pubkey set `prefer_nostr` -> [NostrRecipient]
///   - NIP-05 found without `prefer_nostr`, or whose settings could not be
///     read -> [SmtpRecipient]: the address may be a regular mailbox
///   - NIP-05 not found (server reachable, name absent) -> [SmtpRecipient]
///   - NIP-05 network error or malformed response -> throws, rather than
///     guessing a transport
///
/// [publicSettings] reads the settings of a pubkey, as
/// `NostrMailClient.fetchPublicSettings` does. [receivesEmail] tells whether a
/// domain receives email, by default from its MX records; a lookup that throws
/// counts as yes. An address of [nip05Overrides] is a [NostrRecipient] without
/// any of these lookups.
///
/// See [Transport Preference](https://github.com/nogringo/protocols/blob/main/nostr-mail-settings.md#transport-preference).
Future<Recipient> resolveRecipient({
  required String to,
  required Nip05Resolver nip05Resolver,
  required Future<PublicSettings?> Function(String pubkey) publicSettings,
  Future<bool> Function(String domain) receivesEmail = domainReceivesEmail,
  Map<String, String>? nip05Overrides,
}) async {
  // Accept formatted addresses ("Name" <address>); fall back to the raw value.
  String toAddress = to;
  try {
    toAddress = MailAddress.parse(to).email;
  } catch (_) {
    // Not a formatted address; use the raw value.
  }

  final mailAddress = MailAddress(null, toAddress);
  final bech32Part = toAddress.split('@').first;

  if (toAddress.startsWith('npub1')) {
    try {
      return NostrRecipient(
        pubkey: Npub.decode(bech32Part).pubkey,
        mailAddress: mailAddress,
      );
    } catch (_) {
      throw RecipientResolutionException(to);
    }
  }

  if (RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(toAddress)) {
    return NostrRecipient(
      pubkey: toAddress.toLowerCase(),
      mailAddress: mailAddress,
    );
  }

  if (toAddress.contains('@')) {
    if (nip05Overrides != null && nip05Overrides.containsKey(toAddress)) {
      return NostrRecipient(
        pubkey: nip05Overrides[toAddress]!,
        mailAddress: mailAddress,
      );
    }

    final result = await nip05Resolver.resolve(toAddress);
    return switch (result) {
      Nip05Found(:final data) =>
        !await _mayReceiveEmail(toAddress, receivesEmail) ||
                await _prefersNostr(data.pubkey, publicSettings)
            ? NostrRecipient(pubkey: data.pubkey, mailAddress: mailAddress)
            : SmtpRecipient.fromMailAddress(mailAddress),
      Nip05NotFound() => SmtpRecipient.fromMailAddress(mailAddress),
      Nip05ResolveError() => throw NostrMailException(
        'Cannot classify "$toAddress": its NIP-05 lookup failed. Pass an '
        'explicit NostrRecipient or SmtpRecipient instead of a raw address.',
      ),
    };
  }

  throw RecipientResolutionException(to);
}

Future<bool> _mayReceiveEmail(
  String address,
  Future<bool> Function(String domain) receivesEmail,
) async {
  try {
    return await receivesEmail(address.split('@').last.toLowerCase());
  } on Exception {
    return true;
  }
}

Future<bool> _prefersNostr(
  String pubkey,
  Future<PublicSettings?> Function(String pubkey) publicSettings,
) async {
  try {
    return (await publicSettings(pubkey))?.preferNostr ?? false;
  } on Exception {
    return false;
  }
}
