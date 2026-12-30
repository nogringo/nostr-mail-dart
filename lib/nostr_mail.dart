/// Dart SDK for email over Nostr.
///
/// Send and receive emails via Nostr using NIP-59 gift-wrapped messages.
///
/// Supports both inline emails (up to 28 KB) and large emails via Blossom storage.
library;

export 'src/client.dart' show NostrMailClient;
export 'src/constants.dart';
export 'src/models/attachment_ref.dart';
export 'src/models/download_limits.dart';
export 'src/models/draft.dart' show Draft;
export 'src/models/email.dart' show Email;
export 'src/models/email_delivery.dart';
export 'src/models/email_summary.dart' show EmailSummary;
export 'src/models/paginated_result.dart' show PaginatedResult;
export 'src/models/encrypted_blob.dart';
export 'src/models/gift_wrap_state.dart'
    show FailedGiftWrap, GiftWrapFailure, GiftWrapProgress, GiftWrapStage;
export 'src/models/inline_signature.dart';
export 'src/models/mail_backup.dart';
export 'src/models/mail_entry.dart';
export 'src/models/mail_event.dart';
export 'src/models/ndk_data_response.dart';
export 'src/models/private_settings.dart' show PrivateSettings;
export 'src/models/public_settings.dart' show PublicSettings;
export 'src/models/recipient.dart'
    show Recipient, NostrRecipient, SmtpRecipient;
export 'src/models/scheduled_email.dart'
    show ScheduledEmail, ScheduledEmailDvm, ScheduledEmailStatus;
export 'src/models/sender_verdict.dart';
export 'src/models/signature.dart';
export 'src/services/email_parser.dart' show EmailParser;
export 'src/utils/recipient_resolver.dart' show resolveRecipient;
export 'src/storage/database.dart' show NostrMailDatabase;
export 'src/utils/event_email_parser.dart' show parseEmailEvent;
export 'src/utils/html_to_text.dart' show htmlToText;
export 'src/utils/mail_domain.dart' show domainReceivesEmail;
export 'src/exceptions.dart';
