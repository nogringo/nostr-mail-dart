import 'package:blossom_upload_queue_shim_for_ndk/blossom_upload_queue_shim_for_ndk.dart';
import 'package:broadcast_queue_shim_for_ndk/broadcast_queue_shim_for_ndk.dart';
import 'package:ndk/ndk.dart';
import 'package:rxdart/rxdart.dart';

import '../constants.dart';
import '../models/email_delivery.dart';
import '../storage/delivery_repository.dart';
import '../utils/blob_fetcher.dart';
import 'relay_resolver.dart';

/// Follows a Sent email through the broadcast and Blossom upload queues.
class DeliveryManager {
  final Ndk _ndk;
  final DeliveryRepository _repo;
  final RelayResolver _relayResolver;
  final OfflineBroadcast _broadcastQueue;
  final OfflineBlossomUpload _blossomUploadQueue;
  final List<String>? _defaultBlossomServers;

  DeliveryManager(
    this._ndk,
    this._repo,
    this._relayResolver,
    this._broadcastQueue,
    this._blossomUploadQueue, {
    this._defaultBlossomServers,
  });

  Stream<EmailDelivery?> watch(
    String emailId, {
    required String senderPubkey,
  }) async* {
    final targets = await _repo.getAll(emailId, senderPubkey: senderPubkey);
    if (targets.isEmpty) {
      yield null;
      return;
    }

    yield* CombineLatestStream.list([
      for (final target in targets)
        CombineLatestStream.combine2(
          _broadcastQueue.watch(target.eventId, pubkey: senderPubkey),
          target.blobSha256 == null
              ? Stream<QueuedBlobUpload?>.value(null)
              : Stream.fromFuture(_pinFor(target, senderPubkey)).asyncExpand(
                  (pinFor) => _blossomUploadQueue.watch(
                    target.blobSha256!,
                    pubkey: senderPubkey,
                    pinFor: pinFor,
                  ),
                ),
          (broadcast, upload) => (target, broadcast, upload),
        ),
    ]).asyncMap((states) => _build(emailId, senderPubkey, states));
  }

  /// Each recipient the queue finds listing no relay when it looks their
  /// relays up after the send, as it settles them while this is listened to.
  Stream<UnreachableDelivery> watchUnreachable() async* {
    var lookingUp = <String, QueuedBroadcast>{};
    await for (final pending in _broadcastQueue.watchPending()) {
      final next = {
        for (final b in pending)
          if (b.pendingRelaySet != null && b.pubkey != null) b.key: b,
      };
      for (final MapEntry(:key, value: b) in lookingUp.entries) {
        if (next.containsKey(key)) continue;
        final settled = await _broadcastQueue.get(b.id, pubkey: b.pubkey);
        if (settled == null ||
            settled.status != BroadcastStatus.failed ||
            settled.relays.isNotEmpty) {
          continue;
        }
        for (final (emailId, target) in await _repo.findByEventId(
          b.id,
          senderPubkey: b.pubkey!,
        )) {
          yield UnreachableDelivery(
            emailId: emailId,
            senderPubkey: b.pubkey!,
            recipientPubkey: target.recipientPubkey,
            smtpAddresses: target.smtpAddresses,
          );
        }
      }
      lookingUp = next;
    }
  }

  /// Pushes again every event and blob of [emailId] that some relay or server
  /// still owes, and looks again for the relays of a recipient found with
  /// none. A lookup still pending is left to the queue's own retries.
  Future<void> retry(String emailId, {required String senderPubkey}) async {
    final targets = await _repo.getAll(emailId, senderPubkey: senderPubkey);
    for (final target in {for (final t in targets) t.eventId: t}.values) {
      final broadcast = await _broadcastQueue.get(
        target.eventId,
        pubkey: senderPubkey,
      );
      if (broadcast == null ||
          broadcast.status == BroadcastStatus.delivered ||
          broadcast.pendingRelaySet != null) {
        continue;
      }
      if (broadcast.relays.isEmpty) {
        await _broadcastQueue.broadcast(
          broadcast.event,
          relaySet: _relayResolver.dmRelaySet([target.recipientPubkey]),
          pubkey: senderPubkey,
        );
      } else {
        await _broadcastQueue.rebroadcast(target.eventId, pubkey: senderPubkey);
      }
    }
    final uploads = <String, QueuedBlobUpload>{};
    for (final target in targets.where((t) => t.blobSha256 != null)) {
      final upload = await _blossomUploadQueue.get(
        target.blobSha256!,
        pubkey: senderPubkey,
        pinFor: await _pinFor(target, senderPubkey),
      );
      if (upload != null) uploads[upload.key] = upload;
    }
    for (final upload in uploads.values) {
      if (upload.status != BlobUploadStatus.delivered) {
        await _blossomUploadQueue.reupload(
          upload.sha256,
          pubkey: senderPubkey,
          pinFor: upload.pinFor,
        );
      }
    }
  }

  /// The pins [target]'s blob was queued with: none for the sender's own
  /// copy, the recipient otherwise. An email sent before inbox servers queued
  /// one entry, without pins, for all its readers.
  Future<List<String>> _pinFor(
    DeliveryTarget target,
    String senderPubkey,
  ) async {
    if (target.recipientPubkey == senderPubkey) return const [];
    final pinFor = [target.recipientPubkey];
    final pinned = await _blossomUploadQueue.get(
      target.blobSha256!,
      pubkey: senderPubkey,
      pinFor: pinFor,
    );
    return pinned == null ? const [] : pinFor;
  }

  Future<EmailDelivery?> _build(
    String emailId,
    String senderPubkey,
    List<(DeliveryTarget, QueuedBroadcast?, QueuedBlobUpload?)> states,
  ) async {
    final recipients = <RecipientDelivery>[];
    RecipientDelivery? selfCopy;
    for (final (target, broadcast, upload) in states) {
      // The queues were cleared under the record: nothing left to tell.
      if (broadcast == null) return null;
      if (target.blobSha256 != null && upload == null) return null;

      final lookedUp = target.relays.isEmpty;
      final recipient = RecipientDelivery(
        pubkey: target.recipientPubkey,
        smtpAddresses: target.smtpAddresses,
        relays: _relays(lookedUp ? broadcast.relays : target.relays, broadcast),
        unreachable:
            lookedUp &&
            broadcast.relays.isEmpty &&
            broadcast.status == BroadcastStatus.failed,
        blob: upload == null
            ? null
            : BlobDelivery(
                sha256: upload.sha256,
                servers: await _servers(
                  upload,
                  readers: {senderPubkey, target.recipientPubkey},
                ),
              ),
      );
      if (target.recipientPubkey == senderPubkey) {
        selfCopy = recipient;
      } else {
        recipients.add(recipient);
      }
    }
    return EmailDelivery(
      emailId: emailId,
      recipients: recipients,
      selfCopy: selfCopy,
    );
  }

  List<UrlDelivery> _relays(List<String> relays, QueuedBroadcast broadcast) => [
    for (final url in relays.map(_normalize).toSet())
      if (broadcast.ackedRelays.contains(url))
        UrlDelivery(url: url, status: DeliveryStatus.delivered)
      else if (broadcast.terminalErrors[url] case final error?)
        UrlDelivery(url: url, status: DeliveryStatus.failed, error: error)
      else
        UrlDelivery(
          url: url,
          status: DeliveryStatus.pending,
          error: broadcast.lastErrors[url],
        ),
  ];

  /// The servers of [upload] that [readers] fetch the blob from. An entry
  /// pinned for a reader holds its servers alone. One shared by every reader
  /// is narrowed to their own servers and the defaults, as
  /// `fetchOrLoadEncryptedBlob` asks.
  Future<List<UrlDelivery>> _servers(
    QueuedBlobUpload upload, {
    required Set<String> readers,
  }) async {
    var servers = upload.servers;
    if (upload.pinFor.isEmpty) {
      final readable = {
        for (final pubkey in readers)
          ...await cachedBlossomServers(_ndk.config.cache, pubkey),
        ...?_defaultBlossomServers,
        ...recommendedBlossomServers,
      }.map(_normalize).toSet();
      final counted = servers.where(readable.contains).toList();
      // A server list missing from the cache must not leave the blob pending.
      if (counted.isNotEmpty) servers = counted;
    }

    return [
      for (final url in servers)
        if (upload.ackedServers.contains(url))
          UrlDelivery(url: url, status: DeliveryStatus.delivered)
        else if (upload.rejectedServers[url] case final error?)
          UrlDelivery(url: url, status: DeliveryStatus.failed, error: error)
        else
          UrlDelivery(
            url: url,
            status: DeliveryStatus.pending,
            error: upload.lastErrors[url],
          ),
    ];
  }
}

/// How both queues store a URL, so ours compare with theirs.
String _normalize(String url) {
  var u = url.trim().toLowerCase();
  while (u.endsWith('/')) {
    u = u.substring(0, u.length - 1);
  }
  return u;
}
