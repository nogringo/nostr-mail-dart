/// Nostr Mail protocol constants.
library;

/// Email event kind (NIP-TBD)
const emailKind = 1301;

/// DM relay list event kind (NIP-17)
const dmRelayListKind = 10050;

/// Deletion request event kind (NIP-09)
const deletionRequestKind = 5;

/// Gift wrap event kind (NIP-59)
const giftWrapKind = 1059;

/// Seal event kind (NIP-59)
const sealKind = 13;

/// Label event kind (NIP-32)
const labelKind = 1985;

/// Relay list event kind (NIP-65)
const relayListKind = 10002;

/// Metadata event kind (NIP-01)
const metadataKind = 0;

/// Blossom server list event kind (BUD-01/03)
const blossomServerListKind = 10063;

/// Blossom inbox server list event kind, where others send an account its
/// blobs ([BUD: Inbox servers](https://openspecs.uid.ovh/spec/npub1kg4sdvz3l4fr99n2jdz2vdxe2mpacva87hkdetv76ywacsfq5leqquw5te/bud-inbox-servers))
const blossomInboxServerListKind = 11708;

/// Kind of the event a Blossom request authorizes itself with (BUD-11)
const blossomAuthorizationKind = 24242;

/// Text note repost kind (NIP-18)
const textRepostKind = 6;

/// Generic repost kind (NIP-18)
const genericRepostKind = 16;

/// Draft wrap kind (NIP-37)
const draftWrapKind = 31234;

/// Private relay list kind (NIP-37)
const privateRelayListKind = 10013;

/// Append-only list Add kind (Append-Only Lists NIP)
const listAddKind = 1990;

/// Append-only list Remove kind (Append-Only Lists NIP)
const listRemoveKind = 1991;

/// Address book contact kind (nostr_address_book)
const contactKind = 38522;

/// Generic list kind, each list named by its `d` tag (Generic Lists)
const genericListKind = 36205;

/// Label namespace for mail-related labels
const labelNamespace = 'mail';

/// Folders every mailbox has. Never issued as the id of a user folder or tag.
const reservedFolders = {
  'inbox',
  'sent',
  'archive',
  'trash',
  'spam',
  'requests',
};

/// Largest rumor, in bytes of JSON, that carries its MIME inline. The MIME of
/// a larger one is stored on Blossom servers.
///
/// Relays commonly refuse events over 65536 bytes (strfry's default
/// `maxEventSize`). NIP-44 pads in steps: up to this size the gift wrap weighs
/// about 55 KB, one byte more makes it 66 KB.
const maxInlineSize = 28672;

/// How many times a gift wrap whose signer answered with an error is retried
/// on its own before it is parked and left to the user.
///
/// NIP-46 has no error taxonomy, so a refusal and a signer that cannot
/// decrypt are indistinguishable; each attempt can cost the user an approval
/// prompt, which is what keeps this number small.
const maxSignerAttempts = 3;

/// How many cached events are turned into emails at once.
///
/// The decryption is not what this bounds: with a local key it runs on this
/// isolate anyway, and a remote signer throttles itself. What it bounds is
/// everything downstream, above all the Blossom fetch each email pays for its
/// body and attachments.
const maxProcessingConcurrency = 8;

/// DM relays recommended for the kind 10050 of a new account
const recommendedDmRelays = [
  'wss://relay.nmail.li',
  'wss://relay.nostrcheck.me',
  'wss://relay.nostr.net',
];

/// Default NIP-65 relays used when user has no relay list configured
const recommendedNip65Relays = [
  'wss://relay.nmail.li',
  'wss://relay.ditto.pub',
  'wss://relay.primal.net',
];

/// Default Blossom servers used when user has no server list configured
const recommendedBlossomServers = [
  'https://blossom.nmail.li',
  'https://nostr.download',
  'https://blossom.ditto.pub',
];

/// NIP-78 application-specific data event kind
const appSettingsKind = 30078;

/// D-tag for public settings
const publicSettingsDTag = 'nostr-mail/settings';

/// D-tag for private (encrypted) settings
const privateSettingsDTag = 'nostr-mail/settings/private';

/// D-tag of the append-only list holding the sender verdicts
const sendersListDTag = 'nostr-mail/senders';

/// D-tag of the generic list of the account's Scheduler DVMs
const schedulerDvmsListDTag = 'scheduler-dvms';

/// DNS-over-HTTPS server asked for the MX records of a domain.
const defaultDohServer = 'https://cloudflare-dns.com/dns-query';
