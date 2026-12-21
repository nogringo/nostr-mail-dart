import 'dart:async';

import 'package:blossom_cache/blossom_cache.dart';
import 'package:blossom_upload_queue_shim_for_ndk/blossom_upload_queue_shim_for_ndk.dart';
import 'package:blossom_upload_queue_shim_for_ndk/sembast_store.dart';
import 'package:broadcast_queue_shim_for_ndk/broadcast_queue_shim_for_ndk.dart';
import 'package:dostr_nip05/dostr_nip05.dart';
import 'package:enough_mail_plus/enough_mail.dart' hide MailEvent;
import 'package:ndk/ndk.dart';
import 'package:nostr_event_scheduler/nostr_event_scheduler.dart';
import 'package:rxdart/rxdart.dart';
import 'package:sembast/sembast.dart' hide Filter;
import 'package:sync_engine_shim_for_ndk/sync_engine_shim_for_ndk.dart';

import 'dart:typed_data';

import 'client/backup_manager.dart';
import 'client/delivery_manager.dart';
import 'client/draft_manager.dart';
import 'client/email_sender.dart';
import 'client/event_bus.dart';
import 'client/label_manager.dart';
import 'client/sender_manager.dart';
import 'client/settings_manager.dart';
import 'client/signature_image_manager.dart';
import 'client/mail_sync.dart';
import 'client/watch_manager.dart';
import 'client/relay_resolver.dart';
import 'client/request_auth.dart';
import 'client/schedule_manager.dart';
import 'constants.dart';
import 'exceptions.dart';
import 'models/attachment_ref.dart';
import 'models/download_limits.dart';
import 'models/draft.dart';
import 'models/email_delivery.dart';
import 'models/email.dart';
import 'models/email_summary.dart';
import 'models/gift_wrap_state.dart';
import 'models/inline_signature.dart';
import 'models/mail_backup.dart';
import 'models/mail_entry.dart';
import 'models/mail_event.dart';
import 'models/ndk_data_response.dart';
import 'models/paginated_result.dart';
import 'models/private_settings.dart';
import 'models/public_settings.dart';
import 'models/recipient.dart';
import 'models/scheduled_email.dart';
import 'models/sender_verdict.dart';
import 'models/signature.dart';

import 'storage/database.dart';
import 'storage/delivery_repository.dart';
import 'storage/draft_repository.dart';
import 'storage/email_repository.dart';
import 'storage/gift_wrap_repository.dart';
import 'storage/label_repository.dart';
import 'storage/legacy_sembast_cleanup.dart';
import 'storage/sender_repository.dart';
import 'storage/settings_repository.dart';
import 'storage/tombstone_repository.dart';
import 'storage/models/email_query.dart';
import 'storage/models/email_record.dart';
import 'utils/attachment_extractor.dart';
import 'utils/blob_fetcher.dart';
import 'utils/delete_blob.dart';
import 'utils/release_blobs.dart';
import 'utils/email_mime_text.dart';
import 'utils/forget_gift_wraps.dart';

/// Main entry-point for the nostr_mail SDK.
///
/// This is a thin façade that delegates to specialized internal managers.
/// The public API surface is kept fully backward-compatible.
class NostrMailClient {
  final Ndk _ndk;
  final EmailRepository _emailRepo;
  final LabelRepository _labelRepo;
  final GiftWrapRepository _giftWrapRepo;
  final SettingsRepository _settingsRepo;
  final TombstoneRepository _tombstoneRepo;
  final SenderRepository _senderRepo;
  final DraftRepository _draftRepo;
  final DeliveryRepository _deliveryRepo;
  final EventBus _bus;
  final EmailSender _sender;
  final DeliveryManager _deliveries;
  final LabelManager _labels;
  final SenderManager _senders;
  final SettingsManager _settings;
  final SignatureImageManager _signatureImages;
  final MailSync _sync;
  final WatchManager _watch;
  final ScheduleManager _schedule;
  final DraftManager _drafts;
  final BackupManager _backup;

  /// Direct access to the offline broadcast queue. Use this to surface
  /// pending broadcasts in the UI (`watchPending()`), inspect history
  /// (`listAll()`), or force a retry pass (`retryNow()`).
  ///
  /// Every event the SDK enqueues is attributed to the sending account, so a
  /// shared queue can be filtered or cleared per account. Gift wraps are
  /// attributed to the sender, not to their ephemeral event pubkey.
  ///
  /// When the client was constructed without an explicit queue, it owns
  /// this instance and disposes it as part of [dispose]. When you pass
  /// your own queue to [create], its lifecycle is yours to manage.
  final OfflineBroadcast broadcastQueue;
  final bool _ownsBroadcastQueue;

  /// Direct access to the offline Blossom upload queue. Use this to surface
  /// pending blob uploads in the UI (`watchPending()`), inspect history
  /// (`listAll()`), or force a retry pass (`retryNow()`).
  ///
  /// When the client was constructed without an explicit queue, it owns
  /// this instance and disposes it as part of [dispose]. When you pass
  /// your own queue to [create], its lifecycle is yours to manage.
  final OfflineBlossomUpload blossomUploadQueue;
  final bool _ownsBlossomUploadQueue;

  final Nip05Resolver _nip05Resolver;
  final bool _ownsNip05Resolver;

  final RelayResolver _relayResolver;

  final BlossomCache _blossomCache;

  final List<String>? _defaultBlossomServers;

  final Map<String, String>? nip05Overrides;

  /// Build a [NostrMailClient]. This is the only supported entry point.
  ///
  /// [database] is the mail store, a drift database the caller opens
  /// (`NativeDatabase` on native, `WasmDatabase.open(...).resolvedExecutor` on
  /// web) and closes after [dispose]. A schema bump drops and rebuilds its
  /// computed tables from the NDK cache when it is opened, without network and
  /// without a signer: the NIP-44 output a wrap already yielded is kept.
  ///
  /// [db] is the sembast database shared with the broadcast queue, the
  /// Blossom upload queue, the event scheduler and the sync engine. Versions
  /// before 3.0.0 kept the mail store in it too; [create] drops those stores.
  ///
  /// [syncEngine] keeps the NDK cache filled with everything the account needs
  /// (`sync_engine_shim_for_ndk`), and revisits it every `maxStaleness` of its
  /// own accord, so nothing has to poll this client. It is the caller's:
  /// [create] starts it, which is idempotent, but never stops nor disposes it.
  /// Stop it when the app goes to the background, and share it with the other
  /// SDKs reading the same relays. The requests name the account's relay
  /// lists, which the engine looks up on its `discoveryRelays`: give it the
  /// same [indexerRelays].
  ///
  /// [indexerRelays] are where every NIP-65 (kind 10002) is looked up, and
  /// every other list is looked up on the write relays that NIP-65 names. The
  /// logged account must have a NIP-65 there: its other lists are found
  /// through it, and it receives on its read relays when it has no DM relay
  /// list.
  ///
  /// [defaultNip65Relays] stand in for the NIP-65 write relays of an account
  /// that publishes none. Nothing stands in for where an account receives: its
  /// DM relays (kind 10050), else its NIP-65 read relays. A send to an account
  /// with neither throws [UnreachableRecipientsException].
  ///
  /// Pass [broadcastQueue] to share a single queue across SDKs, tune its
  /// parameters, or inject a custom one in tests. When you provide your own
  /// queue, you also own its lifecycle: call `.start()` yourself before
  /// `create()` (or before the first send), `.dispose()` when you no longer
  /// need it, and clear it yourself on logout (see [clearLocalAccountData]).
  /// It must be able to resolve relay lists, so build it with
  /// `OfflineBroadcast.withNdk` or give it a `relayListFn`: labels, private
  /// settings and deletions name the account's NIP-65 or DM relays rather than
  /// URLs, so the queue looks them up itself instead of holding the call.
  /// When [broadcastQueue] is null, the client instantiates and starts an
  /// internal `OfflineBroadcast.withNdk(ndk, db: db)` that looks the lists up
  /// on [indexerRelays], and `NostrMailClient.dispose()` disposes it.
  ///
  /// [blossomCache] is the local blob store that holds the encrypted bytes
  /// of large emails until every Blossom server has acked the upload. The
  /// caller picks the backend that matches their platform
  /// (`IdbBlossomCache.open(factory: idbFactoryBrowser)` on web,
  /// `idbFactorySembastIo` on native, `newIdbFactoryMemory()` in tests).
  /// The SDK does not own this cache: it will not be closed by [dispose].
  ///
  /// Pass [blossomUploadQueue] to share an upload queue across SDKs, tune
  /// its parameters, or inject a custom one in tests. Same lifecycle rules
  /// as [broadcastQueue]: when you provide it, you own it; when null, the
  /// client instantiates and starts an internal
  /// `OfflineBlossomUpload.withNdk(ndk, cache: blossomCache, db: db)` and
  /// disposes it as part of [dispose].
  ///
  /// [nip05Resolver] finds the `_smtp@<domain>` bridge of a send to an SMTP
  /// recipient. Pass the app's own to share its cache; it stays yours to
  /// close. When null, the client makes one and closes it in [dispose].
  ///
  /// [downloadLimits] holds back the Blossom body of a received email larger
  /// than its sender's verdict allows, see [setDownloadLimits].
  static Future<NostrMailClient> create({
    required Ndk ndk,
    required NostrMailDatabase database,
    required Database db,
    required BlossomCache blossomCache,
    required SyncEngine syncEngine,
    List<String> indexerRelays = defaultIndexerRelays,
    List<String>? defaultNip65Relays,
    List<String>? defaultBlossomServers,
    Map<String, String>? nip05Overrides,
    Nip05Resolver? nip05Resolver,
    OfflineBroadcast? broadcastQueue,
    OfflineBlossomUpload? blossomUploadQueue,
    String? schedulerDvm,
    List<String>? schedulerDvmReadRelays,
    DownloadLimits downloadLimits = DownloadLimits.unlimited,
  }) async {
    await dropLegacySembastStores(db);
    final rebuildOwed = await database.openAndReportDrop();
    syncEngine.start();
    final emailRepo = EmailRepository(database);
    final labelRepo = LabelRepository(database);
    final giftWrapRepo = GiftWrapRepository(database);
    final settingsRepo = SettingsRepository(database);
    final tombstoneRepo = TombstoneRepository(database);
    final senderRepo = SenderRepository(database);
    final draftRepo = DraftRepository(database);
    final deliveryRepo = DeliveryRepository(database);
    final bus = EventBus();

    final relayResolver = RelayResolver(
      ndk,
      indexerRelays: indexerRelays,
      defaultNip65Relays: defaultNip65Relays,
    );
    final OfflineBroadcast queue;
    final bool ownsQueue;
    if (broadcastQueue != null) {
      queue = broadcastQueue;
      ownsQueue = false;
    } else {
      queue = OfflineBroadcast.withNdk(
        ndk,
        db: db,
        relayListDiscoveryRelays: indexerRelays,
      );
      queue.start();
      ownsQueue = true;
    }

    final OfflineBlossomUpload blossomQueue;
    final bool ownsBlossomQueue;
    if (blossomUploadQueue != null) {
      blossomQueue = blossomUploadQueue;
      ownsBlossomQueue = false;
    } else {
      blossomQueue = OfflineBlossomUpload.withNdk(
        ndk,
        cache: blossomCache,
        store: SembastUploadQueueStore(db),
        serverListDiscoveryRelays: indexerRelays,
      );
      blossomQueue.start();
      ownsBlossomQueue = true;
    }

    final nip05 = nip05Resolver ?? Nip05Resolver();

    final settingsManager = SettingsManager(
      ndk,
      settingsRepo,
      relayResolver,
      queue,
    );
    final mailSync = MailSync(
      ndk,
      syncEngine,
      emailRepo,
      labelRepo,
      giftWrapRepo,
      tombstoneRepo,
      senderRepo,
      draftRepo,
      bus,
      relayResolver,
      defaultBlossomServers: defaultBlossomServers,
      blossomCache: blossomCache,
      downloadLimits: downloadLimits,
    );

    // Prime the in-memory settings cache from local storage so the sync
    // read `cachedPrivateSettings()` is ready right after `create()` returns.
    // Without this, callers observe `null` until the first async local read,
    // which races with auth-state listeners that fire before this client
    // is constructed.
    if (ndk.accounts.isLoggedIn) {
      await settingsManager.getLocalPrivateSettings();
    }

    // Declaring is what makes the engine keep this account's mail available
    // and revisit it, so it happens here rather than on a first call the
    // caller has to remember. The relay lookups it needs are not worth
    // delaying `create()` for: the engine walks on once they land.
    if (rebuildOwed) mailSync.oweRebuild();
    mailSync.followActiveAccount();
    mailSync.declare().ignore();

    final emailSender = EmailSender(
      ndk,
      settingsManager,
      relayResolver,
      queue,
      blossomQueue,
      blossomCache,
      emailRepo,
      giftWrapRepo,
      deliveryRepo,
      bus,
      nip05,
      defaultBlossomServers: defaultBlossomServers,
      nip05Overrides: nip05Overrides,
    );

    final scheduleManager = ScheduleManager(
      ndk,
      EventScheduler(
        ndk: ndk,
        broadcast: queue,
        syncEngine: syncEngine,
        db: db,
      ),
      emailSender,
      blossomCache,
      defaultDvm: schedulerDvm,
      defaultDvmReadRelays: schedulerDvmReadRelays,
      defaultBlossomServers: defaultBlossomServers,
    );

    return NostrMailClient._internal(
      ndk: ndk,
      emailRepo: emailRepo,
      labelRepo: labelRepo,
      giftWrapRepo: giftWrapRepo,
      settingsRepo: settingsRepo,
      tombstoneRepo: tombstoneRepo,
      senderRepo: senderRepo,
      draftRepo: draftRepo,
      deliveryRepo: deliveryRepo,
      bus: bus,
      blossomCache: blossomCache,
      defaultBlossomServers: defaultBlossomServers,
      sender: emailSender,
      deliveries: DeliveryManager(
        ndk,
        deliveryRepo,
        relayResolver,
        queue,
        blossomQueue,
        defaultBlossomServers: defaultBlossomServers,
      ),
      schedule: scheduleManager,
      drafts: DraftManager(
        ndk,
        draftRepo,
        emailSender,
        relayResolver,
        queue,
        blossomCache,
        defaultBlossomServers: defaultBlossomServers,
      ),
      labels: LabelManager(
        ndk,
        labelRepo,
        emailRepo,
        giftWrapRepo,
        tombstoneRepo,
        relayResolver,
        bus,
        queue,
      ),
      senders: SenderManager(ndk, senderRepo, relayResolver, bus, queue),
      settings: settingsManager,
      signatureImages: SignatureImageManager(
        ndk,
        settingsManager,
        blossomQueue,
        blossomCache,
        defaultBlossomServers: defaultBlossomServers,
      ),
      sync: mailSync,
      backup: BackupManager(
        ndk,
        mailSync,
        settingsManager,
        emailRepo,
        draftRepo,
        giftWrapRepo,
        blossomCache,
        defaultBlossomServers: defaultBlossomServers,
      ),
      watch: WatchManager(ndk, mailSync, bus, relayResolver),
      broadcastQueue: queue,
      ownsBroadcastQueue: ownsQueue,
      blossomUploadQueue: blossomQueue,
      ownsBlossomUploadQueue: ownsBlossomQueue,
      nip05Resolver: nip05,
      ownsNip05Resolver: nip05Resolver == null,
      relayResolver: relayResolver,
      nip05Overrides: nip05Overrides,
    );
  }

  NostrMailClient._internal({
    required this._ndk,
    required this._emailRepo,
    required this._labelRepo,
    required this._giftWrapRepo,
    required this._settingsRepo,
    required this._tombstoneRepo,
    required this._senderRepo,
    required this._draftRepo,
    required this._deliveryRepo,
    required this._bus,
    required this._blossomCache,
    required this._sender,
    required this._deliveries,
    required this._labels,
    required this._senders,
    required this._settings,
    required this._signatureImages,
    required this._sync,
    required this._backup,
    required this._watch,
    required this._schedule,
    required this._drafts,
    required this.broadcastQueue,
    required this._ownsBroadcastQueue,
    required this.blossomUploadQueue,
    required this._ownsBlossomUploadQueue,
    required this._nip05Resolver,
    required this._ownsNip05Resolver,
    required this._relayResolver,
    this._defaultBlossomServers,
    this.nip05Overrides,
  });

  // ── Reading ─────────────────────────────────────────────────────────────

  String _requirePubkey() {
    final pk = _ndk.accounts.getPublicKey();
    if (pk == null) {
      throw NostrMailException('No account configured in ndk');
    }
    return pk;
  }

  Future<List<Email>> getEmails({int? limit, int? offset}) async {
    final result = await _emailRepo.query(
      EmailQuery(
        recipientPubkey: _requirePubkey(),
        limit: limit,
        offset: offset,
      ),
    );
    return result.items.map((r) => r.toEmail()).toList();
  }

  /// List rows for a mailbox, without reading or parsing any MIME.
  ///
  /// This is what a message list should call. [getInboxEmails] and friends
  /// return full [Email] objects, each holding the message body and, once
  /// [Email.mime] is read, its parsed part tree: fine for one open email,
  /// far too much for a screenful of rows.
  ///
  /// [folder] is `'inbox'`, `'sent'`, `'trash'`, `'archive'`, `'spam'`,
  /// `'requests'`, the id of a user folder, or null to span every folder.
  /// [tag] is the id of a user tag, whose listing leaves out trash, spam and
  /// requests. Pass [limit] and
  /// [offset] to page: without
  /// [limit] the whole mailbox is returned. [search] matches the same indexed
  /// text as [search].
  ///
  /// To list what one sender sent, pass the row's [EmailSummary.senderKey] as
  /// [senderKey]: it tells apart the senders behind one bridge, whose emails
  /// all carry the bridge's pubkey. [fromAddress] alone would let anyone claim
  /// that address.
  ///
  /// The result carries the matching `total` and a `hasMore`, so an endless
  /// list knows when to stop asking. Load the full message with [getEmail]
  /// when the user opens a row.
  Future<PaginatedResult<EmailSummary>> getSummaries({
    String? folder,
    String? tag,
    bool? isRead,
    bool? isStarred,
    bool? hasAttachments,
    String? senderPubkey,
    String? senderKey,
    String? fromAddress,
    String? search,
    int? limit,
    int? offset,
  }) {
    return _emailRepo.querySummaries(
      EmailQuery(
        recipientPubkey: _requirePubkey(),
        folder: folder,
        tag: tag,
        isRead: isRead,
        isStarred: isStarred,
        hasAttachments: hasAttachments,
        senderPubkey: senderPubkey,
        senderKey: senderKey,
        fromAddress: fromAddress,
        search: search,
        limit: limit,
        offset: offset,
      ),
    );
  }

  /// The row of one email, with the folder and tags [getEmail] leaves out.
  Future<EmailSummary?> getSummary(String id) =>
      _emailRepo.getSummary(id, recipientPubkey: _requirePubkey());

  Future<Email?> getEmail(String id) async {
    final record = await _emailRepo.getById(
      id,
      recipientPubkey: _requirePubkey(),
    );
    return record?.toEmail();
  }

  /// Open an email from a Nostr event reference.
  ///
  /// [eventId] can point either to a public email event (kind 1301) or to the
  /// outer NIP-59 gift wrap event (kind 1059). The method checks local storage
  /// first, then fetches the referenced event from the client's DM/write relays
  /// plus any relay hints provided in [relays].
  ///
  /// Returns `null` when the event is not found, is not an email, is not
  /// addressed to the active account, or cannot be decrypted.
  Future<Email?> openEmail({
    required String eventId,
    List<String> relays = const [],
  }) async {
    final pubkey = _requirePubkey();

    final localEmail = await _emailRepo.getById(
      eventId,
      recipientPubkey: pubkey,
    );
    if (localEmail != null) return localEmail.toEmail();

    final localGiftWrapEmail = await _getEmailByGiftWrapId(eventId, pubkey);
    if (localGiftWrapEmail != null) return localGiftWrapEmail;

    final effectiveRelays = await _openEmailRelays(relays, pubkey);
    if (effectiveRelays.isEmpty) return null;

    final events = await _ndk.requests
        .query(
          filter: Filter(ids: [eventId], limit: 1),
          explicitRelays: effectiveRelays,
          auth: authFor(_ndk, pubkey),
        )
        .future;

    Nip01Event? event;
    for (final candidate in events) {
      if (candidate.id == eventId) {
        event = candidate;
        break;
      }
    }
    if (event == null) return null;

    if (event.kind == giftWrapKind) {
      await _sync.onGiftWrap(event);
      return _getEmailByGiftWrapId(eventId, pubkey);
    }

    if (event.kind == emailKind) {
      await _sync.onPublicEmail(event);
      return getEmail(eventId);
    }

    return null;
  }

  Future<Email?> _getEmailByGiftWrapId(String giftWrapId, String pubkey) async {
    var record = await _giftWrapRepo.getByIdForRecipient(
      giftWrapId,
      recipientPubkey: pubkey,
    );
    if (record == null) return null;

    // The rumor id can be known while the email is not: a wrap stops at the
    // seal when the Blossom body behind it is out of reach.
    var email = await _emailForGiftWrap(record, pubkey);
    if (email == null && record['stage'] != GiftWrapStage.stored.name) {
      await _sync.retry(giftWrapId);
      record = await _giftWrapRepo.getByIdForRecipient(
        giftWrapId,
        recipientPubkey: pubkey,
      );
      email = record == null ? null : await _emailForGiftWrap(record, pubkey);
    }

    return email?.toEmail();
  }

  Future<EmailRecord?> _emailForGiftWrap(
    Map<String, dynamic> record,
    String pubkey,
  ) async {
    final rumorId = record['rumorId'] as String?;
    if (rumorId == null) return null;
    return _emailRepo.getById(rumorId, recipientPubkey: pubkey);
  }

  Future<List<String>> _openEmailRelays(
    List<String> relays,
    String pubkey,
  ) async {
    final (dmRelays, writeRelays, readRelays) = await (
      _relayResolver.getDmRelays(pubkey),
      _relayResolver.getWriteRelays(pubkey),
      _relayResolver.getReadRelays(pubkey),
    ).wait;

    return {...dmRelays, ...writeRelays, ...readRelays, ...relays}.toList();
  }

  Future<List<Email>> search(String query, {int? limit, int? offset}) async {
    final result = await _emailRepo.query(
      EmailQuery(
        recipientPubkey: _requirePubkey(),
        search: query,
        limit: limit,
        offset: offset,
      ),
    );
    return result.items.map((r) => r.toEmail()).toList();
  }

  Future<List<Email>> getSentEmails({
    int? limit,
    int? offset,
    bool includeTrashed = false,
    bool includeArchived = false,
  }) async {
    final result = await _emailRepo.query(
      EmailQuery.sent(
        recipientPubkey: _requirePubkey(),
        limit: limit,
        offset: offset,
      ),
    );
    if (includeTrashed && includeArchived) {
      return result.items.map((r) => r.toEmail()).toList();
    }
    return result.items
        .where((r) {
          if (!includeTrashed && r.folder == 'trash') return false;
          if (!includeArchived && r.folder == 'archive') return false;
          return true;
        })
        .map((r) => r.toEmail())
        .toList();
  }

  Future<List<Email>> getInboxEmails({
    int? limit,
    int? offset,
    bool includeTrashed = false,
    bool includeArchived = false,
  }) async {
    final result = await _emailRepo.query(
      EmailQuery.inbox(
        recipientPubkey: _requirePubkey(),
        limit: limit,
        offset: offset,
      ),
    );
    if (includeTrashed && includeArchived) {
      return result.items.map((r) => r.toEmail()).toList();
    }
    return result.items
        .where((r) {
          if (!includeTrashed && r.folder == 'trash') return false;
          if (!includeArchived && r.folder == 'archive') return false;
          return true;
        })
        .map((r) => r.toEmail())
        .toList();
  }

  Future<List<Email>> getTrashedEmails() async {
    final result = await _emailRepo.query(
      EmailQuery.trash(recipientPubkey: _requirePubkey()),
    );
    return result.items.map((r) => r.toEmail()).toList();
  }

  Future<List<Email>> getTrashedEmailsOlderThan(Duration duration) async {
    final pubkey = _requirePubkey();
    final cutoff = DateTime.now().subtract(duration);
    final ids = await _labelRepo.getEmailIdsWithLabelOlderThan(
      'folder:trash',
      cutoff,
      recipientPubkey: pubkey,
    );
    final records = await _emailRepo.getByIds(ids, recipientPubkey: pubkey);
    return records.map((r) => r.toEmail()).toList();
  }

  Future<List<Email>> getArchivedEmails() async {
    final result = await _emailRepo.query(
      EmailQuery.archive(recipientPubkey: _requirePubkey()),
    );
    return result.items.map((r) => r.toEmail()).toList();
  }

  Future<List<Email>> getStarredEmails() async {
    final result = await _emailRepo.query(
      EmailQuery(recipientPubkey: _requirePubkey(), isStarred: true),
    );
    return result.items.map((r) => r.toEmail()).toList();
  }

  // ── Counts ──────────────────────────────────────────────────────────────

  /// Number of unread emails, optionally scoped to a [folder]
  /// (`'inbox'`, `'archive'`, `'sent'`, `'trash'`, a user folder id...) or a
  /// user [tag]. Pass `null` to count across all folders.
  Future<int> getUnreadCount({String? folder, String? tag}) {
    return _emailRepo.count(
      EmailQuery(
        recipientPubkey: _requirePubkey(),
        folder: folder,
        tag: tag,
        isRead: false,
      ),
    );
  }

  /// Reactive stream of [getUnreadCount] for [folder].
  ///
  /// Emits the current value immediately, then re-emits whenever the count
  /// may have changed (new email received, mark as read/unread, folder
  /// change, deletion, verdict on a sender). Ideal for driving a folder badge
  /// with `StreamBuilder`.
  Stream<int> watchUnreadCount({String? folder, String? tag}) =>
      _watchCount(() => getUnreadCount(folder: folder, tag: tag));

  /// How many senders have mail in requests, waiting for a verdict.
  Future<int> getPendingSenderCount() => _emailRepo.countSenderKeys(
    EmailQuery(recipientPubkey: _requirePubkey(), folder: 'requests'),
  );

  /// Reactive stream of [getPendingSenderCount], emitted like
  /// [watchUnreadCount].
  Stream<int> watchPendingSenderCount() => _watchCount(getPendingSenderCount);

  Stream<int> _watchCount(Future<int> Function() read) {
    return Rx.defer(() {
      return Rx.merge<Object?>([
        Stream.value(null),
        _watch.events.debounceTime(const Duration(milliseconds: 50)),
      ]).switchMap((_) => Stream.fromFuture(read())).distinct();
    }, reusable: true);
  }

  // ── NIP-59 Introspection ────────────────────────────────────────────────

  Future<Nip01Event?> getGiftWrap(String emailId) async {
    final pubkey = _ndk.accounts.getPublicKey();
    if (pubkey == null) return null;
    final record = await _giftWrapRepo.getByRumorIdForRecipient(
      emailId,
      recipientPubkey: pubkey,
    );
    if (record == null) return null;
    final event = record['event'];
    if (event != null) return Nip01EventModel.fromJson(event as Map);
    return _ndk.config.cache.loadEvent(record['id'] as String);
  }

  Future<Nip01Event?> getSeal(String emailId) async {
    final pubkey = _ndk.accounts.getPublicKey();
    if (pubkey == null) return null;
    final record = await _giftWrapRepo.getByRumorIdForRecipient(
      emailId,
      recipientPubkey: pubkey,
    );
    if (record == null || record['seal'] == null) return null;
    return Nip01EventModel.fromJson(record['seal'] as Map);
  }

  Future<Nip01Event?> getRumor(String emailId) async {
    final pubkey = _ndk.accounts.getPublicKey();
    if (pubkey == null) return null;
    final record = await _giftWrapRepo.getByRumorIdForRecipient(
      emailId,
      recipientPubkey: pubkey,
    );
    if (record == null || record['rumor'] == null) return null;
    return Nip01EventModel.fromJson(record['rumor'] as Map);
  }

  // ── Attachments and raw MIME ────────────────────────────────────────────

  /// Load the decoded bytes for one of [email]'s attachments.
  ///
  /// Fast path: the bytes live in [BlossomCache] under [AttachmentRef.sha256],
  /// where attachment extraction stored them at sync time.
  ///
  /// Slow path (cache miss, e.g. after LRU eviction): the original full MIME
  /// is reconstructed (decrypted from the source-of-truth Blossom blob, or
  /// read from the local rumor for inline emails) and every attachment is
  /// re-extracted into the cache. The requested bytes are then served from
  /// the cache.
  ///
  /// Returns `null` if the bytes cannot be recovered, e.g. the source-of-
  /// truth blob has been evicted *and* never re-downloaded.
  Future<Uint8List?> getAttachmentBytes(Email email, AttachmentRef ref) async {
    final cached = await _blossomCache.get(ref.sha256);
    if (cached != null) return cached;

    final fullMime = await _reconstructFullMimeText(email);
    if (fullMime == null) return null;

    final mime = MimeMessage.parseFromText(fullMime);
    await extractAttachments(mime: mime, cache: _blossomCache);

    return _blossomCache.get(ref.sha256);
  }

  /// Reconstruct [email]'s original RFC 2822 MIME string with every
  /// attachment body restored.
  ///
  /// Used for `.eml` export, replies that include the full quoted message,
  /// or any consumer flow that needs byte-exact original content. Returns
  /// `null` if the source data is unavailable locally (Blossom blob evicted
  /// without re-download, or inline rumor missing from `gift_wraps`).
  Future<String?> getRawMimeText(Email email) =>
      _reconstructFullMimeText(email);

  /// Convenience over [getRawMimeText] that returns the parsed MIME message.
  Future<MimeMessage?> getRawMime(Email email) async {
    final text = await _reconstructFullMimeText(email);
    if (text == null) return null;
    return MimeMessage.parseFromText(text);
  }

  Future<String?> _reconstructFullMimeText(Email email) => emailMimeText(
    id: email.id,
    recipientPubkey: email.recipientPubkey,
    blossomHash: email.blossomHash,
    decryptionKey: email.decryptionKey,
    decryptionNonce: email.decryptionNonce,
    ndk: _ndk,
    cache: _blossomCache,
    giftWraps: _giftWrapRepo,
    defaultBlossomServers: _defaultBlossomServers,
  );

  // ── Deletion ────────────────────────────────────────────────────────────

  /// Delete emails locally and publish one batched NIP-09 request.
  ///
  /// All [ids] must exist for the active account. The deletion request is
  /// signed before local state is mutated; after signing, local emails,
  /// labels, gift-wrap cache entries and tombstones are updated in batch.
  Future<void> delete(Iterable<String> ids) async {
    final pubkey = _ndk.accounts.getPublicKey();
    if (pubkey == null) {
      throw NostrMailException('No account configured in ndk');
    }

    final uniqueIds = ids.toSet().toList();
    if (uniqueIds.isEmpty) return;

    final emails = await _emailRepo.getByIds(
      uniqueIds,
      recipientPubkey: pubkey,
    );
    if (emails.length != uniqueIds.length) {
      final foundIds = emails.map((e) => e.id).toSet();
      final missingIds = uniqueIds.where((id) => !foundIds.contains(id));
      if (uniqueIds.length == 1) {
        throw NostrMailException('Email not found');
      }
      throw NostrMailException('Emails not found: ${missingIds.join(', ')}');
    }

    final labels = await _labelRepo.getLabelEventsForEmails(
      uniqueIds,
      recipientPubkey: pubkey,
    );

    // A rumor was never published, so the request names the wraps carrying
    // it: NIP-59 has a relay honor a deletion signed by the wrap's p tag. The
    // rumor id stays out, since the sender and every other recipient know it.
    final wrapIdsByRumorId = await _giftWrapRepo.getIdsByRumorIdForRecipient(
      uniqueIds,
      recipientPubkey: pubkey,
    );
    final giftWrapIds = wrapIdsByRumorId.values.expand((ids) => ids).toList();
    // A public email that arrived in the clear is a signed event of its own.
    final signedEmailIds = [
      for (final email in emails)
        if (email.isPublic && !wrapIdsByRumorId.containsKey(email.id)) email.id,
    ];

    final deletionIds = [
      ...signedEmailIds,
      ...labels.map((l) => l.deletionTarget),
      ...giftWrapIds,
    ];
    final targetKinds = {
      if (signedEmailIds.isNotEmpty) emailKind,
      if (giftWrapIds.isNotEmpty) giftWrapKind,
      ...labels.map((l) => l.deletionKind),
    };

    final signed = deletionIds.isEmpty
        ? null
        : await _ndk.accounts.sign(
            Nip01Event(
              pubKey: pubkey,
              kind: deletionRequestKind,
              tags: [
                ...deletionIds.map((id) => ['e', id]),
                ...targetKinds.map((kind) => ['k', kind.toString()]),
              ],
              content: '',
            ),
          );

    // Local-first: remove from local storage immediately, then enqueue the
    // deletion request for durable broadcast. The queue persists the event
    // before any network attempt and retries until every targeted relay has
    // acked.
    await Future.wait([
      _tombstoneRepo.addMany([
        ...uniqueIds,
        ...deletionIds,
      ], recipientPubkey: pubkey),
      _emailRepo.deleteByIds(uniqueIds, recipientPubkey: pubkey),
      _labelRepo.deleteLabelsForEmails(uniqueIds, recipientPubkey: pubkey),
      _giftWrapRepo.removeByRumorIdsForRecipient(
        uniqueIds,
        recipientPubkey: pubkey,
      ),
      forgetGiftWraps(_ndk, deletionIds, recipient: pubkey),
    ]);

    for (final id in uniqueIds) {
      _bus.emit(EmailDeleted(emailId: id));
    }

    final released = await releaseUnusedBlobs(
      {for (final email in emails) ?email.blossomHash},
      pubkey: pubkey,
      emails: _emailRepo,
      cache: _blossomCache,
    );
    _unpinReceivedBlobs(
      {
        for (final email in emails)
          if (email.senderPubkey != pubkey) ?email.blossomHash,
      }.intersection(released),
      pubkey,
    ).ignore();

    if (signed == null) return;
    final targets = <UrlSet>[
      if (targetKinds.contains(giftWrapKind))
        _relayResolver.dmRelaySet([pubkey]),
      if (targetKinds.contains(emailKind) || targetKinds.contains(labelKind))
        _relayResolver.writeRelaySet(pubkey),
    ];
    await broadcastQueue.broadcast(
      signed,
      relaySet: UrlSet.union(targets),
      pubkey: pubkey,
    );
  }

  /// Removes [pubkey]'s pin of the received [hashes] from its own servers
  /// (Blob pinning BUD), where a sender pinned them for it. Best effort and
  /// not retried, like signature images: the servers may be unreachable, and
  /// the key is gone anyway. A sent copy is left alone, since a server that
  /// does not pin may drop the blob for its recipients.
  Future<void> _unpinReceivedBlobs(Set<String> hashes, String pubkey) async {
    if (hashes.isEmpty) return;
    final signer = _ndk.accounts.accounts[pubkey]?.signer;
    if (signer == null || !signer.canSign()) return;
    await deleteBlobs(
      sha256s: hashes,
      servers: await readerBlossomServers(_ndk.config.cache, pubkey),
      signer: signer,
    );
  }

  // ── Repost ──────────────────────────────────────────────────────────────

  Future<void> repost(Nip01Event emailEvent) async {
    final pubkey = _ndk.accounts.getPublicKey();
    if (pubkey == null) {
      throw NostrMailException('No account configured in ndk');
    }

    final writeRelays = await _relayResolver.getWriteRelays(pubkey);

    final tags = <List<String>>[
      ['e', emailEvent.id],
      ['p', emailEvent.pubKey],
      ['k', emailKind.toString()],
      ...writeRelays.map((r) => ['r', r]),
    ];

    final repostEvent = Nip01Event(
      pubKey: pubkey,
      kind: genericRepostKind,
      tags: tags,
      content: Nip01EventModel.fromEntity(emailEvent).toJsonString(),
    );

    final signedRepost = await _ndk.accounts.sign(repostEvent);

    // The repost's `r` tags name the relays it was sent to, so the broadcast
    // targets that very list rather than describing it again.
    final target = UrlSet.explicit(writeRelays);
    await Future.wait([
      broadcastQueue.broadcast(emailEvent, relaySet: target, pubkey: pubkey),
      broadcastQueue.broadcast(signedRepost, relaySet: target, pubkey: pubkey),
    ]);
  }

  // ── Labels ──────────────────────────────────────────────────────────────

  Future<void> addLabel(String emailId, String label) =>
      _labels.addLabel(emailId, label);

  Future<void> removeLabel(String emailId, String label) =>
      _labels.removeLabel(emailId, label);

  Future<List<String>> getLabels(String emailId) => _labels.getLabels(emailId);

  Future<bool> hasLabel(String emailId, String label) =>
      _labels.hasLabel(emailId, label);

  /// Move an email to `'inbox'`, `'sent'`, `'archive'`, `'trash'`, `'spam'`
  /// or a user folder id. Folder labels are exclusive: the previous one goes.
  /// Requests takes no label: it holds what the senders' verdicts leave there.
  Future<void> moveToFolder(String emailId, String folder) =>
      _labels.moveToFolder(emailId, folder);

  /// When the email leaves a user folder, restoring it goes back there.
  Future<void> moveToTrash(String emailId) => _labels.moveToTrash(emailId);
  Future<void> restoreFromTrash(String emailId) =>
      _labels.restoreFromTrash(emailId);
  Future<void> moveToArchive(String emailId) => _labels.moveToArchive(emailId);
  Future<void> restoreFromArchive(String emailId) =>
      _labels.restoreFromArchive(emailId);
  Future<void> markAsRead(String emailId) => _labels.markAsRead(emailId);
  Future<void> markAsUnread(String emailId) => _labels.markAsUnread(emailId);
  Future<void> star(String emailId) => _labels.star(emailId);
  Future<void> unstar(String emailId) => _labels.unstar(emailId);

  Future<void> addTag(String emailId, String tagId) =>
      _labels.addTag(emailId, tagId);

  /// Removes the label only: a tag whose match condition holds the email
  /// keeps it.
  Future<void> removeTag(String emailId, String tagId) =>
      _labels.removeTag(emailId, tagId);

  Future<bool> isTrashed(String emailId) => _labels.isTrashed(emailId);
  Future<bool> isArchived(String emailId) => _labels.isArchived(emailId);
  Future<bool> isRead(String emailId) => _labels.isRead(emailId);
  Future<bool> isStarred(String emailId) => _labels.isStarred(emailId);

  Future<List<String>> getTrashedEmailIds() => _labels.getTrashedEmailIds();
  Future<List<String>> getArchivedEmailIds() => _labels.getArchivedEmailIds();
  Future<List<String>> getStarredEmailIds() => _labels.getStarredEmailIds();
  Future<List<String>> getReadEmailIds() => _labels.getReadEmailIds();

  // ── Senders ─────────────────────────────────────────────────────────────
  //
  // Verdicts on senders, keyed by [EmailSummary.senderKey] and kept in the
  // account's senders list. Received mail with no folder label goes to the
  // inbox when its sender is allowed, to spam when it is blocked, and to
  // requests when it has no verdict.

  /// Accepts [senderKey] from requests, or unblocks it from spam. Applied at
  /// once, and published to the account's write relays.
  Future<void> allowSender(String senderKey) =>
      setSenderVerdicts({senderKey: SenderVerdict.allow});

  /// Refuses [senderKey] from requests, or blocks it. Applied at once, and
  /// published to the account's write relays.
  Future<void> blockSender(String senderKey) =>
      setSenderVerdicts({senderKey: SenderVerdict.block});

  /// Applies a verdict to each sender of [verdicts] at once, allowing some and
  /// blocking others, as when sorting requests. Published as one event, split
  /// only past several hundred senders, so a remote signer is solicited once
  /// for the lot rather than once per sender.
  ///
  /// The bodies held back from these senders that their new limit lets
  /// through are then downloaded in the background.
  Future<void> setSenderVerdicts(Map<String, SenderVerdict> verdicts) async {
    await _senders.setVerdicts(verdicts);
    _sync.downloadHeldBack(senderKeys: verdicts.keys).ignore();
  }

  /// The verdict on [senderKey], null when it has none.
  Future<SenderVerdict?> getSenderVerdict(String senderKey) =>
      _senders.verdictOf(senderKey);

  // ── Watch ───────────────────────────────────────────────────────────────

  Stream<MailEvent> watch() => _watch.watch();
  void stopWatching() => _watch.stopWatching();

  Stream<Email> get onEmail => watch()
      .where((e) => e is EmailReceived)
      .cast<EmailReceived>()
      .map((e) => e.email);

  /// Held-back emails once their body is downloaded.
  Stream<Email> get onDownloaded => watch()
      .where((e) => e is EmailDownloaded)
      .cast<EmailDownloaded>()
      .map((e) => e.email);

  Stream<MailEvent> get onLabel => _watch.onLabel;
  Stream<MailEvent> get onTrash => _watch.onTrash;
  Stream<MailEvent> get onRead => _watch.onRead;
  Stream<MailEvent> get onStarred => _watch.onStarred;

  /// Verdicts changed here or on another device.
  Stream<SenderVerdictChanged> get onSender => _watch.onSender;

  // ── Sync ────────────────────────────────────────────────────────────────

  /// Goes to the relays now, however fresh the coverage is, then rebuilds the
  /// local stores. This is the pull-to-refresh gesture.
  ///
  /// Staying up to date needs no call: the sync engine keeps this account's
  /// requests filled and revisits them on its own, and the client follows
  /// logins and account switches to redraw them.
  Future<void> fetchRecent() => _sync.fetchRecent();

  /// Attempt a gift wrap the sync could not process, whatever state it is in.
  ///
  /// This is the user's own gesture, so it ignores the [maxSignerAttempts]
  /// cap that parks a wrap whose signer keeps answering with an error. It
  /// does not reset the count: if the signer errors again, the wrap stays
  /// parked instead of restarting a round of approval prompts.
  Future<bool> retry(String eventId) => _sync.retry(eventId);

  /// How many gift wraps are still owed work and can still succeed.
  ///
  /// Permanent failures are left out, since anyone can address a malformed
  /// wrap to this account. [getFailedGiftWraps] lists them all.
  Future<int> getFailedCount() => _sync.getFailedCount();

  /// Every gift wrap that has not reached the email store, with the stage it
  /// got to and what stopped it.
  Future<List<FailedGiftWrap>> getFailedGiftWraps() =>
      _sync.getFailedGiftWraps();

  // ── Held-back bodies ────────────────────────────────────────────────────

  /// The limits the sync downloads Blossom bodies under.
  DownloadLimits get downloadLimits => _sync.downloadLimits;

  /// Holds back from now on the Blossom body of a received email larger than
  /// [limits] allows for its sender's verdict. The email is stored without
  /// it, [Email.isDownloaded] false, and lands in its folder like any other.
  ///
  /// The bodies already held back that [limits] lets through are downloaded
  /// before the returned future completes. Those that stay held back are
  /// downloaded by [downloadEmail], by higher limits, or once a verdict on
  /// their sender allows them.
  Future<void> setDownloadLimits(DownloadLimits limits) =>
      _sync.setDownloadLimits(limits);

  /// Downloads the body of email [id] whatever its size, and returns the
  /// email with it. An email already downloaded is returned as it is.
  ///
  /// [watch] then emits [EmailDownloaded]. Throws a [NostrMailException]
  /// when the email does not exist or no Blossom server serves its body.
  Future<Email> downloadEmail(String id) => _sync.download(id);

  // ── Backup ──────────────────────────────────────────────────────────────

  /// A backup of the active account: the events of the NDK cache its mail and
  /// contacts are made of, and the Blossom blobs of its emails and drafts.
  /// A blob missing from the [BlossomCache] is downloaded.
  Future<MailBackup> exportBackup() => _backup.export();

  /// Restores [bytes], a backup of the active account, into the NDK cache and
  /// the [BlossomCache], then rebuilds the mailbox from the cache. Nothing is
  /// published. Contacts reach the cache only: rebuild them with the address
  /// book.
  ///
  /// Throws [InvalidBackupException] for a file that is not a readable
  /// backup, and [BackupAccountMismatchException] for another account's.
  Future<MailBackupRestore> restoreBackup(Uint8List bytes) =>
      _backup.restore(bytes);

  /// The emails of the active account as a ZIP archive of mbox files, one per
  /// folder, for other mail clients. The emails are in clear. An email whose
  /// Blossom blob is not cached is downloaded.
  Future<MailExport> exportMail() => _backup.exportMail();

  // ── Sending ─────────────────────────────────────────────────────────────

  Future<void> send({
    required List<Recipient> to,
    List<Recipient> cc = const [],
    List<Recipient> bcc = const [],
    required String subject,
    required String body,
    MailAddress? from,
    String? htmlBody,
    bool keepCopy = true,
    bool signRumor = false,
    bool isPublic = false,
  }) => _sender.send(
    to: to,
    cc: cc,
    bcc: bcc,
    subject: subject,
    body: body,
    from: from,
    htmlBody: htmlBody,
    keepCopy: keepCopy,
    signRumor: signRumor,
    isPublic: isPublic,
  );

  /// Sends a pre-built MIME message.
  ///
  /// [beforePublish] is called for every fully built outgoing event after its
  /// destination relays are resolved and immediately before it is enqueued.
  Future<void> sendMime(
    MimeMessage message, {
    required List<Recipient> to,
    List<Recipient> cc = const [],
    List<Recipient> bcc = const [],
    bool keepCopy = true,
    bool signRumor = false,
    bool isPublic = false,
    String? mailFrom,
    Future<void> Function(Nip01Event event, List<String> relays)? beforePublish,
  }) => _sender.sendMime(
    message,
    to: to,
    cc: cc,
    bcc: bcc,
    keepCopy: keepCopy,
    signRumor: signRumor,
    isPublic: isPublic,
    mailFrom: mailFrom,
    beforePublish: beforePublish,
  );

  /// The NIP-65 read relays of [pubkey]. A recipient with some can be sent any
  /// email, public or private, whether or not it lists DM relays. Empty when it
  /// publishes no NIP-65, or one without read relays.
  ///
  /// Throws [NetworkRequiredException] when no relay answered the lookup.
  Future<List<String>> getReadRelays(String pubkey) =>
      _relayResolver.getReadRelays(pubkey);

  /// How far the Sent email [emailId] went, recipient by recipient, updated
  /// as the queues retry. Emits null for an email this device did not send.
  ///
  /// A recipient is delivered once one of its relays holds the event and, for
  /// an email sent as a Blossom blob, one of the servers it reads holds the
  /// blob.
  Stream<EmailDelivery?> watchDelivery(String emailId) =>
      _deliveries.watch(emailId, senderPubkey: _requirePubkey());

  /// Pushes again every event and blob of the Sent email [emailId] that some
  /// relay or server still owes, refusals included, and looks again for the
  /// relays of a recipient found with none.
  Future<void> retryDelivery(String emailId) =>
      _deliveries.retry(emailId, senderPubkey: _requirePubkey());

  /// Each recipient of an email the logged account sent from this device that
  /// turned out to list no relay when the queue looked them up after the send,
  /// as the queue settles them while this is listened to.
  Stream<UnreachableDelivery> watchUnreachableDeliveries() => _deliveries
      .watchUnreachable()
      .where((d) => d.senderPubkey == _ndk.accounts.getPublicKey());

  // ── Scheduling ──────────────────────────────────────────────────────────

  /// Schedule an email to be sent at [at] by a Scheduler DVM. Returns the
  /// created [ScheduledEmail]; cancel it with [cancelScheduledEmail].
  ///
  /// Each of [dvmPubkeys] is asked to send the whole email, so one of them
  /// still running at [at] is enough. They publish the same signed events,
  /// which the relays store once. It defaults to the `schedulerDvm` configured
  /// in [create], and throws when there is none. The email is not saved to Sent
  /// now: it lands there through the normal sync once a DVM publishes at [at].
  ///
  /// [dvmReadRelays], or the `schedulerDvmReadRelays` configured in [create],
  /// reach the DVMs whose NIP-65 list cannot be found: self-hosted ones that
  /// are not announced on public relays.
  Future<ScheduledEmail> scheduleEmail({
    required List<Recipient> to,
    List<Recipient> cc = const [],
    List<Recipient> bcc = const [],
    required String subject,
    required String body,
    MailAddress? from,
    String? htmlBody,
    bool keepCopy = true,
    bool signRumor = false,
    bool isPublic = false,
    required DateTime at,
    @Deprecated('Use dvmPubkeys') String? dvmPubkey,
    List<String>? dvmPubkeys,
    List<String>? dvmReadRelays,
  }) => _schedule.scheduleEmail(
    to: to,
    cc: cc,
    bcc: bcc,
    subject: subject,
    body: body,
    from: from,
    htmlBody: htmlBody,
    keepCopy: keepCopy,
    signRumor: signRumor,
    isPublic: isPublic,
    at: at,
    dvmPubkeys: dvmPubkeys ?? (dvmPubkey == null ? null : [dvmPubkey]),
    dvmReadRelays: dvmReadRelays,
  );

  /// Schedule a pre-built [message]. See [scheduleEmail].
  Future<ScheduledEmail> scheduleMime(
    MimeMessage message, {
    required List<Recipient> to,
    List<Recipient> cc = const [],
    List<Recipient> bcc = const [],
    bool keepCopy = true,
    bool signRumor = false,
    bool isPublic = false,
    String? mailFrom,
    required DateTime at,
    @Deprecated('Use dvmPubkeys') String? dvmPubkey,
    List<String>? dvmPubkeys,
    List<String>? dvmReadRelays,
  }) => _schedule.scheduleMime(
    message,
    to: to,
    cc: cc,
    bcc: bcc,
    keepCopy: keepCopy,
    signRumor: signRumor,
    isPublic: isPublic,
    mailFrom: mailFrom,
    at: at,
    dvmPubkeys: dvmPubkeys ?? (dvmPubkey == null ? null : [dvmPubkey]),
    dvmReadRelays: dvmReadRelays,
  );

  /// All scheduled (not-yet-sent) emails, soonest send time first.
  Future<List<ScheduledEmail>> getScheduledEmails() => _schedule.list();

  /// Reactive [getScheduledEmails]: re-emits on schedule, cancel, or DVM
  /// feedback. Call [startScheduling] to receive live DVM feedback and
  /// multi-device updates.
  Stream<List<ScheduledEmail>> watchScheduledEmails() => _schedule.watch();

  /// Cancel a scheduled email by its package id so the DVM never sends it.
  Future<void> cancelScheduledEmail(String packageId) =>
      _schedule.cancel(packageId);

  /// Reconstruct the full editable MIME of a scheduled email so it can be
  /// re-opened in a composer. Unlike [ScheduledEmail], this restores the
  /// complete body and every attachment. Returns null if the package is gone.
  /// Throws when its Blossom blob is neither cached nor downloadable.
  Future<MimeMessage?> getScheduledMime(String packageId) async {
    final text = await _schedule.getPackageMimeText(packageId);
    if (text == null) return null;
    return MimeMessage.parseFromText(text);
  }

  /// Force a one-shot network resync of scheduled emails, cancellations and
  /// DVM status feedback. Updates the local store; [watchScheduledEmails]
  /// re-emits with the result.
  Future<void> resyncScheduledEmails() => _schedule.resync();

  /// Start listening for DVM feedback and multi-device schedule sync. Requires
  /// a logged-in account. Scheduling, listing and cancelling work without it
  /// (local-first); this only adds live status updates. Idempotent.
  Future<void> startScheduling() => _schedule.startListening();

  /// Stop the [startScheduling] subscriptions. Local scheduling still works.
  Future<void> stopScheduling() => _schedule.stopListening();

  // ── Drafts ──────────────────────────────────────────────────────────────

  /// Save [message] as a draft (NIP-37). Pass the [Draft.draftId] of an
  /// existing draft to save over it; without one, a new draft is created.
  /// [mailFrom] is the `mail-from` sending the email would carry.
  ///
  /// Saved locally at once, then published to the account's private relays
  /// (kind 10013), or to its NIP-65 write relays when it has none.
  Future<Draft> saveDraft(
    MimeMessage message, {
    String? draftId,
    String? mailFrom,
  }) => _drafts.save(message, draftId: draftId, mailFrom: mailFrom);

  /// Delete a draft, typically once its email is sent or scheduled.
  Future<void> deleteDraft(String draftId) => _drafts.delete(draftId);

  /// The drafts of the logged account, most recently saved first.
  ///
  /// [pubkey] reads another account known to this device without switching
  /// to it: only its drafts synced while it was the active account, since
  /// the sync follows the active account alone.
  Future<List<Draft>> getDrafts({String? pubkey}) =>
      _drafts.list(pubkey: pubkey);

  /// Reactive [getDrafts]: re-emits on every save or delete, from this device
  /// or, once synced, from another.
  Stream<List<Draft>> watchDrafts({String? pubkey}) =>
      _drafts.watch(pubkey: pubkey);

  /// The complete MIME of a draft, body and attachments included, to re-open
  /// it in a composer. Returns null if the draft is gone. Throws when its
  /// Blossom blob is neither cached nor downloadable. [pubkey] as for
  /// [getDrafts].
  Future<MimeMessage?> getDraftMime(String draftId, {String? pubkey}) async {
    final text = await _drafts.getMimeText(draftId, pubkey: pubkey);
    if (text == null) return null;
    return MimeMessage.parseFromText(text);
  }

  // ── Private Settings ────────────────────────────────────────────────────

  PrivateSettings? cachedPrivateSettings({String? pubkey}) =>
      _settings.cachedPrivateSettings(pubkey: pubkey);

  Future<PrivateSettings?> getLocalPrivateSettings({String? pubkey}) =>
      _settings.getLocalPrivateSettings(pubkey: pubkey);

  Future<PrivateSettings?> fetchPrivateSettings({String? pubkey}) =>
      _settings.fetchPrivateSettings(pubkey: pubkey);

  NdkDataResponse<PrivateSettings> getPrivateSettings({
    String? pubkey,
    Duration? timeout,
  }) => _settings.getPrivateSettings(pubkey: pubkey, timeout: timeout);

  Future<void> setPrivateSettings(PrivateSettings settings, {String? pubkey}) =>
      _settings.setPrivateSettings(settings, pubkey: pubkey);

  Future<void> updatePrivateSettings({
    String? signature,
    List<String>? bridges,
    List<MailAddress>? identities,
    List<MailEntry>? folders,
    List<MailEntry>? tags,
    bool clearSignature = false,
    bool clearBridges = false,
    bool clearIdentities = false,
    bool clearFolders = false,
    bool clearTags = false,
    String? pubkey,
  }) => _settings.updatePrivateSettings(
    signature: signature,
    bridges: bridges,
    identities: identities,
    folders: folders,
    tags: tags,
    clearSignature: clearSignature,
    clearBridges: clearBridges,
    clearIdentities: clearIdentities,
    clearFolders: clearFolders,
    clearTags: clearTags,
    pubkey: pubkey,
  );

  // ── Public Settings ─────────────────────────────────────────────────────

  /// What [pubkey], any account, publishes for others to read. Null when it
  /// publishes nothing. When no relay answers, the copy kept from an earlier
  /// lookup, else throws [NetworkRequiredException].
  Future<PublicSettings?> fetchPublicSettings(String pubkey) =>
      _settings.fetchPublicSettings(pubkey);

  /// Publishes the given fields and keeps the others as they are. It reads the
  /// current settings first, so it throws like [fetchPublicSettings] rather
  /// than erase what it could not read. [pubkey] defaults to the logged
  /// account.
  ///
  /// [preferNostr] asks to receive over Nostr the emails sent to the NIP-05
  /// addresses of the account, see [resolveRecipient].
  Future<void> updatePublicSettings({bool? preferNostr, String? pubkey}) =>
      _settings.updatePublicSettings(preferNostr: preferNostr, pubkey: pubkey);

  // ── Signatures ──────────────────────────────────────────────────────────
  //
  // Stored in the private settings of the logged account. Pick the one an
  // email takes with [PrivateSettings.signatureFor]: nothing is inserted on
  // send.

  /// Throws [NostrMailException] when [name] is empty after trimming, longer
  /// than 64 characters, or already taken case-insensitively.
  ///
  /// Once [PrivateSettings.signatures] exists, the plain text
  /// [PrivateSettings.signature] no longer applies.
  Future<Signature> createSignature(String name, {required String html}) =>
      _settings.createSignature(name, html: html);

  Future<Signature> updateSignature(String id, {String? name, String? html}) =>
      _settings.updateSignature(id, name: name, html: html);

  /// A choice still naming [id] gives no signature.
  Future<void> deleteSignature(String id) => _settings.deleteSignature(id);

  /// The choice of every identity without its own, field by field. Null
  /// removes it.
  Future<void> setDefaultSignature(SignatureChoice? choice) =>
      _settings.setDefaultSignature(choice);

  /// The choice of [identity], an entry of [PrivateSettings.identities]. Null
  /// removes it, falling back to the default choice.
  Future<void> setIdentitySignature(
    MailAddress identity,
    SignatureChoice? choice,
  ) => _settings.setIdentitySignature(identity, choice);

  /// Replaces [identity] in [PrivateSettings.identities] with [to], and moves
  /// its signature choice along.
  Future<void> renameIdentity(MailAddress identity, MailAddress to) =>
      _settings.renameIdentity(identity, to);

  /// Encrypts [bytes], an image of type [mimeType], queues it for the
  /// account's Blossom servers and records it in
  /// [PrivateSettings.signatureImages]. Returns its key: put it in the `src`
  /// of an `<img>` of a signature. [dim] is its pixel size, as
  /// `<width>x<height>`.
  Future<String> addSignatureImage(
    Uint8List bytes, {
    required String mimeType,
    String? dim,
  }) => _signatureImages.add(bytes, mimeType: mimeType, dim: dim);

  /// The decrypted image of [key], from the local cache or the Blossom
  /// servers of [pubkey] (the logged account by default). Null when [key] is
  /// not in [PrivateSettings.signatureImages]. Throws when no server holds
  /// it, or when the blob does not match [key].
  Future<Uint8List?> getSignatureImage(String key, {String? pubkey}) =>
      _signatureImages.get(key, pubkey: pubkey);

  /// Drops [key] from [PrivateSettings.signatureImages] and deletes its blob
  /// from the Blossom servers, best effort. Signatures still showing it are
  /// left as they are.
  Future<void> removeSignatureImage(String key) => _signatureImages.remove(key);

  /// [signature] ready to send: its images become inline parts, pointed at
  /// with `cid:` URLs. Throws when an image cannot be read.
  Future<InlineSignature> inlineSignature(Signature signature) =>
      _signatureImages.inline(signature);

  // ── User folders and tags ───────────────────────────────────────────────
  //
  // Stored in the private settings of the logged account. Read them from
  // [PrivateSettings.folders] and [PrivateSettings.tags].

  /// Throws [NostrMailException] when [name] is empty after trimming, longer
  /// than 64 characters, or already taken case-insensitively.
  Future<MailEntry> createFolder(
    String name, {
    String? color,
    MailMatch? match,
  }) => _settings.createFolder(name, color: color, match: match);

  Future<MailEntry> updateFolder(
    String id, {
    String? name,
    String? color,
    MailMatch? match,
    bool clearColor = false,
    bool clearMatch = false,
  }) => _settings.updateFolder(
    id,
    name: name,
    color: color,
    match: match,
    clearColor: clearColor,
    clearMatch: clearMatch,
  );

  /// Moves the folder to [index] of the display order, clamped to the list.
  /// Writes the whole order as the array order.
  Future<void> reorderFolder(String id, int index) =>
      _settings.reorderFolder(id, index);

  /// Removes the folder from the settings only: emails moved into it keep
  /// their label, and list under its id.
  Future<void> deleteFolder(String id) => _settings.deleteFolder(id);

  Future<MailEntry> createTag(String name, {String? color, MailMatch? match}) =>
      _settings.createTag(name, color: color, match: match);

  Future<MailEntry> updateTag(
    String id, {
    String? name,
    String? color,
    MailMatch? match,
    bool clearColor = false,
    bool clearMatch = false,
  }) => _settings.updateTag(
    id,
    name: name,
    color: color,
    match: match,
    clearColor: clearColor,
    clearMatch: clearMatch,
  );

  /// Moves the tag to [index] of the display order, clamped to the list.
  /// Writes the whole order as the array order.
  Future<void> reorderTag(String id, int index) =>
      _settings.reorderTag(id, index);

  /// Removes the tag from the settings only: emails tagged with it keep
  /// their label, and list under its id.
  Future<void> deleteTag(String id) => _settings.deleteTag(id);

  // ── Lifecycle ───────────────────────────────────────────────────────────

  /// Drops every local record belonging to [pubkey], including its still
  /// undelivered broadcasts and Blossom uploads, so nothing keeps being retried
  /// for an account that logged out. Entries queued for another account, or
  /// queued before 2.6.2 without an account label, are untouched.
  ///
  /// Both queues are only touched when this client owns them. A queue passed to
  /// [create] is the caller's: clear it yourself with
  /// `OfflineBroadcast.clearLocalAccountData(pubkey:)` and
  /// `OfflineBlossomUpload.clearLocalAccountData(pubkey:)`.
  ///
  /// Do not call this for an account that is concurrently sending: a broadcast
  /// overlapping the clear can re-create its record.
  ///
  /// The raw events stay in the NDK cache, which belongs to the caller: clear
  /// it too to forget the account entirely. The account's sync coverage goes
  /// either way, so its next login walks everything back from the relays and
  /// rebuilds its mail, whether or not that cache was cleared.
  Future<void> clearLocalAccountData({required String pubkey}) async {
    await Future.wait([
      _sync.forget(pubkey),
      _emailRepo.clearAll(recipientPubkey: pubkey),
      _labelRepo.clearAll(recipientPubkey: pubkey),
      _giftWrapRepo.clearAll(recipientPubkey: pubkey),
      _settingsRepo.clear(pubkey: pubkey),
      _tombstoneRepo.clearAll(recipientPubkey: pubkey),
      _senderRepo.clearAll(recipientPubkey: pubkey),
      _draftRepo.clearAll(recipientPubkey: pubkey),
      _deliveryRepo.clearAll(senderPubkey: pubkey),
      _blossomCache.unpinAll(blobPinHolder(pubkey)),
      if (_ownsBroadcastQueue)
        broadcastQueue.clearLocalAccountData(pubkey: pubkey),
      if (_ownsBlossomUploadQueue)
        blossomUploadQueue.clearLocalAccountData(pubkey: pubkey),
    ]);
    _settings.clearCache(pubkey: pubkey);
  }

  /// Drops every local record for every account. Same ownership rule as
  /// [clearLocalAccountData]: a caller-provided queue is left alone, since its
  /// pending entries may belong to another SDK sharing it, and the NDK cache
  /// is left untouched.
  ///
  /// This client's sync requests are released, so a clear of the engine that
  /// follows does not walk them straight back. Their coverage stays: the
  /// engine belongs to the caller, so clear it with
  /// `SyncEngine.clearAllLocalData()`, or the next login trusts a coverage
  /// whose mail is gone.
  Future<void> clearAllLocalData() async {
    _sync.release();
    await Future.wait([
      _emailRepo.clearAll(),
      _labelRepo.clearAll(),
      _giftWrapRepo.clearAll(),
      _settingsRepo.clear(),
      _tombstoneRepo.clearAll(),
      _senderRepo.clearAll(),
      _draftRepo.clearAll(),
      _deliveryRepo.clearAll(),
      if (_ownsBroadcastQueue) broadcastQueue.clearAllLocalData(),
      if (_ownsBlossomUploadQueue) blossomUploadQueue.clearAllLocalData(),
    ]);
    _settings.clearCache();
  }

  Future<void> clearAll() => clearAllLocalData();

  /// Stops background workers and, if this client owns either of the
  /// internal queues, disposes them and waits for any in-flight attempt
  /// to finish. Call before closing the drift database, the sembast database
  /// and the Blossom cache.
  ///
  /// When a queue was passed to [create] explicitly, the caller owns its
  /// lifecycle and must dispose it themselves. The Blossom cache and the sync
  /// engine are never owned by the client: this only drops the client's
  /// interest in its sync requests.
  Future<void> dispose() async {
    _watch.dispose();
    _sync.dispose();
    await _schedule.dispose();
    if (_ownsBroadcastQueue) {
      await broadcastQueue.dispose();
    }
    if (_ownsBlossomUploadQueue) {
      await blossomUploadQueue.dispose();
    }
    if (_ownsNip05Resolver) _nip05Resolver.close();
  }
}
