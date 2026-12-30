# nostr_mail — Agent Guide

> Dart SDK for sending and receiving emails over the Nostr protocol using NIP-59 gift-wrapped messages.
> Version: 11.1.0 | Dart SDK: ^3.12.0 | Platforms: Android, iOS, Linux, macOS, Web, Windows

---

## Project Overview

`nostr_mail` is a pub.dev package that lets Nostr users send and receive RFC 2822 emails via the Nostr relay network. Emails are transported as **kind 1301** events inside **NIP-59 gift wraps (kind 1059)**. The SDK handles:

- Building & parsing MIME messages (`enough_mail_plus`)
- Recipient resolution (npub, hex pubkey, NIP-05, or legacy SMTP bridges)
- Local caching (`drift` on SQLite) and full-text search (FTS5)
- Large-attachment offload to **Blossom** servers (AES-256-GCM encrypted blobs)
- Metadata labels (trash, archive, read, starred) via **NIP-32** (kind 1985), gift-wrapped to the account itself ([Nostr Mail Labels](https://github.com/nogringo/protocols/blob/main/nostr-mail-labels.md))
- Cross-device private settings sync via **NIP-78** (kind 30078, NIP-44 encrypted), and public settings others read (`prefer_nostr`)
- Inbox / Requests / Spam routing by sender verdicts, kept in an append-only list (kinds 1990/1991, NIP-44 encrypted) ([Senders And Spam](https://github.com/nogringo/nostr-mail-client/blob/main/docs/senders-and-spam.md))
- Public email posts (signed kind 1301, optionally with BCC gift wraps)
- Email drafts as **NIP-37** draft wraps (kind 31234, `k` 1301) holding the self-copy rumor, on the private relays ([Drafts](https://github.com/nogringo/nostr-mail-client/blob/main/docs/drafts-protocol.md))
- Real-time inbox watching via unified `MailEvent` stream
- Account backups, restored without publishing anything ([Backup](https://github.com/nogringo/nostr-mail-client/blob/main/docs/backup-format.md)), and an mbox export of the emails
- Delivery of each sent email followed recipient by recipient, through the broadcast and Blossom upload queues

### Key NIPs Implemented

| NIP | Purpose |
|-----|---------|
| NIP-01 | Base events, signatures |
| NIP-05 | Identity & bridge resolution (`_smtp@domain`) |
| NIP-09 | Deletion requests (emails, labels, senders list) |
| NIP-17 | DM relay lists (kind 10050) |
| NIP-18 | Generic reposts (kind 16) |
| NIP-32 | Labels (kind 1985, namespace `mail`), carried in gift wraps |
| NIP-37 | Draft wraps (kind 31234) and private relays (kind 10013) |
| NIP-44 | Encryption for private settings and the senders list |
| NIP-59 | Gift wraps (kind 1059) & seals (kind 13), for emails and labels |
| NIP-65 | Write relay lists (kind 10002) |
| NIP-78 | App-specific data (kind 30078) |
| [Append-Only Lists](https://github.com/nogringo/protocols/blob/main/nip-append-only-lists.md) | Senders list (kinds 1990/1991, `d` = `nostr-mail/senders`) |
| BUD-01/03 | Blossom blob storage |
| BUD-11 | Blossom authorization (kind 24242): `upload`, `get`, `delete` |
| [BUD: Inbox servers](https://openspecs.uid.ovh/spec/npub1kg4sdvz3l4fr99n2jdz2vdxe2mpacva87hkdetv76ywacsfq5leqquw5te/bud-inbox-servers) | Inbox server lists (kind 11708): a recipient's blob goes there, pinned for it ([Blob pinning](https://openspecs.uid.ovh/spec/npub1kg4sdvz3l4fr99n2jdz2vdxe2mpacva87hkdetv76ywacsfq5leqquw5te/bud-blob-pinning)) |

---

## Build and Test Commands

```bash
# Install dependencies
dart pub get

# Static analysis (uses package:lints/recommended.yaml)
dart analyze

# Regenerate lib/src/storage/database.g.dart after editing schema.drift
dart run build_runner build --delete-conflicting-outputs

# Run all tests
dart test

# Run a specific test file
dart test test/unit/email_test.dart

# Verbose test output
dart test --reporter=expanded
```

### Known Test Behaviours

- **Every test passes**, offline, in about 25 s for the whole suite.
- Integration tests spin up local `MockRelay` WebSocket servers and `MockBlossomServer` HTTP servers, so they are self-contained.
- `dart test` runs files in parallel: a `MockRelay` given an `explicitPort` must not share it with any other test file, or one of them fails to bind.
- The mail store in tests is `testDatabase()` (`test/helpers/test_database.dart`), an in-memory drift database closed with the test. The sembast database the sync engine and the queues need is opened in memory under the `TestUser` id, so each user gets its own.

---

## Code Organization

```
lib/
├── nostr_mail.dart              # Public API exports
└── src/
    ├── client.dart              # NostrMailClient: public façade, plus reading, openEmail, delete and repost
    ├── constants.dart           # Event kinds, namespaces, default relays/servers
    ├── exceptions.dart          # NostrMailException hierarchy
    ├── models/
    │   ├── email.dart           # Email model wrapping MimeMessage
    │   ├── mail_entry.dart      # MailEntry (user folder or tag) + MailMatch condition
    │   ├── mail_event.dart      # Sealed class: EmailReceived, LabelAdded, etc.
    │   ├── private_settings.dart# Cross-device settings (signatures, bridges, identities, folders, tags)
    │   ├── public_settings.dart # PublicSettings: what an account publishes in clear (prefer_nostr)
    │   ├── signature.dart       # Signature, SignatureChoice (new email / reply), SignatureImage
    │   ├── inline_signature.dart# A signature ready to send: cid: HTML + inline image parts
    │   ├── sender_verdict.dart  # SenderVerdict: allow or block
    │   ├── download_limits.dart # DownloadLimits: Blossom body size the sync downloads, per verdict
    │   ├── encrypted_blob.dart  # AES-GCM blob metadata
    │   ├── email_delivery.dart  # EmailDelivery, RecipientDelivery, UrlDelivery, UnreachableDelivery
    │   ├── draft.dart           # Draft: a listing entry of a saved draft
    │   ├── mail_backup.dart     # MailBackup, MailBackupRestore, MailExport
    │   └── unwrapped_gift_wrap.dart # Seal + Rumor pair
    ├── client/
    │   ├── email_sender.dart    # Build, encrypt, send emails via GiftWraps
    │   ├── mail_sync.dart       # declares the sync requests, fetchRecent(), event processing
    │   ├── watch_manager.dart   # watch() — real-time MailEvent stream
    │   ├── label_manager.dart   # addLabel, removeLabel, broadcast labels
    │   ├── sender_manager.dart  # setSenderVerdicts, allowSender, blockSender: Adds to the senders list
    │   ├── settings_manager.dart# Private settings CRUD + cache, public settings read and update
    │   ├── signature_image_manager.dart # Signature images: encrypted Blossom blobs, cid: inlining
    │   ├── draft_manager.dart   # saveDraft, deleteDraft, list and watch drafts (NIP-37)
    │   ├── delivery_manager.dart# watchDelivery, retryDelivery: a sent email through both queues
    │   ├── backup_manager.dart  # exportBackup, restoreBackup, exportMail (mbox)
    │   └── relay_resolver.dart  # Shared helper: resolve DM, write & read relays (NIP-17/65)
    ├── storage/
    │   ├── schema.drift              # Tables, indexes, email_states view, FTS5 index + triggers
    │   ├── database.dart             # NostrMailDatabase (drift), drop-and-recreate on version change
    │   ├── database.g.dart           # Generated by drift_dev, committed
    │   ├── email_repository.dart     # Reads the email_states view, searches through FTS5
    │   ├── label_repository.dart     # NIP-32 labels, the source of an email's folder/read/starred state
    │   ├── gift_wrap_repository.dart # Tracks un/processed gift wraps
    │   ├── tombstone_repository.dart # NIP-09 deletions already applied
    │   ├── settings_repository.dart  # Local decrypted settings cache
    │   ├── match_repository.dart     # Emails held by a folder/tag match condition
    │   ├── sender_repository.dart    # Senders list entries and their decryptions
    │   ├── draft_repository.dart     # Current version of each draft and the decryptions of its wraps
    │   ├── delivery_repository.dart  # What each send queued for each recipient
    │   ├── legacy_sembast_cleanup.dart # Drops the stores kept in sembast before 3.0.0
    │   └── models/
    │       ├── email_record.dart     # Stored columns + state derived from labels on read
    │       └── email_query.dart      # Query DTO (folder, isRead, search, etc.) + PaginatedResult
    ├── services/
    │   ├── email_parser.dart    # RFC 2822 build / parse helpers
    │   └── bridge_resolver.dart # NIP-05 lookup for bridges & users
    └── utils/
        ├── event_email_parser.dart   # Parses kind 1301 → Email (inline or Blossom)
        ├── recipient_resolver.dart   # npub / hex / NIP-05 (dostr_nip05, not ndk.nip05) + prefer_nostr / bridge resolution
        ├── encrypt_blob.dart         # AES-256-GCM encryption
        ├── gift_wrap.dart            # NIP-59 seal, wrap and unwrap with an explicit signer (not ndk.giftWrap)
        ├── forget_gift_wraps.dart    # forgetGiftWraps(): drops the wraps a deletion names from the NDK cache
        ├── decrypt_blob.dart         # AES-256-GCM decryption
        ├── delete_blob.dart          # deleteBlobs(): Blossom DELETE signed by the account, one token per 40 blobs (not ndk.blossom)
        ├── release_blobs.dart        # releaseUnusedBlobs(): drops the account's cache pin on blobs no email stores
        ├── html_to_text.dart         # htmlToText(), the text/plain a reader sees
        ├── body_preview.dart         # One-line listing snippet, no quotes or signature
        ├── mime_message_cleaner.dart # removeBccHeaders()
        ├── senders_list.dart         # Senders list entries, read and written
        ├── rumor_mime_text.dart      # MIME text of a kind 1301 rumor, inline or from Blossom
        ├── mail_domain.dart         # domainReceivesEmail(), MX lookup over DNS-over-HTTPS
        ├── email_mime_text.dart      # Original MIME of a stored email, from its rumor or Blossom blob
        ├── mbox.dart                 # mboxEntry(), one mboxrd message
        ├── attachment_names.dart     # File names of a MimeMessage's attachments
        └── attachment_counter.dart   # Counts attachments via MimeMessage

test/
├── unit/                        # No network: models, parser, utils, client internals
│   └── storage/                 # One file per repository, on testDatabase()
├── integration/
│   ├── client/                  # Client features: labels, folders, schedule, deletion, sync
│   └── send_receive/            # Delivery: Blossom, bridges, Cc/Bcc, public emails
├── mocks/
│   ├── mock_relay.dart          # Full WebSocket Nostr relay mock
│   ├── mock_blossom_server.dart # Shelf-based Blossom server mock (fixed port, 3000 by default)
│   └── mock_bridge.dart         # SMTP bridge simulator using NostrMailClient
└── helpers/
    ├── allow_sender.dart        # allowSender(), an allow verdict seeded in the store
    ├── publish_relay_lists.dart # publishRelayLists(), listedKeyPair(): the relay lists a send needs
    ├── until_past.dart          # untilPast(), waits out an event dated ahead of the clock
    ├── test_user.dart           # Helper: create user + NDK + both databases + client
    ├── test_database.dart       # testDatabase(), in-memory drift store
    ├── test_blossom_cache.dart  # In-memory BlossomCache
    ├── test_sync_engine.dart
    └── wait_for_broadcasts.dart
```

### Architecture Notes

- **`client.dart`** wires the **manager classes** under `lib/src/client/` in `create()` and delegates to them. Reading (queries over `EmailRepository`), `openEmail`, `delete` and `repost` are still implemented there, not in a manager.
- **`RelayResolver`** eliminates duplication of `_getDmRelays()` / `_getWriteRelays()` across managers.
- **`MailSync`** (in `mail_sync.dart`) declares what the caller-provided `SyncEngine` (`sync_engine_shim_for_ndk`) must keep available, then rebuilds the local stores from the NDK cache. It never queries a relay itself.
- **`filters.dart`** is the single source of truth for all Nostr query filters used by the SDK. `MailSync` uses them both as sync declarations and as cache reads, `WatchManager` for its subscriptions, and `BackupManager` to pick the events of a backup (`backupFilters`) and check those of a restore (`matchesFilter`), so filters can never diverge.
- **Relational storage**: the schema lives in `lib/src/storage/schema.drift`. `labels` is the source of truth for an email's state: the `email_states` view derives `folder` (most recent `folder:` label; else, for received mail, `spam` when its sender is blocked and `requests` when it has no verdict; else the first user folder whose `match` holds, in display order (`sortEntries`); else `sent`/`inbox` from sender == recipient), `is_read` and `is_starred`, so nothing is copied onto the email row and a label landing before its email needs no special handling. It holds one row per label event, not per label, with the gift wrap that carried it: two devices can apply the same label before either sees the other, and removing it names every event. `matches` holds the user folders and tags whose `match` condition holds each email. It is computed in Dart, since SQLite folds the case of ASCII only: `EmailRepository.save` indexes the email it saves, and `SettingsRepository.save` rebuilds the account when the conditions change. `sender_ops` holds one row per entry of each senders list event, and the `sender_verdicts` view resolves the verdict of each sender key from them; `emails.sender_key` is computed in Dart for the same reason as `matches`. Attachment refs are rows of `attachments` (cascade on delete). Search is an FTS5 external-content index over `emails` kept by triggers, so `search()` matches words and prefixes, case and accent insensitive. `deliveries` holds one row per recipient of each email sent from this device (the gift wrap or public event, the relays it reads it from, the blob), since nothing else ties a wrap encrypted to a recipient back to its email.
- **`EmailRecord.folder` / `isRead` / `isStarred` / `labels`** are filled on read and ignored by `save()`.
- **Schema changes**: edit `schema.drift`, bump `NostrMailDatabase.schemaVersion`, regenerate. Any version mismatch drops and recreates every table but the raw ones (`_rawTables`: decryptions, settings, `deliveries`), which hold what no rebuild can recompute; the next pass rebuilds the others from the NDK cache.

---

## Public API Surface

Import everything via:

```dart
import 'package:nostr_mail/nostr_mail.dart';
```

### Main Class: `NostrMailClient`

```dart
await NostrMailClient.create({
  required Ndk ndk,               // Configured ndk instance with logged-in account
  required NostrMailDatabase database, // drift mail store; the caller opens and closes it
  required Database db,           // Sembast database shared with the queues, the scheduler and the sync engine
  required BlossomCache blossomCache, // Local blob store for large emails
  required SyncEngine syncEngine, // sync_engine_shim_for_ndk; started here, never stopped
  List<String> indexerRelays = defaultIndexerRelays, // where every NIP-65 is looked up; give the sync engine the same discoveryRelays
  List<String>? defaultNip65Relays, // write relays of an account with no NIP-65; never where an account receives
  List<String>? defaultBlossomServers,
  Map<String, String>? nip05Overrides, // For testing / local resolution
  Nip05Resolver? nip05Resolver,   // dostr_nip05, looks bridges up; the client closes the one it makes
  OfflineBroadcast? broadcastQueue,
  OfflineBlossomUpload? blossomUploadQueue,
  String? schedulerDvm,
  List<String>? schedulerDvmReadRelays,
})
```

**Lifecycle:**
- `fetchRecent()` — pull to refresh: goes to the relays now, however fresh the coverage is. The only sync method, and never needed to stay up to date: the engine revisits on its own and the client declares its requests from `create()` and from `ndk.accounts.authStateChanges`
- `watch()` — broadcast stream of `MailEvent` (emails, labels, deletions, sender verdicts). Its subscriptions follow `ndk.accounts.authStateChanges`, so a login, a switch or a logout redraws them for the account that takes over; the stream itself survives, and calling `watch()` again is a no-op. When no relay answers the lookup of the account's relay lists, `WatchManager` looks them up again with a backoff (5 seconds doubling up to a minute) until one does, `stopWatching()` or an account change ending it. Each subscription names the account it was drawn for as its NIP-42 identity, see Relay Authentication. A send that keeps a copy emits `EmailReceived` for it once it is saved: the sync skips the wrap the send recorded, so it never emits one
- `stopWatching()` — closes stream & subscriptions
- `clearAllLocalData()` (alias `clearAll()`): wipes local DBs and caches and releases the sync requests. The NDK cache and the sync engine belong to the caller and are left alone: clear the engine too (`SyncEngine.clearAllLocalData()`), or the next login trusts a coverage whose mail is gone
- `clearLocalAccountData(pubkey:)`: wipes local data for one account only, releases its sync requests and forgets its sync coverage, so its next login walks everything back from the relays

**Sending:**
- `send({List<MailAddress> to, cc, bcc, required subject, required body, ...})`
- `sendMime(MimeMessage, ...)` — lower-level, resolves all recipients automatically
- `repost(Nip01Event)` — NIP-18 generic repost
- A send whose recipient (or own copy) publishes neither a DM relay list nor NIP-65 read relays throws `UnreachableRecipientsException` before anything is saved, uploaded or enqueued. `getReadRelays(pubkey)` lets a composer tell beforehand: a recipient with some can be sent any email.

**Delivery:**
- `watchDelivery(emailId)`: an `EmailDelivery` per update of the queues, null for an email this device did not send. One `RecipientDelivery` per recipient (Bcc included, a bridge standing for its addresses, `selfCopy` apart), each listing its relays and, for a Blossom email, its servers as `UrlDelivery`. Delivered once one relay holds the event and one server the blob. A recipient's servers are those its own upload entry targets, pinned for it; an email sent before inbox servers has one entry for all its readers, narrowed to each one's servers.
- `retryDelivery(emailId)`: pushes again what a relay or server still owes, and looks up again the relays of a recipient found with none.
- `watchUnreachableDeliveries()`: each recipient the queue found listing no relay when it looked them up after the send.

**Reading:**
- `getEmails()`, `getInboxEmails()`, `getSentEmails()` — paginated, excludes trashed by default
- `getEmail(id)`, `search(query)`
- `getTrashedEmails()`, `getArchivedEmails()`, `getStarredEmails()`

**Labels (local-first):**
- `addLabel(emailId, label)`, `removeLabel(emailId, label)`
- Convenience: `moveToTrash`, `restoreFromTrash`, `moveToArchive`, `markAsRead`, `star`, etc.
- Labels are saved locally **immediately**, broadcast to DM relays in background.
- Folder labels (`folder:*`) are **mutually exclusive**.
- `moveToFolder(emailId, folder)` takes a reserved folder or a user folder id. `addTag` / `removeTag` take a tag id.
- `moveToTrash` / `moveToArchive` write `prev-folder` when the email leaves a user folder; the matching restore applies it again.

**User folders and tags:**
- `createFolder` / `updateFolder` / `reorderFolder` / `deleteFolder`, same for tags. Stored as `MailEntry` in the private settings (`folders`, `tags`), id of 16 random hex chars. Deleting one leaves its labels on the emails. The array order is the display order; `sortEntries` also honours the `position` of earlier clients, which `createFolder` and `reorderFolder` drop when they write the order.
- `getSummaries(folder: id)` / `getSummaries(tag: id)`. A tag listing leaves out trash, spam and requests.

**Signatures:**
- `createSignature` / `updateSignature` / `deleteSignature`, entries of `PrivateSettings.signatures` (`id`, `name`, `html`). `setDefaultSignature` / `setIdentitySignature` take a `SignatureChoice` (`newEmail`, `reply`: an id, `''` for none, null to fall back to the default). `renameIdentity` moves the identity's choice along.
- `PrivateSettings.signatureFor(from, reply:)` resolves the signature of an email. `send()` inserts nothing: the composer does. While `signatures` is null, the plain text `signature` applies instead.
- `addSignatureImage(bytes, mimeType:)` encrypts an image (AES-256-GCM), queues it for the account's Blossom servers and records it in `signature_images`; the key it returns goes in an `<img src>`. `getSignatureImage(key)` reads it back, checking the SHA-256 before decrypting. `removeSignatureImage(key)` drops the key and deletes the blob, best effort. `inlineSignature(signature)` gives the HTML with `cid:` URLs and the inline parts to add next to the body.
- `identity_signatures` is keyed by the exact string of an identity, so `PrivateSettings` writes `identities` back as it read them and formats only the ones added.

**Senders (local-first):**
- `allowSender(senderKey)` (Accept, Unblock), `blockSender(senderKey)` (Refuse, Block), `getSenderVerdict(senderKey)`, `onSender`.
- `setSenderVerdicts({senderKey: verdict, ...})`: sorts many senders in one Add, split so that no event exceeds 64 KiB. `allowSender` and `blockSender` go through it.
- `getPendingSenderCount()` / `watchPendingSenderCount()`: distinct senders in requests.
- `getSummaries(folder: 'requests')` / `'spam'`, and `senderKey:` to list one sender. `moveToFolder(id, 'requests')` throws: requests takes no label.

**Held-back bodies:**
- `create(downloadLimits:)` / `setDownloadLimits(limits)`: a `DownloadLimits` gives, per verdict on the sender (`allowed`, also for the account's own mail, `unknown`, `blocked`), the bytes a Blossom body may weigh for the sync to download it on its own; null downloads everything, the default. An email past its limit is stored without its body (`Email.isDownloaded` / `EmailSummary.isDownloaded` false, `blobSize` when known) and routed like any other.
- Higher limits (`setDownloadLimits` awaits those downloads) and a new verdict on the sender, local or synced, download what they now let through. `downloadEmail(id)` downloads one whatever its size, from the sender's servers too as a last resort; `watch()` emits `EmailDownloaded` for each.

**Drafts (local-first, NIP-37):**
- `saveDraft(mime, {draftId, mailFrom})`: a new draft without `draftId`, a new version of it with one. The wrap holds the unsigned self-copy rumor `EmailSender.buildSelfRumor` builds; a MIME too large to stay inline goes to Blossom, as for a sent email.
- `deleteDraft(draftId)`: publishes a blank wrap with the same `d`.
- `getDrafts()` / `watchDrafts()`: most recently saved first. `getDraftMime(draftId)`: the complete MIME, to re-open it in a composer. All three take `pubkey:` to read another account's drafts synced on this device, without switching to it.

**Private Settings (NIP-78):**
- `getPrivateSettings()`: local-first `NdkDataResponse`, emits the local cache then newer relay copies
- `fetchPrivateSettings()`: fetch from relays, decrypt, cache
- `getLocalPrivateSettings()` / `cachedPrivateSettings()`: read local cache (no signer needed)
- `setPrivateSettings()`, `updatePrivateSettings(...)`: encrypt and publish. Fields this version does not know, top-level or inside a folder/tag entry, are kept on rewrite, as the spec requires

**Public Settings (NIP-78, in clear):**
- `fetchPublicSettings(pubkey)`: any account's, from its write relays, falling back to the copy in the NDK cache. Throws `NetworkRequiredException` when no relay answered and none is cached.
- `updatePublicSettings(preferNostr:)`: reads the current settings first, so the fields it does not change are kept.
- `resolveRecipient(publicSettings: client.fetchPublicSettings)` gives a `NostrRecipient` for a NIP-05 address only when its domain receives no email (no MX record, or a null MX) or its pubkey set `prefer_nostr`, an `SmtpRecipient` otherwise, a failed settings lookup included. The MX lookup comes first, through `receivesEmail` (`domainReceivesEmail` on `defaultDohServer` unless the app passes its own), and a failed one counts as receiving email. Tests pass their own `receivesEmail` to stay offline. A failed NIP-05 lookup throws. `nip05Overrides` skips both lookups: an inbound bridge resolving its own addresses must never send them back over SMTP.

**Backup:**
- `exportBackup()`: a `MailBackup`, ZIP of the signed events of the NDK cache matching `backupFilters` and the Blossom blobs of the emails and drafts. `missingBlobs` counts blobs neither cached nor downloadable.
- `restoreBackup(bytes)`: checks each event's id, signature and filters and each blob's sha256, saves them to the NDK cache (`saveEventIfAbsent`) and the `BlossomCache`, then `MailSync.rebuild()` replays the whole cache. Publishes nothing. Throws `InvalidBackupException` or `BackupAccountMismatchException`.
- `exportMail()`: a `MailExport`, ZIP of mboxrd files in clear, one per reserved folder then per user folder.

**NIP-59 Introspection:**
- `getGiftWrap(emailId)`, `getSeal(emailId)`, `getRumor(emailId)`

---

## Testing Strategy & Conventions

1. **Unit tests** (`test/unit/`) — no network; repositories run on `testDatabase()`, sembast on `databaseFactoryMemory`.
2. **Integration tests with mocks** — start `MockRelay` / `MockBlossomServer`, create `TestUser` objects, send emails between them, assert on local DB state.
3. **State isolation**: give each `TestUser` a unique id, it names its sembast database. Leave `MockRelay`'s port unset (a random free port) unless the test needs a fixed one, and then pick one no other file uses.
4. **Tear-down pattern** for mock relays:
   ```dart
   final relay = MockRelay(name: 'relay');
   await relay.startServer();
   addTearDown(() async => relay.stopServer());
   ```
5. **TestUser helper** encapsulates key generation, NDK init, both databases (`user.database` for repositories, `user.db` for sembast), and `NostrMailClient` instantiation. Its relays are both the bootstrap and the `indexerRelays`, and it publishes its kind 10050 and 10002 there (`publishesRelayLists: false` to skip them), since a send cannot reach an account without them. `listedKeyPair(relays)` gives a reachable recipient without a client.
6. **MockBlossomServer ports**: the port is fixed (3000 when none is given), never picked by the OS. Give each test file its own (`MockBlossomServer(port: 3461)`), one no other file uses, as for `MockRelay`'s `explicitPort`.

### Running Tests Reliably

The full suite is hermetic (no live network required):

```bash
dart test                    # everything
dart test test/unit          # no network at all
dart test test/integration   # mock relays and Blossom servers
```

---

## Code Style Guidelines

- Lint rules: `analysis_options.yaml` includes `package:lints/recommended.yaml`.
- One analyzer override: `experimental_member_use: ignore`.
- Use `library;` doc comments at the top of library files.
- Prefer named parameters for public APIs.
- Use `Future.wait([...])` and `.wait` (Dart 3 record destructuring) for parallel async work. A record's `.wait` wraps any error in a `ParallelWaitError`: use `Future.wait` where the caller must catch the original one.
- Store raw RFC 2822 MIME in `Email.rawContent`; parse on demand via `enough_mail_plus`.
- Equality on `Email` is **identity-based on `id`** only.

---

## Security Considerations

- **Gift wraps** are decrypted with the NDK signer, and every failure is classified. `permanent` (a local key that cannot open it, a malformed body) is never retried. `transient` (a relay, a Blossom server, the network) is retried on every replay. `signer` covers a remote signer answering with an error: NIP-46 carries no error taxonomy, so a user refusing and a bunker unable to decrypt are indistinguishable, and each attempt can cost an approval prompt. Those get `maxSignerAttempts` tries, then the wrap is parked until `retry(eventId)`, the user's own gesture, which ignores the cap. A wrap records its seal and rumor as soon as it yields them, so a retry resumes at the Blossom fetch instead of asking the signer again.
- **Sender**: the sender of a gift-wrapped email is the signer of its seal. The rumor's pubkey proves nothing and may be random, so nothing reads it as the author. The rumor id is the email id, so a rumor whose id does not match its content is dropped.
- **BCC privacy**: `removeBccHeaders()` strips `Bcc:` and `Resent-Bcc:` from MIME before sending to anyone except the sender (when `keepCopy == true`).
- **Large emails**: A MIME whose rumor exceeds `maxInlineSize` is uploaded to Blossom as an AES-256-GCM encrypted blob. The event then contains only the SHA-256 hash, key, nonce and size. The blob is queued once per reader: the sender's own copy to its kind 10063, signed by the account; each recipient's to its inbox servers (kind 11708), else its kind 10063, else the defaults, with a `p` tag pinning it for that recipient and signed by a throwaway key, so the server never learns the sender. A public email's blob also goes to the sender's servers, where anyone may read it.
- **Blob downloads**: a server learns when and from which address a blob is fetched, so a blob is asked of the reader's own servers (its kind 11708, then its kind 10063, in the NDK cache), then the defaults, never of the sender's during sync: a sender may run its own server. `downloadEmail(id)`, the user's request, asks the sender's servers too, last. The reader's own servers get a BUD-11 `get` token, since an inbox server may serve a blob only to those who pin it; the others are asked anonymously. A token is scoped to one server, not to a blob, and reused for an hour, so a remote signer signs once per server rather than once per email.
- **Held-back bodies**: a download under a `DownloadLimits` never fetches more than the limit. A declared `size` past it, or a limit of 0, costs no request, a `Content-Length` past it is not read, and a body running past it is cut off, so a sender lying about the size gains nothing. A blob already in the `BlossomCache` is used whatever its size.
- **Private settings**: Stored as NIP-78 replaceable events encrypted to self with NIP-44. Decrypted JSON is cached locally so the app can read settings without waking the bunker.
- **Senders list**: entries travel only in NIP-44 content encrypted to self; the events carry no entry tag. Each decryption is kept in `sender_list_decryptions`, a raw table, and failures follow the gift wrap rules (`permanent` never retried, `signer` given up after `maxSignerAttempts`).
- **Public emails**: Must be signed (`signRumor = true`). BCC recipients of public emails receive a **shared signed rumor** gift-wrapped individually, with a `public-ref` tag pointing to the public event.

---

## Important Implementation Details

### Inline vs Blossom Threshold
`maxInlineSize = 28672` bytes, measured by `EmailSender._fitsInline` on the rumor as JSON, which is what gets encrypted: the escaping of the MIME, the tags and the signature count. Relays commonly refuse events over 65536 bytes (strfry's default `maxEventSize`), and NIP-44 pads in steps: a rumor of 28672 bytes gives a gift wrap of 55 KB, one byte more gives 66 KB, and past 40960 bytes the seal no longer fits the NIP-44 plaintext limit of 65535 bytes. Every recipient shares one body, so it is measured with the tags of all their rumors (`rcpt-to` of the bridges, `public-ref` of the Bcc copies).

### Relay Selection
- **`RelayResolver`** is a shared helper instantiated once in `NostrMailClient` and injected into all managers.
- **DM relays** (where an account receives gift wraps): its NIP-17 kind 10050, else its NIP-65 read relays. Never a default: nobody reads an email left there, so an account with neither is unreachable. `recommendedDmRelays` only seeds the 10050 of a new account.
- **Write relays**: read from NIP-65 kind 10002 event; fallback to `recommendedNip65Relays` (`defaultNip65Relays` of `create`).
- **Read relays**: the other half of the same kind 10002, with no fallback. A public email goes to the sender's write relays and to the read relays of every tagged recipient, and is received on the account's own read relays.
- **Lookups**: a NIP-65 is looked up on `indexerRelays` (`defaultIndexerRelays` by default), every other list on the write relays that NIP-65 names; the internal broadcast and Blossom upload queues use the same relays. No request goes to NDK's bootstrap relays. A lookup no relay answered throws `NetworkRequiredException('relay-lists')`: it is not a list that does not exist. The lists are read through the NDK cache, and `MailSync` declares metadata & relay list events (kinds 0, 10002, 10013, 10050, 10063, 11708) in its write-relay sync request, so `RelayResolver` calls usually hit it.
- **Send**: every target is looked up before anything is saved, uploaded or enqueued, so an unreachable one (empty list) stops the whole send with `UnreachableRecipientsException`. A gift wrap target no relay answered for is enqueued anyway with its `UrlSet`, and the broadcast queue looks it up once a relay answers; `watchUnreachableDeliveries` reports one found with none. A scheduled send, the To and Cc of a public email and the bridge of an SMTP recipient still need their lookup answered at send time.
- `RelayResolver` looks every list up with `AuthPolicy.never()`: a wrap goes out under an ephemeral key, so authenticating to find out where to send it would attach the real sender to the send.
- `WatchManager` opens no gift wrap or public email subscription on an empty relay set: NDK would send it to its bootstrap relays.

### Relay Authentication (NIP-42)
`auth` is not a neutral parameter: left unset, ndk authenticates as whoever is logged in *when the challenge lands*, so a request drawn for one account can go out under another's identity. Every account-scoped request therefore names its account. `authFor()` in `lib/src/client/request_auth.dart` resolves it from the pubkey the request was drawn for, and returns `AuthPolicy.never()` for an account that cannot sign, which is what a pubkey-only login already got in practice.

`AuthPolicy.allow()` is the default choice: anonymous first, authenticated once a relay refuses. `AuthPolicy.require()` sends on a connection bound to the account from the start, so it costs a second socket per relay of the set and answers the challenge of any relay that sends one, including relays that would have served the request anonymously; with a NIP-46 signer that is a round trip each. It is reserved for the gift wrap subscription and the sync engine's requests, both on DM relays, where `wss://auth.nostr1.com` serves nothing anonymously. Requests covering write relays use `allow()`: `require()` there would send nothing at all for a pubkey-only login, since a request that cannot be authenticated reaches no relay, and public emails, labels, deletions and metadata do not need an identity.

### Sync (sync_engine_shim_for_ndk)
NDK's `fetchedRanges` is broken and is no longer used. The caller passes a `SyncEngine` from `sync_engine_shim_for_ndk`, which tracks its own coverage per relay/filter pair, paginates, backs off per relay, and adds the 2-day NIP-59 margin on kind 1059. `MailSync` declares five `SyncRequest`s, split by relay set: gift wraps on DM relays, deletions on DM + write relays, public emails on read relays, labels published in clear by earlier versions / the senders list / reposts / settings / metadata (kind 10013 included) on write relays, and drafts on the private relays and the write relays together: a draft is saved on the private relays, or the write relays when the account has none, so drafts saved before the account listed private relays, or by a client ignoring them, stay on the write relays. Those relay sets are `UrlSet`s built by `RelayResolver` (`dmRelaySet`, `writeRelaySet`, `readRelaySet`, `draftReadRelaySet`, and `draftWriteRelaySet` for saving): they name the account's lists, with the fallbacks of Relay Selection (DM relays to the NIP-65 read relays, write relays to `defaultNip65Relays`), and the engine reads them again on every pass, looking them up on its `discoveryRelays`, which should be the client's `indexerRelays`. A relay list change is therefore followed without redrawing the handles. Test engines set `discoveryRelays` to their ndk's bootstrap relays, the mock relays: the default public indexers would take the suite off line. The live subscription and a replay can hand over the same gift wrap at once, so `onGiftWrap` shares one processing per wrap id. Each round replays the senders list first, so the emails it announces are already routed, then the deletions, before the wraps they name are opened. Gift-wrapped labels come with the gift wraps. Each request names the active account as its `authPubkey`, so it goes out on a NIP-42 authenticated connection from the first page: `wss://auth.nostr1.com`, one of the `recommendedDmRelays`, serves nothing without it. The pubkey is part of the request identity, so switching account redraws the handles and starts from a blank coverage, and a pubkey-only login syncs nothing at all since it cannot answer a challenge.

The engine never returns events: it fills the NDK cache. The cache is therefore the source of truth for raw events, and the drift tables are a projection rebuilt from it by `_processFromCache`. A held request revisits its windows every `maxStaleness` on its own, so `MailSync` watches each handle's `SyncRequestStatus.progress` for as long as it holds the handle, and replays the cache on every page that brought events. Mail therefore lands without anyone polling the SDK, and surfaces during a long backfill instead of after it. Replays are serialised through `_replayCache`: asking while a round runs queues a single follow-up, so pages coalesce and no event is processed twice. Every handler is idempotent, so replaying the whole cache costs one lookup per already-known event, and an event whose processing failed is retried on the next pass unless its recorded failure says another attempt cannot help. A schema bump just drops the computed tables; the next pass rebuilds them without network. `gift_wraps` keeps a wrap's event only while it is owed work, since the cache holds it. A wrap opened before 10.0.0 may still have the plaintext `ndk.giftWrap` kept in the cache: processing it again removes that sidecar.

A deletion, local (`delete`) or synced (`onDeletion`), releases the Blossom blob of each email it removes from the `BlossomCache` once no email of the account stores it (`releaseUnusedBlobs`): the account's pin goes, so the cache may evict it, and pins of other accounts or of the upload queue stay. A blob a scheduled email shares with its Sent copy is not checked: evicted, it is downloaded again from the sender's servers, where its pin stays. `delete` also removes the account's pin of the Blossom blob of each received email it deletes, once no email of the account stores it: a `DELETE /<sha256>` (BUD-12) on its own servers (kind 11708, then 10063), which on a server that pins removes the signer's pin alone ([Blob pinning](https://openspecs.uid.ovh/spec/npub1kg4sdvz3l4fr99n2jdz2vdxe2mpacva87hkdetv76ywacsfq5leqquw5te/bud-blob-pinning)). It is best effort, not retried, and only on the device that deletes. A sent copy keeps its pin: on a server that does not pin, the uploader's DELETE may drop the blob for every recipient.

A deletion of a gift wrap, local (`delete`, `removeLabel`) or synced (`onDeletion`), drops the wrap from the NDK cache with `forgetGiftWraps`. The cache applies the NIP-09 author rule only, and a wrap's author is a throwaway key, while NIP-59 has a deletion signed by the wrap's p tag delete it: without this, the wrap of a deleted email stayed on disk, went into backups and was opened again by every rebuild.

### Labels
The protocol is [Nostr Mail Labels](https://github.com/nogringo/protocols/blob/main/nostr-mail-labels.md). A label is a kind 1985 signed by the account, wrapped **without a seal** in a gift wrap addressed to the account itself and published to its DM relays. `MailSync` dispatches a wrap on the kind it yields: a seal holds an email, a kind 1985 is a label, accepted only when authored by the account with a valid signature (`eventVerifier.verify`), since anyone can address a wrap to it. Removal is a kind 5 naming the label's wrap with `["k", "1059"]`. A 1985 published in clear by an earlier version is still applied, and removed by its own id with `["k", "1985"]`. A label this device wraps is recorded open (`saveOpened`), so the sync never asks the signer to decrypt it. User folders and tags are `folder:<id>` / `tag:<id>`, named in the private settings ([Nostr Mail Settings](https://github.com/nogringo/protocols/blob/main/nostr-mail-settings.md)); a label naming an id with no entry is kept.

### Senders
The protocol is [Senders And Spam](https://github.com/nogringo/nostr-mail-client/blob/main/docs/senders-and-spam.md). A verdict is an Add (kind 1990) to the append-only list `nostr-mail/senders`, holding `["sender", <senderKey>, "allow"|"block"]` in its encrypted content, published to the write relays. The most recent Add of a sender wins unless a Remove is strictly later; two Adds in the same second go to the lowest id, which is why `SenderManager` dates a new one after the last event naming that sender. The SDK never publishes a Remove but applies those of other clients, and a kind 5 naming a list event with `["k", "1990"]` or `["k", "1991"]`. A list event this device signs is recorded open, so the sync never asks the signer to decrypt it.

### Drafts
The protocol is [Drafts](https://github.com/nogringo/nostr-mail-client/blob/main/docs/drafts-protocol.md). A draft is a kind 31234 with only `d` (32 random hex chars) and `["k", "1301"]`, whose NIP-44 content to self is the unsigned self-copy rumor, `sig` left out. The latest wrap of a `d` is the current version (highest `created_at`, then lowest id), which is why `DraftManager` dates a save after the current version; a blank content deletes the draft. `drafts` keeps one row per `d`, deleted ones included, so an older version arriving late never resurrects a draft. A wrap this device signs is recorded open.

### Held-back bodies
`MailSync._receive` builds the email of a rumor or public event in two steps: `emailEnvelope` (what the event tells, `isDownloaded` false, a MIME holding only the headers `summaryHeaders` reads from the rumor's `subject`, `from`, `to` and `date` tags) then `completeEmail` (the body, inline or from Blossom under the limit of the sender's verdict). A `BlobTooLargeException` stores the envelope instead, and the wrap is marked stored like any other: the email exists, its body is owed. `emails.downloaded` marks those rows, `blob_size` keeps what was learned of the size (the rumor's `size` tag, else a server's `Content-Length`, forgotten once the bytes prove a declaration wrong). `downloadHeldBack` reconsiders them after `setDownloadLimits` and after every verdict change, `download` fetches one uncapped; both complete the row in place and emit `EmailDownloaded`, unless the email was deleted meanwhile. A held-back bridged email whose rumor has no `from` tag has no From address yet: `senderKey` uses its `mail-from` envelope sender until the body arrives. `EmailSender` writes those tags with `summaryTags` on every Blossom rumor it sends, capped so the rumor stays small enough for NIP-44. Backups and mbox exports skip these bodies rather than download them.

### `Email.isBridged`
An email is bridged when its rumor carries a `mail-from` tag. Its `senderPubkey` is then the bridge's, shared by every legacy sender behind it: `senderKey` tells those senders apart, adding the lowercased From address.

---

## Files to Know

| File | Why it matters |
|------|----------------|
| `lib/src/client.dart` | Public façade: wires the managers and delegates to them, and implements reading, `openEmail`, `delete` and `repost`. |
| `lib/src/constants.dart` | All event kinds and protocol magic values. |
| `lib/src/client/mail_sync.dart` | Declares the sync requests, replays the NDK cache into the local stores, handles decryption. |
| `lib/src/client/filters.dart` | Single source of truth for every Nostr query filter. |
| `lib/src/storage/schema.drift` | The whole local schema: tables, `email_states` view, FTS5 index and triggers. |
| `lib/src/client/relay_resolver.dart` | Shared relay lookup logic (NIP-17/65). |
| `TODO.md` | What is left: batch label operations, offline tests. |
| `CHANGELOG.md` | Detailed per-version breaking changes and new features. |
| `test/mocks/mock_relay.dart` | Very capable Nostr relay mock; reusable for any NDK-based test. |
| `test/mocks/mock_blossom_server.dart` | Shelf-based Blossom mock on a fixed port. |

---

## When Modifying This Codebase

- **Keep `NostrMailClient` backwards-compatible** if possible; consumers rely heavily on `send()`, `fetchRecent()`, and `watch()`.
- **Add tests** for new storage operations in `test/unit/storage/`, and for features in a file under `test/integration/`.
- **Update `CHANGELOG.md`** with user-visible changes, in the format of the releases since 4.0.0: a one-line summary under a major or minor version, then the sections that apply among `Upgrading`, `Breaking`, `Added`, `Changed` and `Fixed`, in that order, each item opening on a bold sentence. A fix starts from the symptom an app saw, not from the mechanism. One line per paragraph and per item, no hard wrap.
- **Update `AGENTS.md`** if you change the architecture, testing patterns, or file layout.
- **Do not commit `.qwen/` or `pubspec.lock`** (both are gitignored).
- If you introduce a new event kind, add it to `lib/src/constants.dart` and re-export from `lib/nostr_mail.dart` only if it is public API.
