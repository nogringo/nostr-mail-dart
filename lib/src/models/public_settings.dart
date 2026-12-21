import 'dart:convert';

import 'package:ndk/domain_layer/entities/nip_01_event.dart';

/// Settings an account publishes unencrypted, for others to read (NIP-78, kind
/// 30078, `d` = `nostr-mail/settings`).
class PublicSettings {
  /// The event these settings were read from, null when not published yet.
  final Nip01Event? sourceEvent;

  /// Every field of the content, unknown ones included: the spec requires a
  /// client to keep what it does not change.
  final Map<String, dynamic> _fields;

  PublicSettings({bool? preferNostr})
    : this._({'prefer_nostr': ?preferNostr}, null);

  const PublicSettings._(this._fields, this.sourceEvent);

  /// Reads the content of an event anyone may have written: one that is not a
  /// JSON object holds no field.
  factory PublicSettings.fromJson(String json, {Nip01Event? sourceEvent}) {
    Object? content;
    try {
      content = jsonDecode(json);
    } on FormatException {
      content = null;
    }
    return PublicSettings._(
      content is Map<String, dynamic> ? content : const {},
      sourceEvent,
    );
  }

  /// Whether the emails sent to a NIP-05 address of this account go over Nostr
  /// rather than SMTP. False unless the account asked for it.
  bool get preferNostr => _fields['prefer_nostr'] == true;

  String toJson() => jsonEncode(_fields);

  /// Copy with updated fields, not published yet: [sourceEvent] is cleared.
  PublicSettings copyWith({bool? preferNostr}) =>
      PublicSettings._({..._fields, 'prefer_nostr': ?preferNostr}, null);

  @override
  String toString() => 'PublicSettings(preferNostr: $preferNostr)';
}
