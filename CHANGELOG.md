## Unreleased

### Changed

- **`maxInlineSize` is 28672, down from 32768, and bounds the rumor as JSON** instead of the MIME alone. Emails received inline from earlier versions read as before.
- **`recommendedDmRelays` names `wss://relay.nostrcheck.me` and `wss://relay.nostr.net` instead of `wss://auth.nostr1.com`**, which has shut down and answers `410 Gone`. An account whose kind 10050 lists the old relay keeps it until the list is published again.
- **`recommendedBlossomServers` names `https://nostr.download` instead of `https://blossom.yakihonne.com`**, which takes only media and refuses encrypted blobs with a 415.

### Fixed

- **An email of about 28 to 32 KB never reached its recipient on many relays**, which refuse events over 65536 bytes: its gift wrap weighed 66 KB or more. It now goes through Blossom. So does an email whose recipients at a bridge, `public-ref` or signature push it over the limit.
- **An email under 32 KB made of short lines failed to send with `Invalid plaintext length`**, after its Sent copy was saved, since JSON writes each line break in four bytes instead of two. It now goes through Blossom too, as does a draft of that size, which relays refused.
- **An app catching `NetworkRequiredException` missed it when a public email was sent offline**, or `openEmail` called offline: both threw a `ParallelWaitError` wrapping it. They now throw it as is.
- **`watch()` called offline stayed silent once the relays were back**, on a device that had not yet cached the relay lists of the account: emails, labels and deletions came only from the periodic sync until the app restarted. It now looks the lists up again, after 5 seconds then at growing intervals of up to a minute, and opens its subscriptions once a relay answers.

## 11.1.0

### Added

- **`ScheduledEmail.dvms` tells where each DVM of a scheduled email stands**, as a `ScheduledEmailDvm` with its `status`, `lastFeedbackAt` and `hasAnswered`. `ScheduledEmail.status` follows the most advanced DVM, so one that never answers did not show.
- **`resolveRecipient` takes `receivesEmail`**, which tells whether a domain receives email. By default it is the new `domainReceivesEmail`, which asks `defaultDohServer` (Cloudflare) for the MX records of the domain of an address found through NIP-05. Pass your own to use another DNS-over-HTTPS server, as in `(domain) => domainReceivesEmail(domain, dohServer: url)`, or answers you already keep.

### Fixed

- **An email to a NIP-05 address that is not a mailbox bounced**, since 11.0.0, unless its owner had published `prefer_nostr`. `resolveRecipient` now returns a `NostrRecipient` when the domain has no MX record or a null MX, without reading the public settings, as [Transport Preference](https://github.com/nogringo/protocols/blob/main/nostr-mail-settings.md#transport-preference) now asks. When the MX lookup fails, `prefer_nostr` decides as before.

## 11.0.0

Sends to a NIP-05 address over Nostr only when its owner asked for it, with the `prefer_nostr` public setting of [Nostr Mail Settings](https://github.com/nogringo/protocols/blob/main/nostr-mail-settings.md#transport-preference).

### Upgrading

- Pass `publicSettings: client.fetchPublicSettings` to `resolveRecipient`.
- Let your users turn `prefer_nostr` on with `updatePublicSettings(preferNostr: true)`: until its owner does, an address resolves to an `SmtpRecipient`.

### Breaking

- **`resolveRecipient` requires `publicSettings`**, which reads the public settings of a pubkey.

### Added

- **`fetchPublicSettings(pubkey)` reads the public settings of any account** from its NIP-65 write relays, as a `PublicSettings`. When no relay answers it gives the copy kept from an earlier lookup, else throws `NetworkRequiredException`.
- **`updatePublicSettings(preferNostr:)` publishes those of the account**, keeping the fields other clients wrote.

### Fixed

- **An email to someone whose NIP-05 address is also their regular mailbox went out as a gift wrap they might never read.** `resolveRecipient` returned a `NostrRecipient` for any address found through NIP-05. It now does so only when the pubkey published `prefer_nostr`, and returns an `SmtpRecipient` otherwise, also when its settings cannot be read. A failed NIP-05 lookup still throws, and an npub, a hex pubkey or an address of `nip05Overrides` is still a `NostrRecipient` without any lookup.
- **An account restored from a backup went back to the default scheduler DVM when its relays no longer held its DVM list.** `exportBackup` left out the `scheduler-dvms` generic list (kind 36205) of [Scheduler DVM](https://openspecs.uid.ovh/spec/npub1kg4sdvz3l4fr99n2jdz2vdxe2mpacva87hkdetv76ywacsfq5leqquw5te/scheduler-dvm#6-users-dvm-list). A backup now carries it and `restoreBackup` puts it back in the NDK cache. `genericListKind` and `schedulerDvmsListDTag` name it.

## 10.1.0

### Added

- **`scheduleEmail` and `scheduleMime` take `dvmPubkeys`**, to schedule an email with several DVMs at once. Each is asked to send the whole email, so it still goes out when one of them is offline or gone, and only once: they publish the same signed events. A cancellation reaches them all.
- **They also take `dvmReadRelays`**, the relays that reach the DVMs whose NIP-65 list cannot be found. They were only configurable in `create`, so an app letting its user pick another DVM could not change them.

### Changed

- **`dvmPubkey` is deprecated** for `dvmPubkeys: [dvmPubkey]`.
- **`nostr_event_scheduler` 0.8.2 is required.** The cancellation of a job and the status of its DVM now go through these relays too, where only the request did.

## 10.0.1

### Changed

- **`recommendedNip65Relays` no longer lists `wss://nos.lol`**, which no longer answers. An account without a relay list falls back to `wss://relay.nmail.li`, `wss://relay.ditto.pub` and `wss://relay.primal.net`.

### Fixed

- **A sent email showed in Sent only once something else reloaded it.** The sending device records its own gift wrap as opened, so the sync skips it when the relays serve it back, and `watch()` emitted nothing for the email. A send that keeps a copy now emits `EmailReceived` with it once the Sent copy is saved.

## 10.0.0

Resolves NIP-05 addresses with `dostr_nip05` instead of `ndk.nip05`, no longer goes through ndk's gift wrap and Blossom helpers, takes the sender of an email from its seal, can hold back the Blossom body of a received email past a size limit set per sender verdict, and sends each recipient its Blossom blob on its [inbox servers](https://openspecs.uid.ovh/spec/npub1kg4sdvz3l4fr99n2jdz2vdxe2mpacva87hkdetv76ywacsfq5leqquw5te/bud-inbox-servers), pinned for it.

### Upgrading

- Needs `url_set_for_ndk` 0.3.0 (`UrlSet.blossomInbox`), `blossom_upload_queue_shim_for_ndk` 0.13.0 (`pinFor`), `sync_engine_shim_for_ndk` 0.10.0 and `broadcast_queue_shim_for_ndk` 0.9.0, which take that `url_set_for_ndk`, `nostr_event_scheduler` 0.8.0, which takes those shims, and `enough_mail_plus` 2.3.1.
- Add `dostr_nip05: ^0.1.0` and pass a `Nip05Resolver` to `resolveRecipient` in place of `ndk`. Give the same one to `create` so the client looks bridges up through the same cache.
- Pass `senderPubkey` to `parseEmailEvent`: the seal's pubkey for a gift-wrapped rumor, the event's own for a signed public email.
- Nothing to migrate locally. The schema moves to 13 and the emails are rebuilt from the NDK cache on first open, without network or signer, each with the sender its seal proves. Deliveries of emails sent before keep reading their single upload entry.

### Breaking

- **`resolveRecipient` takes a `nip05Resolver` instead of `ndk`.** It is a `Nip05Resolver` of `dostr_nip05`, no longer a function returning ndk's `Nip05ResolveResult`.
- **`parseEmailEvent` takes the author as `senderPubkey`.** It took the pubkey of the event it parses, which for a gift-wrapped rumor proves nothing.
- **`MailEvent` gains `EmailDownloaded`.** A `switch` over a `MailEvent` with no default case has to handle it.

### Added

- **`create` takes a `nip05Resolver`**, which looks up the `_smtp@<domain>` bridge of a send to an SMTP recipient. Without one, the client makes its own and closes it in `dispose`.
- **`create` takes `downloadLimits`, and `setDownloadLimits` changes them.** A `DownloadLimits` gives, for each verdict on the sender (`allowed`, `unknown`, `blocked`), the bytes a Blossom body may weigh for the sync to download it on its own. Null, the default, downloads everything as before. An email past its limit is stored without its body and routed like any other, with `isDownloaded` false on `Email` and `EmailSummary`, and `blobSize` its size when known: the rumor's `size` tag, or the `Content-Length` a server announced. Higher limits download the bodies they now let through, and so does a new verdict on their sender, set here or on another device.
- **`downloadEmail(id)` downloads a held-back body whatever its size.** It also asks the servers of the sender, last, which the sync never does. `watch()` then emits `EmailDownloaded` with the complete email, which `onDownloaded` gives alone.
- **A download under a limit never fetches more than the limit.** A declared size past it, or a limit of 0, costs no request, a server announcing more is not read, and one sending more is cut off, so a sender lying about the size gains nothing. `parseEmailEvent` takes the limit as `maxBlobSize` and throws `BlobTooLargeException` past it.
- **A held-back email lists with the `subject`, `from`, `to` and `date` tags of its rumor**, which [Large MIME Support](https://github.com/nogringo/protocols/blob/main/nostr-mail-large-mime-support.md) lets a sender repeat, as an inbound bridge does. Its `mime` holds them as headers until the body replaces them.
- **An email sent through Blossom carries these tags.** `to` lists the To addresses only, never a Bcc one, and is left out past 1,000 characters; `subject` is cut at 300, so the rumor always fits NIP-44.
- **`Email.mailFrom` is the rumor's `mail-from` tag**, the envelope sender of a bridged email. A held-back bridged email whose rumor has no `from` tag is keyed by it in `senderKey`, and has it as `sender`, until its body gives the From address.
- **`blossomInboxServerListKind` (11708).** The sync keeps the account's own inbox server list in the NDK cache, with its other lists.

### Changed

- **NIP-05 lookups no longer go through `ndk.nip05`.** A domain that redirects, which NIP-05 forbids, or whose `nostr.json` gives anything but a hex pubkey is now a failed lookup: a send to an SMTP recipient behind such a bridge throws `BridgeResolutionException`, and `resolveRecipient` throws for such an address. What a resolver found is kept in its own cache, in memory unless it is built on a `Nip05Cache`, no longer in the NDK cache.
- **A backup and an mbox export leave out the bodies held back** instead of downloading them. A backup still holds their gift wraps, so a restore stores them held back again, and an export counts them in `missingEmails`.
- **Gift wraps no longer go through `ndk.giftWrap`.** It wrote the decrypted seal and rumor of every wrap it opened to the NDK cache, next to the copy the mail store already keeps, and sealed with whichever account was logged in when the call landed. The SDK now seals with the signer of the email's author, opens a wrap with the signer of the account it is addressed to, and writes nothing it decrypts to the NDK cache. A seal whose signature does not hold is given up on at once, instead of after `maxSignerAttempts` with a remote signer. The rebuild this version runs on first open removes what `ndk.giftWrap` left in the NDK cache.
- **A gift wrap no longer keeps a copy of its event in the mail store once processed.** The NDK cache holds it already: `gift_wraps` keeps the event only while the wrap is owed work, and `getGiftWrap` reads a processed one from the cache.
- **A large email's blob is queued once per reader.** The sender's own copy goes to its Blossom servers (kind 10063), signed by the account, as before. Each recipient's goes to its inbox servers (kind 11708), else its Blossom servers, else the defaults, with a `p` tag that pins it for that recipient alone ([Blob pinning](https://openspecs.uid.ovh/spec/npub1kg4sdvz3l4fr99n2jdz2vdxe2mpacva87hkdetv76ywacsfq5leqquw5te/bud-blob-pinning)), and is signed by a throwaway key: the server never learns who sent it. A public email's blob also goes to the sender's servers, where anyone may read it. A Bcc blob no longer reaches the recipients' servers, and the sender's own copy no longer reaches theirs when it differs.
- **A blob is looked for on the reader's inbox servers first**, then its Blossom servers, then the defaults. The reader's own servers get a BUD-11 `get` token it signs, scoped to that server and reused for an hour, so a private inbox server serves it. The defaults and the sender's servers are still asked anonymously. A reader that cannot sign asks anonymously everywhere.
- **`watchDelivery` follows each recipient's own upload entry**, so a recipient's blob lists its inbox servers, and `retryDelivery` pushes each entry still owed.
- **`delete` removes the account's pin of a received email's blob** once no other email of the account stores it, with a `DELETE /<sha256>` on its own servers (kind 11708, then 10063). On a server that pins, that removes this pin alone, and the sender cannot tell. It is best effort and not retried, and one signature covers up to 40 blobs. A sent copy keeps its pin, since a server that does not pin may drop the blob for every recipient.

### Fixed

- **A deleted email stayed on disk and in backups.** Its gift wrap stayed in the NDK cache, whose NIP-09 rule only honors a deletion signed by the event's author, a throwaway key for a wrap, while NIP-59 gives that deletion to the wrap's p tag. `exportBackup` then put the wrap in the archive, and a restore or a schema change asked the signer to open it again before deleting the email once more. Deleting an email, removing a label and a deletion arriving from another device now drop their wraps from the NDK cache, and a rebuild applies the deletions before opening any wrap.
- **Anyone could send an email that showed as coming from someone else.** The sender of a gift-wrapped email was the pubkey its rumor names, which whoever seals it writes freely, so a wrap sealed by one key and naming another in its rumor showed as sent by that other, and was routed on that other's sender verdict. The sender is now the signer of the seal, the only proof of who wrote the email, and a rumor may name any pubkey, a random one included.
- **An email could be replaced by another under the same id.** The id of a rumor was taken as written and the email stored under it overwritten, so anyone who knew the id of an email in the mailbox, a Cc recipient or any reader of a public email, could change its content. A rumor whose id does not match its content is now dropped.
- **A server serving the wrong bytes no longer loses a large email.** The bytes of a downloaded blob were cached without checking their hash: bytes from a faulty server failed to decrypt, the email was marked failed for good, and the bad bytes stayed in the cache. A blob is now downloaded with a plain `GET /<sha256>` instead of `ndk.blossom.getBlob`, and a server whose bytes do not match the sha256 is skipped for the next one.
- **A sender could learn when and from where its email was downloaded.** A blob was asked first of the servers in the most recent kind 10063 of the sender and recipient, so a sender running its own server saw the address of every download, and when: right after delivery, since the sync downloads on its own. A blob is now asked of the recipient's own servers, then the defaults, where [Large MIME Support](https://github.com/nogringo/protocols/blob/main/nostr-mail-large-mime-support.md) has a sender upload it. Only `downloadEmail` asks the sender's servers, last. The lists of a download, and of a signature image's deletion, are read from the NDK cache instead of being queried on NDK's bootstrap relays.
- **Removing a signature image deletes its blob from the Blossom servers.** `ndk.blossom.deleteBlob` signed the deletion with a throwaway key whenever ndk had no `AuthHandler`, so servers refused it and the blob stayed. The deletion is now a plain `DELETE /<sha256>` signed by the account that uploaded it.
- **An attached email, such as an `.eml` file, is one attachment again.** The extractor, `Draft.attachmentNames` and `ScheduledEmail.attachmentNames` went down into its parts, so a received email listed the files inside the attached one in its place, and the attached email itself could not be opened. Needs `enough_mail_plus` 2.3.1, whose `decodeContentBinary` returns the attached email whole.
- **A deleted email lets its Blossom blob go from the cache** once no other email of the account stores it, on the device that deletes it and on every other one when the sync applies the deletion. The account's pin was kept for good, so the cache could never evict the blob.

## 9.0.0

Moves to ndk 0.11.0-dev.3, which fixes sends to SMTP recipients with `ndk_drift`.

### Breaking

- **Dependencies.** Require `ndk: ^0.11.0-dev.3`, whose changelog lists what changes. `SembastCacheManager` moved to the `ndk_sembast` package, and `ndk_drift` needs 0.2.1-dev.2 or later. 8.1.1 accepts this ndk version but does not compile with it.

### Changed

- **`resolveRecipient` can return an `SmtpRecipient` for up to an hour** after an address gets its NIP-05 record: ndk now remembers that a lookup found none.

### Fixed

- **Sends to SMTP recipients with `ndk_drift`.** Every send to an SMTP recipient failed with `Bad state: Too many elements` once two keys of the same bridge were cached. ndk now caches one key per NIP-05 identifier, and the `ndk_drift` migration drops the old records.

## 8.1.1

### Fixed

- **Count streams keep updating after `stopWatching()`.** It closed the event bus, so a `watchUnreadCount()` or `watchPendingSenderCount()` stream started before it stopped emitting and kept its last value. It now keeps updating across an account change. The stream `watch()` returns ends on `dispose()` only, no longer on `stopWatching()`.

## 8.1.0

Backups of an account, and an mbox export of its emails.

### Added

- **Backups.** `exportBackup()` returns a `MailBackup` of the active account, a ZIP archive in the [Nostr mail backup](https://github.com/nogringo/nostr-mail-client/blob/main/docs/backup-format.md) format: the events of the NDK cache its mail and contacts are made of, and the Blossom blobs of its emails and drafts. A blob missing from the `BlossomCache` is downloaded, and `missingBlobs` counts those neither cached nor downloadable.
- **Restore.** `restoreBackup(bytes)` puts a backup of the active account back into the NDK cache and the `BlossomCache`, then rebuilds the mailbox from the cache. Nothing is published. The `MailBackupRestore` it returns counts what was kept and what was rejected: an event with an invalid id or signature or outside the backup filters, a blob whose sha256 does not match its name. Contacts reach the NDK cache only, for the address book to rebuild. It throws the new `InvalidBackupException` for a file that is not a readable backup, and `BackupAccountMismatchException` for another account's.
- **Mbox export.** `exportMail()` returns a `MailExport`: the emails of the active account in clear, as a ZIP archive of mbox files (mboxrd), one per folder, for other mail clients. An email whose blob is not cached is downloaded, and `missingEmails` counts those that could not be.

## 8.0.0

Delivery followed recipient by recipient, sends that no longer wait on an offline lookup, and no default relays standing in for an account's own.

### Upgrading

- Build a Blossom upload queue you pass to `create` with `blossom_upload_queue_shim_for_ndk: ^0.12.0`.
- Remove `defaultDmRelays` from `create`. Relay lists are looked up on `indexerRelays`, `defaultIndexerRelays` unless you pass it: give the sync engine the same relays as its `discoveryRelays` instead of adding the default relays to them, and check that the accounts of your app publish their NIP-65 there.
- Catch `UnreachableRecipientsException` around sends: an account that publishes neither a DM relay list nor NIP-65 read relays can no longer be sent to.
- Nothing to migrate locally. The schema moves to 10 and the computed tables are rebuilt from the NDK cache on first open, without network or signer. The new `deliveries` table survives later schema changes, and `clearLocalAccountData` and `clearAllLocalData` empty it.

### Breaking

- **An account receives only where it says it does**: on its DM relays (kind 10050), or on its NIP-65 read relays when it publishes no DM relay list. Nothing stands in for an account that publishes neither: gift wraps no longer go to the default DM relays, nor public emails to the default NIP-65 relays. A send that would reach such an account throws the new `UnreachableRecipientsException` before anything is saved, uploaded or enqueued, scheduled sends included. Its `recipients` lists the recipients it cannot reach, an SMTP recipient when its bridge is one of them, and `sender` says the sender's own copy has nowhere to go. The To and Cc of a public email need NIP-65 read relays.
- **Relay lists are looked up on the new `indexerRelays` of `create`**, `defaultIndexerRelays` by default: the NIP-65 there, every other list on the write relays that NIP-65 names. The logged account must have a NIP-65 on those indexers. `defaultDmRelays` is gone from `create`, and the internal broadcast and Blossom upload queues look lists up on `indexerRelays` alone. No request goes to NDK's bootstrap relays.
- **Dependencies.** Require `blossom_upload_queue_shim_for_ndk: ^0.12.0`, whose changelog lists what changes. A server answering 413 or 415 refuses a blob for good: a recipient whose servers all refuse it is not delivered.

### Added

- **Delivery, recipient by recipient.** `watchDelivery(emailId)` emits an `EmailDelivery` as the broadcast and Blossom upload queues retry, or null for an email this device did not send. Each `RecipientDelivery` lists the relays the recipient reads the email from and, for an email sent as a Blossom blob, the servers it reads the blob from, each a `UrlDelivery` with its refusal or last error. Bcc recipients are included, a bridge stands for the addresses it relays to, and the sender's own copy comes apart as `selfCopy`. A recipient is delivered once one of its relays holds the event and one of its servers holds the blob. `retryDelivery(emailId)` pushes again whatever a relay or server still owes. Only the emails sent from this device from this version on are known.
- **`watchUnreachableDeliveries()`** emits an `UnreachableDelivery` for each recipient of the logged account's emails whose relays the queue looked up after the send and found none.
- **`getReadRelays(pubkey)`** returns the NIP-65 read relays of a pubkey. A recipient with some can be sent any email, public or private, so a composer can tell before sending. An empty list is a recipient without a usable NIP-65.

### Changed

- **A send no longer needs every relay lookup answered.** When no relay answered for a recipient's relay lists, offline for instance, its gift wrap is saved and enqueued, and the broadcast queue looks its relays up once a relay answers. Its `RecipientDelivery` lists no relay until then, and fails with its new `unreachable` flag set when the lookup finds none. `retryDelivery` looks its relays up again, and `beforePublish` gets an empty relay list for that gift wrap. A scheduled send, the To and Cc of a public email and the bridge of an SMTP recipient still need their lookup answered at send time: the send throws `NetworkRequiredException` otherwise. The queue looks relays up with its own `relayListFn`, which `OfflineBroadcast.withNdk` builds with NDK's default NIP-42 policy.
- **An unanswered relay list lookup throws.** When no relay answered, it throws `NetworkRequiredException` with the `relay-lists` operation instead of passing for a missing list. The client's own lookups of another account's lists never authenticate (NIP-42).

## 7.0.0

Signatures, folders ordered by their array, and a sync that follows relay list changes.

### Upgrading

- Move to `sync_engine_shim_for_ndk: ^0.9.0` and build the engine with `store: SembastSyncStore(db)` instead of `db`. It reads back the coverage earlier versions wrote.
- Add `recommendedDmRelays` and `recommendedNip65Relays`, or your `defaultDmRelays` and `defaultNip65Relays`, to the engine's `discoveryRelays`, public indexers by default, so a relay list published only there is found.

### Breaking

- **Dependencies.** Require `sync_engine_shim_for_ndk: ^0.9.0`. The engine passed to `create` takes `store: SembastSyncStore(db)` instead of `db`.
- **An account without NIP-65 uses `recommendedNip65Relays`.** An account that publishes no NIP-65 (kind 10002) reads and writes on `recommendedNip65Relays`, or the new `defaultNip65Relays` of `create`, instead of the default DM relays. Labels published in clear, the senders list, settings and drafts such an account wrote on the default DM relays are no longer read.
- **Folders and tags are ordered by their array**, as [Nostr Mail Settings](https://github.com/nogringo/protocols/blob/main/nostr-mail-settings.md) now defines. `updateFolder` and `updateTag` lose `position` and `clearPosition`, and the `MailEntry` constructor and `copyWith` lose `position`: move an entry with the new `reorderFolder(id, index)` and `reorderTag(id, index)`. A `position` written by an earlier client still orders its array through `sortEntries`, and the first matching folder is picked in that order. `createFolder`, `createTag` and the reorders write the order and drop every `position` of the array.

### Added

- **Signatures**, as [Nostr Mail Settings](https://github.com/nogringo/protocols/blob/main/nostr-mail-settings.md) now defines: `PrivateSettings.signatures`, `defaultSignature` and `identitySignatures`, managed with `createSignature`, `updateSignature`, `deleteSignature`, `setDefaultSignature` and `setIdentitySignature`. `PrivateSettings.signatureFor(from, reply:)` gives the signature an email takes; `send()` inserts nothing. While `signatures` is absent, the plain text `signature` still applies. `renameIdentity` replaces an identity and moves its choice along.
- **Signature images.** `addSignatureImage` encrypts an image, queues it for the account's Blossom servers and records it in `PrivateSettings.signatureImages`, returning the key an `<img src>` of a signature names. `getSignatureImage` reads it back, `removeSignatureImage` drops it and deletes its blob. `inlineSignature` turns a signature into `cid:` HTML plus the inline parts to add to the message (`InlineSignature.addImagesTo`).
- **Another account's drafts.** `getDrafts`, `watchDrafts` and `getDraftMime` take an optional `pubkey` to read the drafts of another account known to this device without switching to it. Only the drafts synced while that account was active are there.
- **Blob size.** An email or a draft whose MIME goes to Blossom carries the size of the encrypted blob in a `size` tag, as [Large MIME Support](https://github.com/nogringo/protocols/blob/main/nostr-mail-large-mime-support.md) now defines.

### Changed

- **The sync follows relay list changes.** The sync requests name the account's relay lists rather than the relays they held at login, and the engine reads them again on every pass: a change of the DM, NIP-65 or private relay list is followed without a login, an account switch or a `fetchRecent`. The engine looks the lists up on its `discoveryRelays`, see Upgrading.

### Fixed

- **Emails announced twice.** An email reaching the live subscription while a sync replay covered it was stored and announced twice on `onEmail`.
- **Identities rewritten.** Rewriting the private settings rewrote every identity, quoting its name and turning a non-ASCII one into an encoded word (`=?utf8?Q?...?=`). Identities are now written back as they were read.

## 6.0.1

### Changed

- **Clearing local data releases the sync requests**: those of the cleared account for `clearLocalAccountData`, all of them for `clearAllLocalData`, so the engine does not refill the stores of an account on its way out. An account still logged in syncs again on its next login, account switch or `fetchRecent`.
- **`clearAllLocalData` leaves the engine's coverage alone**, since the engine belongs to the caller. Clear it with `SyncEngine.clearAllLocalData()`, or the next login finds nothing left to fetch.

### Fixed

- **`clearLocalAccountData` forgets the account's sync coverage.** It kept it, so the next login took the account's history for already synced and never fetched it again: the mailbox stayed empty until a `fetchRecent`, and for good when the NDK cache had been cleared too. That login now walks everything back from the relays.

## 6.0.0

Received mail sorted between Inbox, Requests and Spam by the verdict of its sender, as [Senders And Spam](https://github.com/nogringo/nostr-mail-client/blob/main/docs/senders-and-spam.md) defines.

### Upgrading

- Every received email with no folder label leaves the inbox for requests until its sender is accepted with `allowSender`. An app that does not list the `requests` folder no longer shows that mail anywhere.
- Nothing to migrate locally. The schema moves to 8 and is rebuilt from the NDK cache on first launch, keeping the decryptions already stored.

### Breaking

- **Received mail is routed by the verdict of its sender.** An email with no folder label goes to the inbox when its sender is allowed, to `spam` when it is blocked, and to the new `requests` folder when it has no verdict. The account's own mail is never routed this way. A folder label still wins over any verdict.
- **User folder conditions only sort mail from allowed senders**, and tag listings leave out requests, so a stranger cannot reach either by meeting a condition on purpose.
- **`requests` is a reserved folder.** It takes no label: `moveToFolder(id, 'requests')` throws.
- **`EmailSummary` takes a required `senderKey`.**
- **`MailEvent` gains `SenderVerdictChanged`**, emitted when the verdict on a sender changes, here or on another device. A `switch` covering every `MailEvent` needs a case for it.

### Added

- **Sender verdicts.** `allowSender` and `blockSender` record a verdict on a sender, `getSenderVerdict` reads it back and `onSender` reports changes. Verdicts live in an append-only list (`kind:1990` / `1991`, `d` tag `nostr-mail/senders`), encrypted to the account itself and published to its write relays, so every device shares them. Removals and deletions published by other clients are applied.
- **`setSenderVerdicts`** sorts many senders at once, allowing some and blocking others in a single event, so a remote signer is solicited once for the lot instead of once per sender.
- **`getPendingSenderCount` / `watchPendingSenderCount`**: how many senders have mail in requests, for a badge or a banner.
- **`senderKey`** on `Email` and `EmailSummary`, and as a `getSummaries` filter: the sender's pubkey, plus the lowercased From address when the email is bridged. It tells apart the senders behind one bridge, and replaces `senderPubkey` + `fromAddress` to list what one sender sent.

## 5.0.0

Blossom blobs released per account, and large scheduled emails shown in full.

### Breaking

- **Dependencies.** Require `blossom_cache: ^0.5.0` and `blossom_upload_queue_shim_for_ndk: ^0.9.0`. A custom `BlossomCache` must now take a holder in `pin` / `unpin` and provide `unpinAll`.

### Fixed

- **Logging out releases the account's Blossom blobs.** A downloaded blob was pinned for good, and the sender's own copy of a large email not at all. Both are now pinned for the account, and `clearLocalAccountData` releases that account's pins, so the cache can evict what no remaining account reads.
- **Large emails open without waiting on relays.** Opening an email over 32 KB, or processing it again during sync, looked up the Blossom server lists on the relays (up to 5 s) even when its blob was already in the cache. The lookup now happens only when the blob has to be downloaded.
- **Large scheduled emails.** A scheduled email over 32 KB, whose body lives on Blossom, listed with no subject, recipients or preview. It now lists in full.

## 4.0.0

User folders and tags, labels hidden from relays, and a Bcc leak closed on large emails.

### Upgrading

- Move to `ndk: ^0.10.0-dev.7`.
- Update every app sharing an account at once: devices on 3.x no longer see the labels and deletions this version publishes.
- Nothing to migrate locally. The schema moves to 5 and is rebuilt from the NDK cache on first launch, keeping the decryptions already stored.

### Breaking

- **Labels are private.** They travel in gift wraps, as [Nostr Mail Labels](https://github.com/nogringo/protocols/blob/main/nostr-mail-labels.md) defines, so relays no longer see what is labelled nor when. A label is signed and wrapped without a seal to the account itself, on its DM relays. Removing one deletes its wrap (`kind:5` with `k` 1059). A client reading only `kind:1985` in clear no longer sees new labels. Those published by earlier versions are still read, and removed by their own id.
- **Deleting an email no longer tells its sender.** The deletion names the gift wraps, not the rumor id, which no relay holds and which the sender and the other recipients could match. Devices on 3.x do not apply these deletions. Deletions from earlier versions are still applied.
- **Dependencies.** Require `ndk: ^0.10.0-dev.7` and `blossom_upload_queue_shim_for_ndk: ^0.8.0`, since 0.7.x does not compile against ndk dev.7.

### Added

- **User folders and tags**, as [Nostr Mail Labels](https://github.com/nogringo/protocols/blob/main/nostr-mail-labels.md) and [Nostr Mail Settings](https://github.com/nogringo/protocols/blob/main/nostr-mail-settings.md) define them. `createFolder`, `updateFolder`, `deleteFolder` and the same for tags store them in the private settings, which gain `folders` and `tags` (`MailEntry`). `moveToFolder(id, folder)`, `addTag` and `removeTag` label an email `folder:<id>` / `tag:<id>`. Deleting a folder or a tag leaves the labels on the emails.
- **Automatic sorting.** A folder or tag with a `match` condition (`MailMatch`: sender, subject, attachment) holds the emails it matches, without any label event. An email with no folder label lands in the first matching folder, by position.
- **Listing by tag.** `getSummaries`, `getUnreadCount` and `watchUnreadCount` take a `tag`, whose listing leaves out trash and spam, and `folder` takes a user folder id. `EmailSummary` and `EmailRecord` carry their `tags`.
- **Restore to the right folder.** `moveToTrash` and `moveToArchive` record the user folder the email leaves (`prev-folder`), and `restoreFromTrash` / `restoreFromArchive` move it back there.
- `getFailedCount()` and `getFailedGiftWraps()` also count label wraps, which cannot be told from an email before they are decrypted.

### Fixed

- **Bcc leak on large emails.** An email over 32 KB put its `Bcc:` header in the Blossom blob every recipient could open. Recipients now get a blob without it, and only the sender's copy keeps it. A public email's self copy also goes through Blossom instead of carrying the whole MIME inline.
- **Public emails reach their recipients.** They follow NIP-65: sent to the sender's write relays and to the read relays of each `to`/`cc` recipient, received on the account's read relays. They used to arrive only when both accounts' write relays overlapped.
- **A removed label stays removed.** A label applied on two devices before they synced came back, since removing it named only the event this device knew.
- **Settings written by a newer client survive.** Writing the private settings kept only the fields this version knows and dropped the others.

## 3.2.3

- Require `ndk: ^0.10.0-dev.6`, `nostr_event_scheduler: ^0.5.4` and `sync_engine_shim_for_ndk: ^0.7.1`. ndk renamed `RelayAuth` to `AuthPolicy`: code passing one to ndk directly needs the new name.

## 3.2.2

- Creating the schema drops any leftover entity first. A store whose creation was cut short failed every later open with `index emails_recipient_date already exists`; it is now repaired on the next open.

## 3.2.1

- Require `nostr_event_scheduler: ^0.5.3`. A scheduled email's status follows the latest `kind:7000` feedback again, including from a DVM that encrypts it with its own key as the spec now describes, and cancelling a scheduled email tags each DVM its requests named.

## 3.2.0

- **Breaking**: require `broadcast_queue_shim_for_ndk: ^0.6.0`, `nostr_event_scheduler: ^0.5.1` and `sync_engine_shim_for_ndk: ^0.7.0` (0.6.x is no longer accepted). A `broadcastQueue` passed to `create` must now be able to resolve relay lists, so build it with `OfflineBroadcast.withNdk` or give it a `relayListFn`.
- Labels, private settings and deletions no longer resolve their relays before queueing: they hand the queue the account's NIP-65 or DM relay list as a `RelaySet` and it resolves it on its own, offline included. Adding a label or saving settings no longer waits on a relay list, and the event reaches the relays once the queue has resolved them rather than during the call.
- The queue the client owns looks relay lists up on the public indexers plus `defaultDmRelays`, not on the indexers alone.
- Sending an email keeps resolving its relays itself: `beforePublish` still reports the exact list an event is queued for, and it is still that list a public email names in its `public-ref` tag.
- **Breaking**: `getPrivateSettings()` is renamed `getLocalPrivateSettings()`. It still reads only the decrypted local cache, without a signer.
- **New**: every private settings method takes an optional `pubkey`: `getLocalPrivateSettings`, `fetchPrivateSettings`, `setPrivateSettings`, `updatePrivateSettings` and the new `getPrivateSettings`. It defaults to the logged account and can name any account ndk holds with a signer, so the settings of another account are read and written without switching to it.
- **Breaking**: the `cachedPrivateSettings` getter is now the method `cachedPrivateSettings({pubkey})`, so the synchronous read takes the same `pubkey`. Add `()` to existing reads.
- **New**: `getPrivateSettings({pubkey, timeout})` reads the private settings local-first, following the local-first reads ADR of ndk (relaystr/ndk#702). Its `stream` emits the local settings with a `cache` origin right away, even when there are none, then every newer relay copy with a `relays` origin. `(null, relays)` means the relays confirmed no settings exist. An undecryptable relay copy, or no relay answering, is a stream error instead of `null`. `future` completes with the last emission.
- `NdkDataResponse`, `NdkValue` and `DataOrigin` are exported, as a local copy of the ADR types until ndk ships them.
- **Fix**: `removeLabel` (and `markAsUnread`, `unstar`, `restoreFromTrash`, `restoreFromArchive`) signs the deletion before removing the label locally. A signer failure now throws and leaves the label in place, instead of removing it on this device only.
- **Breaking**: `flushBroadcasts()` and `flushBlossomUploads()` are removed from the client. Wait on `broadcastQueue` and `blossomUploadQueue` directly instead.
- **Fix**: deleting a sent email before the sync brought its gift wrap back now deletes that wrap on the relays. The deletion only named the rumor id, which no relay holds, so the wrap stayed there. The sender's own wrap is now recorded at send time, so `getGiftWrap`, `getSeal` and `getRumor` also answer for a sent email right away.
- **Breaking**: `ScheduledEmailStatus` gains `sending`, reported while some of the DVM jobs are published and the others are still queued. A `switch` over the enum must handle it.
- **New**: `ScheduledEmail.statusMessage` carries the DVM's message for the status, typically why a job failed or was rejected.
- `getScheduledEmails()` and `watchScheduledEmails()` now list the soonest send time first, instead of the most recently created schedule first.

## 3.1.2

- **Fix**: the listing preview shows the body as the reader sees it. It was the raw text/plain part, which for an email composed as markdown showed the syntax and its escapes (`\-\- Sent with [https://x\.org](https://x.org)`). The preview now renders the HTML part when there is one, drops quoted replies with their `On ... wrote:` line and everything after the `-- ` signature delimiter, and is empty when nothing is left. It is computed once at insert into a new `preview` column, so the schema version moves to 3 and the projection is rebuilt from the NDK cache on upgrade.
- `ScheduledEmail.bodyPreview` follows the same rules and no longer ends with `...`: truncation is left to the layout.
- `htmlToText()` is exported. It renders HTML as the text/plain alternative a rich-text composer should send: one line per block, links as `text <url>`, list items as `* ` or `1. `, quotes prefixed with `> `, and a `--` line as the `-- ` delimiter. `Email.body` uses it when an email has no text part, which also stops the content of `<style>` elements leaking into the text.

## 3.1.1

- `getSummaries()` filters by sender with `senderPubkey` and `fromAddress`, the address matched without regard to ASCII case. A bridged email carries the bridge's pubkey, shared by every sender behind it, so list one of them by passing both. The address alone would let any sender claim it.

## 3.1.0

- The sync engine and every account-scoped request name their account as their NIP-42 identity. `wss://auth.nostr1.com`, the first default DM relay, serves nothing anonymously, and a request naming nobody went out under whoever was logged in when the challenge landed. Every account walks its window once more on this upgrade, and a pubkey-only login stops syncing. Requires `sync_engine_shim_for_ndk` 0.6.0 or 0.7.x.
- Resolving a recipient's DM relays stays anonymous. The gift wrap goes out under an ephemeral key, so authenticating to find where to send it attached the real sender to the send.
- **Fix**: the live subscriptions follow the active account. Opened for whoever was logged in and never closed, they left a public email addressed to the previous account landing in the new one's mailbox after a switch.
- **Fix**: the live subscriptions write what they receive to the NDK cache. An event seen only in real time was projected and then lost until the sync engine walked its period again.
- `getSummaries()` lists a mailbox from the indexed columns alone, a few hundred bytes a row instead of the whole message, and returns a `PaginatedResult`, now exported. An `Email` parses its MIME on first read of `.mime` rather than in its constructor.
- `labels` is indexed on `(email_id, recipient_pubkey, label)`, which the `email_states` view needs to resolve a row without rescanning every label of the account. Counting the inbox of a 5000 email store took 360 ms and now takes about 2 ms, as does the `getUnreadCount()` that `watchUnreadCount` re-runs on every change.
- Schema version 2: the recipients and the sender's display name are indexed, and what a gift wrap yields once opened moves to its own table, so a schema change no longer spends a signer approval. The tables are rebuilt from the NDK cache on first open, and the client now asks for the replay that refills them.

## 3.0.0

- **Breaking**: the mail store moves from sembast to drift (SQLite). `NostrMailClient.create` takes a `database: NostrMailDatabase`, which the caller opens (`NativeDatabase` on native, `WasmDatabase.open` on web) and closes after `dispose()`. The sembast `db` is still required: the broadcast queue, the Blossom upload queue, the event scheduler and the sync engine keep theirs. Sembast holds every store in memory, which is what made a large mailbox cost a gigabyte in a browser tab.
- **Breaking**: `kSchemaVersion` and `migrateSchemaIfNeeded` are gone. A schema change bumps `NostrMailDatabase.schemaVersion`, and any mismatch drops and rebuilds the tables from the NDK cache when the store opens.
- **Breaking**: `search()` runs on an FTS5 index. It matches words and prefixes, case and accent insensitive, instead of arbitrary substrings.
- The stores earlier versions kept in the sembast database are dropped on the first `create()`. Nothing is lost: they were a projection of the NDK cache, and the next pass rebuilds them without network.
- An email's folder, read and starred state are derived from its labels by a SQL view instead of being copied onto the row. A label landing before its email, or a wrap coming back through the sync, can no longer leave a row out of step with its labels.
- On the web, ship `sqlite3.wasm` and `drift_worker.js` in `web/`; see the README.
- **Breaking**: `NostrMailClient.create` takes a `syncEngine` (`sync_engine_shim_for_ndk`), which replaces NDK's broken `fetchedRanges`. It belongs to the caller: `create()` starts it but never stops nor disposes it.
- **Breaking**: `sync()` and `resync()` are gone. `fetchRecent()` is the only one left, and it is the pull-to-refresh gesture. Nothing has to be called to stay up to date: the client declares what the active account needs and follows logins and account switches, and the engine revisits on its own.
- **Breaking**: `migrateSchemaIfNeeded` no longer takes an `ndk`.
- **Breaking**: `getFailedEvents()` becomes `getFailedGiftWraps()` and returns `FailedGiftWrap`, which carries the stage a wrap reached, what stopped it and how many attempts it cost.
- **Breaking**: requires `ndk` 0.9.0, `nostr_event_scheduler` 0.4.0, `broadcast_queue_shim_for_ndk` 0.5.0, `blossom_upload_queue_shim_for_ndk` 0.7.0 and `sync_engine_shim_for_ndk` 0.4.0.
- The NDK cache is now the source of truth for raw events, and the local stores a projection of it replayed on every page that lands. Mail therefore surfaces during a long backfill instead of after it, an event whose processing fails is retried on the next pass unless its recorded failure says another attempt cannot help, and a schema bump rebuilds the stores without going back to the relays.
- `clearLocalAccountData(pubkey:)` and `clearAllLocalData()` no longer touch NDK state, so clear the NDK cache too to forget an account entirely.
- **Fix**: a sent email no longer loses its labels when its own gift wrap comes back through the sync and rebuilds the row from scratch.
- **Fix**: an email whose labels landed before it now picks them up. The labels were saved but had no row to be denormalized onto, so the email stayed in the inbox, unread and unstarred, while `getLabels()` reported it trashed, read or starred.
- **Fix**: deleting an encrypted email now names its gift wrap in the NIP-09 request. Only the rumor id was named, an event no relay has ever held, so the wrap stayed on the relays forever. NIP-59 has relays honor a deletion signed by the pubkey in the wrap's `p` tag, which is the recipient. The rumor id is still named too: it is what other devices match against their own rows.
- Gift wraps are also tombstoned by their own event id now, so a relay re-serving a deleted one costs a lookup per replay instead of unwrapping and unsealing it every time.
- A gift wrap now records why it failed, and that decides what happens next: a permanent failure (a local key that cannot open it, a malformed body) is never retried, a transient one (relay, Blossom server, network) is retried on the next pass, and a remote signer's error is retried `maxSignerAttempts` times before the wrap is parked. NIP-46 carries no error taxonomy, so a user refusing and a bunker unable to decrypt cannot be told apart, and each attempt can cost the user an approval prompt.
- **Fix**: a remote signer's error no longer marks a gift wrap as processed, which used to drop the mail for good.
- **Fix**: a gift wrap that arrived while another account was active is processed when that account comes back, instead of waiting for an explicit `retry`.
- A gift wrap records its seal and rumor as soon as it yields them, so a failure on the Blossom body resumes at the download instead of asking the signer to decrypt again.
- `getFailedCount()` leaves out permanently failed wraps: anyone can address a malformed wrap to an account, so a count a stranger inflates is not worth showing. `getFailedGiftWraps()` still lists them.

## 2.6.2

- Every event the SDK enqueues is now attributed to the sending account in the broadcast queue, and every blob upload to the uploading account. Gift wraps are attributed to the sender rather than to their ephemeral event pubkey, so they can be filtered and cleared per account.
- Blob uploads are now signed by the account that queued them instead of by whoever is logged in when a retry fires.
- `clearLocalAccountData(pubkey:)` and `clearAllLocalData()` now also drop the matching entries in the broadcast and Blossom upload queues, so nothing keeps being retried for an account that logged out. Only queues the client created itself are touched: one passed to `create()` may be shared with other SDKs, so clearing it stays the caller's job.
- Entries queued by an earlier version carry no account label. They keep being retried and are only removed by `clearAllLocalData()`.

## 2.6.1

- Upgrade `nostr_event_scheduler` to 0.3.0 (multi-account, multi-DVM API) and adapt the internal `ScheduleManager`: every scheduler call now acts for the active account explicitly. No public API change.
- Bump `broadcast_queue_shim_for_ndk` to 0.4.0, `blossom_cache` to 0.4.0 and `blossom_upload_queue_shim_for_ndk` to 0.6.0.

## 2.6.0

- **New**: `clearLocalAccountData(pubkey:)` removes local cache for one account, and `clearAllLocalData()` removes local cache for every account. Both clear matching NDK fetched ranges so the next sync can rebuild from relays. `clearAll()` stays as an alias of `clearAllLocalData()`.
- **Fix**: Gift wraps are now stored with their own `recipientPubkey` and read back per account, so `getGiftWrap()`, `getSeal()`, `getRumor()`, retries, the failed-event counters and deletions never touch another account's cache. A wrap that arrives mid account-switch is kept for its own recipient instead of being dropped once its fetched range is marked covered.
- **Breaking**: Bumped local schema version to rebuild gift-wrap records with `recipientPubkey`, allowing account-scoped local data cleanup. Existing local caches are wiped once on startup and rebuilt from the relays.

## 2.5.0

- **New**: `openEmail()` opens an email from a Nostr event reference, accepting either a public email event id (kind 1301) or an outer NIP-59 gift wrap id (kind 1059), with optional relay hints for notification/deep-link flows.

## 2.4.0

- **New**: `sendMime()` accepts an optional `beforePublish` callback, invoked with each fully built outgoing event and its resolved destination relays immediately before it is added to the broadcast queue.

## 2.3.0

- **New**: Email scheduling through a Scheduler DVM. `scheduleEmail()`/`scheduleMime()` queue an email for future delivery at a given time (one DVM job per outgoing gift wrap or public event); `getScheduledEmails()`/`watchScheduledEmails()` list and observe them; `cancelScheduledEmail()` deletes the package so the DVM never sends; `getScheduledMime()` reconstructs the full editable MIME to re-open a scheduled email in a composer; `resyncScheduledEmails()` forces a one-shot resync; `startScheduling()`/`stopScheduling()` toggle live DVM feedback and multi-device sync. Configure the DVM via `schedulerDvm`/`schedulerDvmReadRelays` on `create()`.
- **New**: Exported `ScheduledEmail` and `ScheduledEmailStatus`.
- **New**: A scheduled email dates its rumors and MIME `Date` header at the schedule time, so the recipient sees the send date; the visible gift-wrap envelope stays randomized in the 2 days before it, never revealing that the email was pre-built.
- **Refactor**: Split event building from broadcasting in `EmailSender` behind a `Delivery` abstraction, so immediate and scheduled sends share one build path.
- **Dependencies**: Added `nostr_event_scheduler ^0.2.3`. Upgraded `ndk` from `0.8.4-dev.5` to `0.8.4-dev.7`.

## 2.2.2

- **Breaking**: `send()`/`sendMime()` take typed `Recipient` lists (`NostrRecipient`/`SmtpRecipient`) per `to`/`cc`/`bcc` instead of `MailAddress`; the caller picks each recipient's transport. `resolveRecipient()` returns a `Recipient` (not a pubkey), drops its `from` arg, and throws on a NIP-05 network/malformed result instead of misrouting a Nostr recipient to the bridge. `Recipient` types and `resolveRecipient()` are now exported.
- **New**: Emails to legacy recipients carry the SMTP envelope on the bridge rumor (`mail-from` + one `rcpt-to` per `to`/`cc`/`bcc`), fixing BCC-to-legacy delivery; bridge delivery now applies to public emails too.
- **Breaking**: Raised the minimum Dart SDK version from 3.10.8 to 3.12.0.
- **Dependencies**: Upgraded `ndk` from `0.8.4-dev.2` to `0.8.4-dev.5` for improved broadcast authentication and live subscription handling.
- **Refactor**: Simplified internal `NostrMailClient`, `SyncEngine`, and `BridgeResolver` constructors using Dart 3.12 private named initializing formals.
- **Tests**: Updated `MockRelay` to broadcast matching events to live subscriptions and apply NIP-01 replacement rules to replaceable and addressable events.
- **Tests**: Added remote-signer hooks for validating signer-modified event timestamps and content, with safer dynamic tag parsing.
- **Tests**: Removed the obsolete `mark_unread_persists` integration test after the mock relay began honoring deletion requests, which meant the test no longer exercised stale label re-delivery.

## 2.2.1

- **Fix**: NIP-05 recipient resolution now uses `ndk.nip05.resolve()` from NDK `0.8.4-dev.2`, reusing NDK's cache and in-flight request deduplication.

## 2.2.0

- **Breaking**: `NostrMailClient.delete(...)` now accepts `Iterable<String>` and publishes one batched NIP-09 deletion request with multiple `e` tags, including any NIP-32 label events attached to those emails.
- **Fix**: Local email deletions now create tombstones immediately, so stale relays that ignore NIP-09 cannot re-serve deleted emails into the local cache on the next sync.
- **Fix**: Deleting an email now removes the associated gift-wrap cache entry by decrypted rumor id instead of assuming the gift-wrap event id equals the email id.
- **Fix**: Restoring a trashed sent email now returns it to Sent instead of Inbox by deriving the restored mailbox from the sender/owner pubkeys.

## 2.1.0

- **Breaking**: `getPrivateSettings()` is now local-first. It reads the decrypted local settings cache without fetching from relays or requiring a signer.
- **Breaking**: Removed `getCachedPrivateSettings()`. Use `getPrivateSettings()` for the async local read or `cachedPrivateSettings` for the synchronous in-memory getter.
- **New**: `fetchPrivateSettings()` fetches NIP-78 settings from relays, decrypts them, and refreshes the local cache.
- **Change**: `updatePrivateSettings()` now reads existing settings through the local-first `getPrivateSettings()` path, then reuses `setPrivateSettings()` to encrypt and enqueue relay sync.
- **Fix**: `NostrMailClient.create()` now primes `cachedPrivateSettings` from local storage when a pubkey is configured. Previously the sync getter stayed `null` until a caller awaited a settings read, which made user-facing settings (signature, bridges, identities) appear reset after sign-out/sign-in: auth-state listeners fired before the new client was constructed, and nothing re-triggered the load once it was.

## 2.0.1

- **Fix**: Marking an email as unread no longer reverts to read after a refresh. A NIP-09 deletion tombstone store records every deleted label event id and `onLabelAddition` skips any event that has been tombstoned, so a stale label event re-served by a relay that does not honor NIP-09 (or by NDK's in-memory cache, which never acts on deletions) is dropped instead of re-applied. Works the same way for star/unstar and folder restores.
- **Breaking**: `Email.isBridged` is now a `final` field instead of a getter. The previous getter parsed the MIME `From:` header heuristically; per the nostr-mail-core spec, bridge detection must come from the `mail-from` tag on the rumor. The parser (`parseEmailEvent`) and `EmailSender._saveSelfCopy` now derive the value from `event.getFirstTag('mail-from') != null`, and `EmailRecord.toEmail()` round-trips it through storage. Callers that construct `Email` directly must now pass `isBridged:`.
- **Fix**: Inbound nostr-native emails whose sender did not set a MIME `From:` header are no longer falsely classified as bridged. The old heuristic returned `true` whenever the From address was missing or unparseable; the spec-compliant tag check makes the classification deterministic.

## 2.0.0

- **Breaking**: Attachments no longer live in Sembast. Each attachment is extracted at sync time and stored in `BlossomCache` keyed by its content sha256 (unpinned, LRU-evictable). The original encrypted Blossom blob remains pinned as the source of truth, so any evicted attachment can be regenerated locally without going back to the relays.
- **Breaking**: `Email` no longer exposes `rawContent`. It now carries `lightMimeText` (the RFC 2822 envelope with attachment bodies emptied) and `attachmentRefs` (`{ filename, contentType, size, sha256, contentId }`). The `email.mime` getter still returns a parsed `MimeMessage`, but its attachment parts have empty bodies.
- **Breaking**: `EmailRecord` mirrors the same shape change. Existing rows are wiped on upgrade via the `kSchemaVersion` bump (full resync from relays + Blossom servers).
- **Breaking**: `EmailParser.parseMime` is removed. Construct `Email` directly, or use `MimeMessage.parseFromText` if all you need is a parsed MIME.
- **Breaking**: `parseEmailEvent` and `SyncEngine` now require a non-null `BlossomCache`.
- **New**: `NostrMailClient.getAttachmentBytes(email, ref)` - lazy load attachment bytes. Cache hit is instant; cache miss decrypts the source-of-truth blob and re-extracts every attachment, then serves the requested one.
- **New**: `NostrMailClient.getRawMimeText(email)` and `getRawMime(email)` - reconstruct the original byte-exact RFC 2822 MIME on demand (for `.eml` export, reply with full quote, etc.).
- **Fix**: Opening a folder containing emails with large attachments no longer triggers a multi-second MIME parse on every list load (previous behaviour pulled the full base64 attachment off disk for every row, just to display the list).

## 1.16.0

- **New**: Durable outbound queues - `OfflineBroadcast` for Nostr events and `OfflineBlossomUpload` for blob uploads. Both are exposed on `NostrMailClient` (`broadcastQueue`, `blossomUploadQueue`).
- **New**: Local-first `send()` / `sendMime()` / `delete()` - persisted locally before any network attempt; enqueued for automatic retry until fully delivered.
- **New**: `filters.dart` - single source of truth for all 7 Nostr query filters. Eliminates duplication between `SyncEngine` and `WatchManager`.
- **Improvement**: `SyncEngine` now syncs all filters defined in `filters.md` (gift wraps, public emails, labels, reposts, settings, metadata/relay lists). Label and deletion filters are now more precise (`#L: mail`, unified `#k` tag).
- **Improvement**: Parallelized `fetchRecent()` - fetches all 7 filter categories concurrently, then processes events in parallel via `GapSync.processBatch()` and `Future.wait`. Leverages NDK PR #632 signer concurrency queue to protect remote signers.
- **Improvement**: Downloaded Blossom blobs are now cached locally. Subsequent reparses (e.g. after schema migration) reuse the cached encrypted blob instead of re-downloading.

## 1.15.0

- **New**: Automatic schema migration on client construction
  - Local stores (`emails`, `labels`, `gift_wraps`, `private_settings`) and ndk fetched ranges are wiped and rebuilt on every schema version mismatch — the client re-syncs from relays and Blossom on next sync.
  - `kSchemaVersion` constant: bump it whenever the shape of any locally stored record changes.
  - `migrateSchemaIfNeeded(db:, ndk:)` exposed for advanced cases (manual force-resync, tests). Returns `true` when a migration ran.
- **API change**: `NostrMailClient(...)` → `await NostrMailClient.create(...)`
  - The factory is now async so the migration runs before any repository touches the DB. Update call sites accordingly.

## 1.14.2

- **Fix**: Removed manual MIME header unfolding - delegate to `enough_mail_plus` which correctly handles RFC 2822 folding

## 1.14.1

- **Improvement**: split client.dart in multiple files

## 1.14.0

- **New**: NIP-18 repost support
  - `repost(Nip01Event emailEvent)` — Repost an email to followers using kind 16 generic repost

## 1.13.0

- **New**: Added `getTrashedEmailsOlderThan` method to easily query old deleted emails.
- **Improvement**: `saveLabel` now properly stores the original Nostr event's `createdAt` timestamp, allowing duration-based queries on labels.
- **Fix**: Resolved state bleeding in tests by ensuring isolated in-memory database filenames for Sembast.

## 1.12.1

- **Fix**: BCC visibility rules now properly applied for email privacy
  - `removeBccHeaders()` — Utility function that removes `Bcc` and `Resent-Bcc` headers from MIME messages
  - `sendMime()` now correctly applies BCC visibility rules:
    - **Sender's copy** (keepCopy): sees TO + CC + BCC (all recipients visible)
    - **TO/CC recipients**: sees TO + CC only (BCC hidden)
    - **BCC recipients**: sees TO + CC only (other BCC hidden for privacy)
  - BCC recipients are now hidden from TO/CC recipients per email standards

## 1.12.0

- **New**: Access to technical NIP-59 details (Gift Wrap, Seal, Rumor)
  - `getGiftWrap(emailId)` — Retrieve the original kind 1059 event
  - `getSeal(emailId)` — Retrieve the decrypted kind 13 seal event
  - `getRumor(emailId)` — Retrieve the decrypted kind 1301 rumor event
- **Improvement**: Enhanced Gift Wrap storage
  - `GiftWrapStore` now persists decrypted seals and rumors
  - Faster retrieval of technical details without re-decryption
- **New**: `UnwrappedGiftWrap` model for handling NIP-59 event pairs

## 1.11.0

- **New**: `identities` field in `PrivateSettings` — a list of RFC 5322 `MailAddress` entries for multi-identity support
  - `identities` replaces the single `defaultAddress` concept with a flexible list
  - `defaultAddress` is now a convenience getter returning `identities?.first`
  - `updatePrivateSettings()` accepts `identities` and `clearIdentities` parameters
  - `send()` now uses the first identity as the default "From" address when `from` is not provided
- **Breaking**: `defaultAddress` removed from `PrivateSettings` constructor, `fromJson`, `toJson`, and `copyWith`
- **Breaking**: `updatePrivateSettings()` no longer accepts `defaultAddress` or `clearDefaultAddress` parameters

## 1.10.0

- **New**: NIP-78 private settings with NIP-44 encryption for cross-device synchronization
  - `PrivateSettings` model: `signature`, `defaultAddress`, `bridges`, `sourceEvent`
  - `getPrivateSettings()` — fetch and decrypt from relays (write relays, kind 30078)
  - `setPrivateSettings()` — encrypt and broadcast to relays
  - `updatePrivateSettings()` — update a single field with read-modify-write
  - `getCachedPrivateSettings()` — read local decrypted cache (no signer required)
  - `cachedPrivateSettings` — synchronous getter for in-memory cache (multi-pubkey Map)
  - `PrivateSettingsStore` — local decrypted JSON cache keyed by pubkey
  - Settings cleared on `clearAll()`
  - Comprehensive unit and integration tests

## 1.9.1

- **Fix**: Reduce Blossom threshold from 60KB to 32KB to prevent NIP-44 plaintext limit overflow. NIP-59 double wrapping (Rumor → Seal → Gift Wrap) expands payload size via Base64 + padding, making 60KB unsafe.

## 1.9.0

- **Breaking**: Refactored `Email` model to use `MimeMessage` internally for RFC 2822 compliance
  - Removed direct fields: `from`, `to`, `subject`, `body`, `date`
  - New API: access parsed data via `email.mime.fromEmail`, `email.mime.to`, `email.mime.decodeSubject()`, `email.mime.decodeTextPlainPart()`, `email.mime.decodeTextHtmlPart()`
  - Added `htmlBody` and `textBody` getters for direct access
  - `date` now uses MIME `Date` header with fallback to Nostr event creation time
- **New**: `createdAt` field on `Email` to preserve original Nostr event timestamp
- **New**: `rawMime` getter as alias for `rawContent`
- **Performance**: `EmailReceived` event now contains full `Email` object instead of just `emailId`, `from`, `subject` - eliminates redundant database lookups
- **Performance**: `onEmail` stream no longer calls `getEmail()` for each event
- **Fix**: JSON serialization handles nullable `from` and `subject` fields for malformed emails
- **Fix**: Tests updated to use new MIME-based API throughout

## 1.8.1

- **Fix**: Switch to `enough_mail_plus` to fix critical email header folding issues. This resolves problems where long email addresses in `From` headers were being incorrectly folded, causing SpamAssassin flags and delivery issues.
- **Improvement**: Enhanced RFC-compliance for email rendering.

## 1.8.0

- **New**: Global email search functionality. Search by subject, body, or sender across all local emails using Sembast regex filters. Search is case-insensitive and handles special characters safely.

## 1.7.0

- **New**: Support for large emails (> 60KB) via Blossom storage

## 1.6.1

- **Fix**: Folder labels are now mutually exclusive. When adding a `folder:` label (inbox, sent, trash, archive), any existing `folder:` label is automatically removed. This prevents emails from appearing in multiple folder views simultaneously when moved between folders.

## 1.6.0

- **New**: Support for formatted email addresses with display names (e.g., `"Alice" <alice@uid.ovh>`)
- **New**: `resolveRecipient()` function extracted to `utils/recipient_resolver.dart` for better testability
- **Improvement**: Use `enough_mail`'s `MailAddress.parse()` and `encode()` for RFC-compliant address formatting
- **Fix**: Domain extraction now works correctly when `from` address contains display name

## 1.5.0

- **New**: Archives helper functions

## 1.4.5

- **Fix**: html content is encoded in base64

## 1.4.4

- **Refactor**: improve gift wrap processing and simplify API

## 1.4.3

- **Fix**: save giftwraps events outside of NDK cache

## 1.4.2

- **New**: add fetchRecent() for simple parallel sync without fetchedRanges

## 1.4.0

- **New**: `resync()` method to clear fetchedRanges and sync from scratch (useful for recovering late-arriving events)
- **Improvement**: Refactored filter creation into reusable private methods

## 1.3.1

- **Bug fix**: `recipientPubkey` now correctly extracted from the `p` tag of the email event instead of using the gift wrap recipient
- **Bug fix**: Fallback to HTML body for single-part HTML emails
- **Breaking**: Emails without a `p` tag are now skipped (malformed emails)

## 1.3.0

- **New**: NIP-32 labels system (`addLabel`, `removeLabel`, `moveToTrash`, `markAsRead`, `star`, etc.)
- **New**: Unified `watch()` stream with `MailEvent` sealed class (`EmailReceived`, `EmailDeleted`, `LabelAdded`, `LabelRemoved`)
- **New**: Convenience stream getters (`onEmail`, `onTrash`, `onRead`, `onStarred`, `onLabel`)
- **New**: `getInboxEmails()` and `getSentEmails()` with pagination and `includeTrashed` option
- **New**: `htmlBody` getter on `Email` (parsed on demand from rawContent)
- **New**: `stopWatching()` method to close stream and cleanup resources
- **Improvement**: Local-first labels (save and notify immediately, broadcast in background)
- **Improvement**: Shared broadcast stream for `watch()` (multiple listeners share same subscriptions)

## 1.2.2

- Use the new ndk version

## 1.2.1

- Use the new ndk version

## 1.2.0

- **Performance fix**: `watchInbox()` now uses `limit: 0` to only receive new real-time events, avoiding re-processing of historical gift wraps at startup
- **New**: `sync()` now accepts optional `limit`, `since`, and `until` parameters for incremental sync

## 1.1.1

- **Security fix**: Added `recipientPubkey` field to Email model to properly filter emails by recipient
- **Performance fix**: Mark all gift wraps as processed after decryption to avoid re-decrypting DMs and other non-email content on each sync

## 1.1.0

- RFC 2822 compatibility: addresses without domain now get `@nostr` suffix
- Standardized on npub format for all Nostr addresses (hex pubkeys auto-converted)
- Fixed: "To" field was empty when sending to npub addresses

## 1.0.0

- Initial version.
