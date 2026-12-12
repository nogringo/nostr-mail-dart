import 'package:blossom_cache/blossom_cache.dart';

import '../storage/email_repository.dart';
import 'blob_fetcher.dart';

/// Drops [pubkey]'s pin on the [hashes] that no email of it stores any more,
/// so [cache] may evict them, and returns those hashes. Pins held by another
/// account, or by the upload queue while it sends, stay.
Future<Set<String>> releaseUnusedBlobs(
  Iterable<String> hashes, {
  required String pubkey,
  required EmailRepository emails,
  required BlossomCache cache,
}) async {
  final candidates = hashes.toSet();
  if (candidates.isEmpty) return {};
  final unused = candidates.difference(
    await emails.referencedBlobs(candidates, recipientPubkey: pubkey),
  );
  for (final hash in unused) {
    await cache.unpin(hash, by: blobPinHolder(pubkey));
  }
  return unused;
}
