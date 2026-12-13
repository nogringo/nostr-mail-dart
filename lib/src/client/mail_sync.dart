import 'dart:async';
import 'dart:convert';

import 'package:blossom_cache/blossom_cache.dart';
import 'package:enough_mail_plus/enough_mail.dart' show MimeMessage;
import 'package:ndk/ndk.dart';
import 'package:sync_engine_shim_for_ndk/sync_engine_shim_for_ndk.dart';

import '../constants.dart';
import '../exceptions.dart';
import '../models/download_limits.dart';
import '../models/email.dart';
import '../models/gift_wrap_state.dart';
import '../models/mail_event.dart';
import '../models/sender_verdict.dart';
import '../models/unwrapped_gift_wrap.dart';
import '../storage/draft_repository.dart';
import '../storage/email_repository.dart';
import '../storage/gift_wrap_repository.dart';
import '../storage/label_repository.dart';
import '../storage/models/email_record.dart';
import '../storage/sender_repository.dart';
import '../storage/tombstone_repository.dart';
import '../utils/senders_list.dart';
import '../utils/throttle.dart';
import 'cache_window.dart';
import 'relay_resolver.dart';
import 'replay_queue.dart';
import '../utils/event_email_parser.dart';
import '../utils/forget_gift_wraps.dart';
import '../utils/gift_wrap.dart';
import '../utils/release_blobs.dart';
import '../utils/rumor_mime_text.dart';
import 'event_bus.dart';
import 'filters.dart';

/// Orchestrates inbound synchronization from Nostr relays.
///
/// The [SyncEngine] shim keeps the NDK cache filled with everything this
/// account needs; the cache is then the source of truth for raw events, and
/// the local tables are a projection of it rebuilt by
/// [_processFromCache]. An event whose processing fails therefore stays in the
/// cache, and is retried whenever a round covers it again: the engine walking
/// its period a second time, or a [fetchRecent], which replays everything.
class MailSync {
  final Ndk _ndk;
  final SyncEngine _engine;
  final EmailRepository _emails;
  final LabelRepository _labels;
  final GiftWrapRepository _giftWraps;
  final TombstoneRepository _tombstones;
  final SenderRepository _senders;
  final DraftRepository _drafts;
  final EventBus _bus;
  final RelayResolver _relays;
  final List<String> _defaultBlossomServers;
  final BlossomCache _blossomCache;
  DownloadLimits _limits;

  /// One handle per scope of [_ensureHandles], held until the account changes
  /// or the client is disposed.
  final Map<String, SyncHandle> _handles = {};

  /// The account [_handles] were declared for.
  String? _declaredFor;

  final Map<SyncHandle, StreamSubscription<SyncRequestStatus>> _watchers = {};

  StreamSubscription<Account?>? _account;

  /// The last page seen per handle. A status carries the page that landed, and
  /// is re-emitted on every phase change and replayed to every new listener,
  /// so the instance itself is what tells a new page from an echo.
  final Map<SyncHandle, SyncProgress> _lastProgress = {};

  Future<void>? _replaying;

  /// What the next round has to cover.
  final _owed = ReplayQueue();

  MailSync(
    this._ndk,
    this._engine,
    this._emails,
    this._labels,
    this._giftWraps,
    this._tombstones,
    this._senders,
    this._drafts,
    this._bus,
    this._relays, {
    required this._blossomCache,
    List<String>? defaultBlossomServers,
    DownloadLimits downloadLimits = DownloadLimits.unlimited,
  }) : _defaultBlossomServers =
           defaultBlossomServers ?? recommendedBlossomServers,
       _limits = downloadLimits;

  String? get _pubkey => _ndk.accounts.getPublicKey();

  void _assertPubkey() {
    if (_pubkey == null) {
      throw NostrMailException('No account configured in ndk');
    }
  }

  // ── Public API ──────────────────────────────────────────────────────────

  /// Goes to the relays now, however fresh the coverage is, then rebuilds the
  /// local stores. This is the pull-to-refresh gesture, and the only reason
  /// left to ask for anything: staying up to date needs no call at all.
  Future<void> fetchRecent() async {
    _assertPubkey();
    final handles = _ensureHandles();
    await Future.wait(handles.map(_engine.refresh));
    await _replayCache();
  }

  /// Declares this account's requests, so the engine keeps them filled and
  /// revisits them on its own. Called on every account change; idempotent.
  Future<void> declare() async {
    if (_pubkey == null) {
      release();
      return;
    }
    _ensureHandles();

    if (_rebuildOwed) {
      _rebuildOwed = false;
      _replayCache().ignore();
    }
  }

  /// Says the local stores were dropped and have to be rebuilt whole.
  ///
  /// Nothing else would ask: the engine's coverage did not move, so its rounds
  /// bring no page, and without this the mailbox stays empty until a
  /// [fetchRecent]. The pass itself needs no network, and no signer for a wrap
  /// whose decryption survived the drop.
  void oweRebuild() => _rebuildOwed = true;

  bool _rebuildOwed = false;

  /// Rebuilds the local stores from the whole NDK cache.
  Future<void> rebuild() {
    _assertPubkey();
    return _replayCache();
  }

  /// Drops this client's interest in its sync requests, which stops the engine
  /// revisiting them. The coverage it persisted survives; the engine itself
  /// belongs to the caller and is never started, stopped or disposed here.
  void release() {
    for (final handle in _handles.values) {
      _drop(handle);
    }
    _handles.clear();
    _declaredFor = null;
  }

  /// Forgets what was synced for [pubkey], on every relay it was synced from,
  /// so its next [declare] walks everything back from scratch. A dropped
  /// projection under a coverage that survived is never rebuilt: covered
  /// ground brings no page. Its requests are released first, or the engine
  /// would walk them back at once for an account on its way out.
  Future<void> forget(String pubkey) async {
    if (_declaredFor == pubkey) release();
    for (final filter in _filtersOf(pubkey)) {
      await _engine.forgetFilter(filter, authPubkey: pubkey);
    }
  }

  /// Follows the active account: what to sync is derived from its pubkey, so a
  /// login, a switch or a logout has to redraw every request. Without this the
  /// caller would have to remember to say so, and forgetting would look like a
  /// mailbox that simply stopped filling.
  void followActiveAccount() {
    _account ??= _ndk.accounts.authStateChanges.listen((_) {
      declare().ignore();
    });
  }

  /// Stops following the account and drops every request.
  void dispose() {
    _account?.cancel().ignore();
    _account = null;
    release();
  }

  // ── Sync requests ───────────────────────────────────────────────────────

  /// Declares everything this account needs locally, split by the relay set
  /// each filter belongs to. Reposts, settings and metadata are declared only
  /// to warm the NDK cache: nothing processes them here.
  List<SyncHandle> _ensureHandles() {
    final pubkey = _pubkey!;

    final dmRelays = _relays.dmRelaySet([pubkey]);
    final writeRelays = _relays.writeRelaySet(pubkey);
    final readRelays = _relays.readRelaySet(pubkey);
    final draftRelays = _relays.draftReadRelaySet(pubkey);
    final allRelays = UrlSet.union([dmRelays, writeRelays]);
    _declaredFor = pubkey;

    return [
      _ensure('emails', [emailFilter(pubkey)], dmRelays, authPubkey: pubkey),
      _ensure(
        'deletions',
        [deletionFilter(pubkey)],
        allRelays,
        authPubkey: pubkey,
      ),
      // NIP-65: an event mentioning the account is published to its read
      // relays.
      _ensure(
        'read',
        [publicEmailFilter(pubkey)],
        readRelays,
        authPubkey: pubkey,
      ),
      _ensure(
        'write',
        [
          labelFilter(pubkey),
          sendersFilter(pubkey),
          repostFilter(pubkey),
          settingsFilter(pubkey),
          metadataFilter(pubkey),
        ],
        writeRelays,
        authPubkey: pubkey,
      ),
      _ensure('drafts', [draftFilter(pubkey)], draftRelays, authPubkey: pubkey),
    ];
  }

  /// Every filter [_ensureHandles] declares for [pubkey].
  List<Filter> _filtersOf(String pubkey) => [
    emailFilter(pubkey),
    deletionFilter(pubkey),
    publicEmailFilter(pubkey),
    labelFilter(pubkey),
    sendersFilter(pubkey),
    repostFilter(pubkey),
    settingsFilter(pubkey),
    metadataFilter(pubkey),
    draftFilter(pubkey),
  ];

  /// The engine derives the request identity from the filters, the relay set
  /// and [authPubkey], and switching account rewrites the filters: a
  /// hand-written id would pin whichever it saw first. The relay set names
  /// lists rather than urls, and the engine reads them again on every pass.
  ///
  /// [authPubkey] is passed rather than read back from ndk: the account can
  /// change while the relays resolve, and a request must not carry one
  /// account's filters under another's identity.
  SyncHandle _ensure(
    String scope,
    List<Filter> filters,
    UrlSet relays, {
    required String authPubkey,
  }) {
    final handle = _engine.ensure(
      SyncRequest(filters: filters, relays: relays, authPubkey: authPubkey),
    );

    final held = _handles[scope];
    if (held == handle) {
      // ensure() counts one more holder per call; a scope only ever holds one.
      _engine.release(handle);
    } else {
      if (held != null) _drop(held);
      _handles[scope] = handle;
      _watch(handle);
    }

    return handle;
  }

  /// Replays the cache on every page [handle] brings in, for as long as it is
  /// held. A held request revisits its windows on its own every
  /// `maxStaleness`, so most pages land outside any call of ours: watching
  /// only during one would leave that mail sitting in the cache, unprojected.
  void _watch(SyncHandle handle) {
    _watchers[handle] = _engine.watchStatus(handle).listen((status) {
      final progress = status.progress;
      if (progress == null || identical(_lastProgress[handle], progress)) {
        return;
      }
      _lastProgress[handle] = progress;

      // A page that brought nothing cannot have changed the cache, and most
      // pages of a routine pass are empty ones closing a window.
      if (progress.eventCount == 0) return;

      // Best effort: nobody is awaiting this round, and the cache keeps what
      // failed, so a later round retries it.
      _replayCache(CacheWindow.of(progress)).ignore();
    });
  }

  void _drop(SyncHandle handle) {
    _engine.release(handle);
    _watchers.remove(handle)?.cancel().ignore();
    _lastProgress.remove(handle);
  }

  // ── Cache processing ────────────────────────────────────────────────────

  /// Replays the cache, one round at a time. Asking again while a round runs
  /// queues a single follow-up instead of racing it, so a walk landing twenty
  /// pages costs a handful of rounds rather than twenty, and two rounds never
  /// process the same event at once.
  ///
  /// [window] is the period to cover; null covers the whole cache. Everything
  /// asked for while a round runs is merged into the one that follows.
  Future<void> _replayCache([CacheWindow? window]) {
    _owed.owe(window);
    return _replaying ??= _replayRounds();
  }

  Future<void> _replayRounds() async {
    try {
      while (_owed.isPending) {
        final window = _owed.take();
        try {
          await _processFromCache(window);
        } catch (_) {
          // Nothing else covers this ground: the page that asked for it is
          // long acknowledged, and the engine will not walk its period again
          // until the coverage goes stale.
          _owed.owe(window);
          rethrow;
        }
      }
    } finally {
      _replaying = null;
    }
  }

  /// Rebuilds the local stores from the NDK cache, over [window] or over
  /// everything when it is null.
  ///
  /// Every handler is idempotent, so a round may cover ground already
  /// projected. It should still cover as little as possible: the cache hands
  /// back a decoded event per match, which is what a mailbox-sized replay
  /// spends its time on.
  Future<void> _processFromCache(CacheWindow? window) async {
    final pubkey = _pubkey;
    if (pubkey == null) return;

    // Gift wraps, labels included, and public emails run in parallel, up to
    // [maxProcessingConcurrency] at a time. The senders list, deletions and
    // labels published in clear stay sequential.
    //
    // A cancelled signer request ends the round: the only error that reaches
    // here, and the wraps left would each ask the user again.

    // Verdicts first, so the emails this round announces are already routed.
    for (final event in await _fromCache(sendersFilter(pubkey), window)) {
      await onSendersList(event);
    }

    // Deletions before the wraps, which they drop from the cache: a rebuild
    // never asks the signer to open a wrap the account deleted.
    for (final event in await _fromCache(deletionFilter(pubkey), window)) {
      await onDeletion(event);
    }

    await forEachThrottled(
      await _fromCache(emailFilter(pubkey), window),
      maxProcessingConcurrency,
      onGiftWrap,
    );

    await forEachThrottled(
      await _fromCache(publicEmailFilter(pubkey), window),
      maxProcessingConcurrency,
      onPublicEmail,
    );

    for (final event in await _fromCache(labelFilter(pubkey), window)) {
      await onLabelAddition(event);
    }

    for (final event in await _fromCache(draftFilter(pubkey), window)) {
      await onDraftWrap(event);
    }
  }

  Future<List<Nip01Event>> _fromCache(Filter filter, CacheWindow? window) =>
      _ndk.config.cache.loadEvents(
        ids: filter.ids,
        pubKeys: filter.authors,
        kinds: filter.kinds,
        tags: filter.tags,
        since: window?.since ?? filter.since,
        until: window?.until ?? filter.until,
      );

  /// Retry processing a single failed gift wrap.
  Future<bool> retry(String eventId) async {
    final pubkey = _pubkey;
    if (pubkey == null) return false;
    final event = await _giftWraps.getUnprocessed(
      eventId,
      recipientPubkey: pubkey,
    );
    if (event == null) return false;
    return _processEvent(event);
  }

  Future<int> getFailedCount() {
    final pubkey = _pubkey;
    if (pubkey == null) return Future.value(0);
    return _giftWraps.getFailedCount(recipientPubkey: pubkey);
  }

  Future<List<FailedGiftWrap>> getFailedGiftWraps() {
    final pubkey = _pubkey;
    if (pubkey == null) return Future.value(const []);
    return _giftWraps.getUnfinished(recipientPubkey: pubkey);
  }

  // ── Event processing ────────────────────────────────────────────────────

  /// Wraps being processed. The live subscription and a cache replay can hand
  /// over the same wrap at once, and each would store and announce the email.
  final Map<String, Future<void>> _giftWrapsInFlight = {};

  Future<void> onGiftWrap(Nip01Event event) =>
      _giftWrapsInFlight[event.id] ??= _onGiftWrap(event).whenComplete(() {
        _giftWrapsInFlight.remove(event.id);
      });

  Future<void> _onGiftWrap(Nip01Event event) async {
    final owner = event.getFirstTag('p');
    if (owner == null || !_ndk.accounts.hasAccount(owner)) return;

    // A deleted email's wrap keeps being served, and dropping its row makes it
    // look new on every replay. Its own id is tombstoned alongside the rumor
    // id, so recognizing it here costs a lookup instead of two decryptions.
    if (await _tombstones.contains(event.id, recipientPubkey: owner)) return;

    // Stored under the wrap's own recipient, not the active account, so one
    // arriving mid account-switch stays retryable instead of being dropped.
    final progress = await _giftWraps.save(event, recipientPubkey: owner);
    if (owner != _pubkey) return;
    if (!_worthAttempting(progress)) return;
    await _processEvent(event);
  }

  /// Whether a wrap is worth an attempt.
  ///
  /// A permanent failure never turns into a success. A signer failure might,
  /// since a refusal and an impossible decryption reach us as the same error,
  /// but every attempt can cost the user an approval prompt: past
  /// [maxSignerAttempts] the wrap is parked, and only [retry] reopens it.
  bool _worthAttempting(GiftWrapProgress progress) {
    if (progress.stage == GiftWrapStage.stored) return false;
    return switch (progress.failure) {
      GiftWrapFailure.permanent => false,
      GiftWrapFailure.signer => progress.attempts < maxSignerAttempts,
      GiftWrapFailure.transient => true,
      null => true,
    };
  }

  Future<bool> _processEvent(Nip01Event event) async {
    final myPubkey = _pubkey;
    if (myPubkey == null) return false;

    final recipientTag = event.getFirstTag('p');
    if (recipientTag != myPubkey) return false;

    try {
      var unwrapped = await _giftWraps.getUnsealed(event.id);
      if (unwrapped == null) {
        unwrapped = await _unwrapGiftWrap(event, myPubkey);
        if (unwrapped == null) return false;
        await _giftWraps.updateUnsealed(
          giftWrapId: event.id,
          recipientPubkey: myPubkey,
          seal: unwrapped.seal,
          rumor: unwrapped.payload,
        );
      } else {
        await _forgetNdkDecryptions(event.id, unwrapped, myPubkey);
      }

      final seal = unwrapped.seal;
      if (seal == null) {
        final applied = await _applyWrappedLabel(unwrapped.payload, event.id);
        await _giftWraps.markStored(event.id);
        return applied;
      }

      final rumor = unwrapped.payload;

      // The rumor id is the email id: a forged one would replace the email
      // stored under it.
      if (rumor.kind != emailKind || !Nip01Utils.isIdValid(rumor)) {
        await _giftWraps.markStored(event.id);
        return false;
      }

      final isPublicRef = rumor.getFirstTag('public-ref') != null;

      // Skip emails the user already deleted locally. Gift wraps can be
      // re-served by relays that ignore NIP-09, while the tombstone is keyed
      // by the user-facing email id (the rumor id).
      if (await _tombstones.contains(rumor.id, recipientPubkey: myPubkey)) {
        await _tombstones.add(event.id, recipientPubkey: myPubkey);
        await _giftWraps.remove(event.id);
        return false;
      }

      // The recipient for storage purposes is always the active account —
      // gift wraps are addressed to us, so we own this row. Using the
      // rumor's first 'p' tag is wrong for cc/bcc, where it points at the
      // primary "to" recipient instead of us.
      // Only the seal's signature proves who wrote it: the rumor's pubkey
      // proves nothing and may be random.
      final email = await _receive(
        emailEnvelope(
          event: rumor,
          senderPubkey: seal.pubKey,
          recipientPubkey: myPubkey,
          isPublic: isPublicRef,
        ),
        inlineContent: rumor.content,
      );

      await _emails.save(EmailRecord.fromEmail(email));
      await _giftWraps.markStored(event.id);

      _bus.emit(EmailReceived(email: email, timestamp: email.date));
      return true;
    } on SignerRequestCancelledException {
      rethrow;
    } catch (error) {
      // Past the seal, what is left is the body: a malformed one will never
      // parse, anything else is a server we could not reach.
      await _giftWraps.recordFailure(
        giftWrapId: event.id,
        failure: error is EmailParseException || error is FormatException
            ? GiftWrapFailure.permanent
            : GiftWrapFailure.transient,
      );
      return false;
    }
  }

  /// [envelope] with its body, or still without it when its blob is larger
  /// than the limit of its sender lets the sync download.
  Future<Email> _receive(
    Email envelope, {
    required String inlineContent,
  }) async {
    try {
      return await completeEmail(
        envelope,
        inlineContent: inlineContent,
        ndk: _ndk,
        blossomCache: _blossomCache,
        defaultBlossomServers: _defaultBlossomServers,
        maxBlobSize: await _downloadLimitOf(envelope),
      );
    } on BlobTooLargeException catch (error) {
      return _heldBack(envelope, error);
    }
  }

  /// The bytes the blob of [email] may weigh for the sync to download it.
  Future<int?> _downloadLimitOf(Email email) async {
    if (email.blossomHash == null) return null;
    if (email.senderPubkey == email.recipientPubkey) return _limits.allowed;
    return _limits.of(
      await _senders.verdictOf(
        email.senderKey,
        recipientPubkey: email.recipientPubkey,
      ),
    );
  }

  // ── Held-back bodies ────────────────────────────────────────────────────

  DownloadLimits get downloadLimits => _limits;

  /// Applies [limits] from now on, and downloads the bodies held back that
  /// they let through.
  Future<void> setDownloadLimits(DownloadLimits limits) {
    _limits = limits;
    return downloadHeldBack();
  }

  /// Downloads the bodies held back that the limits let through, only those
  /// of [senderKeys] when given. A failed download leaves its email held back
  /// until the next new verdict, new limits or [download].
  Future<void> downloadHeldBack({Iterable<String>? senderKeys}) async {
    final pubkey = _pubkey;
    if (pubkey == null) return;
    final held = await _emails.pendingDownloads(
      recipientPubkey: pubkey,
      senderKeys: senderKeys,
    );
    await forEachThrottled(held, maxProcessingConcurrency, (record) async {
      final envelope = record.toEmail();
      final limit = await _downloadLimitOf(envelope);
      final size = envelope.blobSize;
      if (limit != null && size != null && size > limit) return;
      try {
        await (_downloads[envelope.id] ??= _complete(envelope, maxSize: limit)
            .whenComplete(() {
              _downloads.remove(envelope.id);
            }));
      } catch (_) {}
    });
  }

  /// Downloads the body of email [id] whatever its size, at the user's
  /// request, and returns the email with it. The servers of its sender are
  /// asked too, last.
  Future<Email> download(String id) async {
    _assertPubkey();
    final pubkey = _pubkey!;
    // An attempt under a limit may already be on its way.
    await _downloads[id]?.catchError((_) => null);
    final record = await _emails.getById(id, recipientPubkey: pubkey);
    if (record == null) throw NostrMailException('No email $id');
    final email = record.toEmail();
    if (email.isDownloaded) return email;
    final downloaded = await _complete(email, trySenderServers: true);
    if (downloaded == null) throw NostrMailException('No email $id');
    return downloaded;
  }

  /// Downloads under a limit, one per email at a time.
  final Map<String, Future<Email?>> _downloads = {};

  /// [envelope] with its body, stored in its place. Null when the body is
  /// past [maxSize], what it taught of the size then recorded, or when the
  /// email was deleted meanwhile.
  Future<Email?> _complete(
    Email envelope, {
    int? maxSize,
    bool trySenderServers = false,
  }) async {
    final Email email;
    try {
      email = await completeEmail(
        envelope,
        ndk: _ndk,
        blossomCache: _blossomCache,
        defaultBlossomServers: _defaultBlossomServers,
        maxBlobSize: maxSize,
        trySenderServers: trySenderServers,
      );
    } on BlobTooLargeException catch (error) {
      if (error.size != envelope.blobSize &&
          await _stillStored(envelope.id, envelope.recipientPubkey)) {
        await _emails.save(EmailRecord.fromEmail(_heldBack(envelope, error)));
      }
      return null;
    }
    if (!await _stillStored(email.id, email.recipientPubkey)) return null;
    await _emails.save(EmailRecord.fromEmail(email));
    _bus.emit(EmailDownloaded(email: email));
    return email;
  }

  Future<bool> _stillStored(String id, String recipientPubkey) async =>
      await _emails.folderOf(id, recipientPubkey: recipientPubkey) != null;

  Future<void> onPublicEmail(Nip01Event event) async {
    if (event.sig == null || event.sig!.isEmpty) return;
    if (event.kind != emailKind) return;

    final recipientPubkey = _pubkey;
    if (recipientPubkey == null) return;
    if (await _tombstones.contains(
      event.id,
      recipientPubkey: recipientPubkey,
    )) {
      return;
    }

    // Every sync replays the whole cache, and parsing pulls Blossom blobs.
    if (await _emails.getById(event.id, recipientPubkey: recipientPubkey) !=
        null) {
      return;
    }

    try {
      final email = await _receive(
        emailEnvelope(
          event: event,
          senderPubkey: event.pubKey,
          recipientPubkey: recipientPubkey,
          isPublic: true,
        ),
        inlineContent: event.content,
      );

      await _emails.save(EmailRecord.fromEmail(email));
      _bus.emit(EmailReceived(email: email, timestamp: email.date));
    } catch (_) {
      // Silently ignore malformed public emails
    }
  }

  Future<void> onDeletion(Nip01Event event) async {
    final pubkey = _pubkey;
    if (pubkey == null) return;
    if (event.pubKey != pubkey) return;

    for (final tag in event.tags) {
      if (tag.isNotEmpty && tag[0] == 'e') {
        final deletedEventId = tag[1];

        // Already tombstoned means this deletion was applied before, or the
        // local action that published it removed its rows itself. Skipping
        // spares a full label scan per tag on every replay of the cache.
        if (await _tombstones.contains(
          deletedEventId,
          recipientPubkey: pubkey,
        )) {
          continue;
        }

        // Record a tombstone unconditionally so the deleted event is not
        // re-applied if a relay re-serves it (or if a stale NDK cache
        // hands it back) before the relay has acted on this deletion.
        await _tombstones.add(deletedEventId, recipientPubkey: pubkey);
        await forgetGiftWraps(_ndk, [deletedEventId], recipient: pubkey);

        // A wrap is named by its own id, a public email too. Earlier versions
        // named the rumor, which still matches the email row directly.
        final emailId =
            await _giftWraps.getRumorIdForRecipient(
              deletedEventId,
              recipientPubkey: pubkey,
            ) ??
            deletedEventId;
        final email = await _emails.getById(emailId, recipientPubkey: pubkey);
        if (email != null) {
          await _emails.delete(emailId, recipientPubkey: pubkey);
          await releaseUnusedBlobs(
            [?email.blossomHash],
            pubkey: pubkey,
            emails: _emails,
            cache: _blossomCache,
          );
          await _labels.deleteLabelsForEmail(emailId, recipientPubkey: pubkey);
          final wrapIds = await _giftWraps.getIdsByRumorIdsForRecipient([
            emailId,
          ], recipientPubkey: pubkey);
          // Tombstone the wraps before dropping their rows, so a relay
          // re-serving them costs a lookup rather than a decryption.
          await _tombstones.addMany([
            emailId,
            ...wrapIds,
          ], recipientPubkey: pubkey);
          await _giftWraps.removeByRumorIdsForRecipient([
            emailId,
          ], recipientPubkey: pubkey);
          await forgetGiftWraps(_ndk, wrapIds, recipient: pubkey);
          _bus.emit(EmailDeleted(emailId: emailId));
          continue;
        }

        final labelEvent = await _labels.getLabelEvent(
          deletedEventId,
          recipientPubkey: pubkey,
        );
        if (labelEvent != null) {
          final emailId = labelEvent.emailId;
          final label = labelEvent.label;
          await _labels.removeLabelEvent(
            labelEvent.labelEventId,
            recipientPubkey: pubkey,
          );
          // Another device may have applied the same label: it stays.
          if (!await _labels.hasLabel(
            emailId,
            label,
            recipientPubkey: pubkey,
          )) {
            _bus.emit(
              LabelRemoved(
                emailId: emailId,
                label: label,
                timestamp: DateTime.fromMillisecondsSinceEpoch(
                  event.createdAt * 1000,
                ),
              ),
            );
          }
          continue;
        }

        _emitVerdicts(
          await _senders.removeEvent(deletedEventId, recipientPubkey: pubkey),
          event.createdAt,
        );
      }
    }
  }

  /// Lists being processed. Like a wrap, a list the live subscription and a
  /// cache replay hand over at once would ask the signer twice.
  final Map<String, Future<void>> _sendersListsInFlight = {};

  /// An Add or a Remove on the account's senders list, whose entries travel
  /// in content encrypted to the account itself.
  Future<void> onSendersList(Nip01Event event) =>
      _sendersListsInFlight[event.id] ??= _onSendersList(event).whenComplete(
        () {
          _sendersListsInFlight.remove(event.id);
        },
      );

  Future<void> _onSendersList(Nip01Event event) async {
    final account = _ndk.accounts.getLoggedAccount();
    if (account == null || event.pubKey != account.pubkey) return;
    if (event.kind != listAddKind && event.kind != listRemoveKind) return;
    if (event.getDtag() != sendersListDTag) return;

    final pubkey = account.pubkey;
    if (await _tombstones.contains(event.id, recipientPubkey: pubkey)) return;
    if (await _senders.hasEvent(event.id, recipientPubkey: pubkey)) return;

    final plaintext = await _sendersListPlaintext(event, account);
    if (plaintext == null) return;

    _emitVerdicts(
      await _senders.saveEntries(
        eventId: event.id,
        recipientPubkey: pubkey,
        isAdd: event.kind == listAddKind,
        createdAt: event.createdAt,
        entries: sendersListEntries(event, plaintext),
      ),
      event.createdAt,
    );
  }

  /// The decrypted content of [event], read back once the signer produced it.
  /// Like a gift wrap, an event is given up on after a failure on a key we
  /// hold, or after [maxSignerAttempts] errors from a remote signer.
  Future<String?> _sendersListPlaintext(
    Nip01Event event,
    Account account,
  ) async {
    if (event.content.isEmpty) return '';
    final pubkey = account.pubkey;
    final stored = await _senders.getDecryption(
      event.id,
      recipientPubkey: pubkey,
    );
    if (stored?.plaintext case final plaintext?) return plaintext;
    if (stored != null && !_worthDecrypting(stored.failure, stored.attempts)) {
      return null;
    }
    if (!account.signer.canSign()) return null;

    try {
      final plaintext = await account.signer.decryptNip44(
        ciphertext: event.content,
        senderPubKey: pubkey,
      );
      if (plaintext == null) {
        throw NostrMailException('Cannot decrypt the senders list');
      }
      await _senders.saveDecryption(
        eventId: event.id,
        recipientPubkey: pubkey,
        plaintext: plaintext,
      );
      return plaintext;
    } on SignerRequestCancelledException {
      rethrow;
    } catch (error) {
      await _senders.recordFailure(
        eventId: event.id,
        recipientPubkey: pubkey,
        failure: _decryptionFailure(error),
      );
      return null;
    }
  }

  /// A version of one of the account's drafts. The latest wrap of a `d` is
  /// the current version, and a blank one deletes the draft.
  Future<void> onDraftWrap(Nip01Event event) async {
    final account = _ndk.accounts.getLoggedAccount();
    if (account == null || event.pubKey != account.pubkey) return;
    if (event.kind != draftWrapKind) return;
    if (event.getFirstTag('k') != emailKind.toString()) return;
    final draftId = event.getDtag();
    if (draftId == null || draftId.isEmpty) return;

    final pubkey = account.pubkey;
    final current = await _drafts.get(draftId, recipientPubkey: pubkey);
    if (current != null &&
        !_supersedes(event, current.createdAt, current.eventId)) {
      return;
    }

    if (event.content.isEmpty) {
      await _drafts.saveVersion(
        draftId: draftId,
        recipientPubkey: pubkey,
        eventId: event.id,
        createdAt: event.createdAt,
      );
      return;
    }

    final plaintext = await _draftPlaintext(event, account);
    if (plaintext == null) return;

    final MimeMessage message;
    try {
      final rumor = Nip01EventModel.fromJson(
        jsonDecode(plaintext) as Map<String, dynamic>,
      );
      final text = await rumorMimeText(
        rumor,
        ndk: _ndk,
        cache: _blossomCache,
        reader: pubkey,
        defaultBlossomServers: _defaultBlossomServers,
      );
      if (text == null) return;
      message = MimeMessage.parseFromText(text);
    } catch (_) {
      // A blob not uploaded yet: the next round that covers it tries again.
      return;
    }

    await _drafts.saveVersion(
      draftId: draftId,
      recipientPubkey: pubkey,
      eventId: event.id,
      createdAt: event.createdAt,
      message: message,
    );
  }

  /// NIP-01 addressable ordering: highest `created_at`, then lowest id.
  static bool _supersedes(Nip01Event event, int createdAt, String eventId) =>
      event.createdAt > createdAt ||
      (event.createdAt == createdAt && event.id.compareTo(eventId) < 0);

  /// The rumor JSON of a draft wrap, under the same retry rules as
  /// [_sendersListPlaintext].
  Future<String?> _draftPlaintext(Nip01Event event, Account account) async {
    final pubkey = account.pubkey;
    final stored = await _drafts.getDecryption(
      event.id,
      recipientPubkey: pubkey,
    );
    if (stored?.plaintext case final plaintext?) return plaintext;
    if (stored != null && !_worthDecrypting(stored.failure, stored.attempts)) {
      return null;
    }
    if (!account.signer.canSign()) return null;

    try {
      final plaintext = await account.signer.decryptNip44(
        ciphertext: event.content,
        senderPubKey: pubkey,
      );
      if (plaintext == null) {
        throw NostrMailException('Cannot decrypt the draft');
      }
      await _drafts.saveDecryption(
        eventId: event.id,
        recipientPubkey: pubkey,
        plaintext: plaintext,
      );
      return plaintext;
    } on SignerRequestCancelledException {
      rethrow;
    } catch (error) {
      await _drafts.recordFailure(
        eventId: event.id,
        recipientPubkey: pubkey,
        failure: _decryptionFailure(error),
      );
      return null;
    }
  }

  /// Whether a payload whose last decryption ended in [failure], after
  /// [attempts] tries, is worth another one.
  static bool _worthDecrypting(String? failure, int attempts) =>
      failure != GiftWrapFailure.permanent.name &&
      !(failure == GiftWrapFailure.signer.name &&
          attempts >= maxSignerAttempts);

  void _emitVerdicts(Map<String, SenderVerdict?> changes, int createdAt) {
    if (changes.isNotEmpty) {
      downloadHeldBack(senderKeys: changes.keys).ignore();
    }
    final timestamp = DateTime.fromMillisecondsSinceEpoch(createdAt * 1000);
    changes.forEach(
      (senderKey, verdict) => _bus.emit(
        SenderVerdictChanged(
          senderKey: senderKey,
          verdict: verdict,
          timestamp: timestamp,
        ),
      ),
    );
  }

  /// A label published in clear, as versions before gift-wrapped labels did.
  Future<void> onLabelAddition(Nip01Event event) => _applyLabel(event);

  /// A label that arrived in a gift wrap, without a seal. Anyone can address
  /// a wrap to this account and ndk checks nothing inside it, so the label
  /// must carry the account's own valid signature.
  Future<bool> _applyWrappedLabel(Nip01Event label, String wrapId) async {
    if (label.kind != labelKind) return false;
    if (!await _ndk.config.eventVerifier.verify(label)) return false;
    return _applyLabel(label, wrapId: wrapId);
  }

  /// Records [event] as one of the events carrying its label, and reports
  /// whether it is a label of the active account that still stands.
  Future<bool> _applyLabel(Nip01Event event, {String? wrapId}) async {
    final pubkey = _pubkey;
    if (pubkey == null) return false;

    // A label event must be authored by the active account — labels are
    // published by the account that owns them, so a label whose author
    // differs from the active pubkey belongs to someone else.
    if (event.pubKey != pubkey) return false;

    // Skip events the user has deleted: relays that don't honor NIP-09
    // and NDK's in-memory cache can both re-serve these. A wrapped label is
    // deleted by its wrap.
    if (await _tombstones.contains(
      wrapId ?? event.id,
      recipientPubkey: pubkey,
    )) {
      return false;
    }

    final namespaceTag = event.tags.firstWhere(
      (t) => t.isNotEmpty && t[0] == 'L' && t[1] == labelNamespace,
      orElse: () => [],
    );
    if (namespaceTag.isEmpty) return false;

    final labelTag = event.tags.firstWhere(
      (t) => t.length >= 3 && t[0] == 'l' && t[2] == labelNamespace,
      orElse: () => [],
    );
    if (labelTag.isEmpty) return false;
    final label = labelTag[1];

    final emailTag = event.tags.firstWhere(
      (t) => t.isNotEmpty && t[0] == 'e',
      orElse: () => [],
    );
    if (emailTag.isEmpty) return false;
    final emailId = emailTag[1];
    final prevFolder = event.getFirstTag('prev-folder');

    if (await _labels.hasLabelEvent(event.id, recipientPubkey: pubkey)) {
      return true;
    }
    final alreadyApplied = await _labels.hasLabel(
      emailId,
      label,
      recipientPubkey: pubkey,
    );

    await _labels.saveLabel(
      emailId: emailId,
      label: label,
      labelEventId: event.id,
      wrapId: wrapId,
      timestamp: event.createdAt,
      recipientPubkey: pubkey,
      prevFolder: prevFolder,
    );

    if (alreadyApplied) return true;
    _bus.emit(
      LabelAdded(
        emailId: emailId,
        label: label,
        labelEventId: event.id,
        timestamp: DateTime.fromMillisecondsSinceEpoch(event.createdAt * 1000),
      ),
    );
    return true;
  }

  // ── Gift wrap helpers ───────────────────────────────────────────────────

  /// `ndk.giftWrap`, used before 10.0.0, kept a plaintext of each wrap and
  /// seal it opened in the NDK cache, which nothing reads any more.
  Future<void> _forgetNdkDecryptions(
    String wrapId,
    UnwrappedGiftWrap unwrapped,
    String viewer,
  ) async {
    final cache = _ndk.config.cache;
    final seal = unwrapped.seal;
    await Future.wait([
      for (final id in [wrapId, if (seal != null) seal.id])
        cache.removeDecryptedEventPayloadRecord(
          eventId: id,
          viewerPubKey: viewer,
        ),
    ]);
  }

  /// A wrap is dispatched on the kind of what it carries: a seal holds an
  /// email, anything else was wrapped as is, as a label is.
  Future<UnwrappedGiftWrap?> _unwrapGiftWrap(
    Nip01Event giftWrapEvent,
    String recipientPubkey,
  ) async {
    final signer = _ndk.accounts.accounts[recipientPubkey]?.signer;
    if (signer == null) return null;
    try {
      return await unwrapGiftWrap(
        giftWrapEvent,
        signer: signer,
        verifier: _ndk.config.eventVerifier,
      );
    } on SignerRequestCancelledException {
      rethrow;
    } catch (error) {
      await _giftWraps.recordFailure(
        giftWrapId: giftWrapEvent.id,
        failure: _decryptionFailure(error),
      );
      return null;
    }
  }

  /// A decryption that failed on a key we hold will fail the same way forever.
  /// A remote signer's answer says nothing: NIP-46 carries no error taxonomy,
  /// so a user refusing and a bunker unable to decrypt arrive identically.
  GiftWrapFailure _decryptionFailure(Object error) {
    if (error is FormatException) return GiftWrapFailure.permanent;
    return _ndk.accounts.getLoggedAccount()?.type == AccountType.privateKey
        ? GiftWrapFailure.permanent
        : GiftWrapFailure.signer;
  }
}

/// [envelope] still without its body, with what [error] taught of its size.
Email _heldBack(Email envelope, BlobTooLargeException error) => Email(
  id: envelope.id,
  senderPubkey: envelope.senderPubkey,
  recipientPubkey: envelope.recipientPubkey,
  lightMimeText: envelope.lightMimeText,
  attachmentRefs: envelope.attachmentRefs,
  blossomHash: envelope.blossomHash,
  decryptionKey: envelope.decryptionKey,
  decryptionNonce: envelope.decryptionNonce,
  createdAt: envelope.createdAt,
  isPublic: envelope.isPublic,
  isBridged: envelope.isBridged,
  mailFrom: envelope.mailFrom,
  blobSize: error.size,
  isDownloaded: false,
);
