import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:blossom_cache/blossom_cache.dart';
import 'package:ndk/ndk.dart';

import '../constants.dart';
import '../exceptions.dart';
import '../models/mail_backup.dart';
import '../models/mail_entry.dart';
import '../storage/draft_repository.dart';
import '../storage/email_repository.dart';
import '../storage/gift_wrap_repository.dart';
import '../utils/blob_fetcher.dart';
import '../utils/email_mime_text.dart';
import '../utils/mbox.dart';
import '../utils/throttle.dart';
import 'filters.dart';
import 'mail_sync.dart';
import 'settings_manager.dart';

const _format = 'nostr-mail-backup';
const _version = 1;
const _manifestPath = 'manifest.json';
const _eventsPath = 'events.jsonl';
const _blobsDir = 'blobs/';

const _reservedFolderFiles = {
  'inbox': 'Inbox',
  'sent': 'Sent',
  'archive': 'Archive',
  'trash': 'Trash',
  'spam': 'Spam',
  'requests': 'Requests',
};

/// Exports and restores backups of the active account, and exports its
/// emails for other mail clients.
class BackupManager {
  final Ndk _ndk;
  final MailSync _sync;
  final SettingsManager _settings;
  final EmailRepository _emails;
  final DraftRepository _drafts;
  final GiftWrapRepository _giftWraps;
  final BlossomCache _blossomCache;
  final List<String>? _defaultBlossomServers;

  BackupManager(
    this._ndk,
    this._sync,
    this._settings,
    this._emails,
    this._drafts,
    this._giftWraps,
    this._blossomCache, {
    this._defaultBlossomServers,
  });

  String _requirePubkey() {
    final pubkey = _ndk.accounts.getPublicKey();
    if (pubkey == null) {
      throw NostrMailException('No account configured in ndk');
    }
    return pubkey;
  }

  Future<MailBackup> export() async {
    final pubkey = _requirePubkey();

    final events = <String, Nip01Event>{};
    for (final filter in backupFilters(pubkey)) {
      for (final event in await _ndk.config.cache.loadEvents(
        pubKeys: filter.authors,
        kinds: filter.kinds,
        tags: filter.tags,
      )) {
        // NDK caches an event it broadcasts before signing it.
        if (event.sig?.isNotEmpty ?? false) events[event.id] = event;
      }
    }

    final (:blobs, :missing) = await _blobs(pubkey);

    final archive = Archive()
      ..addFile(
        ArchiveFile.string(
          _manifestPath,
          jsonEncode({
            'format': _format,
            'version': _version,
            'pubkey': pubkey,
            'created_at': DateTime.now().millisecondsSinceEpoch ~/ 1000,
          }),
        ),
      )
      ..addFile(
        ArchiveFile.string(
          _eventsPath,
          events.values
              .map((e) => jsonEncode(Nip01EventModel.fromEntity(e).toJson()))
              .join('\n'),
        ),
      );
    for (final MapEntry(key: hash, value: bytes) in blobs.entries) {
      archive.addFile(
        ArchiveFile.bytes('$_blobsDir$hash', bytes)
          ..compression = CompressionType.none,
      );
    }

    return MailBackup(
      bytes: ZipEncoder().encodeBytes(archive),
      missingBlobs: missing,
    );
  }

  Future<({Map<String, Uint8List> blobs, int missing})> _blobs(
    String pubkey,
  ) async {
    final involved = <String, List<String>>{};
    for (final blob in await _emails.blossomBlobs(recipientPubkey: pubkey)) {
      involved[blob.hash] ??= [blob.senderPubkey, pubkey];
    }
    for (final plaintext in await _drafts.currentPlaintexts(
      recipientPubkey: pubkey,
    )) {
      final rumor = Nip01EventModel.fromJson(
        jsonDecode(plaintext) as Map<String, dynamic>,
      );
      final hash = rumor.getFirstTag('x');
      if (hash != null) involved[hash] ??= [pubkey];
    }

    final blobs = <String, Uint8List>{};
    var missing = 0;
    await forEachThrottled(
      involved.entries.toList(),
      maxProcessingConcurrency,
      (entry) async {
        try {
          blobs[entry.key] = await fetchOrLoadEncryptedBlob(
            blossomHash: entry.key,
            involvedPubkeys: entry.value,
            cache: _blossomCache,
            ndk: _ndk,
            pinFor: pubkey,
            defaultBlossomServers: _defaultBlossomServers,
          );
        } catch (_) {
          missing++;
        }
      },
    );
    return (blobs: blobs, missing: missing);
  }

  Future<MailBackupRestore> restore(Uint8List bytes) async {
    final pubkey = _requirePubkey();

    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw InvalidBackupException('not a ZIP archive');
    }

    final manifest = _readJson(archive, _manifestPath);
    if (manifest is! Map || manifest['format'] != _format) {
      throw InvalidBackupException('no $_format manifest');
    }
    final version = manifest['version'];
    if (version is! int || version > _version) {
      throw InvalidBackupException('unsupported version $version');
    }
    final backupPubkey = manifest['pubkey'];
    if (backupPubkey is! String) {
      throw InvalidBackupException('no pubkey');
    }
    if (backupPubkey != pubkey) {
      throw BackupAccountMismatchException(backupPubkey);
    }

    final filters = backupFilters(pubkey);
    final lines = LineSplitter.split(
      utf8.decode(archive.find(_eventsPath)?.readBytes() ?? const []),
    ).where((line) => line.isNotEmpty).toList();
    var events = 0;
    var rejectedEvents = 0;
    await forEachThrottled(lines, maxProcessingConcurrency, (line) async {
      final event = await _validEvent(line, filters);
      if (event == null) {
        rejectedEvents++;
        return;
      }
      await _ndk.config.cache.saveEventIfAbsent(event);
      events++;
    });

    var blobs = 0;
    var rejectedBlobs = 0;
    for (final file in archive) {
      if (!file.isFile || !file.name.startsWith(_blobsDir)) continue;
      final hash = file.name.substring(_blobsDir.length);
      final data = file.readBytes() ?? Uint8List(0);
      if (_sha256Hex(data) != hash) {
        rejectedBlobs++;
        continue;
      }
      await _blossomCache.put(
        data,
        sha256: hash,
        type: 'application/octet-stream',
        pinBy: blobPinHolder(pubkey),
      );
      blobs++;
    }

    await _sync.rebuild();

    return MailBackupRestore(
      events: events,
      rejectedEvents: rejectedEvents,
      blobs: blobs,
      rejectedBlobs: rejectedBlobs,
    );
  }

  Future<MailExport> exportMail() async {
    final pubkey = _requirePubkey();
    final rows = await _emails.exportRows(recipientPubkey: pubkey);

    final entries = List<String?>.filled(rows.length, null);
    await forEachThrottled(
      List.generate(rows.length, (i) => i),
      maxProcessingConcurrency,
      (i) async {
        final row = rows[i];
        // Its body was held back, and an export is no reason to download it.
        if (!row.downloaded) return;
        try {
          final mime = await emailMimeText(
            id: row.id,
            senderPubkey: row.senderPubkey,
            recipientPubkey: pubkey,
            blossomHash: row.blossomHash,
            decryptionKey: row.decryptionKey,
            decryptionNonce: row.decryptionNonce,
            ndk: _ndk,
            cache: _blossomCache,
            giftWraps: _giftWraps,
            defaultBlossomServers: _defaultBlossomServers,
          );
          if (mime != null) entries[i] = mboxEntry(row.from, row.date, mime);
        } catch (_) {}
      },
    );

    final settings = await _settings.getLocalPrivateSettings(pubkey: pubkey);
    final userFolders = sortEntries(settings?.folders ?? const []);
    final known = {...reservedFolders, for (final f in userFolders) f.id};

    final mboxes = <String, StringBuffer>{};
    var missing = 0;
    for (final (i, row) in rows.indexed) {
      final entry = entries[i];
      if (entry == null) {
        missing++;
        continue;
      }
      final folder = known.contains(row.folder)
          ? row.folder
          : (row.senderPubkey == pubkey ? 'sent' : 'inbox');
      (mboxes[folder] ??= StringBuffer()).write(entry);
    }

    final archive = Archive();
    final taken = <String>{};
    void add(String folder, String name) {
      final mbox = mboxes[folder];
      if (mbox == null) return;
      var unique = name;
      for (var n = 2; !taken.add(unique.toLowerCase()); n++) {
        unique = '$name ($n)';
      }
      archive.addFile(ArchiveFile.string('$unique.mbox', mbox.toString()));
    }

    for (final MapEntry(key: folder, value: name)
        in _reservedFolderFiles.entries) {
      add(folder, name);
    }
    for (final folder in userFolders) {
      add(folder.id, folder.name.replaceAll(RegExp(r'[/\\:*?"<>|]'), '_'));
    }

    return MailExport(
      bytes: ZipEncoder().encodeBytes(archive),
      missingEmails: missing,
    );
  }

  Object? _readJson(Archive archive, String path) {
    final data = archive.find(path)?.readBytes();
    if (data == null) return null;
    try {
      return jsonDecode(utf8.decode(data));
    } on FormatException {
      return null;
    }
  }

  Future<Nip01Event?> _validEvent(String line, List<Filter> filters) async {
    final Nip01Event event;
    try {
      event = Nip01EventModel.fromJson(
        jsonDecode(line) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
    if (!filters.any((filter) => matchesFilter(filter, event))) return null;
    if (!Nip01Utils.isIdValid(event)) return null;
    if (!await _ndk.config.eventVerifier.verify(event)) return null;
    return event.copyWith(validSig: true);
  }

  static String _sha256Hex(Uint8List data) =>
      Sha256.of(data).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}
