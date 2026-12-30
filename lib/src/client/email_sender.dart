import 'relay_resolver.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:blossom_cache/blossom_cache.dart';
import 'package:blossom_upload_queue_shim_for_ndk/blossom_upload_queue_shim_for_ndk.dart';
import 'package:broadcast_queue_shim_for_ndk/broadcast_queue_shim_for_ndk.dart';
import 'package:dostr_nip05/dostr_nip05.dart';
import 'package:dostr_nip19/dostr_nip19.dart';
import 'package:enough_mail_plus/enough_mail.dart';
import 'package:ndk/ndk.dart';

import '../constants.dart';
import '../exceptions.dart';
import '../models/email.dart';
import '../models/mail_event.dart';
import '../models/recipient.dart';
import '../services/bridge_resolver.dart';
import '../services/email_parser.dart';
import '../storage/delivery_repository.dart';
import '../storage/email_repository.dart';
import '../storage/gift_wrap_repository.dart';
import '../storage/models/email_record.dart';
import '../utils/attachment_extractor.dart';
import '../utils/blob_fetcher.dart';
import '../utils/encrypt_blob.dart';
import '../utils/gift_wrap.dart';
import '../utils/mime_message_cleaner.dart';
import '../utils/summary_tags.dart';
import 'settings_manager.dart';
import 'email_delivery.dart';
import 'event_bus.dart';

/// Handles building, encrypting and sending emails via Nostr GiftWraps.
class EmailSender {
  final Ndk _ndk;
  final EmailParser _parser;
  final SettingsManager _settings;
  final RelayResolver _relays;
  final OfflineBroadcast _broadcastQueue;
  final OfflineBlossomUpload _blossomUploadQueue;
  final BlossomCache _blossomCache;
  final EmailRepository _emailRepo;
  final GiftWrapRepository _giftWrapRepo;
  final DeliveryRepository _deliveryRepo;
  final EventBus _bus;
  final List<String> _defaultBlossomServers;
  final Nip05Resolver _nip05;
  final Map<String, String>? nip05Overrides;

  EmailSender(
    this._ndk,
    this._settings,
    this._relays,
    this._broadcastQueue,
    this._blossomUploadQueue,
    this._blossomCache,
    this._emailRepo,
    this._giftWrapRepo,
    this._deliveryRepo,
    this._bus,
    this._nip05, {
    List<String>? defaultBlossomServers,
    this.nip05Overrides,
  }) : _parser = EmailParser(),
       _defaultBlossomServers =
           defaultBlossomServers ?? recommendedBlossomServers;

  String? get _pubkey => _ndk.accounts.getPublicKey();

  void _assertPubkey() {
    if (_pubkey == null) {
      throw NostrMailException('No account configured in ndk');
    }
  }

  /// Build and send an email to already-resolved [Recipient]s.
  ///
  /// Each recipient is an explicit [NostrRecipient] or [SmtpRecipient], so there
  /// is no in-send NIP-05 guessing. Use [resolveRecipient] to turn a raw address
  /// into a [Recipient].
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
  }) async {
    final message = await composeMime(
      to: to,
      cc: cc,
      bcc: bcc,
      subject: subject,
      body: body,
      from: from,
      htmlBody: htmlBody,
    );
    return sendMime(
      message,
      to: to,
      cc: cc,
      bcc: bcc,
      keepCopy: keepCopy,
      signRumor: signRumor,
      isPublic: isPublic,
    );
  }

  /// Compose the RFC 2822 MIME for an email, resolving the From identity the
  /// same way [send] does: explicit [from], else the first configured identity,
  /// else `<npub>@nostr`.
  Future<MimeMessage> composeMime({
    required List<Recipient> to,
    List<Recipient> cc = const [],
    List<Recipient> bcc = const [],
    required String subject,
    required String body,
    MailAddress? from,
    String? htmlBody,
  }) async {
    _assertPubkey();
    final senderPubkey = _pubkey!;

    final MailAddress finalFrom;
    if (from != null) {
      finalFrom = from;
    } else {
      final cached = await _settings.getLocalPrivateSettings();
      if (cached?.identities != null && cached!.identities!.isNotEmpty) {
        finalFrom = cached.identities!.first;
      } else {
        final senderNpub = Npub(senderPubkey).encode();
        finalFrom = MailAddress(null, '$senderNpub@nostr');
      }
    }

    List<MailAddress>? addresses(List<Recipient> rs) =>
        rs.isEmpty ? null : rs.map((r) => r.mailAddress).toList();

    final rawContent = _parser.build(
      from: finalFrom,
      to: to.map((r) => r.mailAddress).toList(),
      cc: addresses(cc),
      bcc: addresses(bcc),
      subject: subject,
      body: body,
      htmlBody: htmlBody,
    );

    return MimeMessage.parseFromText(rawContent);
  }

  /// Send a pre-constructed [MimeMessage] to already-resolved [Recipient]s.
  ///
  /// [to]/[cc]/[bcc] drive routing; the MIME headers drive only display and the
  /// relayed content. The grouping matters: a public email's To/Cc go in the
  /// public event while Bcc is gift-wrapped privately.
  ///
  /// A gift wrap whose recipient's relays no relay answered for is queued
  /// anyway, and the queue looks them up once it can. The recipient's delivery
  /// fails if it then lists none.
  ///
  /// [beforePublish] is called with each fully built outgoing event and the
  /// exact resolved relay list immediately before the event is enqueued, empty
  /// for a gift wrap whose relays the queue looks up.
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
  }) {
    _assertPubkey();
    return _dispatch(
      message,
      to: to,
      cc: cc,
      bcc: bcc,
      keepCopy: keepCopy,
      signRumor: signRumor,
      isPublic: isPublic,
      mailFrom: mailFrom,
      delivery: BroadcastDelivery(
        _broadcastQueue,
        _buildGiftWrap,
        beforePublish,
        senderPubkey: _pubkey!,
        receivingRelays: (pubkey) => _relays.dmRelaySet([pubkey]),
      ),
    );
  }

  /// Build every event this email would publish, dated at [rumorCreatedAt]
  /// (epoch seconds), without broadcasting. Hands the events to a scheduler so a
  /// DVM publishes them later. No local Sent copy is written; the sender's own
  /// gift wrap is among the returned events and lands in Sent via the normal
  /// sync once published.
  ///
  /// Also returns the sender's self-copy rumor: the full email as a kind:1301
  /// event, dated at the schedule time. The scheduler stores it as the package's
  /// display context, so a scheduled email is read back like any other email.
  Future<({List<OutgoingEvent> events, Nip01Event selfRumor})> buildOutgoing(
    MimeMessage message, {
    required List<Recipient> to,
    List<Recipient> cc = const [],
    List<Recipient> bcc = const [],
    bool keepCopy = true,
    bool signRumor = false,
    bool isPublic = false,
    String? mailFrom,
    required int rumorCreatedAt,
  }) async {
    final delivery = ScheduleDelivery(rumorCreatedAt, _buildGiftWrap);
    final selfRumor = await _dispatch(
      message,
      to: to,
      cc: cc,
      bcc: bcc,
      keepCopy: keepCopy,
      signRumor: signRumor,
      isPublic: isPublic,
      mailFrom: mailFrom,
      delivery: delivery,
    );
    return (events: delivery.items, selfRumor: selfRumor);
  }

  /// The self-copy rumor sending [message] at [createdAt] (epoch seconds)
  /// would build, without sending anything: the full MIME, Bcc included,
  /// inline or in a Blossom blob pinned for the sender.
  Future<Nip01Event> buildSelfRumor(
    MimeMessage message, {
    String? mailFrom,
    required int createdAt,
  }) async {
    _assertPubkey();
    final senderPubkey = _pubkey!;

    final rawContent = message.renderMessage();
    final tags = [
      ['p', senderPubkey],
      if (mailFrom != null) ['mail-from', mailFrom],
    ];
    final inline = _fitsInline(rawContent, tags: tags, pubkey: senderPubkey);
    final blobTags = inline
        ? const <List<String>>[]
        : [
            ...await _uploadBlob(
              rawContent,
              readers: {senderPubkey},
              senderPubkey: senderPubkey,
              pinBy: blobPinHolder(senderPubkey),
            ),
            ...summaryTags(message),
          ];

    return Nip01Event(
      pubKey: senderPubkey,
      kind: emailKind,
      tags: [...tags, ...blobTags],
      content: inline ? rawContent : '',
      createdAt: createdAt,
    );
  }

  /// Whether the rumor of [pubkey] holding [content] and [tags] stays within
  /// [maxInlineSize], with its signature when it is [signed].
  bool _fitsInline(
    String content, {
    required List<List<String>> tags,
    required String pubkey,
    bool signed = false,
  }) {
    if (content.length > maxInlineSize) return false;
    final rumor = Nip01Event(
      pubKey: pubkey,
      kind: emailKind,
      tags: tags,
      content: content,
      sig: signed ? '0' * 128 : null,
    );
    final json = Nip01EventModel.fromEntity(rumor).toJsonString();
    return utf8.encode(json).length <= maxInlineSize;
  }

  Future<Nip01Event> _dispatch(
    MimeMessage message, {
    required List<Recipient> to,
    List<Recipient> cc = const [],
    List<Recipient> bcc = const [],
    bool keepCopy = true,
    bool signRumor = false,
    bool isPublic = false,
    String? mailFrom,
    required Delivery delivery,
  }) async {
    _assertPubkey();
    final senderPubkey = _pubkey!;

    if (isPublic && !signRumor) {
      throw NostrMailException(
        'Public emails must be signed (signRumor must be true)',
      );
    }

    if (to.isEmpty && cc.isEmpty && bcc.isEmpty) {
      throw NostrMailException('No recipients provided');
    }

    final fromAddress = message.fromEmail;

    Set<String> nostrPubkeys(List<Recipient> rs) =>
        rs.whereType<NostrRecipient>().map((r) => r.pubkey).toSet();
    final toNostr = nostrPubkeys(to);
    final ccNostr = nostrPubkeys(cc);
    final bccNostr = nostrPubkeys(bcc);

    // Every legacy recipient is relayed through the sender's own bridge
    // (_smtp@<sender-domain>), resolved once here. Deterministic, not a guess:
    // the caller already told us which recipients are SMTP.
    final smtpEmails = [
      ...to,
      ...cc,
      ...bcc,
    ].whereType<SmtpRecipient>().map((r) => r.email).toList();
    final rcptToByBridge = <String, List<String>>{};
    if (smtpEmails.isNotEmpty) {
      if (fromAddress == null || !fromAddress.contains('@')) {
        throw NostrMailException(
          'A from address with a domain is required to relay to legacy '
          'recipients',
        );
      }
      final bridgePubkey = await BridgeResolver(
        _nip05,
        nip05Overrides: nip05Overrides,
      ).resolveBridgePubkey(fromAddress.split('@').last);
      rcptToByBridge[bridgePubkey] = smtpEmails;
    }

    // Nostr recipients drive the public event / direct gift wraps; bridges are
    // served separately by _publishToBridges, so they never enter these sets.
    final recipientPubkeys = {
      ...toNostr,
      ...ccNostr,
      ...bccNostr,
      ...rcptToByBridge.keys,
    };
    final publicRecipientPubkeys = {...toNostr, ...ccNostr};
    final bccRecipientPubkeys = {...bccNostr};

    final rawContent = message.renderMessage();
    final recipientContent = removeBccHeaders(rawContent);

    final targetPubkeys = {...toNostr, ...ccNostr, ...bccNostr};
    if (keepCopy) targetPubkeys.add(senderPubkey);

    // Looked up before anything is saved or enqueued: a target with no relay
    // stops the whole send, not the part of it still ahead. A gift wrap target
    // no relay answered for is left to the queue to look up.
    final wrapPubkeys = {
      if (isPublic) ...bccNostr else ...targetPubkeys,
      if (isPublic && keepCopy) senderPubkey,
      ...rcptToByBridge.keys,
    };
    Future<Map<String, T>> relaysOf<T>(
      Set<String> pubkeys,
      Future<T> Function(String pubkey) lookUp,
    ) async =>
        Map.fromIterables(pubkeys, await Future.wait(pubkeys.map(lookUp)));
    final dmLookup = relaysOf(wrapPubkeys, _relays.findDmRelays);
    final readLookup = relaysOf(
      isPublic ? publicRecipientPubkeys : const <String>{},
      _relays.getReadRelays,
    );
    // Not a record's `.wait`, which wraps errors in a ParallelWaitError.
    await Future.wait([dmLookup, readLookup]);
    final dmRelays = await dmLookup;
    final readRelays = await readLookup;
    final notLookedUp = [
      for (final MapEntry(:key, :value) in dmRelays.entries)
        if (value == null) key,
    ];
    if (notLookedUp.isNotEmpty && !delivery.looksUpRelays) {
      throw NetworkRequiredException(
        'relay-lists',
        'no relay answered for ${notLookedUp.join(', ')}',
      );
    }
    final unreachable = {
      for (final MapEntry(:key, :value) in [
        ...dmRelays.entries,
        ...readRelays.entries,
      ])
        if (value != null && value.isEmpty) key,
    };
    if (unreachable.isNotEmpty) {
      final bridgeUnreachable = rcptToByBridge.keys.any(unreachable.contains);
      throw UnreachableRecipientsException(
        [...to, ...cc, ...bcc]
            .where(
              (r) => switch (r) {
                NostrRecipient(:final pubkey) => unreachable.contains(pubkey),
                SmtpRecipient() => bridgeUnreachable,
              },
            )
            .toList(),
        sender: keepCopy && unreachable.contains(senderPubkey),
      );
    }

    final writeRelays = isPublic
        ? await _relays.getWriteRelays(senderPubkey)
        : const <String>[];

    // The recipients share one body, so it is measured with every tag the
    // rumor of any of them may carry.
    final envelopeTags = [
      ['p', senderPubkey],
      if (mailFrom != null)
        ['mail-from', mailFrom]
      else if (smtpEmails.isNotEmpty)
        ['mail-from', fromAddress!],
      for (final email in smtpEmails) ['rcpt-to', email],
      if (isPublic && bccNostr.isNotEmpty)
        ['public-ref', '0' * 64, ...writeRelays],
    ];
    bool fitsInline(String content) => _fitsInline(
      content,
      tags: envelopeTags,
      pubkey: senderPubkey,
      signed: signRumor,
    );
    final senderInline = fitsInline(rawContent);
    final recipientInline = senderInline || fitsInline(recipientContent);
    final senderBody = senderInline ? rawContent : '';
    final recipientBody = recipientInline ? recipientContent : '';

    // The self-copy rumor is always built (it is the scheduler's display
    // context and the future Sent copy); only its delivery is gated on keepCopy.
    late final Nip01Event senderRumor;
    final targets = <DeliveryTarget>[];

    final baseTags = <List<String>>[];
    if (mailFrom != null) baseTags.add(['mail-from', mailFrom]);

    // Recipients hold the key of their blob, so the one carrying the Bcc
    // header is kept for the sender's own copy.
    var senderBlobTags = const <List<String>>[];
    var recipientBlobTags = const <List<String>>[];
    if (!senderInline) {
      // Anyone may read a public email, and finds it on the sender's servers.
      final recipientReaders = {
        ...recipientPubkeys,
        if (isPublic) senderPubkey,
      };
      final sameContent = recipientContent == rawContent;
      // Bcc is no summary tag, so both copies share them.
      final summary = summaryTags(message);
      senderBlobTags = [
        ...await _uploadBlob(
          rawContent,
          readers: {
            if (keepCopy) senderPubkey,
            if (sameContent) ...recipientReaders,
          },
          senderPubkey: senderPubkey,
          pinBy: blobPinHolder(senderPubkey),
        ),
        ...summary,
      ];
      if (sameContent) {
        recipientBlobTags = senderBlobTags;
      } else if (!recipientInline) {
        recipientBlobTags = [
          ...await _uploadBlob(
            recipientContent,
            readers: recipientReaders,
            senderPubkey: senderPubkey,
          ),
          ...summary,
        ];
      }
    }
    final senderTags = [...baseTags, ...senderBlobTags];
    final recipientTags = [...baseTags, ...recipientBlobTags];

    if (isPublic) {
      final tags = List<List<String>>.from(recipientTags);
      for (final pubkey in publicRecipientPubkeys) {
        tags.add(['p', pubkey]);
      }

      final emailEvent = Nip01Event(
        pubKey: senderPubkey,
        kind: emailKind,
        tags: tags,
        content: recipientBody,
        createdAt: delivery.rumorCreatedAt,
      );

      final signedPublicEvent = await _ndk.accounts.sign(emailEvent);

      // NIP-65: the author's write relays, and the read relays of everyone it
      // tags, which is where they look for it. BCC recipients are not tagged
      // and get a wrap instead.
      final publicEventRelays = {
        ...writeRelays,
        ...readRelays.values.expand((relays) => relays),
      }.toList();

      // Persist the sender's local copy before any broadcast is enqueued.
      // From here on every step is either a local write or a durable
      // enqueue, so a crash between save and broadcast cannot leave the
      // user without a Sent entry.
      final senderEmailEvent = Nip01Event(
        pubKey: senderPubkey,
        kind: emailKind,
        tags: [
          ...senderTags,
          ['p', senderPubkey],
        ],
        content: senderBody,
        createdAt: delivery.rumorCreatedAt,
      );
      senderRumor = signRumor
          ? await _ndk.accounts.sign(senderEmailEvent)
          : senderEmailEvent;

      if (keepCopy && delivery.saveSelfCopy) {
        await _saveSelfCopy(
          rumor: senderRumor,
          mimeContent: rawContent,
          senderPubkey: senderPubkey,
          isPublic: true,
        );
      }

      await delivery.deliverEvent(signedPublicEvent, publicEventRelays);
      for (final pubkey in publicRecipientPubkeys) {
        targets.add(
          DeliveryTarget(
            recipientPubkey: pubkey,
            eventId: signedPublicEvent.id,
            relays: readRelays[pubkey]!,
            blobSha256: signedPublicEvent.getFirstTag('x'),
          ),
        );
      }

      final bccTags = List<List<String>>.from(recipientTags)
        ..add(['public-ref', signedPublicEvent.id, ...writeRelays]);

      final bccRumor = Nip01Event(
        pubKey: senderPubkey,
        kind: emailKind,
        tags: bccTags,
        content: recipientBody,
        createdAt: delivery.rumorCreatedAt,
      );

      final signedBccRumor = await _ndk.accounts.sign(bccRumor);

      final bccFutures = bccRecipientPubkeys.map((pubkey) async {
        final wrap = await delivery.deliverGiftWrap(
          signedBccRumor,
          pubkey,
          dmRelays[pubkey],
        );
        targets.add(_wrapTarget(pubkey, wrap, signedBccRumor));
      });

      if (keepCopy) {
        final wrap = await _deliverSelfCopy(
          delivery,
          senderRumor,
          senderPubkey,
          dmRelays[senderPubkey],
        );
        targets.add(_wrapTarget(senderPubkey, wrap, senderRumor));
      }

      await Future.wait(bccFutures);
    } else {
      // Build and persist the sender's local copy before any broadcast.
      // Every network-required step (recipient resolution, Blossom server
      // lookup) has already succeeded by this point — anything past here
      // is a local write or a durable enqueue. Saving up-front guarantees
      // the email lands in the local Sent folder even if a per-recipient
      // sign call fails inside the parallel publish below.
      final senderEvent = Nip01Event(
        pubKey: senderPubkey,
        kind: emailKind,
        tags: [
          ['p', senderPubkey],
          ...senderTags,
        ],
        content: senderBody,
        createdAt: delivery.rumorCreatedAt,
      );
      senderRumor = signRumor
          ? await _ndk.accounts.sign(senderEvent)
          : senderEvent;
      if (keepCopy && delivery.saveSelfCopy) {
        await _saveSelfCopy(
          rumor: senderRumor,
          mimeContent: rawContent,
          senderPubkey: senderPubkey,
          isPublic: false,
        );
      }

      final sendFutures = targetPubkeys.map((pubkey) async {
        // Reuse the pre-built sender rumor so rumor.id stays stable:
        // when the gift wrap comes back via sync, the dedup is a no-op.
        if (keepCopy && pubkey == senderPubkey) {
          final wrap = await _deliverSelfCopy(
            delivery,
            senderRumor,
            pubkey,
            dmRelays[pubkey],
          );
          targets.add(_wrapTarget(pubkey, wrap, senderRumor));
          return;
        }

        final emailEvent = Nip01Event(
          pubKey: senderPubkey,
          kind: emailKind,
          tags: [
            ['p', pubkey],
            ...recipientTags,
          ],
          content: recipientBody,
          createdAt: delivery.rumorCreatedAt,
        );

        final eventToPublish = signRumor
            ? await _ndk.accounts.sign(emailEvent)
            : emailEvent;

        final wrap = await delivery.deliverGiftWrap(
          eventToPublish,
          pubkey,
          dmRelays[pubkey],
        );
        targets.add(_wrapTarget(pubkey, wrap, eventToPublish));
      });

      await Future.wait(sendFutures);
    }

    // A legacy recipient is always reached the same way, public or not: a gift
    // wrap to its bridge carrying the SMTP envelope.
    await _publishToBridges(
      senderPubkey: senderPubkey,
      rcptToByBridge: rcptToByBridge,
      dmRelays: dmRelays,
      fromAddress: fromAddress,
      explicitMailFrom: mailFrom,
      baseTags: recipientTags,
      content: recipientBody,
      signRumor: signRumor,
      delivery: delivery,
      targets: targets,
    );

    if (keepCopy && delivery.saveSelfCopy) {
      await _deliveryRepo.saveAll(
        senderRumor.id,
        senderPubkey: senderPubkey,
        targets: targets,
      );
    }

    return senderRumor;
  }

  DeliveryTarget _wrapTarget(
    String recipientPubkey,
    OutgoingEvent wrap,
    Nip01Event rumor, {
    List<String> smtpAddresses = const [],
  }) => DeliveryTarget(
    recipientPubkey: recipientPubkey,
    smtpAddresses: smtpAddresses,
    eventId: wrap.event.id,
    relays: wrap.relays,
    blobSha256: rumor.getFirstTag('x'),
  );

  /// Encrypts [content] into a Blossom blob, queues it for each of [readers]
  /// and returns the tags pointing to it.
  ///
  /// The sender's own copy goes to its Blossom servers, signed by the account
  /// and so pinned for it. Any other reader gets the blob on its inbox
  /// servers, or its Blossom servers without an inbox list, pinned for it
  /// alone (BUD: Inbox servers). Without either list, the defaults, which
  /// every reader asks too.
  Future<List<List<String>>> _uploadBlob(
    String content, {
    required Set<String> readers,
    required String senderPubkey,
    String? pinBy,
  }) async {
    final encryptedBlob = await encryptBlob(
      Uint8List.fromList(utf8.encode(content)),
    );
    // The queue reads bytes from the cache when it actually uploads, so
    // the blob has to be there before we enqueue.
    final descriptor = await _blossomCache.put(
      encryptedBlob.bytes,
      type: 'application/octet-stream',
      pinBy: pinBy,
    );
    final defaults = UrlSet.explicit(_defaultBlossomServers);
    for (final reader in readers) {
      final own = reader == senderPubkey;
      // The pubkey binds every retry to the sending account instead of
      // whoever happens to be logged in when the retry fires.
      await _blossomUploadQueue.upload(
        sha256: descriptor.sha256,
        serverSet: UrlSet.fallback([
          if (!own) UrlSet.blossomInbox(reader),
          UrlSet.blossom(reader),
          defaults,
        ]),
        contentType: 'application/octet-stream',
        pubkey: senderPubkey,
        pinFor: [if (!own) reader],
      );
    }
    return [
      ['x', descriptor.sha256],
      ['encryption-algorithm', 'aes-gcm'],
      ['decryption-key', encryptedBlob.key],
      ['decryption-nonce', encryptedBlob.nonce],
      ['size', '${encryptedBlob.bytes.length}'],
    ];
  }

  /// Send each SMTP bridge a gift-wrapped rumor with the envelope it relays on:
  /// `mail-from` (the sender) and one `rcpt-to` per legacy recipient. Runs for
  /// public and private emails alike - a bridge is always reached by gift wrap.
  Future<void> _publishToBridges({
    required String senderPubkey,
    required Map<String, List<String>> rcptToByBridge,
    required Map<String, List<String>?> dmRelays,
    required String? fromAddress,
    required String? explicitMailFrom,
    required List<List<String>> baseTags,
    required String content,
    required bool signRumor,
    required Delivery delivery,
    required List<DeliveryTarget> targets,
  }) async {
    if (rcptToByBridge.isEmpty) return;

    final futures = rcptToByBridge.entries.map((entry) async {
      final bridgePubkey = entry.key;
      final tags = List<List<String>>.from(baseTags)
        ..insert(0, ['p', bridgePubkey]);
      // `explicitMailFrom` is the inbound relay's sender; outbound we synthesise
      // mail-from from the sender's own address.
      if (explicitMailFrom == null && fromAddress != null) {
        tags.add(['mail-from', fromAddress]);
      }
      for (final rcptTo in entry.value) {
        tags.add(['rcpt-to', rcptTo]);
      }
      final event = Nip01Event(
        pubKey: senderPubkey,
        kind: emailKind,
        tags: tags,
        content: content,
        createdAt: delivery.rumorCreatedAt,
      );
      final rumor = signRumor ? await _ndk.accounts.sign(event) : event;
      final wrap = await delivery.deliverGiftWrap(
        rumor,
        bridgePubkey,
        dmRelays[bridgePubkey],
      );
      targets.add(
        _wrapTarget(bridgePubkey, wrap, rumor, smtpAddresses: entry.value),
      );
    });
    await Future.wait(futures);
  }

  /// Optimistic local write of the sender's own copy.
  ///
  /// The same rumor will eventually come back via the gift wrap sync. Saving
  /// it now means the UI shows the email in `Sent` instantly, independently
  /// of relay round-trips. The save is idempotent on `rumor.id`, so the
  /// sync-engine path is a no-op once the gift wrap arrives, and emits no
  /// [EmailReceived]: this one does.
  Future<void> _saveSelfCopy({
    required Nip01Event rumor,
    required String mimeContent,
    required String senderPubkey,
    required bool isPublic,
  }) async {
    final mimeMessage = MimeMessage.parseFromText(mimeContent);
    final extracted = await extractAttachments(
      mime: mimeMessage,
      cache: _blossomCache,
    );
    final email = Email(
      id: rumor.id,
      senderPubkey: senderPubkey,
      recipientPubkey: senderPubkey,
      lightMimeText: extracted.lightMimeText,
      attachmentRefs: extracted.refs,
      blossomHash: rumor.getFirstTag('x'),
      decryptionKey: rumor.getFirstTag('decryption-key'),
      decryptionNonce: rumor.getFirstTag('decryption-nonce'),
      createdAt: DateTime.fromMillisecondsSinceEpoch(rumor.createdAt * 1000),
      isPublic: isPublic,
      // Per nostr-mail-core spec: bridged when the rumor carries mail-from.
      isBridged: rumor.getFirstTag('mail-from') != null,
      mimeMessage: mimeMessage,
    );
    await _emailRepo.save(EmailRecord.fromEmail(email));
    _bus.emit(EmailReceived(email: email, timestamp: email.date));
  }

  /// Delivers the sender's own wrap and, when the Sent copy was saved locally,
  /// records the wrap too: a deletion needs its id, and the sync may not have
  /// brought it back yet. The wrap goes to the NDK cache at once, since the
  /// mail store keeps no copy and the queue's first attempt may not have run.
  Future<OutgoingEvent> _deliverSelfCopy(
    Delivery delivery,
    Nip01Event rumor,
    String senderPubkey,
    List<String>? relays,
  ) => delivery.deliverGiftWrap(
    rumor,
    senderPubkey,
    relays,
    onBuilt: delivery.saveSelfCopy
        ? (wrap) async {
            await _ndk.config.cache.saveEvent(wrap.event);
            await _giftWrapRepo.saveOpened(
              wrap.event,
              recipientPubkey: senderPubkey,
              seal: wrap.seal!,
              rumor: rumor,
            );
          }
        : null,
  );

  Future<OutgoingEvent> _buildGiftWrap(
    Nip01Event rumor,
    String recipientPubkey,
    List<String> relays,
  ) async {
    final signer = _ndk.accounts.accounts[rumor.pubKey]?.signer;
    if (signer == null) {
      throw NostrMailException('No account in ndk for ${rumor.pubKey}');
    }
    // For a scheduled send the rumor is dated at the schedule time; the seal
    // and wrap are dated in the 2 days before it, so the envelope never
    // reveals the email was pre-built.
    final seal = await sealRumor(
      rumor,
      recipientPubkey: recipientPubkey,
      signer: signer,
    );
    final giftWrapEvent = await wrapEvent(
      seal,
      recipientPubkey: recipientPubkey,
      createdAtBefore: rumor.createdAt,
      signerFactory: _ndk.config.eventSignerFactory,
    );
    return OutgoingEvent(giftWrapEvent, relays, seal: seal);
  }
}
