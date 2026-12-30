import 'dart:async';

import 'package:ndk/ndk.dart';

import '../exceptions.dart';
import '../models/mail_event.dart';
import 'event_bus.dart';
import 'filters.dart';
import 'relay_resolver.dart';
import 'request_auth.dart';
import 'mail_sync.dart';

/// Manages real-time Nostr subscriptions and routes incoming events
/// to the [MailSync] for processing.
class WatchManager {
  final Ndk _ndk;
  final MailSync _sync;
  final EventBus _bus;
  final RelayResolver _relays;

  WatchManager(this._ndk, this._sync, this._bus, this._relays);

  String? get _pubkey => _ndk.accounts.getPublicKey();

  /// The open subscriptions, by ndk request id, held until the account changes
  /// or [stopWatching] is called.
  final List<String> _requestIds = [];

  /// The account [_requestIds] were opened for, null while nothing is watched.
  String? _watched;

  StreamSubscription<Account?>? _account;

  /// The next attempt at looking up relay lists no relay answered for.
  Timer? _retry;

  static const _initialBackoff = Duration(seconds: 5);
  static const _maxBackoff = Duration(minutes: 1);

  /// Bumped on every teardown. A setup still resolving its relays, and an
  /// event still in flight on a closed subscription, both carry the generation
  /// they were opened under, and are dropped once it is over.
  int _generation = 0;

  /// Start watching and return the broadcast stream of [MailEvent]s.
  Stream<MailEvent> watch() {
    final pubkey = _pubkey;
    if (pubkey == null) {
      throw NostrMailException('No account configured in ndk');
    }

    // Ensure the stream exists
    _bus.stream;

    _followActiveAccount();
    _redraw(pubkey);

    return _bus.stream;
  }

  /// Stop all subscriptions. The event bus stays open: streams built on
  /// [events], such as the count watchers, outlive an account change.
  void stopWatching() {
    _account?.cancel().ignore();
    _account = null;
    _closeSubscriptions();
  }

  void dispose() {
    stopWatching();
    _bus.close();
  }

  // ── Stream helpers ──────────────────────────────────────────────────────

  /// All mail events from the internal bus, including those emitted by
  /// local actions (e.g. [LabelManager.markAsRead]) regardless of whether
  /// network subscriptions have been started via [watch].
  Stream<MailEvent> get events => _bus.stream;

  Stream<MailEvent> get onLabel =>
      _bus.stream.where((e) => e is LabelAdded || e is LabelRemoved);

  Stream<MailEvent> get onTrash =>
      onLabel.where((e) => _getLabelFromEvent(e) == 'folder:trash');

  Stream<MailEvent> get onRead =>
      onLabel.where((e) => _getLabelFromEvent(e) == 'state:read');

  Stream<MailEvent> get onStarred =>
      onLabel.where((e) => _getLabelFromEvent(e) == 'flag:starred');

  Stream<SenderVerdictChanged> get onSender =>
      _bus.stream.where((e) => e is SenderVerdictChanged).cast();

  String? _getLabelFromEvent(MailEvent e) {
    if (e is LabelAdded) return e.label;
    if (e is LabelRemoved) return e.label;
    return null;
  }

  // ── Subscriptions ───────────────────────────────────────────────────────

  /// Follows the active account: every filter is drawn from its pubkey, so a
  /// login, a switch or a logout has to redraw the subscriptions. Without this
  /// the account left behind keeps its own open, and what they bring in is
  /// processed under whoever is logged in now.
  void _followActiveAccount() {
    _account ??= _ndk.accounts.authStateChanges.listen((_) => _redraw(_pubkey));
  }

  void _redraw(String? pubkey) {
    if (_watched == pubkey) return;
    _closeSubscriptions();
    if (pubkey == null) return;
    _watched = pubkey;
    _setupSubscriptions(pubkey, _generation, _initialBackoff).ignore();
  }

  void _closeSubscriptions() {
    _generation++;
    _retry?.cancel();
    _retry = null;
    for (final requestId in _requestIds) {
      _ndk.requests.closeSubscription(requestId).ignore();
    }
    _requestIds.clear();
    _watched = null;
  }

  /// Opens the subscriptions of [pubkey], trying again after [backoff] when no
  /// relay answers the lookup of its relay lists.
  Future<void> _setupSubscriptions(
    String pubkey,
    int generation,
    Duration backoff,
  ) async {
    final List<List<String>> lists;
    try {
      lists = await Future.wait([
        _relays.getDmRelays(pubkey),
        _relays.getWriteRelays(pubkey),
        _relays.getReadRelays(pubkey),
      ]);
    } on NetworkRequiredException {
      if (generation != _generation) return;
      final doubled = backoff * 2;
      final next = doubled > _maxBackoff ? _maxBackoff : doubled;
      _retry = Timer(
        backoff,
        () => _setupSubscriptions(pubkey, generation, next).ignore(),
      );
      return;
    }
    if (generation != _generation) return;
    final [dmRelays, writeRelays, readRelays] = lists;
    final allRelays = {...dmRelays, ...writeRelays}.toList();
    final auth = authFor(_ndk, pubkey);

    // Gift wraps (emails and labels). Authenticated before the relay asks:
    // the first default DM relay serves nothing anonymously, the sync engine
    // already holds an authenticated connection to that set, and a relay that
    // stays silent instead of refusing never triggers a late authentication.
    // NDK sends a request with no explicit relay to its bootstrap relays.
    if (dmRelays.isNotEmpty) {
      _open(
        _ndk.requests.subscription(
          filter: emailFilter(pubkey)..limit = 0,
          explicitRelays: dmRelays,
          cacheWrite: true,
          auth: authFor(_ndk, pubkey, fromStart: true),
        ),
        generation,
        process: _sync.onGiftWrap,
      );
    }

    // Public emails, published to the read relays of those they mention
    if (readRelays.isNotEmpty) {
      _open(
        _ndk.requests.subscription(
          filter: publicEmailFilter(pubkey)..limit = 0,
          explicitRelays: readRelays,
          cacheWrite: true,
          auth: auth,
        ),
        generation,
        process: _sync.onPublicEmail,
      );
    }

    // Labels published in clear by earlier versions
    _open(
      _ndk.requests.subscription(
        filter: labelFilter(pubkey)..limit = 0,
        explicitRelays: writeRelays,
        cacheWrite: true,
        auth: auth,
      ),
      generation,
      process: _sync.onLabelAddition,
    );

    // Sender verdicts
    _open(
      _ndk.requests.subscription(
        filter: sendersFilter(pubkey)..limit = 0,
        explicitRelays: writeRelays,
        cacheWrite: true,
        auth: auth,
      ),
      generation,
      process: _sync.onSendersList,
    );

    // Unified deletions (emails, labels, reposts)
    _open(
      _ndk.requests.subscription(
        filter: deletionFilter(pubkey)..limit = 0,
        explicitRelays: allRelays,
        cacheWrite: true,
        auth: auth,
      ),
      generation,
      process: _sync.onDeletion,
    );

    // Reposts
    _open(
      _ndk.requests.subscription(
        filter: repostFilter(pubkey)..limit = 0,
        explicitRelays: writeRelays,
        cacheWrite: true,
        auth: auth,
      ),
      generation,
    );

    // Private settings
    _open(
      _ndk.requests.subscription(
        filter: settingsFilter(pubkey)..limit = 0,
        explicitRelays: writeRelays,
        cacheWrite: true,
        auth: auth,
      ),
      generation,
    );

    // Metadata & relay lists
    _open(
      _ndk.requests.subscription(
        filter: metadataFilter(pubkey)..limit = 0,
        explicitRelays: writeRelays,
        cacheWrite: true,
        auth: auth,
      ),
      generation,
    );
  }

  /// Holds [subscription] so it can be closed, and routes what it brings to
  /// [process]. A subscription with nothing to process is still listened to:
  /// an unlistened stream never runs, and these ones fill the NDK cache.
  void _open(
    NdkResponse subscription,
    int generation, {
    Future<void> Function(Nip01Event)? process,
  }) {
    _requestIds.add(subscription.requestId);
    subscription.stream.listen((event) {
      // Closing is asynchronous, and the handlers store under the account that
      // is active now: an event arriving late would land in its mailbox.
      if (generation != _generation) return;
      process?.call(event).ignore();
    });
  }
}
