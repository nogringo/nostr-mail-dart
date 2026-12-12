import 'dart:typed_data';

import 'package:nostr_mail/src/models/email.dart';
import 'package:nostr_mail/src/storage/email_repository.dart';
import 'package:nostr_mail/src/storage/models/email_record.dart';
import 'package:nostr_mail/src/utils/blob_fetcher.dart';
import 'package:nostr_mail/src/utils/release_blobs.dart';
import 'package:test/test.dart';

import '../../helpers/test_blossom_cache.dart';
import '../../helpers/test_database.dart';

void main() {
  const me = 'me';

  test('releases the blobs no email stores, and only its own pins', () async {
    final emails = EmailRepository(testDatabase());
    final cache = await openTestBlossomCache('release_blobs');
    for (final hash in ['kept', 'gone']) {
      await cache.put(
        Uint8List.fromList(hash.codeUnits),
        sha256: hash,
        type: 'application/octet-stream',
        pinBy: blobPinHolder(me),
      );
    }
    await cache.pin('gone', by: blobPinHolder('another account'));
    await emails.save(
      EmailRecord.fromEmail(
        Email(
          id: 'e1',
          senderPubkey: 'sender',
          recipientPubkey: me,
          lightMimeText: '',
          attachmentRefs: const [],
          blossomHash: 'kept',
          decryptionKey: 'key',
          decryptionNonce: 'nonce',
          createdAt: DateTime.fromMillisecondsSinceEpoch(1000),
          isBridged: false,
          isDownloaded: false,
        ),
      ),
    );

    final released = await releaseUnusedBlobs(
      ['kept', 'gone'],
      pubkey: me,
      emails: emails,
      cache: cache,
    );

    expect(released, {'gone'});
    expect((await cache.head('kept'))!.pinnedBy, {blobPinHolder(me)});
    expect((await cache.head('gone'))!.pinnedBy, {
      blobPinHolder('another account'),
    });
  });
}
