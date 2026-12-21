import 'package:ndk/ndk.dart';

import '../constants.dart';

/// Filter for incoming gift-wrap emails (kind 1059).
Filter emailFilter(String pubkey) =>
    Filter(kinds: [GiftWrap.kGiftWrapEventkind], pTags: [pubkey]);

/// Filter for public emails where the user is mentioned (kind 1301).
Filter publicEmailFilter(String pubkey) =>
    Filter(kinds: [emailKind], pTags: [pubkey]);

/// Filter for NIP-32 label additions (kind 1985, namespace "mail").
Filter labelFilter(String pubkey) =>
    Filter(kinds: [labelKind], authors: [pubkey])
      ..setTag('L', [labelNamespace]);

const _mailDeletableKinds = [
  giftWrapKind,
  emailKind,
  labelKind,
  genericRepostKind,
  listAddKind,
  listRemoveKind,
];

/// Unified deletion filter (kind 5) covering emails, labels, reposts and the
/// senders list.
Filter deletionFilter(String pubkey) =>
    _deletionFilter(pubkey, _mailDeletableKinds);

Filter _deletionFilter(String pubkey, List<int> kinds) =>
    Filter(kinds: [deletionRequestKind], authors: [pubkey])
      ..setTag('k', [for (final kind in kinds) kind.toString()]);

/// Filter for the senders list (kinds 1990, 1991).
Filter sendersFilter(String pubkey) =>
    Filter(kinds: [listAddKind, listRemoveKind], authors: [pubkey])
      ..setTag('d', [sendersListDTag]);

/// Filter for generic reposts (kind 16).
Filter repostFilter(String pubkey) =>
    Filter(kinds: [genericRepostKind], authors: [pubkey]);

/// Filter for encrypted private settings (kind 30078).
Filter settingsFilter(String pubkey) =>
    Filter(kinds: [appSettingsKind], authors: [pubkey])
      ..setTag('d', [privateSettingsDTag]);

/// Filter for the public settings of any account (kind 30078).
Filter publicSettingsFilter(String pubkey) =>
    Filter(kinds: [appSettingsKind], authors: [pubkey])
      ..setTag('d', [publicSettingsDTag]);

/// Filter for the account's email drafts (kind 31234 with `k` 1301).
Filter draftFilter(String pubkey) =>
    Filter(kinds: [draftWrapKind], authors: [pubkey])
      ..setTag('k', [emailKind.toString()]);

/// Filter for metadata and relay lists
/// (kinds 0, 10002, 10013, 10050, 10063, 11708).
Filter metadataFilter(String pubkey) => Filter(
  kinds: [
    metadataKind,
    relayListKind,
    privateRelayListKind,
    dmRelayListKind,
    blossomServerListKind,
    blossomInboxServerListKind,
  ],
  authors: [pubkey],
);

/// Filter for the account's address book contacts (kind 38522).
Filter contactFilter(String pubkey) =>
    Filter(kinds: [contactKind], authors: [pubkey]);

/// Filter for the account's Scheduler DVM list (kind 36205, `d`
/// `scheduler-dvms`).
Filter schedulerDvmsFilter(String pubkey) =>
    Filter(kinds: [genericListKind], authors: [pubkey])
      ..setTag('d', [schedulerDvmsListDTag]);

/// The filters whose matching events make up a backup of [pubkey].
List<Filter> backupFilters(String pubkey) => [
  emailFilter(pubkey),
  publicEmailFilter(pubkey),
  _deletionFilter(pubkey, [..._mailDeletableKinds, contactKind]),
  labelFilter(pubkey),
  sendersFilter(pubkey),
  repostFilter(pubkey),
  settingsFilter(pubkey),
  draftFilter(pubkey),
  contactFilter(pubkey),
  schedulerDvmsFilter(pubkey),
  metadataFilter(pubkey),
];

/// Whether [event] matches [filter], as a relay would decide it.
bool matchesFilter(Filter filter, Nip01Event event) {
  final ids = filter.ids;
  if (ids != null && !ids.contains(event.id)) return false;
  final authors = filter.authors;
  if (authors != null && !authors.contains(event.pubKey)) return false;
  final kinds = filter.kinds;
  if (kinds != null && !kinds.contains(event.kind)) return false;
  final since = filter.since;
  if (since != null && event.createdAt < since) return false;
  final until = filter.until;
  if (until != null && event.createdAt > until) return false;
  for (final MapEntry(key: key, value: values)
      in (filter.tags ?? const <String, List<String>>{}).entries) {
    // ndk 0.11 stores tag keys bare, earlier versions keep the '#'.
    final name = key.startsWith('#') ? key.substring(1) : key;
    final matched = event.tags.any(
      (tag) => tag.length > 1 && tag[0] == name && values.contains(tag[1]),
    );
    if (!matched) return false;
  }
  return true;
}
