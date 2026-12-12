import 'package:ndk/ndk.dart';

import '../constants.dart';

/// Drops from the NDK cache those of [ids] that are gift wraps addressed to
/// [recipient]. NIP-59 gives the deletion of a wrap to its p tag, which the
/// cache's own NIP-09 rule, matching the throwaway author, never honors.
Future<void> forgetGiftWraps(
  Ndk ndk,
  Iterable<String> ids, {
  required String recipient,
}) async {
  final unique = ids.toSet().toList();
  if (unique.isEmpty) return;
  await ndk.config.cache.removeEvents(
    ids: unique,
    kinds: const [giftWrapKind],
    tags: {
      'p': [recipient],
    },
  );
}
