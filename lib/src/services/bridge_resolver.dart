import 'package:dostr_nip05/dostr_nip05.dart';

import '../exceptions.dart';

class BridgeResolver {
  final Nip05Resolver _nip05;
  final Map<String, String>? nip05Overrides;

  BridgeResolver(this._nip05, {this.nip05Overrides});

  /// Resolve bridge pubkey via NIP-05 lookup for _smtp@domain
  Future<String> resolveBridgePubkey(String domain) async {
    final nip05 = '_smtp@$domain';
    if (nip05Overrides != null && nip05Overrides!.containsKey(nip05)) {
      return nip05Overrides![nip05]!;
    }

    final result = await _nip05.resolve(nip05);
    return switch (result) {
      Nip05Found(:final data) => data.pubkey,
      Nip05NotFound() ||
      Nip05ResolveError() => throw BridgeResolutionException(domain),
    };
  }

  /// Resolve any NIP-05 identifier (user@domain) to pubkey.
  ///
  /// Returns null when the name is not registered or cannot be resolved, for
  /// example because the server cannot be reached or is blocked by browser
  /// transport policy such as CORS.
  Future<String?> resolveNip05(String identifier) async {
    if (nip05Overrides != null && nip05Overrides!.containsKey(identifier)) {
      return nip05Overrides![identifier]!;
    }

    final parts = identifier.split('@');
    if (parts.length != 2) return null;

    final result = await _nip05.resolve(identifier);
    return switch (result) {
      Nip05Found(:final data) => data.pubkey,
      Nip05NotFound() || Nip05ResolveError() => null,
    };
  }
}
