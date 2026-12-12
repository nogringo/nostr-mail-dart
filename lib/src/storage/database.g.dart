// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class Emails extends Table with TableInfo<Emails, EmailRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Emails(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _senderPubkeyMeta = const VerificationMeta(
    'senderPubkey',
  );
  late final GeneratedColumn<String> senderPubkey = GeneratedColumn<String>(
    'sender_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _senderKeyMeta = const VerificationMeta(
    'senderKey',
  );
  late final GeneratedColumn<String> senderKey = GeneratedColumn<String>(
    'sender_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _recipientPubkeyMeta = const VerificationMeta(
    'recipientPubkey',
  );
  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isPublicMeta = const VerificationMeta(
    'isPublic',
  );
  late final GeneratedColumn<bool> isPublic = GeneratedColumn<bool>(
    'is_public',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isBridgedMeta = const VerificationMeta(
    'isBridged',
  );
  late final GeneratedColumn<bool> isBridged = GeneratedColumn<bool>(
    'is_bridged',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lightMimeTextMeta = const VerificationMeta(
    'lightMimeText',
  );
  late final GeneratedColumn<String> lightMimeText = GeneratedColumn<String>(
    'light_mime_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _blossomHashMeta = const VerificationMeta(
    'blossomHash',
  );
  late final GeneratedColumn<String> blossomHash = GeneratedColumn<String>(
    'blossom_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _decryptionKeyMeta = const VerificationMeta(
    'decryptionKey',
  );
  late final GeneratedColumn<String> decryptionKey = GeneratedColumn<String>(
    'decryption_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _decryptionNonceMeta = const VerificationMeta(
    'decryptionNonce',
  );
  late final GeneratedColumn<String> decryptionNonce = GeneratedColumn<String>(
    'decryption_nonce',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fromAddressMeta = const VerificationMeta(
    'fromAddress',
  );
  late final GeneratedColumn<String> fromAddress = GeneratedColumn<String>(
    'from_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fromNameMeta = const VerificationMeta(
    'fromName',
  );
  late final GeneratedColumn<String> fromName = GeneratedColumn<String>(
    'from_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _bodyPlainMeta = const VerificationMeta(
    'bodyPlain',
  );
  late final GeneratedColumn<String> bodyPlain = GeneratedColumn<String>(
    'body_plain',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _previewMeta = const VerificationMeta(
    'preview',
  );
  late final GeneratedColumn<String> preview = GeneratedColumn<String>(
    'preview',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _toAddressesMeta = const VerificationMeta(
    'toAddresses',
  );
  late final GeneratedColumn<String> toAddresses = GeneratedColumn<String>(
    'to_addresses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'[]\'',
    defaultValue: const CustomExpression('\'[]\''),
  );
  static const VerificationMeta _ccAddressesMeta = const VerificationMeta(
    'ccAddresses',
  );
  late final GeneratedColumn<String> ccAddresses = GeneratedColumn<String>(
    'cc_addresses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'[]\'',
    defaultValue: const CustomExpression('\'[]\''),
  );
  static const VerificationMeta _bccAddressesMeta = const VerificationMeta(
    'bccAddresses',
  );
  late final GeneratedColumn<String> bccAddresses = GeneratedColumn<String>(
    'bcc_addresses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'[]\'',
    defaultValue: const CustomExpression('\'[]\''),
  );
  static const VerificationMeta _mailFromMeta = const VerificationMeta(
    'mailFrom',
  );
  late final GeneratedColumn<String> mailFrom = GeneratedColumn<String>(
    'mail_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _blobSizeMeta = const VerificationMeta(
    'blobSize',
  );
  late final GeneratedColumn<int> blobSize = GeneratedColumn<int>(
    'blob_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _downloadedMeta = const VerificationMeta(
    'downloaded',
  );
  late final GeneratedColumn<bool> downloaded = GeneratedColumn<bool>(
    'downloaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT TRUE',
    defaultValue: const CustomExpression('TRUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    senderPubkey,
    senderKey,
    recipientPubkey,
    isPublic,
    isBridged,
    lightMimeText,
    blossomHash,
    decryptionKey,
    decryptionNonce,
    createdAt,
    date,
    fromAddress,
    fromName,
    subject,
    bodyPlain,
    preview,
    toAddresses,
    ccAddresses,
    bccAddresses,
    mailFrom,
    blobSize,
    downloaded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'emails';
  @override
  VerificationContext validateIntegrity(
    Insertable<EmailRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sender_pubkey')) {
      context.handle(
        _senderPubkeyMeta,
        senderPubkey.isAcceptableOrUnknown(
          data['sender_pubkey']!,
          _senderPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_senderPubkeyMeta);
    }
    if (data.containsKey('sender_key')) {
      context.handle(
        _senderKeyMeta,
        senderKey.isAcceptableOrUnknown(data['sender_key']!, _senderKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_senderKeyMeta);
    }
    if (data.containsKey('recipient_pubkey')) {
      context.handle(
        _recipientPubkeyMeta,
        recipientPubkey.isAcceptableOrUnknown(
          data['recipient_pubkey']!,
          _recipientPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientPubkeyMeta);
    }
    if (data.containsKey('is_public')) {
      context.handle(
        _isPublicMeta,
        isPublic.isAcceptableOrUnknown(data['is_public']!, _isPublicMeta),
      );
    } else if (isInserting) {
      context.missing(_isPublicMeta);
    }
    if (data.containsKey('is_bridged')) {
      context.handle(
        _isBridgedMeta,
        isBridged.isAcceptableOrUnknown(data['is_bridged']!, _isBridgedMeta),
      );
    } else if (isInserting) {
      context.missing(_isBridgedMeta);
    }
    if (data.containsKey('light_mime_text')) {
      context.handle(
        _lightMimeTextMeta,
        lightMimeText.isAcceptableOrUnknown(
          data['light_mime_text']!,
          _lightMimeTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lightMimeTextMeta);
    }
    if (data.containsKey('blossom_hash')) {
      context.handle(
        _blossomHashMeta,
        blossomHash.isAcceptableOrUnknown(
          data['blossom_hash']!,
          _blossomHashMeta,
        ),
      );
    }
    if (data.containsKey('decryption_key')) {
      context.handle(
        _decryptionKeyMeta,
        decryptionKey.isAcceptableOrUnknown(
          data['decryption_key']!,
          _decryptionKeyMeta,
        ),
      );
    }
    if (data.containsKey('decryption_nonce')) {
      context.handle(
        _decryptionNonceMeta,
        decryptionNonce.isAcceptableOrUnknown(
          data['decryption_nonce']!,
          _decryptionNonceMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('from_address')) {
      context.handle(
        _fromAddressMeta,
        fromAddress.isAcceptableOrUnknown(
          data['from_address']!,
          _fromAddressMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromAddressMeta);
    }
    if (data.containsKey('from_name')) {
      context.handle(
        _fromNameMeta,
        fromName.isAcceptableOrUnknown(data['from_name']!, _fromNameMeta),
      );
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('body_plain')) {
      context.handle(
        _bodyPlainMeta,
        bodyPlain.isAcceptableOrUnknown(data['body_plain']!, _bodyPlainMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyPlainMeta);
    }
    if (data.containsKey('preview')) {
      context.handle(
        _previewMeta,
        preview.isAcceptableOrUnknown(data['preview']!, _previewMeta),
      );
    }
    if (data.containsKey('to_addresses')) {
      context.handle(
        _toAddressesMeta,
        toAddresses.isAcceptableOrUnknown(
          data['to_addresses']!,
          _toAddressesMeta,
        ),
      );
    }
    if (data.containsKey('cc_addresses')) {
      context.handle(
        _ccAddressesMeta,
        ccAddresses.isAcceptableOrUnknown(
          data['cc_addresses']!,
          _ccAddressesMeta,
        ),
      );
    }
    if (data.containsKey('bcc_addresses')) {
      context.handle(
        _bccAddressesMeta,
        bccAddresses.isAcceptableOrUnknown(
          data['bcc_addresses']!,
          _bccAddressesMeta,
        ),
      );
    }
    if (data.containsKey('mail_from')) {
      context.handle(
        _mailFromMeta,
        mailFrom.isAcceptableOrUnknown(data['mail_from']!, _mailFromMeta),
      );
    }
    if (data.containsKey('blob_size')) {
      context.handle(
        _blobSizeMeta,
        blobSize.isAcceptableOrUnknown(data['blob_size']!, _blobSizeMeta),
      );
    }
    if (data.containsKey('downloaded')) {
      context.handle(
        _downloadedMeta,
        downloaded.isAcceptableOrUnknown(data['downloaded']!, _downloadedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EmailRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmailRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      senderPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_pubkey'],
      )!,
      senderKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_key'],
      )!,
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      isPublic: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_public'],
      )!,
      isBridged: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_bridged'],
      )!,
      lightMimeText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}light_mime_text'],
      )!,
      blossomHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blossom_hash'],
      ),
      decryptionKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decryption_key'],
      ),
      decryptionNonce: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decryption_nonce'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      fromAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_address'],
      )!,
      fromName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_name'],
      ),
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      bodyPlain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_plain'],
      )!,
      preview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preview'],
      )!,
      toAddresses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_addresses'],
      )!,
      ccAddresses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cc_addresses'],
      )!,
      bccAddresses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bcc_addresses'],
      )!,
      mailFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mail_from'],
      ),
      blobSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}blob_size'],
      ),
      downloaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}downloaded'],
      )!,
    );
  }

  @override
  Emails createAlias(String alias) {
    return Emails(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class EmailRow extends DataClass implements Insertable<EmailRow> {
  final String id;
  final String senderPubkey;

  /// Lowercased in Dart: SQLite folds the case of ASCII only.
  final String senderKey;
  final String recipientPubkey;
  final bool isPublic;
  final bool isBridged;
  final String lightMimeText;
  final String? blossomHash;
  final String? decryptionKey;
  final String? decryptionNonce;
  final int createdAt;
  final int date;
  final String fromAddress;
  final String? fromName;
  final String subject;
  final String bodyPlain;
  final String preview;

  /// JSON arrays of {name, email}, so a listing draws the header line without
  /// reading light_mime_text.
  final String toAddresses;
  final String ccAddresses;
  final String bccAddresses;

  /// The rumor's mail-from tag: the envelope sender of a bridged email.
  final String? mailFrom;

  /// Bytes of the encrypted Blossom blob, null for an inline email. For one not
  /// downloaded, what its rumor declares or a server announced, if anything.
  final int? blobSize;

  /// False while the Blossom body waits for a download: the row then holds only
  /// what the rumor and seal tell.
  final bool downloaded;
  const EmailRow({
    required this.id,
    required this.senderPubkey,
    required this.senderKey,
    required this.recipientPubkey,
    required this.isPublic,
    required this.isBridged,
    required this.lightMimeText,
    this.blossomHash,
    this.decryptionKey,
    this.decryptionNonce,
    required this.createdAt,
    required this.date,
    required this.fromAddress,
    this.fromName,
    required this.subject,
    required this.bodyPlain,
    required this.preview,
    required this.toAddresses,
    required this.ccAddresses,
    required this.bccAddresses,
    this.mailFrom,
    this.blobSize,
    required this.downloaded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sender_pubkey'] = Variable<String>(senderPubkey);
    map['sender_key'] = Variable<String>(senderKey);
    map['recipient_pubkey'] = Variable<String>(recipientPubkey);
    map['is_public'] = Variable<bool>(isPublic);
    map['is_bridged'] = Variable<bool>(isBridged);
    map['light_mime_text'] = Variable<String>(lightMimeText);
    if (!nullToAbsent || blossomHash != null) {
      map['blossom_hash'] = Variable<String>(blossomHash);
    }
    if (!nullToAbsent || decryptionKey != null) {
      map['decryption_key'] = Variable<String>(decryptionKey);
    }
    if (!nullToAbsent || decryptionNonce != null) {
      map['decryption_nonce'] = Variable<String>(decryptionNonce);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['date'] = Variable<int>(date);
    map['from_address'] = Variable<String>(fromAddress);
    if (!nullToAbsent || fromName != null) {
      map['from_name'] = Variable<String>(fromName);
    }
    map['subject'] = Variable<String>(subject);
    map['body_plain'] = Variable<String>(bodyPlain);
    map['preview'] = Variable<String>(preview);
    map['to_addresses'] = Variable<String>(toAddresses);
    map['cc_addresses'] = Variable<String>(ccAddresses);
    map['bcc_addresses'] = Variable<String>(bccAddresses);
    if (!nullToAbsent || mailFrom != null) {
      map['mail_from'] = Variable<String>(mailFrom);
    }
    if (!nullToAbsent || blobSize != null) {
      map['blob_size'] = Variable<int>(blobSize);
    }
    map['downloaded'] = Variable<bool>(downloaded);
    return map;
  }

  EmailsCompanion toCompanion(bool nullToAbsent) {
    return EmailsCompanion(
      id: Value(id),
      senderPubkey: Value(senderPubkey),
      senderKey: Value(senderKey),
      recipientPubkey: Value(recipientPubkey),
      isPublic: Value(isPublic),
      isBridged: Value(isBridged),
      lightMimeText: Value(lightMimeText),
      blossomHash: blossomHash == null && nullToAbsent
          ? const Value.absent()
          : Value(blossomHash),
      decryptionKey: decryptionKey == null && nullToAbsent
          ? const Value.absent()
          : Value(decryptionKey),
      decryptionNonce: decryptionNonce == null && nullToAbsent
          ? const Value.absent()
          : Value(decryptionNonce),
      createdAt: Value(createdAt),
      date: Value(date),
      fromAddress: Value(fromAddress),
      fromName: fromName == null && nullToAbsent
          ? const Value.absent()
          : Value(fromName),
      subject: Value(subject),
      bodyPlain: Value(bodyPlain),
      preview: Value(preview),
      toAddresses: Value(toAddresses),
      ccAddresses: Value(ccAddresses),
      bccAddresses: Value(bccAddresses),
      mailFrom: mailFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(mailFrom),
      blobSize: blobSize == null && nullToAbsent
          ? const Value.absent()
          : Value(blobSize),
      downloaded: Value(downloaded),
    );
  }

  factory EmailRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmailRow(
      id: serializer.fromJson<String>(json['id']),
      senderPubkey: serializer.fromJson<String>(json['sender_pubkey']),
      senderKey: serializer.fromJson<String>(json['sender_key']),
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      isPublic: serializer.fromJson<bool>(json['is_public']),
      isBridged: serializer.fromJson<bool>(json['is_bridged']),
      lightMimeText: serializer.fromJson<String>(json['light_mime_text']),
      blossomHash: serializer.fromJson<String?>(json['blossom_hash']),
      decryptionKey: serializer.fromJson<String?>(json['decryption_key']),
      decryptionNonce: serializer.fromJson<String?>(json['decryption_nonce']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      date: serializer.fromJson<int>(json['date']),
      fromAddress: serializer.fromJson<String>(json['from_address']),
      fromName: serializer.fromJson<String?>(json['from_name']),
      subject: serializer.fromJson<String>(json['subject']),
      bodyPlain: serializer.fromJson<String>(json['body_plain']),
      preview: serializer.fromJson<String>(json['preview']),
      toAddresses: serializer.fromJson<String>(json['to_addresses']),
      ccAddresses: serializer.fromJson<String>(json['cc_addresses']),
      bccAddresses: serializer.fromJson<String>(json['bcc_addresses']),
      mailFrom: serializer.fromJson<String?>(json['mail_from']),
      blobSize: serializer.fromJson<int?>(json['blob_size']),
      downloaded: serializer.fromJson<bool>(json['downloaded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sender_pubkey': serializer.toJson<String>(senderPubkey),
      'sender_key': serializer.toJson<String>(senderKey),
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'is_public': serializer.toJson<bool>(isPublic),
      'is_bridged': serializer.toJson<bool>(isBridged),
      'light_mime_text': serializer.toJson<String>(lightMimeText),
      'blossom_hash': serializer.toJson<String?>(blossomHash),
      'decryption_key': serializer.toJson<String?>(decryptionKey),
      'decryption_nonce': serializer.toJson<String?>(decryptionNonce),
      'created_at': serializer.toJson<int>(createdAt),
      'date': serializer.toJson<int>(date),
      'from_address': serializer.toJson<String>(fromAddress),
      'from_name': serializer.toJson<String?>(fromName),
      'subject': serializer.toJson<String>(subject),
      'body_plain': serializer.toJson<String>(bodyPlain),
      'preview': serializer.toJson<String>(preview),
      'to_addresses': serializer.toJson<String>(toAddresses),
      'cc_addresses': serializer.toJson<String>(ccAddresses),
      'bcc_addresses': serializer.toJson<String>(bccAddresses),
      'mail_from': serializer.toJson<String?>(mailFrom),
      'blob_size': serializer.toJson<int?>(blobSize),
      'downloaded': serializer.toJson<bool>(downloaded),
    };
  }

  EmailRow copyWith({
    String? id,
    String? senderPubkey,
    String? senderKey,
    String? recipientPubkey,
    bool? isPublic,
    bool? isBridged,
    String? lightMimeText,
    Value<String?> blossomHash = const Value.absent(),
    Value<String?> decryptionKey = const Value.absent(),
    Value<String?> decryptionNonce = const Value.absent(),
    int? createdAt,
    int? date,
    String? fromAddress,
    Value<String?> fromName = const Value.absent(),
    String? subject,
    String? bodyPlain,
    String? preview,
    String? toAddresses,
    String? ccAddresses,
    String? bccAddresses,
    Value<String?> mailFrom = const Value.absent(),
    Value<int?> blobSize = const Value.absent(),
    bool? downloaded,
  }) => EmailRow(
    id: id ?? this.id,
    senderPubkey: senderPubkey ?? this.senderPubkey,
    senderKey: senderKey ?? this.senderKey,
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    isPublic: isPublic ?? this.isPublic,
    isBridged: isBridged ?? this.isBridged,
    lightMimeText: lightMimeText ?? this.lightMimeText,
    blossomHash: blossomHash.present ? blossomHash.value : this.blossomHash,
    decryptionKey: decryptionKey.present
        ? decryptionKey.value
        : this.decryptionKey,
    decryptionNonce: decryptionNonce.present
        ? decryptionNonce.value
        : this.decryptionNonce,
    createdAt: createdAt ?? this.createdAt,
    date: date ?? this.date,
    fromAddress: fromAddress ?? this.fromAddress,
    fromName: fromName.present ? fromName.value : this.fromName,
    subject: subject ?? this.subject,
    bodyPlain: bodyPlain ?? this.bodyPlain,
    preview: preview ?? this.preview,
    toAddresses: toAddresses ?? this.toAddresses,
    ccAddresses: ccAddresses ?? this.ccAddresses,
    bccAddresses: bccAddresses ?? this.bccAddresses,
    mailFrom: mailFrom.present ? mailFrom.value : this.mailFrom,
    blobSize: blobSize.present ? blobSize.value : this.blobSize,
    downloaded: downloaded ?? this.downloaded,
  );
  EmailRow copyWithCompanion(EmailsCompanion data) {
    return EmailRow(
      id: data.id.present ? data.id.value : this.id,
      senderPubkey: data.senderPubkey.present
          ? data.senderPubkey.value
          : this.senderPubkey,
      senderKey: data.senderKey.present ? data.senderKey.value : this.senderKey,
      recipientPubkey: data.recipientPubkey.present
          ? data.recipientPubkey.value
          : this.recipientPubkey,
      isPublic: data.isPublic.present ? data.isPublic.value : this.isPublic,
      isBridged: data.isBridged.present ? data.isBridged.value : this.isBridged,
      lightMimeText: data.lightMimeText.present
          ? data.lightMimeText.value
          : this.lightMimeText,
      blossomHash: data.blossomHash.present
          ? data.blossomHash.value
          : this.blossomHash,
      decryptionKey: data.decryptionKey.present
          ? data.decryptionKey.value
          : this.decryptionKey,
      decryptionNonce: data.decryptionNonce.present
          ? data.decryptionNonce.value
          : this.decryptionNonce,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      date: data.date.present ? data.date.value : this.date,
      fromAddress: data.fromAddress.present
          ? data.fromAddress.value
          : this.fromAddress,
      fromName: data.fromName.present ? data.fromName.value : this.fromName,
      subject: data.subject.present ? data.subject.value : this.subject,
      bodyPlain: data.bodyPlain.present ? data.bodyPlain.value : this.bodyPlain,
      preview: data.preview.present ? data.preview.value : this.preview,
      toAddresses: data.toAddresses.present
          ? data.toAddresses.value
          : this.toAddresses,
      ccAddresses: data.ccAddresses.present
          ? data.ccAddresses.value
          : this.ccAddresses,
      bccAddresses: data.bccAddresses.present
          ? data.bccAddresses.value
          : this.bccAddresses,
      mailFrom: data.mailFrom.present ? data.mailFrom.value : this.mailFrom,
      blobSize: data.blobSize.present ? data.blobSize.value : this.blobSize,
      downloaded: data.downloaded.present
          ? data.downloaded.value
          : this.downloaded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmailRow(')
          ..write('id: $id, ')
          ..write('senderPubkey: $senderPubkey, ')
          ..write('senderKey: $senderKey, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('isPublic: $isPublic, ')
          ..write('isBridged: $isBridged, ')
          ..write('lightMimeText: $lightMimeText, ')
          ..write('blossomHash: $blossomHash, ')
          ..write('decryptionKey: $decryptionKey, ')
          ..write('decryptionNonce: $decryptionNonce, ')
          ..write('createdAt: $createdAt, ')
          ..write('date: $date, ')
          ..write('fromAddress: $fromAddress, ')
          ..write('fromName: $fromName, ')
          ..write('subject: $subject, ')
          ..write('bodyPlain: $bodyPlain, ')
          ..write('preview: $preview, ')
          ..write('toAddresses: $toAddresses, ')
          ..write('ccAddresses: $ccAddresses, ')
          ..write('bccAddresses: $bccAddresses, ')
          ..write('mailFrom: $mailFrom, ')
          ..write('blobSize: $blobSize, ')
          ..write('downloaded: $downloaded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    senderPubkey,
    senderKey,
    recipientPubkey,
    isPublic,
    isBridged,
    lightMimeText,
    blossomHash,
    decryptionKey,
    decryptionNonce,
    createdAt,
    date,
    fromAddress,
    fromName,
    subject,
    bodyPlain,
    preview,
    toAddresses,
    ccAddresses,
    bccAddresses,
    mailFrom,
    blobSize,
    downloaded,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmailRow &&
          other.id == this.id &&
          other.senderPubkey == this.senderPubkey &&
          other.senderKey == this.senderKey &&
          other.recipientPubkey == this.recipientPubkey &&
          other.isPublic == this.isPublic &&
          other.isBridged == this.isBridged &&
          other.lightMimeText == this.lightMimeText &&
          other.blossomHash == this.blossomHash &&
          other.decryptionKey == this.decryptionKey &&
          other.decryptionNonce == this.decryptionNonce &&
          other.createdAt == this.createdAt &&
          other.date == this.date &&
          other.fromAddress == this.fromAddress &&
          other.fromName == this.fromName &&
          other.subject == this.subject &&
          other.bodyPlain == this.bodyPlain &&
          other.preview == this.preview &&
          other.toAddresses == this.toAddresses &&
          other.ccAddresses == this.ccAddresses &&
          other.bccAddresses == this.bccAddresses &&
          other.mailFrom == this.mailFrom &&
          other.blobSize == this.blobSize &&
          other.downloaded == this.downloaded);
}

class EmailsCompanion extends UpdateCompanion<EmailRow> {
  final Value<String> id;
  final Value<String> senderPubkey;
  final Value<String> senderKey;
  final Value<String> recipientPubkey;
  final Value<bool> isPublic;
  final Value<bool> isBridged;
  final Value<String> lightMimeText;
  final Value<String?> blossomHash;
  final Value<String?> decryptionKey;
  final Value<String?> decryptionNonce;
  final Value<int> createdAt;
  final Value<int> date;
  final Value<String> fromAddress;
  final Value<String?> fromName;
  final Value<String> subject;
  final Value<String> bodyPlain;
  final Value<String> preview;
  final Value<String> toAddresses;
  final Value<String> ccAddresses;
  final Value<String> bccAddresses;
  final Value<String?> mailFrom;
  final Value<int?> blobSize;
  final Value<bool> downloaded;
  final Value<int> rowid;
  const EmailsCompanion({
    this.id = const Value.absent(),
    this.senderPubkey = const Value.absent(),
    this.senderKey = const Value.absent(),
    this.recipientPubkey = const Value.absent(),
    this.isPublic = const Value.absent(),
    this.isBridged = const Value.absent(),
    this.lightMimeText = const Value.absent(),
    this.blossomHash = const Value.absent(),
    this.decryptionKey = const Value.absent(),
    this.decryptionNonce = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.date = const Value.absent(),
    this.fromAddress = const Value.absent(),
    this.fromName = const Value.absent(),
    this.subject = const Value.absent(),
    this.bodyPlain = const Value.absent(),
    this.preview = const Value.absent(),
    this.toAddresses = const Value.absent(),
    this.ccAddresses = const Value.absent(),
    this.bccAddresses = const Value.absent(),
    this.mailFrom = const Value.absent(),
    this.blobSize = const Value.absent(),
    this.downloaded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmailsCompanion.insert({
    required String id,
    required String senderPubkey,
    required String senderKey,
    required String recipientPubkey,
    required bool isPublic,
    required bool isBridged,
    required String lightMimeText,
    this.blossomHash = const Value.absent(),
    this.decryptionKey = const Value.absent(),
    this.decryptionNonce = const Value.absent(),
    required int createdAt,
    required int date,
    required String fromAddress,
    this.fromName = const Value.absent(),
    required String subject,
    required String bodyPlain,
    this.preview = const Value.absent(),
    this.toAddresses = const Value.absent(),
    this.ccAddresses = const Value.absent(),
    this.bccAddresses = const Value.absent(),
    this.mailFrom = const Value.absent(),
    this.blobSize = const Value.absent(),
    this.downloaded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       senderPubkey = Value(senderPubkey),
       senderKey = Value(senderKey),
       recipientPubkey = Value(recipientPubkey),
       isPublic = Value(isPublic),
       isBridged = Value(isBridged),
       lightMimeText = Value(lightMimeText),
       createdAt = Value(createdAt),
       date = Value(date),
       fromAddress = Value(fromAddress),
       subject = Value(subject),
       bodyPlain = Value(bodyPlain);
  static Insertable<EmailRow> custom({
    Expression<String>? id,
    Expression<String>? senderPubkey,
    Expression<String>? senderKey,
    Expression<String>? recipientPubkey,
    Expression<bool>? isPublic,
    Expression<bool>? isBridged,
    Expression<String>? lightMimeText,
    Expression<String>? blossomHash,
    Expression<String>? decryptionKey,
    Expression<String>? decryptionNonce,
    Expression<int>? createdAt,
    Expression<int>? date,
    Expression<String>? fromAddress,
    Expression<String>? fromName,
    Expression<String>? subject,
    Expression<String>? bodyPlain,
    Expression<String>? preview,
    Expression<String>? toAddresses,
    Expression<String>? ccAddresses,
    Expression<String>? bccAddresses,
    Expression<String>? mailFrom,
    Expression<int>? blobSize,
    Expression<bool>? downloaded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (senderPubkey != null) 'sender_pubkey': senderPubkey,
      if (senderKey != null) 'sender_key': senderKey,
      if (recipientPubkey != null) 'recipient_pubkey': recipientPubkey,
      if (isPublic != null) 'is_public': isPublic,
      if (isBridged != null) 'is_bridged': isBridged,
      if (lightMimeText != null) 'light_mime_text': lightMimeText,
      if (blossomHash != null) 'blossom_hash': blossomHash,
      if (decryptionKey != null) 'decryption_key': decryptionKey,
      if (decryptionNonce != null) 'decryption_nonce': decryptionNonce,
      if (createdAt != null) 'created_at': createdAt,
      if (date != null) 'date': date,
      if (fromAddress != null) 'from_address': fromAddress,
      if (fromName != null) 'from_name': fromName,
      if (subject != null) 'subject': subject,
      if (bodyPlain != null) 'body_plain': bodyPlain,
      if (preview != null) 'preview': preview,
      if (toAddresses != null) 'to_addresses': toAddresses,
      if (ccAddresses != null) 'cc_addresses': ccAddresses,
      if (bccAddresses != null) 'bcc_addresses': bccAddresses,
      if (mailFrom != null) 'mail_from': mailFrom,
      if (blobSize != null) 'blob_size': blobSize,
      if (downloaded != null) 'downloaded': downloaded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmailsCompanion copyWith({
    Value<String>? id,
    Value<String>? senderPubkey,
    Value<String>? senderKey,
    Value<String>? recipientPubkey,
    Value<bool>? isPublic,
    Value<bool>? isBridged,
    Value<String>? lightMimeText,
    Value<String?>? blossomHash,
    Value<String?>? decryptionKey,
    Value<String?>? decryptionNonce,
    Value<int>? createdAt,
    Value<int>? date,
    Value<String>? fromAddress,
    Value<String?>? fromName,
    Value<String>? subject,
    Value<String>? bodyPlain,
    Value<String>? preview,
    Value<String>? toAddresses,
    Value<String>? ccAddresses,
    Value<String>? bccAddresses,
    Value<String?>? mailFrom,
    Value<int?>? blobSize,
    Value<bool>? downloaded,
    Value<int>? rowid,
  }) {
    return EmailsCompanion(
      id: id ?? this.id,
      senderPubkey: senderPubkey ?? this.senderPubkey,
      senderKey: senderKey ?? this.senderKey,
      recipientPubkey: recipientPubkey ?? this.recipientPubkey,
      isPublic: isPublic ?? this.isPublic,
      isBridged: isBridged ?? this.isBridged,
      lightMimeText: lightMimeText ?? this.lightMimeText,
      blossomHash: blossomHash ?? this.blossomHash,
      decryptionKey: decryptionKey ?? this.decryptionKey,
      decryptionNonce: decryptionNonce ?? this.decryptionNonce,
      createdAt: createdAt ?? this.createdAt,
      date: date ?? this.date,
      fromAddress: fromAddress ?? this.fromAddress,
      fromName: fromName ?? this.fromName,
      subject: subject ?? this.subject,
      bodyPlain: bodyPlain ?? this.bodyPlain,
      preview: preview ?? this.preview,
      toAddresses: toAddresses ?? this.toAddresses,
      ccAddresses: ccAddresses ?? this.ccAddresses,
      bccAddresses: bccAddresses ?? this.bccAddresses,
      mailFrom: mailFrom ?? this.mailFrom,
      blobSize: blobSize ?? this.blobSize,
      downloaded: downloaded ?? this.downloaded,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (senderPubkey.present) {
      map['sender_pubkey'] = Variable<String>(senderPubkey.value);
    }
    if (senderKey.present) {
      map['sender_key'] = Variable<String>(senderKey.value);
    }
    if (recipientPubkey.present) {
      map['recipient_pubkey'] = Variable<String>(recipientPubkey.value);
    }
    if (isPublic.present) {
      map['is_public'] = Variable<bool>(isPublic.value);
    }
    if (isBridged.present) {
      map['is_bridged'] = Variable<bool>(isBridged.value);
    }
    if (lightMimeText.present) {
      map['light_mime_text'] = Variable<String>(lightMimeText.value);
    }
    if (blossomHash.present) {
      map['blossom_hash'] = Variable<String>(blossomHash.value);
    }
    if (decryptionKey.present) {
      map['decryption_key'] = Variable<String>(decryptionKey.value);
    }
    if (decryptionNonce.present) {
      map['decryption_nonce'] = Variable<String>(decryptionNonce.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (fromAddress.present) {
      map['from_address'] = Variable<String>(fromAddress.value);
    }
    if (fromName.present) {
      map['from_name'] = Variable<String>(fromName.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (bodyPlain.present) {
      map['body_plain'] = Variable<String>(bodyPlain.value);
    }
    if (preview.present) {
      map['preview'] = Variable<String>(preview.value);
    }
    if (toAddresses.present) {
      map['to_addresses'] = Variable<String>(toAddresses.value);
    }
    if (ccAddresses.present) {
      map['cc_addresses'] = Variable<String>(ccAddresses.value);
    }
    if (bccAddresses.present) {
      map['bcc_addresses'] = Variable<String>(bccAddresses.value);
    }
    if (mailFrom.present) {
      map['mail_from'] = Variable<String>(mailFrom.value);
    }
    if (blobSize.present) {
      map['blob_size'] = Variable<int>(blobSize.value);
    }
    if (downloaded.present) {
      map['downloaded'] = Variable<bool>(downloaded.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmailsCompanion(')
          ..write('id: $id, ')
          ..write('senderPubkey: $senderPubkey, ')
          ..write('senderKey: $senderKey, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('isPublic: $isPublic, ')
          ..write('isBridged: $isBridged, ')
          ..write('lightMimeText: $lightMimeText, ')
          ..write('blossomHash: $blossomHash, ')
          ..write('decryptionKey: $decryptionKey, ')
          ..write('decryptionNonce: $decryptionNonce, ')
          ..write('createdAt: $createdAt, ')
          ..write('date: $date, ')
          ..write('fromAddress: $fromAddress, ')
          ..write('fromName: $fromName, ')
          ..write('subject: $subject, ')
          ..write('bodyPlain: $bodyPlain, ')
          ..write('preview: $preview, ')
          ..write('toAddresses: $toAddresses, ')
          ..write('ccAddresses: $ccAddresses, ')
          ..write('bccAddresses: $bccAddresses, ')
          ..write('mailFrom: $mailFrom, ')
          ..write('blobSize: $blobSize, ')
          ..write('downloaded: $downloaded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Attachments extends Table with TableInfo<Attachments, AttachmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Attachments(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _emailIdMeta = const VerificationMeta(
    'emailId',
  );
  late final GeneratedColumn<String> emailId = GeneratedColumn<String>(
    'email_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES emails(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _filenameMeta = const VerificationMeta(
    'filename',
  );
  late final GeneratedColumn<String> filename = GeneratedColumn<String>(
    'filename',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _contentTypeMeta = const VerificationMeta(
    'contentType',
  );
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
    'content_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  late final GeneratedColumn<String> contentId = GeneratedColumn<String>(
    'content_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    emailId,
    position,
    filename,
    contentType,
    size,
    sha256,
    contentId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttachmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('email_id')) {
      context.handle(
        _emailIdMeta,
        emailId.isAcceptableOrUnknown(data['email_id']!, _emailIdMeta),
      );
    } else if (isInserting) {
      context.missing(_emailIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('filename')) {
      context.handle(
        _filenameMeta,
        filename.isAcceptableOrUnknown(data['filename']!, _filenameMeta),
      );
    }
    if (data.containsKey('content_type')) {
      context.handle(
        _contentTypeMeta,
        contentType.isAcceptableOrUnknown(
          data['content_type']!,
          _contentTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentTypeMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {emailId, position};
  @override
  AttachmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttachmentRow(
      emailId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      filename: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filename'],
      ),
      contentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_type'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_id'],
      ),
    );
  }

  @override
  Attachments createAlias(String alias) {
    return Attachments(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(email_id, position)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AttachmentRow extends DataClass implements Insertable<AttachmentRow> {
  final String emailId;
  final int position;
  final String? filename;
  final String contentType;
  final int size;
  final String sha256;
  final String? contentId;
  const AttachmentRow({
    required this.emailId,
    required this.position,
    this.filename,
    required this.contentType,
    required this.size,
    required this.sha256,
    this.contentId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['email_id'] = Variable<String>(emailId);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || filename != null) {
      map['filename'] = Variable<String>(filename);
    }
    map['content_type'] = Variable<String>(contentType);
    map['size'] = Variable<int>(size);
    map['sha256'] = Variable<String>(sha256);
    if (!nullToAbsent || contentId != null) {
      map['content_id'] = Variable<String>(contentId);
    }
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      emailId: Value(emailId),
      position: Value(position),
      filename: filename == null && nullToAbsent
          ? const Value.absent()
          : Value(filename),
      contentType: Value(contentType),
      size: Value(size),
      sha256: Value(sha256),
      contentId: contentId == null && nullToAbsent
          ? const Value.absent()
          : Value(contentId),
    );
  }

  factory AttachmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttachmentRow(
      emailId: serializer.fromJson<String>(json['email_id']),
      position: serializer.fromJson<int>(json['position']),
      filename: serializer.fromJson<String?>(json['filename']),
      contentType: serializer.fromJson<String>(json['content_type']),
      size: serializer.fromJson<int>(json['size']),
      sha256: serializer.fromJson<String>(json['sha256']),
      contentId: serializer.fromJson<String?>(json['content_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'email_id': serializer.toJson<String>(emailId),
      'position': serializer.toJson<int>(position),
      'filename': serializer.toJson<String?>(filename),
      'content_type': serializer.toJson<String>(contentType),
      'size': serializer.toJson<int>(size),
      'sha256': serializer.toJson<String>(sha256),
      'content_id': serializer.toJson<String?>(contentId),
    };
  }

  AttachmentRow copyWith({
    String? emailId,
    int? position,
    Value<String?> filename = const Value.absent(),
    String? contentType,
    int? size,
    String? sha256,
    Value<String?> contentId = const Value.absent(),
  }) => AttachmentRow(
    emailId: emailId ?? this.emailId,
    position: position ?? this.position,
    filename: filename.present ? filename.value : this.filename,
    contentType: contentType ?? this.contentType,
    size: size ?? this.size,
    sha256: sha256 ?? this.sha256,
    contentId: contentId.present ? contentId.value : this.contentId,
  );
  AttachmentRow copyWithCompanion(AttachmentsCompanion data) {
    return AttachmentRow(
      emailId: data.emailId.present ? data.emailId.value : this.emailId,
      position: data.position.present ? data.position.value : this.position,
      filename: data.filename.present ? data.filename.value : this.filename,
      contentType: data.contentType.present
          ? data.contentType.value
          : this.contentType,
      size: data.size.present ? data.size.value : this.size,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentRow(')
          ..write('emailId: $emailId, ')
          ..write('position: $position, ')
          ..write('filename: $filename, ')
          ..write('contentType: $contentType, ')
          ..write('size: $size, ')
          ..write('sha256: $sha256, ')
          ..write('contentId: $contentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    emailId,
    position,
    filename,
    contentType,
    size,
    sha256,
    contentId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttachmentRow &&
          other.emailId == this.emailId &&
          other.position == this.position &&
          other.filename == this.filename &&
          other.contentType == this.contentType &&
          other.size == this.size &&
          other.sha256 == this.sha256 &&
          other.contentId == this.contentId);
}

class AttachmentsCompanion extends UpdateCompanion<AttachmentRow> {
  final Value<String> emailId;
  final Value<int> position;
  final Value<String?> filename;
  final Value<String> contentType;
  final Value<int> size;
  final Value<String> sha256;
  final Value<String?> contentId;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.emailId = const Value.absent(),
    this.position = const Value.absent(),
    this.filename = const Value.absent(),
    this.contentType = const Value.absent(),
    this.size = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.contentId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String emailId,
    required int position,
    this.filename = const Value.absent(),
    required String contentType,
    required int size,
    required String sha256,
    this.contentId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : emailId = Value(emailId),
       position = Value(position),
       contentType = Value(contentType),
       size = Value(size),
       sha256 = Value(sha256);
  static Insertable<AttachmentRow> custom({
    Expression<String>? emailId,
    Expression<int>? position,
    Expression<String>? filename,
    Expression<String>? contentType,
    Expression<int>? size,
    Expression<String>? sha256,
    Expression<String>? contentId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (emailId != null) 'email_id': emailId,
      if (position != null) 'position': position,
      if (filename != null) 'filename': filename,
      if (contentType != null) 'content_type': contentType,
      if (size != null) 'size': size,
      if (sha256 != null) 'sha256': sha256,
      if (contentId != null) 'content_id': contentId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? emailId,
    Value<int>? position,
    Value<String?>? filename,
    Value<String>? contentType,
    Value<int>? size,
    Value<String>? sha256,
    Value<String?>? contentId,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      emailId: emailId ?? this.emailId,
      position: position ?? this.position,
      filename: filename ?? this.filename,
      contentType: contentType ?? this.contentType,
      size: size ?? this.size,
      sha256: sha256 ?? this.sha256,
      contentId: contentId ?? this.contentId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (emailId.present) {
      map['email_id'] = Variable<String>(emailId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (filename.present) {
      map['filename'] = Variable<String>(filename.value);
    }
    if (contentType.present) {
      map['content_type'] = Variable<String>(contentType.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (contentId.present) {
      map['content_id'] = Variable<String>(contentId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('emailId: $emailId, ')
          ..write('position: $position, ')
          ..write('filename: $filename, ')
          ..write('contentType: $contentType, ')
          ..write('size: $size, ')
          ..write('sha256: $sha256, ')
          ..write('contentId: $contentId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Labels extends Table with TableInfo<Labels, LabelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Labels(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _labelEventIdMeta = const VerificationMeta(
    'labelEventId',
  );
  late final GeneratedColumn<String> labelEventId = GeneratedColumn<String>(
    'label_event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _emailIdMeta = const VerificationMeta(
    'emailId',
  );
  late final GeneratedColumn<String> emailId = GeneratedColumn<String>(
    'email_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _wrapIdMeta = const VerificationMeta('wrapId');
  late final GeneratedColumn<String> wrapId = GeneratedColumn<String>(
    'wrap_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  late final GeneratedColumn<int> timestamp = GeneratedColumn<int>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _recipientPubkeyMeta = const VerificationMeta(
    'recipientPubkey',
  );
  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _prevFolderMeta = const VerificationMeta(
    'prevFolder',
  );
  late final GeneratedColumn<String> prevFolder = GeneratedColumn<String>(
    'prev_folder',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    labelEventId,
    emailId,
    label,
    wrapId,
    timestamp,
    recipientPubkey,
    prevFolder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'labels';
  @override
  VerificationContext validateIntegrity(
    Insertable<LabelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('label_event_id')) {
      context.handle(
        _labelEventIdMeta,
        labelEventId.isAcceptableOrUnknown(
          data['label_event_id']!,
          _labelEventIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_labelEventIdMeta);
    }
    if (data.containsKey('email_id')) {
      context.handle(
        _emailIdMeta,
        emailId.isAcceptableOrUnknown(data['email_id']!, _emailIdMeta),
      );
    } else if (isInserting) {
      context.missing(_emailIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('wrap_id')) {
      context.handle(
        _wrapIdMeta,
        wrapId.isAcceptableOrUnknown(data['wrap_id']!, _wrapIdMeta),
      );
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('recipient_pubkey')) {
      context.handle(
        _recipientPubkeyMeta,
        recipientPubkey.isAcceptableOrUnknown(
          data['recipient_pubkey']!,
          _recipientPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientPubkeyMeta);
    }
    if (data.containsKey('prev_folder')) {
      context.handle(
        _prevFolderMeta,
        prevFolder.isAcceptableOrUnknown(data['prev_folder']!, _prevFolderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {labelEventId};
  @override
  LabelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LabelRow(
      labelEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_event_id'],
      )!,
      emailId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      wrapId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wrap_id'],
      ),
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timestamp'],
      )!,
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      prevFolder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prev_folder'],
      ),
    );
  }

  @override
  Labels createAlias(String alias) {
    return Labels(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class LabelRow extends DataClass implements Insertable<LabelRow> {
  final String labelEventId;
  final String emailId;
  final String label;

  /// The gift wrap that carried the label, which is what a deletion names.
  /// Null for a label published in clear.
  final String? wrapId;
  final int timestamp;
  final String recipientPubkey;

  /// The user folder a folder:trash or folder:archive label moved the email out
  /// of, applied again on restore.
  final String? prevFolder;
  const LabelRow({
    required this.labelEventId,
    required this.emailId,
    required this.label,
    this.wrapId,
    required this.timestamp,
    required this.recipientPubkey,
    this.prevFolder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['label_event_id'] = Variable<String>(labelEventId);
    map['email_id'] = Variable<String>(emailId);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || wrapId != null) {
      map['wrap_id'] = Variable<String>(wrapId);
    }
    map['timestamp'] = Variable<int>(timestamp);
    map['recipient_pubkey'] = Variable<String>(recipientPubkey);
    if (!nullToAbsent || prevFolder != null) {
      map['prev_folder'] = Variable<String>(prevFolder);
    }
    return map;
  }

  LabelsCompanion toCompanion(bool nullToAbsent) {
    return LabelsCompanion(
      labelEventId: Value(labelEventId),
      emailId: Value(emailId),
      label: Value(label),
      wrapId: wrapId == null && nullToAbsent
          ? const Value.absent()
          : Value(wrapId),
      timestamp: Value(timestamp),
      recipientPubkey: Value(recipientPubkey),
      prevFolder: prevFolder == null && nullToAbsent
          ? const Value.absent()
          : Value(prevFolder),
    );
  }

  factory LabelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LabelRow(
      labelEventId: serializer.fromJson<String>(json['label_event_id']),
      emailId: serializer.fromJson<String>(json['email_id']),
      label: serializer.fromJson<String>(json['label']),
      wrapId: serializer.fromJson<String?>(json['wrap_id']),
      timestamp: serializer.fromJson<int>(json['timestamp']),
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      prevFolder: serializer.fromJson<String?>(json['prev_folder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'label_event_id': serializer.toJson<String>(labelEventId),
      'email_id': serializer.toJson<String>(emailId),
      'label': serializer.toJson<String>(label),
      'wrap_id': serializer.toJson<String?>(wrapId),
      'timestamp': serializer.toJson<int>(timestamp),
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'prev_folder': serializer.toJson<String?>(prevFolder),
    };
  }

  LabelRow copyWith({
    String? labelEventId,
    String? emailId,
    String? label,
    Value<String?> wrapId = const Value.absent(),
    int? timestamp,
    String? recipientPubkey,
    Value<String?> prevFolder = const Value.absent(),
  }) => LabelRow(
    labelEventId: labelEventId ?? this.labelEventId,
    emailId: emailId ?? this.emailId,
    label: label ?? this.label,
    wrapId: wrapId.present ? wrapId.value : this.wrapId,
    timestamp: timestamp ?? this.timestamp,
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    prevFolder: prevFolder.present ? prevFolder.value : this.prevFolder,
  );
  LabelRow copyWithCompanion(LabelsCompanion data) {
    return LabelRow(
      labelEventId: data.labelEventId.present
          ? data.labelEventId.value
          : this.labelEventId,
      emailId: data.emailId.present ? data.emailId.value : this.emailId,
      label: data.label.present ? data.label.value : this.label,
      wrapId: data.wrapId.present ? data.wrapId.value : this.wrapId,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      recipientPubkey: data.recipientPubkey.present
          ? data.recipientPubkey.value
          : this.recipientPubkey,
      prevFolder: data.prevFolder.present
          ? data.prevFolder.value
          : this.prevFolder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LabelRow(')
          ..write('labelEventId: $labelEventId, ')
          ..write('emailId: $emailId, ')
          ..write('label: $label, ')
          ..write('wrapId: $wrapId, ')
          ..write('timestamp: $timestamp, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('prevFolder: $prevFolder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    labelEventId,
    emailId,
    label,
    wrapId,
    timestamp,
    recipientPubkey,
    prevFolder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LabelRow &&
          other.labelEventId == this.labelEventId &&
          other.emailId == this.emailId &&
          other.label == this.label &&
          other.wrapId == this.wrapId &&
          other.timestamp == this.timestamp &&
          other.recipientPubkey == this.recipientPubkey &&
          other.prevFolder == this.prevFolder);
}

class LabelsCompanion extends UpdateCompanion<LabelRow> {
  final Value<String> labelEventId;
  final Value<String> emailId;
  final Value<String> label;
  final Value<String?> wrapId;
  final Value<int> timestamp;
  final Value<String> recipientPubkey;
  final Value<String?> prevFolder;
  final Value<int> rowid;
  const LabelsCompanion({
    this.labelEventId = const Value.absent(),
    this.emailId = const Value.absent(),
    this.label = const Value.absent(),
    this.wrapId = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.recipientPubkey = const Value.absent(),
    this.prevFolder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LabelsCompanion.insert({
    required String labelEventId,
    required String emailId,
    required String label,
    this.wrapId = const Value.absent(),
    required int timestamp,
    required String recipientPubkey,
    this.prevFolder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : labelEventId = Value(labelEventId),
       emailId = Value(emailId),
       label = Value(label),
       timestamp = Value(timestamp),
       recipientPubkey = Value(recipientPubkey);
  static Insertable<LabelRow> custom({
    Expression<String>? labelEventId,
    Expression<String>? emailId,
    Expression<String>? label,
    Expression<String>? wrapId,
    Expression<int>? timestamp,
    Expression<String>? recipientPubkey,
    Expression<String>? prevFolder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (labelEventId != null) 'label_event_id': labelEventId,
      if (emailId != null) 'email_id': emailId,
      if (label != null) 'label': label,
      if (wrapId != null) 'wrap_id': wrapId,
      if (timestamp != null) 'timestamp': timestamp,
      if (recipientPubkey != null) 'recipient_pubkey': recipientPubkey,
      if (prevFolder != null) 'prev_folder': prevFolder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LabelsCompanion copyWith({
    Value<String>? labelEventId,
    Value<String>? emailId,
    Value<String>? label,
    Value<String?>? wrapId,
    Value<int>? timestamp,
    Value<String>? recipientPubkey,
    Value<String?>? prevFolder,
    Value<int>? rowid,
  }) {
    return LabelsCompanion(
      labelEventId: labelEventId ?? this.labelEventId,
      emailId: emailId ?? this.emailId,
      label: label ?? this.label,
      wrapId: wrapId ?? this.wrapId,
      timestamp: timestamp ?? this.timestamp,
      recipientPubkey: recipientPubkey ?? this.recipientPubkey,
      prevFolder: prevFolder ?? this.prevFolder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (labelEventId.present) {
      map['label_event_id'] = Variable<String>(labelEventId.value);
    }
    if (emailId.present) {
      map['email_id'] = Variable<String>(emailId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (wrapId.present) {
      map['wrap_id'] = Variable<String>(wrapId.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<int>(timestamp.value);
    }
    if (recipientPubkey.present) {
      map['recipient_pubkey'] = Variable<String>(recipientPubkey.value);
    }
    if (prevFolder.present) {
      map['prev_folder'] = Variable<String>(prevFolder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LabelsCompanion(')
          ..write('labelEventId: $labelEventId, ')
          ..write('emailId: $emailId, ')
          ..write('label: $label, ')
          ..write('wrapId: $wrapId, ')
          ..write('timestamp: $timestamp, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('prevFolder: $prevFolder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Matches extends Table with TableInfo<Matches, MatchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Matches(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _emailIdMeta = const VerificationMeta(
    'emailId',
  );
  late final GeneratedColumn<String> emailId = GeneratedColumn<String>(
    'email_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES emails(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _recipientPubkeyMeta = const VerificationMeta(
    'recipientPubkey',
  );
  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isFolderMeta = const VerificationMeta(
    'isFolder',
  );
  late final GeneratedColumn<bool> isFolder = GeneratedColumn<bool>(
    'is_folder',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    emailId,
    recipientPubkey,
    entryId,
    isFolder,
    rank,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('email_id')) {
      context.handle(
        _emailIdMeta,
        emailId.isAcceptableOrUnknown(data['email_id']!, _emailIdMeta),
      );
    } else if (isInserting) {
      context.missing(_emailIdMeta);
    }
    if (data.containsKey('recipient_pubkey')) {
      context.handle(
        _recipientPubkeyMeta,
        recipientPubkey.isAcceptableOrUnknown(
          data['recipient_pubkey']!,
          _recipientPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientPubkeyMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('is_folder')) {
      context.handle(
        _isFolderMeta,
        isFolder.isAcceptableOrUnknown(data['is_folder']!, _isFolderMeta),
      );
    } else if (isInserting) {
      context.missing(_isFolderMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {emailId, entryId};
  @override
  MatchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatchRow(
      emailId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email_id'],
      )!,
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      isFolder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_folder'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
    );
  }

  @override
  Matches createAlias(String alias) {
    return Matches(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(email_id, entry_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class MatchRow extends DataClass implements Insertable<MatchRow> {
  final String emailId;
  final String recipientPubkey;
  final String entryId;
  final bool isFolder;

  /// The folder's place in display order: the first match wins.
  final int rank;
  const MatchRow({
    required this.emailId,
    required this.recipientPubkey,
    required this.entryId,
    required this.isFolder,
    required this.rank,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['email_id'] = Variable<String>(emailId);
    map['recipient_pubkey'] = Variable<String>(recipientPubkey);
    map['entry_id'] = Variable<String>(entryId);
    map['is_folder'] = Variable<bool>(isFolder);
    map['rank'] = Variable<int>(rank);
    return map;
  }

  MatchesCompanion toCompanion(bool nullToAbsent) {
    return MatchesCompanion(
      emailId: Value(emailId),
      recipientPubkey: Value(recipientPubkey),
      entryId: Value(entryId),
      isFolder: Value(isFolder),
      rank: Value(rank),
    );
  }

  factory MatchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatchRow(
      emailId: serializer.fromJson<String>(json['email_id']),
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      entryId: serializer.fromJson<String>(json['entry_id']),
      isFolder: serializer.fromJson<bool>(json['is_folder']),
      rank: serializer.fromJson<int>(json['rank']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'email_id': serializer.toJson<String>(emailId),
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'entry_id': serializer.toJson<String>(entryId),
      'is_folder': serializer.toJson<bool>(isFolder),
      'rank': serializer.toJson<int>(rank),
    };
  }

  MatchRow copyWith({
    String? emailId,
    String? recipientPubkey,
    String? entryId,
    bool? isFolder,
    int? rank,
  }) => MatchRow(
    emailId: emailId ?? this.emailId,
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    entryId: entryId ?? this.entryId,
    isFolder: isFolder ?? this.isFolder,
    rank: rank ?? this.rank,
  );
  MatchRow copyWithCompanion(MatchesCompanion data) {
    return MatchRow(
      emailId: data.emailId.present ? data.emailId.value : this.emailId,
      recipientPubkey: data.recipientPubkey.present
          ? data.recipientPubkey.value
          : this.recipientPubkey,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      isFolder: data.isFolder.present ? data.isFolder.value : this.isFolder,
      rank: data.rank.present ? data.rank.value : this.rank,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatchRow(')
          ..write('emailId: $emailId, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('entryId: $entryId, ')
          ..write('isFolder: $isFolder, ')
          ..write('rank: $rank')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(emailId, recipientPubkey, entryId, isFolder, rank);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatchRow &&
          other.emailId == this.emailId &&
          other.recipientPubkey == this.recipientPubkey &&
          other.entryId == this.entryId &&
          other.isFolder == this.isFolder &&
          other.rank == this.rank);
}

class MatchesCompanion extends UpdateCompanion<MatchRow> {
  final Value<String> emailId;
  final Value<String> recipientPubkey;
  final Value<String> entryId;
  final Value<bool> isFolder;
  final Value<int> rank;
  final Value<int> rowid;
  const MatchesCompanion({
    this.emailId = const Value.absent(),
    this.recipientPubkey = const Value.absent(),
    this.entryId = const Value.absent(),
    this.isFolder = const Value.absent(),
    this.rank = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MatchesCompanion.insert({
    required String emailId,
    required String recipientPubkey,
    required String entryId,
    required bool isFolder,
    required int rank,
    this.rowid = const Value.absent(),
  }) : emailId = Value(emailId),
       recipientPubkey = Value(recipientPubkey),
       entryId = Value(entryId),
       isFolder = Value(isFolder),
       rank = Value(rank);
  static Insertable<MatchRow> custom({
    Expression<String>? emailId,
    Expression<String>? recipientPubkey,
    Expression<String>? entryId,
    Expression<bool>? isFolder,
    Expression<int>? rank,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (emailId != null) 'email_id': emailId,
      if (recipientPubkey != null) 'recipient_pubkey': recipientPubkey,
      if (entryId != null) 'entry_id': entryId,
      if (isFolder != null) 'is_folder': isFolder,
      if (rank != null) 'rank': rank,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MatchesCompanion copyWith({
    Value<String>? emailId,
    Value<String>? recipientPubkey,
    Value<String>? entryId,
    Value<bool>? isFolder,
    Value<int>? rank,
    Value<int>? rowid,
  }) {
    return MatchesCompanion(
      emailId: emailId ?? this.emailId,
      recipientPubkey: recipientPubkey ?? this.recipientPubkey,
      entryId: entryId ?? this.entryId,
      isFolder: isFolder ?? this.isFolder,
      rank: rank ?? this.rank,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (emailId.present) {
      map['email_id'] = Variable<String>(emailId.value);
    }
    if (recipientPubkey.present) {
      map['recipient_pubkey'] = Variable<String>(recipientPubkey.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (isFolder.present) {
      map['is_folder'] = Variable<bool>(isFolder.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchesCompanion(')
          ..write('emailId: $emailId, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('entryId: $entryId, ')
          ..write('isFolder: $isFolder, ')
          ..write('rank: $rank, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class GiftWraps extends Table with TableInfo<GiftWraps, GiftWrapRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  GiftWraps(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _recipientPubkeyMeta = const VerificationMeta(
    'recipientPubkey',
  );
  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _eventMeta = const VerificationMeta('event');
  late final GeneratedColumn<String> event = GeneratedColumn<String>(
    'event',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  late final GeneratedColumn<String> stage = GeneratedColumn<String>(
    'stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _failureMeta = const VerificationMeta(
    'failure',
  );
  late final GeneratedColumn<String> failure = GeneratedColumn<String>(
    'failure',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recipientPubkey,
    event,
    stage,
    attempts,
    failure,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gift_wraps';
  @override
  VerificationContext validateIntegrity(
    Insertable<GiftWrapRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('recipient_pubkey')) {
      context.handle(
        _recipientPubkeyMeta,
        recipientPubkey.isAcceptableOrUnknown(
          data['recipient_pubkey']!,
          _recipientPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientPubkeyMeta);
    }
    if (data.containsKey('event')) {
      context.handle(
        _eventMeta,
        event.isAcceptableOrUnknown(data['event']!, _eventMeta),
      );
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    } else if (isInserting) {
      context.missing(_stageMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('failure')) {
      context.handle(
        _failureMeta,
        failure.isAcceptableOrUnknown(data['failure']!, _failureMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GiftWrapRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GiftWrapRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      event: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event'],
      ),
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stage'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      failure: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure'],
      ),
    );
  }

  @override
  GiftWraps createAlias(String alias) {
    return GiftWraps(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class GiftWrapRow extends DataClass implements Insertable<GiftWrapRow> {
  final String id;
  final String recipientPubkey;

  /// Kept only while the wrap is owed work, for a retry: the NDK cache holds it.
  final String? event;
  final String stage;
  final int attempts;
  final String? failure;
  const GiftWrapRow({
    required this.id,
    required this.recipientPubkey,
    this.event,
    required this.stage,
    required this.attempts,
    this.failure,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['recipient_pubkey'] = Variable<String>(recipientPubkey);
    if (!nullToAbsent || event != null) {
      map['event'] = Variable<String>(event);
    }
    map['stage'] = Variable<String>(stage);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || failure != null) {
      map['failure'] = Variable<String>(failure);
    }
    return map;
  }

  GiftWrapsCompanion toCompanion(bool nullToAbsent) {
    return GiftWrapsCompanion(
      id: Value(id),
      recipientPubkey: Value(recipientPubkey),
      event: event == null && nullToAbsent
          ? const Value.absent()
          : Value(event),
      stage: Value(stage),
      attempts: Value(attempts),
      failure: failure == null && nullToAbsent
          ? const Value.absent()
          : Value(failure),
    );
  }

  factory GiftWrapRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GiftWrapRow(
      id: serializer.fromJson<String>(json['id']),
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      event: serializer.fromJson<String?>(json['event']),
      stage: serializer.fromJson<String>(json['stage']),
      attempts: serializer.fromJson<int>(json['attempts']),
      failure: serializer.fromJson<String?>(json['failure']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'event': serializer.toJson<String?>(event),
      'stage': serializer.toJson<String>(stage),
      'attempts': serializer.toJson<int>(attempts),
      'failure': serializer.toJson<String?>(failure),
    };
  }

  GiftWrapRow copyWith({
    String? id,
    String? recipientPubkey,
    Value<String?> event = const Value.absent(),
    String? stage,
    int? attempts,
    Value<String?> failure = const Value.absent(),
  }) => GiftWrapRow(
    id: id ?? this.id,
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    event: event.present ? event.value : this.event,
    stage: stage ?? this.stage,
    attempts: attempts ?? this.attempts,
    failure: failure.present ? failure.value : this.failure,
  );
  GiftWrapRow copyWithCompanion(GiftWrapsCompanion data) {
    return GiftWrapRow(
      id: data.id.present ? data.id.value : this.id,
      recipientPubkey: data.recipientPubkey.present
          ? data.recipientPubkey.value
          : this.recipientPubkey,
      event: data.event.present ? data.event.value : this.event,
      stage: data.stage.present ? data.stage.value : this.stage,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      failure: data.failure.present ? data.failure.value : this.failure,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GiftWrapRow(')
          ..write('id: $id, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('event: $event, ')
          ..write('stage: $stage, ')
          ..write('attempts: $attempts, ')
          ..write('failure: $failure')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, recipientPubkey, event, stage, attempts, failure);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GiftWrapRow &&
          other.id == this.id &&
          other.recipientPubkey == this.recipientPubkey &&
          other.event == this.event &&
          other.stage == this.stage &&
          other.attempts == this.attempts &&
          other.failure == this.failure);
}

class GiftWrapsCompanion extends UpdateCompanion<GiftWrapRow> {
  final Value<String> id;
  final Value<String> recipientPubkey;
  final Value<String?> event;
  final Value<String> stage;
  final Value<int> attempts;
  final Value<String?> failure;
  final Value<int> rowid;
  const GiftWrapsCompanion({
    this.id = const Value.absent(),
    this.recipientPubkey = const Value.absent(),
    this.event = const Value.absent(),
    this.stage = const Value.absent(),
    this.attempts = const Value.absent(),
    this.failure = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GiftWrapsCompanion.insert({
    required String id,
    required String recipientPubkey,
    this.event = const Value.absent(),
    required String stage,
    this.attempts = const Value.absent(),
    this.failure = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       recipientPubkey = Value(recipientPubkey),
       stage = Value(stage);
  static Insertable<GiftWrapRow> custom({
    Expression<String>? id,
    Expression<String>? recipientPubkey,
    Expression<String>? event,
    Expression<String>? stage,
    Expression<int>? attempts,
    Expression<String>? failure,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recipientPubkey != null) 'recipient_pubkey': recipientPubkey,
      if (event != null) 'event': event,
      if (stage != null) 'stage': stage,
      if (attempts != null) 'attempts': attempts,
      if (failure != null) 'failure': failure,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GiftWrapsCompanion copyWith({
    Value<String>? id,
    Value<String>? recipientPubkey,
    Value<String?>? event,
    Value<String>? stage,
    Value<int>? attempts,
    Value<String?>? failure,
    Value<int>? rowid,
  }) {
    return GiftWrapsCompanion(
      id: id ?? this.id,
      recipientPubkey: recipientPubkey ?? this.recipientPubkey,
      event: event ?? this.event,
      stage: stage ?? this.stage,
      attempts: attempts ?? this.attempts,
      failure: failure ?? this.failure,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (recipientPubkey.present) {
      map['recipient_pubkey'] = Variable<String>(recipientPubkey.value);
    }
    if (event.present) {
      map['event'] = Variable<String>(event.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(stage.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (failure.present) {
      map['failure'] = Variable<String>(failure.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GiftWrapsCompanion(')
          ..write('id: $id, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('event: $event, ')
          ..write('stage: $stage, ')
          ..write('attempts: $attempts, ')
          ..write('failure: $failure, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Unsealed extends Table with TableInfo<Unsealed, UnsealedRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Unsealed(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wrapIdMeta = const VerificationMeta('wrapId');
  late final GeneratedColumn<String> wrapId = GeneratedColumn<String>(
    'wrap_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _recipientPubkeyMeta = const VerificationMeta(
    'recipientPubkey',
  );
  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sealMeta = const VerificationMeta('seal');
  late final GeneratedColumn<String> seal = GeneratedColumn<String>(
    'seal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _rumorMeta = const VerificationMeta('rumor');
  late final GeneratedColumn<String> rumor = GeneratedColumn<String>(
    'rumor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rumorIdMeta = const VerificationMeta(
    'rumorId',
  );
  late final GeneratedColumn<String> rumorId = GeneratedColumn<String>(
    'rumor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    wrapId,
    recipientPubkey,
    seal,
    rumor,
    rumorId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unsealed';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnsealedRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('wrap_id')) {
      context.handle(
        _wrapIdMeta,
        wrapId.isAcceptableOrUnknown(data['wrap_id']!, _wrapIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wrapIdMeta);
    }
    if (data.containsKey('recipient_pubkey')) {
      context.handle(
        _recipientPubkeyMeta,
        recipientPubkey.isAcceptableOrUnknown(
          data['recipient_pubkey']!,
          _recipientPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientPubkeyMeta);
    }
    if (data.containsKey('seal')) {
      context.handle(
        _sealMeta,
        seal.isAcceptableOrUnknown(data['seal']!, _sealMeta),
      );
    }
    if (data.containsKey('rumor')) {
      context.handle(
        _rumorMeta,
        rumor.isAcceptableOrUnknown(data['rumor']!, _rumorMeta),
      );
    } else if (isInserting) {
      context.missing(_rumorMeta);
    }
    if (data.containsKey('rumor_id')) {
      context.handle(
        _rumorIdMeta,
        rumorId.isAcceptableOrUnknown(data['rumor_id']!, _rumorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rumorIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wrapId};
  @override
  UnsealedRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnsealedRow(
      wrapId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wrap_id'],
      )!,
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      seal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seal'],
      ),
      rumor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rumor'],
      )!,
      rumorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rumor_id'],
      )!,
    );
  }

  @override
  Unsealed createAlias(String alias) {
    return Unsealed(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class UnsealedRow extends DataClass implements Insertable<UnsealedRow> {
  final String wrapId;
  final String recipientPubkey;

  /// Null for a label, which travels signed without a seal: rumor then holds
  /// the signed label itself.
  final String? seal;
  final String rumor;
  final String rumorId;
  const UnsealedRow({
    required this.wrapId,
    required this.recipientPubkey,
    this.seal,
    required this.rumor,
    required this.rumorId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['wrap_id'] = Variable<String>(wrapId);
    map['recipient_pubkey'] = Variable<String>(recipientPubkey);
    if (!nullToAbsent || seal != null) {
      map['seal'] = Variable<String>(seal);
    }
    map['rumor'] = Variable<String>(rumor);
    map['rumor_id'] = Variable<String>(rumorId);
    return map;
  }

  UnsealedCompanion toCompanion(bool nullToAbsent) {
    return UnsealedCompanion(
      wrapId: Value(wrapId),
      recipientPubkey: Value(recipientPubkey),
      seal: seal == null && nullToAbsent ? const Value.absent() : Value(seal),
      rumor: Value(rumor),
      rumorId: Value(rumorId),
    );
  }

  factory UnsealedRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnsealedRow(
      wrapId: serializer.fromJson<String>(json['wrap_id']),
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      seal: serializer.fromJson<String?>(json['seal']),
      rumor: serializer.fromJson<String>(json['rumor']),
      rumorId: serializer.fromJson<String>(json['rumor_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wrap_id': serializer.toJson<String>(wrapId),
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'seal': serializer.toJson<String?>(seal),
      'rumor': serializer.toJson<String>(rumor),
      'rumor_id': serializer.toJson<String>(rumorId),
    };
  }

  UnsealedRow copyWith({
    String? wrapId,
    String? recipientPubkey,
    Value<String?> seal = const Value.absent(),
    String? rumor,
    String? rumorId,
  }) => UnsealedRow(
    wrapId: wrapId ?? this.wrapId,
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    seal: seal.present ? seal.value : this.seal,
    rumor: rumor ?? this.rumor,
    rumorId: rumorId ?? this.rumorId,
  );
  UnsealedRow copyWithCompanion(UnsealedCompanion data) {
    return UnsealedRow(
      wrapId: data.wrapId.present ? data.wrapId.value : this.wrapId,
      recipientPubkey: data.recipientPubkey.present
          ? data.recipientPubkey.value
          : this.recipientPubkey,
      seal: data.seal.present ? data.seal.value : this.seal,
      rumor: data.rumor.present ? data.rumor.value : this.rumor,
      rumorId: data.rumorId.present ? data.rumorId.value : this.rumorId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnsealedRow(')
          ..write('wrapId: $wrapId, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('seal: $seal, ')
          ..write('rumor: $rumor, ')
          ..write('rumorId: $rumorId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(wrapId, recipientPubkey, seal, rumor, rumorId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnsealedRow &&
          other.wrapId == this.wrapId &&
          other.recipientPubkey == this.recipientPubkey &&
          other.seal == this.seal &&
          other.rumor == this.rumor &&
          other.rumorId == this.rumorId);
}

class UnsealedCompanion extends UpdateCompanion<UnsealedRow> {
  final Value<String> wrapId;
  final Value<String> recipientPubkey;
  final Value<String?> seal;
  final Value<String> rumor;
  final Value<String> rumorId;
  final Value<int> rowid;
  const UnsealedCompanion({
    this.wrapId = const Value.absent(),
    this.recipientPubkey = const Value.absent(),
    this.seal = const Value.absent(),
    this.rumor = const Value.absent(),
    this.rumorId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnsealedCompanion.insert({
    required String wrapId,
    required String recipientPubkey,
    this.seal = const Value.absent(),
    required String rumor,
    required String rumorId,
    this.rowid = const Value.absent(),
  }) : wrapId = Value(wrapId),
       recipientPubkey = Value(recipientPubkey),
       rumor = Value(rumor),
       rumorId = Value(rumorId);
  static Insertable<UnsealedRow> custom({
    Expression<String>? wrapId,
    Expression<String>? recipientPubkey,
    Expression<String>? seal,
    Expression<String>? rumor,
    Expression<String>? rumorId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wrapId != null) 'wrap_id': wrapId,
      if (recipientPubkey != null) 'recipient_pubkey': recipientPubkey,
      if (seal != null) 'seal': seal,
      if (rumor != null) 'rumor': rumor,
      if (rumorId != null) 'rumor_id': rumorId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnsealedCompanion copyWith({
    Value<String>? wrapId,
    Value<String>? recipientPubkey,
    Value<String?>? seal,
    Value<String>? rumor,
    Value<String>? rumorId,
    Value<int>? rowid,
  }) {
    return UnsealedCompanion(
      wrapId: wrapId ?? this.wrapId,
      recipientPubkey: recipientPubkey ?? this.recipientPubkey,
      seal: seal ?? this.seal,
      rumor: rumor ?? this.rumor,
      rumorId: rumorId ?? this.rumorId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wrapId.present) {
      map['wrap_id'] = Variable<String>(wrapId.value);
    }
    if (recipientPubkey.present) {
      map['recipient_pubkey'] = Variable<String>(recipientPubkey.value);
    }
    if (seal.present) {
      map['seal'] = Variable<String>(seal.value);
    }
    if (rumor.present) {
      map['rumor'] = Variable<String>(rumor.value);
    }
    if (rumorId.present) {
      map['rumor_id'] = Variable<String>(rumorId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnsealedCompanion(')
          ..write('wrapId: $wrapId, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('seal: $seal, ')
          ..write('rumor: $rumor, ')
          ..write('rumorId: $rumorId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Deliveries extends Table with TableInfo<Deliveries, DeliveryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Deliveries(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _emailIdMeta = const VerificationMeta(
    'emailId',
  );
  late final GeneratedColumn<String> emailId = GeneratedColumn<String>(
    'email_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _senderPubkeyMeta = const VerificationMeta(
    'senderPubkey',
  );
  late final GeneratedColumn<String> senderPubkey = GeneratedColumn<String>(
    'sender_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _recipientPubkeyMeta = const VerificationMeta(
    'recipientPubkey',
  );
  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _smtpAddressesMeta = const VerificationMeta(
    'smtpAddresses',
  );
  late final GeneratedColumn<String> smtpAddresses = GeneratedColumn<String>(
    'smtp_addresses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'[]\'',
    defaultValue: const CustomExpression('\'[]\''),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _relaysMeta = const VerificationMeta('relays');
  late final GeneratedColumn<String> relays = GeneratedColumn<String>(
    'relays',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _blobSha256Meta = const VerificationMeta(
    'blobSha256',
  );
  late final GeneratedColumn<String> blobSha256 = GeneratedColumn<String>(
    'blob_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    emailId,
    senderPubkey,
    recipientPubkey,
    smtpAddresses,
    eventId,
    relays,
    blobSha256,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deliveries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeliveryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('email_id')) {
      context.handle(
        _emailIdMeta,
        emailId.isAcceptableOrUnknown(data['email_id']!, _emailIdMeta),
      );
    } else if (isInserting) {
      context.missing(_emailIdMeta);
    }
    if (data.containsKey('sender_pubkey')) {
      context.handle(
        _senderPubkeyMeta,
        senderPubkey.isAcceptableOrUnknown(
          data['sender_pubkey']!,
          _senderPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_senderPubkeyMeta);
    }
    if (data.containsKey('recipient_pubkey')) {
      context.handle(
        _recipientPubkeyMeta,
        recipientPubkey.isAcceptableOrUnknown(
          data['recipient_pubkey']!,
          _recipientPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientPubkeyMeta);
    }
    if (data.containsKey('smtp_addresses')) {
      context.handle(
        _smtpAddressesMeta,
        smtpAddresses.isAcceptableOrUnknown(
          data['smtp_addresses']!,
          _smtpAddressesMeta,
        ),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('relays')) {
      context.handle(
        _relaysMeta,
        relays.isAcceptableOrUnknown(data['relays']!, _relaysMeta),
      );
    } else if (isInserting) {
      context.missing(_relaysMeta);
    }
    if (data.containsKey('blob_sha256')) {
      context.handle(
        _blobSha256Meta,
        blobSha256.isAcceptableOrUnknown(data['blob_sha256']!, _blobSha256Meta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {emailId, recipientPubkey};
  @override
  DeliveryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeliveryRow(
      emailId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email_id'],
      )!,
      senderPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_pubkey'],
      )!,
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      smtpAddresses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smtp_addresses'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      relays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relays'],
      )!,
      blobSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blob_sha256'],
      ),
    );
  }

  @override
  Deliveries createAlias(String alias) {
    return Deliveries(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(email_id, recipient_pubkey)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class DeliveryRow extends DataClass implements Insertable<DeliveryRow> {
  final String emailId;
  final String senderPubkey;

  /// A Nostr recipient, the sender for its own copy, or a bridge.
  final String recipientPubkey;

  /// JSON array of the addresses a bridge relays to, empty otherwise.
  final String smtpAddresses;

  /// The gift wrap, or the public event the recipient reads.
  final String eventId;

  /// JSON array of the relays the recipient reads event_id from.
  final String relays;
  final String? blobSha256;
  const DeliveryRow({
    required this.emailId,
    required this.senderPubkey,
    required this.recipientPubkey,
    required this.smtpAddresses,
    required this.eventId,
    required this.relays,
    this.blobSha256,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['email_id'] = Variable<String>(emailId);
    map['sender_pubkey'] = Variable<String>(senderPubkey);
    map['recipient_pubkey'] = Variable<String>(recipientPubkey);
    map['smtp_addresses'] = Variable<String>(smtpAddresses);
    map['event_id'] = Variable<String>(eventId);
    map['relays'] = Variable<String>(relays);
    if (!nullToAbsent || blobSha256 != null) {
      map['blob_sha256'] = Variable<String>(blobSha256);
    }
    return map;
  }

  DeliveriesCompanion toCompanion(bool nullToAbsent) {
    return DeliveriesCompanion(
      emailId: Value(emailId),
      senderPubkey: Value(senderPubkey),
      recipientPubkey: Value(recipientPubkey),
      smtpAddresses: Value(smtpAddresses),
      eventId: Value(eventId),
      relays: Value(relays),
      blobSha256: blobSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(blobSha256),
    );
  }

  factory DeliveryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeliveryRow(
      emailId: serializer.fromJson<String>(json['email_id']),
      senderPubkey: serializer.fromJson<String>(json['sender_pubkey']),
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      smtpAddresses: serializer.fromJson<String>(json['smtp_addresses']),
      eventId: serializer.fromJson<String>(json['event_id']),
      relays: serializer.fromJson<String>(json['relays']),
      blobSha256: serializer.fromJson<String?>(json['blob_sha256']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'email_id': serializer.toJson<String>(emailId),
      'sender_pubkey': serializer.toJson<String>(senderPubkey),
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'smtp_addresses': serializer.toJson<String>(smtpAddresses),
      'event_id': serializer.toJson<String>(eventId),
      'relays': serializer.toJson<String>(relays),
      'blob_sha256': serializer.toJson<String?>(blobSha256),
    };
  }

  DeliveryRow copyWith({
    String? emailId,
    String? senderPubkey,
    String? recipientPubkey,
    String? smtpAddresses,
    String? eventId,
    String? relays,
    Value<String?> blobSha256 = const Value.absent(),
  }) => DeliveryRow(
    emailId: emailId ?? this.emailId,
    senderPubkey: senderPubkey ?? this.senderPubkey,
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    smtpAddresses: smtpAddresses ?? this.smtpAddresses,
    eventId: eventId ?? this.eventId,
    relays: relays ?? this.relays,
    blobSha256: blobSha256.present ? blobSha256.value : this.blobSha256,
  );
  DeliveryRow copyWithCompanion(DeliveriesCompanion data) {
    return DeliveryRow(
      emailId: data.emailId.present ? data.emailId.value : this.emailId,
      senderPubkey: data.senderPubkey.present
          ? data.senderPubkey.value
          : this.senderPubkey,
      recipientPubkey: data.recipientPubkey.present
          ? data.recipientPubkey.value
          : this.recipientPubkey,
      smtpAddresses: data.smtpAddresses.present
          ? data.smtpAddresses.value
          : this.smtpAddresses,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      relays: data.relays.present ? data.relays.value : this.relays,
      blobSha256: data.blobSha256.present
          ? data.blobSha256.value
          : this.blobSha256,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeliveryRow(')
          ..write('emailId: $emailId, ')
          ..write('senderPubkey: $senderPubkey, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('smtpAddresses: $smtpAddresses, ')
          ..write('eventId: $eventId, ')
          ..write('relays: $relays, ')
          ..write('blobSha256: $blobSha256')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    emailId,
    senderPubkey,
    recipientPubkey,
    smtpAddresses,
    eventId,
    relays,
    blobSha256,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeliveryRow &&
          other.emailId == this.emailId &&
          other.senderPubkey == this.senderPubkey &&
          other.recipientPubkey == this.recipientPubkey &&
          other.smtpAddresses == this.smtpAddresses &&
          other.eventId == this.eventId &&
          other.relays == this.relays &&
          other.blobSha256 == this.blobSha256);
}

class DeliveriesCompanion extends UpdateCompanion<DeliveryRow> {
  final Value<String> emailId;
  final Value<String> senderPubkey;
  final Value<String> recipientPubkey;
  final Value<String> smtpAddresses;
  final Value<String> eventId;
  final Value<String> relays;
  final Value<String?> blobSha256;
  final Value<int> rowid;
  const DeliveriesCompanion({
    this.emailId = const Value.absent(),
    this.senderPubkey = const Value.absent(),
    this.recipientPubkey = const Value.absent(),
    this.smtpAddresses = const Value.absent(),
    this.eventId = const Value.absent(),
    this.relays = const Value.absent(),
    this.blobSha256 = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeliveriesCompanion.insert({
    required String emailId,
    required String senderPubkey,
    required String recipientPubkey,
    this.smtpAddresses = const Value.absent(),
    required String eventId,
    required String relays,
    this.blobSha256 = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : emailId = Value(emailId),
       senderPubkey = Value(senderPubkey),
       recipientPubkey = Value(recipientPubkey),
       eventId = Value(eventId),
       relays = Value(relays);
  static Insertable<DeliveryRow> custom({
    Expression<String>? emailId,
    Expression<String>? senderPubkey,
    Expression<String>? recipientPubkey,
    Expression<String>? smtpAddresses,
    Expression<String>? eventId,
    Expression<String>? relays,
    Expression<String>? blobSha256,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (emailId != null) 'email_id': emailId,
      if (senderPubkey != null) 'sender_pubkey': senderPubkey,
      if (recipientPubkey != null) 'recipient_pubkey': recipientPubkey,
      if (smtpAddresses != null) 'smtp_addresses': smtpAddresses,
      if (eventId != null) 'event_id': eventId,
      if (relays != null) 'relays': relays,
      if (blobSha256 != null) 'blob_sha256': blobSha256,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeliveriesCompanion copyWith({
    Value<String>? emailId,
    Value<String>? senderPubkey,
    Value<String>? recipientPubkey,
    Value<String>? smtpAddresses,
    Value<String>? eventId,
    Value<String>? relays,
    Value<String?>? blobSha256,
    Value<int>? rowid,
  }) {
    return DeliveriesCompanion(
      emailId: emailId ?? this.emailId,
      senderPubkey: senderPubkey ?? this.senderPubkey,
      recipientPubkey: recipientPubkey ?? this.recipientPubkey,
      smtpAddresses: smtpAddresses ?? this.smtpAddresses,
      eventId: eventId ?? this.eventId,
      relays: relays ?? this.relays,
      blobSha256: blobSha256 ?? this.blobSha256,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (emailId.present) {
      map['email_id'] = Variable<String>(emailId.value);
    }
    if (senderPubkey.present) {
      map['sender_pubkey'] = Variable<String>(senderPubkey.value);
    }
    if (recipientPubkey.present) {
      map['recipient_pubkey'] = Variable<String>(recipientPubkey.value);
    }
    if (smtpAddresses.present) {
      map['smtp_addresses'] = Variable<String>(smtpAddresses.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (relays.present) {
      map['relays'] = Variable<String>(relays.value);
    }
    if (blobSha256.present) {
      map['blob_sha256'] = Variable<String>(blobSha256.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeliveriesCompanion(')
          ..write('emailId: $emailId, ')
          ..write('senderPubkey: $senderPubkey, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('smtpAddresses: $smtpAddresses, ')
          ..write('eventId: $eventId, ')
          ..write('relays: $relays, ')
          ..write('blobSha256: $blobSha256, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Tombstones extends Table with TableInfo<Tombstones, TombstoneRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Tombstones(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _recipientPubkeyMeta = const VerificationMeta(
    'recipientPubkey',
  );
  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [eventId, recipientPubkey, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tombstones';
  @override
  VerificationContext validateIntegrity(
    Insertable<TombstoneRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('recipient_pubkey')) {
      context.handle(
        _recipientPubkeyMeta,
        recipientPubkey.isAcceptableOrUnknown(
          data['recipient_pubkey']!,
          _recipientPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientPubkeyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  TombstoneRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TombstoneRow(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  Tombstones createAlias(String alias) {
    return Tombstones(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TombstoneRow extends DataClass implements Insertable<TombstoneRow> {
  final String eventId;
  final String recipientPubkey;
  final int createdAt;
  const TombstoneRow({
    required this.eventId,
    required this.recipientPubkey,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['recipient_pubkey'] = Variable<String>(recipientPubkey);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  TombstonesCompanion toCompanion(bool nullToAbsent) {
    return TombstonesCompanion(
      eventId: Value(eventId),
      recipientPubkey: Value(recipientPubkey),
      createdAt: Value(createdAt),
    );
  }

  factory TombstoneRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TombstoneRow(
      eventId: serializer.fromJson<String>(json['event_id']),
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'event_id': serializer.toJson<String>(eventId),
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  TombstoneRow copyWith({
    String? eventId,
    String? recipientPubkey,
    int? createdAt,
  }) => TombstoneRow(
    eventId: eventId ?? this.eventId,
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    createdAt: createdAt ?? this.createdAt,
  );
  TombstoneRow copyWithCompanion(TombstonesCompanion data) {
    return TombstoneRow(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      recipientPubkey: data.recipientPubkey.present
          ? data.recipientPubkey.value
          : this.recipientPubkey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TombstoneRow(')
          ..write('eventId: $eventId, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(eventId, recipientPubkey, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TombstoneRow &&
          other.eventId == this.eventId &&
          other.recipientPubkey == this.recipientPubkey &&
          other.createdAt == this.createdAt);
}

class TombstonesCompanion extends UpdateCompanion<TombstoneRow> {
  final Value<String> eventId;
  final Value<String> recipientPubkey;
  final Value<int> createdAt;
  final Value<int> rowid;
  const TombstonesCompanion({
    this.eventId = const Value.absent(),
    this.recipientPubkey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TombstonesCompanion.insert({
    required String eventId,
    required String recipientPubkey,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       recipientPubkey = Value(recipientPubkey),
       createdAt = Value(createdAt);
  static Insertable<TombstoneRow> custom({
    Expression<String>? eventId,
    Expression<String>? recipientPubkey,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (recipientPubkey != null) 'recipient_pubkey': recipientPubkey,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TombstonesCompanion copyWith({
    Value<String>? eventId,
    Value<String>? recipientPubkey,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return TombstonesCompanion(
      eventId: eventId ?? this.eventId,
      recipientPubkey: recipientPubkey ?? this.recipientPubkey,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (recipientPubkey.present) {
      map['recipient_pubkey'] = Variable<String>(recipientPubkey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TombstonesCompanion(')
          ..write('eventId: $eventId, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Settings extends Table with TableInfo<Settings, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Settings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pubkeyMeta = const VerificationMeta('pubkey');
  late final GeneratedColumn<String> pubkey = GeneratedColumn<String>(
    'pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [pubkey, json];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pubkey')) {
      context.handle(
        _pubkeyMeta,
        pubkey.isAcceptableOrUnknown(data['pubkey']!, _pubkeyMeta),
      );
    } else if (isInserting) {
      context.missing(_pubkeyMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pubkey};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      pubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pubkey'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
    );
  }

  @override
  Settings createAlias(String alias) {
    return Settings(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final String pubkey;
  final String json;
  const SettingsRow({required this.pubkey, required this.json});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pubkey'] = Variable<String>(pubkey);
    map['json'] = Variable<String>(json);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(pubkey: Value(pubkey), json: Value(json));
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      pubkey: serializer.fromJson<String>(json['pubkey']),
      json: serializer.fromJson<String>(json['json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pubkey': serializer.toJson<String>(pubkey),
      'json': serializer.toJson<String>(json),
    };
  }

  SettingsRow copyWith({String? pubkey, String? json}) =>
      SettingsRow(pubkey: pubkey ?? this.pubkey, json: json ?? this.json);
  SettingsRow copyWithCompanion(SettingsCompanion data) {
    return SettingsRow(
      pubkey: data.pubkey.present ? data.pubkey.value : this.pubkey,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('pubkey: $pubkey, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(pubkey, json);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.pubkey == this.pubkey &&
          other.json == this.json);
}

class SettingsCompanion extends UpdateCompanion<SettingsRow> {
  final Value<String> pubkey;
  final Value<String> json;
  final Value<int> rowid;
  const SettingsCompanion({
    this.pubkey = const Value.absent(),
    this.json = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String pubkey,
    required String json,
    this.rowid = const Value.absent(),
  }) : pubkey = Value(pubkey),
       json = Value(json);
  static Insertable<SettingsRow> custom({
    Expression<String>? pubkey,
    Expression<String>? json,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pubkey != null) 'pubkey': pubkey,
      if (json != null) 'json': json,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? pubkey,
    Value<String>? json,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      pubkey: pubkey ?? this.pubkey,
      json: json ?? this.json,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pubkey.present) {
      map['pubkey'] = Variable<String>(pubkey.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('pubkey: $pubkey, ')
          ..write('json: $json, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SenderListDecryptions extends Table
    with TableInfo<SenderListDecryptions, SenderListDecryptionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SenderListDecryptions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _recipientPubkeyMeta = const VerificationMeta(
    'recipientPubkey',
  );
  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _plaintextMeta = const VerificationMeta(
    'plaintext',
  );
  late final GeneratedColumn<String> plaintext = GeneratedColumn<String>(
    'plaintext',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _failureMeta = const VerificationMeta(
    'failure',
  );
  late final GeneratedColumn<String> failure = GeneratedColumn<String>(
    'failure',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    recipientPubkey,
    plaintext,
    failure,
    attempts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sender_list_decryptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SenderListDecryptionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('recipient_pubkey')) {
      context.handle(
        _recipientPubkeyMeta,
        recipientPubkey.isAcceptableOrUnknown(
          data['recipient_pubkey']!,
          _recipientPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientPubkeyMeta);
    }
    if (data.containsKey('plaintext')) {
      context.handle(
        _plaintextMeta,
        plaintext.isAcceptableOrUnknown(data['plaintext']!, _plaintextMeta),
      );
    }
    if (data.containsKey('failure')) {
      context.handle(
        _failureMeta,
        failure.isAcceptableOrUnknown(data['failure']!, _failureMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  SenderListDecryptionRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SenderListDecryptionRow(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      plaintext: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plaintext'],
      ),
      failure: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
    );
  }

  @override
  SenderListDecryptions createAlias(String alias) {
    return SenderListDecryptions(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SenderListDecryptionRow extends DataClass
    implements Insertable<SenderListDecryptionRow> {
  final String eventId;
  final String recipientPubkey;

  /// Null until decrypted.
  final String? plaintext;
  final String? failure;
  final int attempts;
  const SenderListDecryptionRow({
    required this.eventId,
    required this.recipientPubkey,
    this.plaintext,
    this.failure,
    required this.attempts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['recipient_pubkey'] = Variable<String>(recipientPubkey);
    if (!nullToAbsent || plaintext != null) {
      map['plaintext'] = Variable<String>(plaintext);
    }
    if (!nullToAbsent || failure != null) {
      map['failure'] = Variable<String>(failure);
    }
    map['attempts'] = Variable<int>(attempts);
    return map;
  }

  SenderListDecryptionsCompanion toCompanion(bool nullToAbsent) {
    return SenderListDecryptionsCompanion(
      eventId: Value(eventId),
      recipientPubkey: Value(recipientPubkey),
      plaintext: plaintext == null && nullToAbsent
          ? const Value.absent()
          : Value(plaintext),
      failure: failure == null && nullToAbsent
          ? const Value.absent()
          : Value(failure),
      attempts: Value(attempts),
    );
  }

  factory SenderListDecryptionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SenderListDecryptionRow(
      eventId: serializer.fromJson<String>(json['event_id']),
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      plaintext: serializer.fromJson<String?>(json['plaintext']),
      failure: serializer.fromJson<String?>(json['failure']),
      attempts: serializer.fromJson<int>(json['attempts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'event_id': serializer.toJson<String>(eventId),
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'plaintext': serializer.toJson<String?>(plaintext),
      'failure': serializer.toJson<String?>(failure),
      'attempts': serializer.toJson<int>(attempts),
    };
  }

  SenderListDecryptionRow copyWith({
    String? eventId,
    String? recipientPubkey,
    Value<String?> plaintext = const Value.absent(),
    Value<String?> failure = const Value.absent(),
    int? attempts,
  }) => SenderListDecryptionRow(
    eventId: eventId ?? this.eventId,
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    plaintext: plaintext.present ? plaintext.value : this.plaintext,
    failure: failure.present ? failure.value : this.failure,
    attempts: attempts ?? this.attempts,
  );
  SenderListDecryptionRow copyWithCompanion(
    SenderListDecryptionsCompanion data,
  ) {
    return SenderListDecryptionRow(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      recipientPubkey: data.recipientPubkey.present
          ? data.recipientPubkey.value
          : this.recipientPubkey,
      plaintext: data.plaintext.present ? data.plaintext.value : this.plaintext,
      failure: data.failure.present ? data.failure.value : this.failure,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SenderListDecryptionRow(')
          ..write('eventId: $eventId, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('plaintext: $plaintext, ')
          ..write('failure: $failure, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(eventId, recipientPubkey, plaintext, failure, attempts);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SenderListDecryptionRow &&
          other.eventId == this.eventId &&
          other.recipientPubkey == this.recipientPubkey &&
          other.plaintext == this.plaintext &&
          other.failure == this.failure &&
          other.attempts == this.attempts);
}

class SenderListDecryptionsCompanion
    extends UpdateCompanion<SenderListDecryptionRow> {
  final Value<String> eventId;
  final Value<String> recipientPubkey;
  final Value<String?> plaintext;
  final Value<String?> failure;
  final Value<int> attempts;
  final Value<int> rowid;
  const SenderListDecryptionsCompanion({
    this.eventId = const Value.absent(),
    this.recipientPubkey = const Value.absent(),
    this.plaintext = const Value.absent(),
    this.failure = const Value.absent(),
    this.attempts = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SenderListDecryptionsCompanion.insert({
    required String eventId,
    required String recipientPubkey,
    this.plaintext = const Value.absent(),
    this.failure = const Value.absent(),
    this.attempts = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       recipientPubkey = Value(recipientPubkey);
  static Insertable<SenderListDecryptionRow> custom({
    Expression<String>? eventId,
    Expression<String>? recipientPubkey,
    Expression<String>? plaintext,
    Expression<String>? failure,
    Expression<int>? attempts,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (recipientPubkey != null) 'recipient_pubkey': recipientPubkey,
      if (plaintext != null) 'plaintext': plaintext,
      if (failure != null) 'failure': failure,
      if (attempts != null) 'attempts': attempts,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SenderListDecryptionsCompanion copyWith({
    Value<String>? eventId,
    Value<String>? recipientPubkey,
    Value<String?>? plaintext,
    Value<String?>? failure,
    Value<int>? attempts,
    Value<int>? rowid,
  }) {
    return SenderListDecryptionsCompanion(
      eventId: eventId ?? this.eventId,
      recipientPubkey: recipientPubkey ?? this.recipientPubkey,
      plaintext: plaintext ?? this.plaintext,
      failure: failure ?? this.failure,
      attempts: attempts ?? this.attempts,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (recipientPubkey.present) {
      map['recipient_pubkey'] = Variable<String>(recipientPubkey.value);
    }
    if (plaintext.present) {
      map['plaintext'] = Variable<String>(plaintext.value);
    }
    if (failure.present) {
      map['failure'] = Variable<String>(failure.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SenderListDecryptionsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('plaintext: $plaintext, ')
          ..write('failure: $failure, ')
          ..write('attempts: $attempts, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SenderOps extends Table with TableInfo<SenderOps, SenderOpRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SenderOps(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _recipientPubkeyMeta = const VerificationMeta(
    'recipientPubkey',
  );
  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _senderKeyMeta = const VerificationMeta(
    'senderKey',
  );
  late final GeneratedColumn<String> senderKey = GeneratedColumn<String>(
    'sender_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isAddMeta = const VerificationMeta('isAdd');
  late final GeneratedColumn<bool> isAdd = GeneratedColumn<bool>(
    'is_add',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _verdictMeta = const VerificationMeta(
    'verdict',
  );
  late final GeneratedColumn<String> verdict = GeneratedColumn<String>(
    'verdict',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    recipientPubkey,
    senderKey,
    isAdd,
    verdict,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sender_ops';
  @override
  VerificationContext validateIntegrity(
    Insertable<SenderOpRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('recipient_pubkey')) {
      context.handle(
        _recipientPubkeyMeta,
        recipientPubkey.isAcceptableOrUnknown(
          data['recipient_pubkey']!,
          _recipientPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientPubkeyMeta);
    }
    if (data.containsKey('sender_key')) {
      context.handle(
        _senderKeyMeta,
        senderKey.isAcceptableOrUnknown(data['sender_key']!, _senderKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_senderKeyMeta);
    }
    if (data.containsKey('is_add')) {
      context.handle(
        _isAddMeta,
        isAdd.isAcceptableOrUnknown(data['is_add']!, _isAddMeta),
      );
    } else if (isInserting) {
      context.missing(_isAddMeta);
    }
    if (data.containsKey('verdict')) {
      context.handle(
        _verdictMeta,
        verdict.isAcceptableOrUnknown(data['verdict']!, _verdictMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId, senderKey};
  @override
  SenderOpRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SenderOpRow(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      senderKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_key'],
      )!,
      isAdd: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_add'],
      )!,
      verdict: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verdict'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  SenderOps createAlias(String alias) {
    return SenderOps(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(event_id, sender_key)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SenderOpRow extends DataClass implements Insertable<SenderOpRow> {
  final String eventId;
  final String recipientPubkey;
  final String senderKey;
  final bool isAdd;
  final String? verdict;
  final int createdAt;
  const SenderOpRow({
    required this.eventId,
    required this.recipientPubkey,
    required this.senderKey,
    required this.isAdd,
    this.verdict,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['recipient_pubkey'] = Variable<String>(recipientPubkey);
    map['sender_key'] = Variable<String>(senderKey);
    map['is_add'] = Variable<bool>(isAdd);
    if (!nullToAbsent || verdict != null) {
      map['verdict'] = Variable<String>(verdict);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SenderOpsCompanion toCompanion(bool nullToAbsent) {
    return SenderOpsCompanion(
      eventId: Value(eventId),
      recipientPubkey: Value(recipientPubkey),
      senderKey: Value(senderKey),
      isAdd: Value(isAdd),
      verdict: verdict == null && nullToAbsent
          ? const Value.absent()
          : Value(verdict),
      createdAt: Value(createdAt),
    );
  }

  factory SenderOpRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SenderOpRow(
      eventId: serializer.fromJson<String>(json['event_id']),
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      senderKey: serializer.fromJson<String>(json['sender_key']),
      isAdd: serializer.fromJson<bool>(json['is_add']),
      verdict: serializer.fromJson<String?>(json['verdict']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'event_id': serializer.toJson<String>(eventId),
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'sender_key': serializer.toJson<String>(senderKey),
      'is_add': serializer.toJson<bool>(isAdd),
      'verdict': serializer.toJson<String?>(verdict),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  SenderOpRow copyWith({
    String? eventId,
    String? recipientPubkey,
    String? senderKey,
    bool? isAdd,
    Value<String?> verdict = const Value.absent(),
    int? createdAt,
  }) => SenderOpRow(
    eventId: eventId ?? this.eventId,
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    senderKey: senderKey ?? this.senderKey,
    isAdd: isAdd ?? this.isAdd,
    verdict: verdict.present ? verdict.value : this.verdict,
    createdAt: createdAt ?? this.createdAt,
  );
  SenderOpRow copyWithCompanion(SenderOpsCompanion data) {
    return SenderOpRow(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      recipientPubkey: data.recipientPubkey.present
          ? data.recipientPubkey.value
          : this.recipientPubkey,
      senderKey: data.senderKey.present ? data.senderKey.value : this.senderKey,
      isAdd: data.isAdd.present ? data.isAdd.value : this.isAdd,
      verdict: data.verdict.present ? data.verdict.value : this.verdict,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SenderOpRow(')
          ..write('eventId: $eventId, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('senderKey: $senderKey, ')
          ..write('isAdd: $isAdd, ')
          ..write('verdict: $verdict, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    eventId,
    recipientPubkey,
    senderKey,
    isAdd,
    verdict,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SenderOpRow &&
          other.eventId == this.eventId &&
          other.recipientPubkey == this.recipientPubkey &&
          other.senderKey == this.senderKey &&
          other.isAdd == this.isAdd &&
          other.verdict == this.verdict &&
          other.createdAt == this.createdAt);
}

class SenderOpsCompanion extends UpdateCompanion<SenderOpRow> {
  final Value<String> eventId;
  final Value<String> recipientPubkey;
  final Value<String> senderKey;
  final Value<bool> isAdd;
  final Value<String?> verdict;
  final Value<int> createdAt;
  final Value<int> rowid;
  const SenderOpsCompanion({
    this.eventId = const Value.absent(),
    this.recipientPubkey = const Value.absent(),
    this.senderKey = const Value.absent(),
    this.isAdd = const Value.absent(),
    this.verdict = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SenderOpsCompanion.insert({
    required String eventId,
    required String recipientPubkey,
    required String senderKey,
    required bool isAdd,
    this.verdict = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       recipientPubkey = Value(recipientPubkey),
       senderKey = Value(senderKey),
       isAdd = Value(isAdd),
       createdAt = Value(createdAt);
  static Insertable<SenderOpRow> custom({
    Expression<String>? eventId,
    Expression<String>? recipientPubkey,
    Expression<String>? senderKey,
    Expression<bool>? isAdd,
    Expression<String>? verdict,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (recipientPubkey != null) 'recipient_pubkey': recipientPubkey,
      if (senderKey != null) 'sender_key': senderKey,
      if (isAdd != null) 'is_add': isAdd,
      if (verdict != null) 'verdict': verdict,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SenderOpsCompanion copyWith({
    Value<String>? eventId,
    Value<String>? recipientPubkey,
    Value<String>? senderKey,
    Value<bool>? isAdd,
    Value<String?>? verdict,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return SenderOpsCompanion(
      eventId: eventId ?? this.eventId,
      recipientPubkey: recipientPubkey ?? this.recipientPubkey,
      senderKey: senderKey ?? this.senderKey,
      isAdd: isAdd ?? this.isAdd,
      verdict: verdict ?? this.verdict,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (recipientPubkey.present) {
      map['recipient_pubkey'] = Variable<String>(recipientPubkey.value);
    }
    if (senderKey.present) {
      map['sender_key'] = Variable<String>(senderKey.value);
    }
    if (isAdd.present) {
      map['is_add'] = Variable<bool>(isAdd.value);
    }
    if (verdict.present) {
      map['verdict'] = Variable<String>(verdict.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SenderOpsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('senderKey: $senderKey, ')
          ..write('isAdd: $isAdd, ')
          ..write('verdict: $verdict, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class DraftDecryptions extends Table
    with TableInfo<DraftDecryptions, DraftDecryptionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DraftDecryptions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _recipientPubkeyMeta = const VerificationMeta(
    'recipientPubkey',
  );
  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _plaintextMeta = const VerificationMeta(
    'plaintext',
  );
  late final GeneratedColumn<String> plaintext = GeneratedColumn<String>(
    'plaintext',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _failureMeta = const VerificationMeta(
    'failure',
  );
  late final GeneratedColumn<String> failure = GeneratedColumn<String>(
    'failure',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    recipientPubkey,
    plaintext,
    failure,
    attempts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_decryptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftDecryptionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('recipient_pubkey')) {
      context.handle(
        _recipientPubkeyMeta,
        recipientPubkey.isAcceptableOrUnknown(
          data['recipient_pubkey']!,
          _recipientPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientPubkeyMeta);
    }
    if (data.containsKey('plaintext')) {
      context.handle(
        _plaintextMeta,
        plaintext.isAcceptableOrUnknown(data['plaintext']!, _plaintextMeta),
      );
    }
    if (data.containsKey('failure')) {
      context.handle(
        _failureMeta,
        failure.isAcceptableOrUnknown(data['failure']!, _failureMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  DraftDecryptionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftDecryptionRow(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      plaintext: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plaintext'],
      ),
      failure: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
    );
  }

  @override
  DraftDecryptions createAlias(String alias) {
    return DraftDecryptions(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class DraftDecryptionRow extends DataClass
    implements Insertable<DraftDecryptionRow> {
  final String eventId;
  final String recipientPubkey;

  /// Null until decrypted.
  final String? plaintext;
  final String? failure;
  final int attempts;
  const DraftDecryptionRow({
    required this.eventId,
    required this.recipientPubkey,
    this.plaintext,
    this.failure,
    required this.attempts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['recipient_pubkey'] = Variable<String>(recipientPubkey);
    if (!nullToAbsent || plaintext != null) {
      map['plaintext'] = Variable<String>(plaintext);
    }
    if (!nullToAbsent || failure != null) {
      map['failure'] = Variable<String>(failure);
    }
    map['attempts'] = Variable<int>(attempts);
    return map;
  }

  DraftDecryptionsCompanion toCompanion(bool nullToAbsent) {
    return DraftDecryptionsCompanion(
      eventId: Value(eventId),
      recipientPubkey: Value(recipientPubkey),
      plaintext: plaintext == null && nullToAbsent
          ? const Value.absent()
          : Value(plaintext),
      failure: failure == null && nullToAbsent
          ? const Value.absent()
          : Value(failure),
      attempts: Value(attempts),
    );
  }

  factory DraftDecryptionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftDecryptionRow(
      eventId: serializer.fromJson<String>(json['event_id']),
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      plaintext: serializer.fromJson<String?>(json['plaintext']),
      failure: serializer.fromJson<String?>(json['failure']),
      attempts: serializer.fromJson<int>(json['attempts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'event_id': serializer.toJson<String>(eventId),
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'plaintext': serializer.toJson<String?>(plaintext),
      'failure': serializer.toJson<String?>(failure),
      'attempts': serializer.toJson<int>(attempts),
    };
  }

  DraftDecryptionRow copyWith({
    String? eventId,
    String? recipientPubkey,
    Value<String?> plaintext = const Value.absent(),
    Value<String?> failure = const Value.absent(),
    int? attempts,
  }) => DraftDecryptionRow(
    eventId: eventId ?? this.eventId,
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    plaintext: plaintext.present ? plaintext.value : this.plaintext,
    failure: failure.present ? failure.value : this.failure,
    attempts: attempts ?? this.attempts,
  );
  DraftDecryptionRow copyWithCompanion(DraftDecryptionsCompanion data) {
    return DraftDecryptionRow(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      recipientPubkey: data.recipientPubkey.present
          ? data.recipientPubkey.value
          : this.recipientPubkey,
      plaintext: data.plaintext.present ? data.plaintext.value : this.plaintext,
      failure: data.failure.present ? data.failure.value : this.failure,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftDecryptionRow(')
          ..write('eventId: $eventId, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('plaintext: $plaintext, ')
          ..write('failure: $failure, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(eventId, recipientPubkey, plaintext, failure, attempts);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftDecryptionRow &&
          other.eventId == this.eventId &&
          other.recipientPubkey == this.recipientPubkey &&
          other.plaintext == this.plaintext &&
          other.failure == this.failure &&
          other.attempts == this.attempts);
}

class DraftDecryptionsCompanion extends UpdateCompanion<DraftDecryptionRow> {
  final Value<String> eventId;
  final Value<String> recipientPubkey;
  final Value<String?> plaintext;
  final Value<String?> failure;
  final Value<int> attempts;
  final Value<int> rowid;
  const DraftDecryptionsCompanion({
    this.eventId = const Value.absent(),
    this.recipientPubkey = const Value.absent(),
    this.plaintext = const Value.absent(),
    this.failure = const Value.absent(),
    this.attempts = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftDecryptionsCompanion.insert({
    required String eventId,
    required String recipientPubkey,
    this.plaintext = const Value.absent(),
    this.failure = const Value.absent(),
    this.attempts = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       recipientPubkey = Value(recipientPubkey);
  static Insertable<DraftDecryptionRow> custom({
    Expression<String>? eventId,
    Expression<String>? recipientPubkey,
    Expression<String>? plaintext,
    Expression<String>? failure,
    Expression<int>? attempts,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (recipientPubkey != null) 'recipient_pubkey': recipientPubkey,
      if (plaintext != null) 'plaintext': plaintext,
      if (failure != null) 'failure': failure,
      if (attempts != null) 'attempts': attempts,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftDecryptionsCompanion copyWith({
    Value<String>? eventId,
    Value<String>? recipientPubkey,
    Value<String?>? plaintext,
    Value<String?>? failure,
    Value<int>? attempts,
    Value<int>? rowid,
  }) {
    return DraftDecryptionsCompanion(
      eventId: eventId ?? this.eventId,
      recipientPubkey: recipientPubkey ?? this.recipientPubkey,
      plaintext: plaintext ?? this.plaintext,
      failure: failure ?? this.failure,
      attempts: attempts ?? this.attempts,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (recipientPubkey.present) {
      map['recipient_pubkey'] = Variable<String>(recipientPubkey.value);
    }
    if (plaintext.present) {
      map['plaintext'] = Variable<String>(plaintext.value);
    }
    if (failure.present) {
      map['failure'] = Variable<String>(failure.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftDecryptionsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('plaintext: $plaintext, ')
          ..write('failure: $failure, ')
          ..write('attempts: $attempts, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Drafts extends Table with TableInfo<Drafts, DraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Drafts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recipientPubkeyMeta = const VerificationMeta(
    'recipientPubkey',
  );
  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _draftIdMeta = const VerificationMeta(
    'draftId',
  );
  late final GeneratedColumn<String> draftId = GeneratedColumn<String>(
    'draft_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fromAddressMeta = const VerificationMeta(
    'fromAddress',
  );
  late final GeneratedColumn<String> fromAddress = GeneratedColumn<String>(
    'from_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _toAddressesMeta = const VerificationMeta(
    'toAddresses',
  );
  late final GeneratedColumn<String> toAddresses = GeneratedColumn<String>(
    'to_addresses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'[]\'',
    defaultValue: const CustomExpression('\'[]\''),
  );
  static const VerificationMeta _ccAddressesMeta = const VerificationMeta(
    'ccAddresses',
  );
  late final GeneratedColumn<String> ccAddresses = GeneratedColumn<String>(
    'cc_addresses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'[]\'',
    defaultValue: const CustomExpression('\'[]\''),
  );
  static const VerificationMeta _bccAddressesMeta = const VerificationMeta(
    'bccAddresses',
  );
  late final GeneratedColumn<String> bccAddresses = GeneratedColumn<String>(
    'bcc_addresses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'[]\'',
    defaultValue: const CustomExpression('\'[]\''),
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _previewMeta = const VerificationMeta(
    'preview',
  );
  late final GeneratedColumn<String> preview = GeneratedColumn<String>(
    'preview',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _attachmentNamesMeta = const VerificationMeta(
    'attachmentNames',
  );
  late final GeneratedColumn<String> attachmentNames = GeneratedColumn<String>(
    'attachment_names',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'[]\'',
    defaultValue: const CustomExpression('\'[]\''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    recipientPubkey,
    draftId,
    eventId,
    createdAt,
    deleted,
    fromAddress,
    toAddresses,
    ccAddresses,
    bccAddresses,
    subject,
    preview,
    attachmentNames,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('recipient_pubkey')) {
      context.handle(
        _recipientPubkeyMeta,
        recipientPubkey.isAcceptableOrUnknown(
          data['recipient_pubkey']!,
          _recipientPubkeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientPubkeyMeta);
    }
    if (data.containsKey('draft_id')) {
      context.handle(
        _draftIdMeta,
        draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta),
      );
    } else if (isInserting) {
      context.missing(_draftIdMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    } else if (isInserting) {
      context.missing(_deletedMeta);
    }
    if (data.containsKey('from_address')) {
      context.handle(
        _fromAddressMeta,
        fromAddress.isAcceptableOrUnknown(
          data['from_address']!,
          _fromAddressMeta,
        ),
      );
    }
    if (data.containsKey('to_addresses')) {
      context.handle(
        _toAddressesMeta,
        toAddresses.isAcceptableOrUnknown(
          data['to_addresses']!,
          _toAddressesMeta,
        ),
      );
    }
    if (data.containsKey('cc_addresses')) {
      context.handle(
        _ccAddressesMeta,
        ccAddresses.isAcceptableOrUnknown(
          data['cc_addresses']!,
          _ccAddressesMeta,
        ),
      );
    }
    if (data.containsKey('bcc_addresses')) {
      context.handle(
        _bccAddressesMeta,
        bccAddresses.isAcceptableOrUnknown(
          data['bcc_addresses']!,
          _bccAddressesMeta,
        ),
      );
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    }
    if (data.containsKey('preview')) {
      context.handle(
        _previewMeta,
        preview.isAcceptableOrUnknown(data['preview']!, _previewMeta),
      );
    }
    if (data.containsKey('attachment_names')) {
      context.handle(
        _attachmentNamesMeta,
        attachmentNames.isAcceptableOrUnknown(
          data['attachment_names']!,
          _attachmentNamesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recipientPubkey, draftId};
  @override
  DraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftRow(
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      draftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      fromAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_address'],
      ),
      toAddresses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_addresses'],
      )!,
      ccAddresses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cc_addresses'],
      )!,
      bccAddresses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bcc_addresses'],
      )!,
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      preview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preview'],
      )!,
      attachmentNames: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachment_names'],
      )!,
    );
  }

  @override
  Drafts createAlias(String alias) {
    return Drafts(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(recipient_pubkey, draft_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class DraftRow extends DataClass implements Insertable<DraftRow> {
  final String recipientPubkey;
  final String draftId;
  final String eventId;
  final int createdAt;
  final bool deleted;
  final String? fromAddress;
  final String toAddresses;
  final String ccAddresses;
  final String bccAddresses;
  final String subject;
  final String preview;

  /// JSON array of file names.
  final String attachmentNames;
  const DraftRow({
    required this.recipientPubkey,
    required this.draftId,
    required this.eventId,
    required this.createdAt,
    required this.deleted,
    this.fromAddress,
    required this.toAddresses,
    required this.ccAddresses,
    required this.bccAddresses,
    required this.subject,
    required this.preview,
    required this.attachmentNames,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['recipient_pubkey'] = Variable<String>(recipientPubkey);
    map['draft_id'] = Variable<String>(draftId);
    map['event_id'] = Variable<String>(eventId);
    map['created_at'] = Variable<int>(createdAt);
    map['deleted'] = Variable<bool>(deleted);
    if (!nullToAbsent || fromAddress != null) {
      map['from_address'] = Variable<String>(fromAddress);
    }
    map['to_addresses'] = Variable<String>(toAddresses);
    map['cc_addresses'] = Variable<String>(ccAddresses);
    map['bcc_addresses'] = Variable<String>(bccAddresses);
    map['subject'] = Variable<String>(subject);
    map['preview'] = Variable<String>(preview);
    map['attachment_names'] = Variable<String>(attachmentNames);
    return map;
  }

  DraftsCompanion toCompanion(bool nullToAbsent) {
    return DraftsCompanion(
      recipientPubkey: Value(recipientPubkey),
      draftId: Value(draftId),
      eventId: Value(eventId),
      createdAt: Value(createdAt),
      deleted: Value(deleted),
      fromAddress: fromAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(fromAddress),
      toAddresses: Value(toAddresses),
      ccAddresses: Value(ccAddresses),
      bccAddresses: Value(bccAddresses),
      subject: Value(subject),
      preview: Value(preview),
      attachmentNames: Value(attachmentNames),
    );
  }

  factory DraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftRow(
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      draftId: serializer.fromJson<String>(json['draft_id']),
      eventId: serializer.fromJson<String>(json['event_id']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      fromAddress: serializer.fromJson<String?>(json['from_address']),
      toAddresses: serializer.fromJson<String>(json['to_addresses']),
      ccAddresses: serializer.fromJson<String>(json['cc_addresses']),
      bccAddresses: serializer.fromJson<String>(json['bcc_addresses']),
      subject: serializer.fromJson<String>(json['subject']),
      preview: serializer.fromJson<String>(json['preview']),
      attachmentNames: serializer.fromJson<String>(json['attachment_names']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'draft_id': serializer.toJson<String>(draftId),
      'event_id': serializer.toJson<String>(eventId),
      'created_at': serializer.toJson<int>(createdAt),
      'deleted': serializer.toJson<bool>(deleted),
      'from_address': serializer.toJson<String?>(fromAddress),
      'to_addresses': serializer.toJson<String>(toAddresses),
      'cc_addresses': serializer.toJson<String>(ccAddresses),
      'bcc_addresses': serializer.toJson<String>(bccAddresses),
      'subject': serializer.toJson<String>(subject),
      'preview': serializer.toJson<String>(preview),
      'attachment_names': serializer.toJson<String>(attachmentNames),
    };
  }

  DraftRow copyWith({
    String? recipientPubkey,
    String? draftId,
    String? eventId,
    int? createdAt,
    bool? deleted,
    Value<String?> fromAddress = const Value.absent(),
    String? toAddresses,
    String? ccAddresses,
    String? bccAddresses,
    String? subject,
    String? preview,
    String? attachmentNames,
  }) => DraftRow(
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    draftId: draftId ?? this.draftId,
    eventId: eventId ?? this.eventId,
    createdAt: createdAt ?? this.createdAt,
    deleted: deleted ?? this.deleted,
    fromAddress: fromAddress.present ? fromAddress.value : this.fromAddress,
    toAddresses: toAddresses ?? this.toAddresses,
    ccAddresses: ccAddresses ?? this.ccAddresses,
    bccAddresses: bccAddresses ?? this.bccAddresses,
    subject: subject ?? this.subject,
    preview: preview ?? this.preview,
    attachmentNames: attachmentNames ?? this.attachmentNames,
  );
  DraftRow copyWithCompanion(DraftsCompanion data) {
    return DraftRow(
      recipientPubkey: data.recipientPubkey.present
          ? data.recipientPubkey.value
          : this.recipientPubkey,
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      fromAddress: data.fromAddress.present
          ? data.fromAddress.value
          : this.fromAddress,
      toAddresses: data.toAddresses.present
          ? data.toAddresses.value
          : this.toAddresses,
      ccAddresses: data.ccAddresses.present
          ? data.ccAddresses.value
          : this.ccAddresses,
      bccAddresses: data.bccAddresses.present
          ? data.bccAddresses.value
          : this.bccAddresses,
      subject: data.subject.present ? data.subject.value : this.subject,
      preview: data.preview.present ? data.preview.value : this.preview,
      attachmentNames: data.attachmentNames.present
          ? data.attachmentNames.value
          : this.attachmentNames,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftRow(')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('draftId: $draftId, ')
          ..write('eventId: $eventId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deleted: $deleted, ')
          ..write('fromAddress: $fromAddress, ')
          ..write('toAddresses: $toAddresses, ')
          ..write('ccAddresses: $ccAddresses, ')
          ..write('bccAddresses: $bccAddresses, ')
          ..write('subject: $subject, ')
          ..write('preview: $preview, ')
          ..write('attachmentNames: $attachmentNames')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    recipientPubkey,
    draftId,
    eventId,
    createdAt,
    deleted,
    fromAddress,
    toAddresses,
    ccAddresses,
    bccAddresses,
    subject,
    preview,
    attachmentNames,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftRow &&
          other.recipientPubkey == this.recipientPubkey &&
          other.draftId == this.draftId &&
          other.eventId == this.eventId &&
          other.createdAt == this.createdAt &&
          other.deleted == this.deleted &&
          other.fromAddress == this.fromAddress &&
          other.toAddresses == this.toAddresses &&
          other.ccAddresses == this.ccAddresses &&
          other.bccAddresses == this.bccAddresses &&
          other.subject == this.subject &&
          other.preview == this.preview &&
          other.attachmentNames == this.attachmentNames);
}

class DraftsCompanion extends UpdateCompanion<DraftRow> {
  final Value<String> recipientPubkey;
  final Value<String> draftId;
  final Value<String> eventId;
  final Value<int> createdAt;
  final Value<bool> deleted;
  final Value<String?> fromAddress;
  final Value<String> toAddresses;
  final Value<String> ccAddresses;
  final Value<String> bccAddresses;
  final Value<String> subject;
  final Value<String> preview;
  final Value<String> attachmentNames;
  final Value<int> rowid;
  const DraftsCompanion({
    this.recipientPubkey = const Value.absent(),
    this.draftId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.fromAddress = const Value.absent(),
    this.toAddresses = const Value.absent(),
    this.ccAddresses = const Value.absent(),
    this.bccAddresses = const Value.absent(),
    this.subject = const Value.absent(),
    this.preview = const Value.absent(),
    this.attachmentNames = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftsCompanion.insert({
    required String recipientPubkey,
    required String draftId,
    required String eventId,
    required int createdAt,
    required bool deleted,
    this.fromAddress = const Value.absent(),
    this.toAddresses = const Value.absent(),
    this.ccAddresses = const Value.absent(),
    this.bccAddresses = const Value.absent(),
    this.subject = const Value.absent(),
    this.preview = const Value.absent(),
    this.attachmentNames = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : recipientPubkey = Value(recipientPubkey),
       draftId = Value(draftId),
       eventId = Value(eventId),
       createdAt = Value(createdAt),
       deleted = Value(deleted);
  static Insertable<DraftRow> custom({
    Expression<String>? recipientPubkey,
    Expression<String>? draftId,
    Expression<String>? eventId,
    Expression<int>? createdAt,
    Expression<bool>? deleted,
    Expression<String>? fromAddress,
    Expression<String>? toAddresses,
    Expression<String>? ccAddresses,
    Expression<String>? bccAddresses,
    Expression<String>? subject,
    Expression<String>? preview,
    Expression<String>? attachmentNames,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recipientPubkey != null) 'recipient_pubkey': recipientPubkey,
      if (draftId != null) 'draft_id': draftId,
      if (eventId != null) 'event_id': eventId,
      if (createdAt != null) 'created_at': createdAt,
      if (deleted != null) 'deleted': deleted,
      if (fromAddress != null) 'from_address': fromAddress,
      if (toAddresses != null) 'to_addresses': toAddresses,
      if (ccAddresses != null) 'cc_addresses': ccAddresses,
      if (bccAddresses != null) 'bcc_addresses': bccAddresses,
      if (subject != null) 'subject': subject,
      if (preview != null) 'preview': preview,
      if (attachmentNames != null) 'attachment_names': attachmentNames,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftsCompanion copyWith({
    Value<String>? recipientPubkey,
    Value<String>? draftId,
    Value<String>? eventId,
    Value<int>? createdAt,
    Value<bool>? deleted,
    Value<String?>? fromAddress,
    Value<String>? toAddresses,
    Value<String>? ccAddresses,
    Value<String>? bccAddresses,
    Value<String>? subject,
    Value<String>? preview,
    Value<String>? attachmentNames,
    Value<int>? rowid,
  }) {
    return DraftsCompanion(
      recipientPubkey: recipientPubkey ?? this.recipientPubkey,
      draftId: draftId ?? this.draftId,
      eventId: eventId ?? this.eventId,
      createdAt: createdAt ?? this.createdAt,
      deleted: deleted ?? this.deleted,
      fromAddress: fromAddress ?? this.fromAddress,
      toAddresses: toAddresses ?? this.toAddresses,
      ccAddresses: ccAddresses ?? this.ccAddresses,
      bccAddresses: bccAddresses ?? this.bccAddresses,
      subject: subject ?? this.subject,
      preview: preview ?? this.preview,
      attachmentNames: attachmentNames ?? this.attachmentNames,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recipientPubkey.present) {
      map['recipient_pubkey'] = Variable<String>(recipientPubkey.value);
    }
    if (draftId.present) {
      map['draft_id'] = Variable<String>(draftId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (fromAddress.present) {
      map['from_address'] = Variable<String>(fromAddress.value);
    }
    if (toAddresses.present) {
      map['to_addresses'] = Variable<String>(toAddresses.value);
    }
    if (ccAddresses.present) {
      map['cc_addresses'] = Variable<String>(ccAddresses.value);
    }
    if (bccAddresses.present) {
      map['bcc_addresses'] = Variable<String>(bccAddresses.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (preview.present) {
      map['preview'] = Variable<String>(preview.value);
    }
    if (attachmentNames.present) {
      map['attachment_names'] = Variable<String>(attachmentNames.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftsCompanion(')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('draftId: $draftId, ')
          ..write('eventId: $eventId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deleted: $deleted, ')
          ..write('fromAddress: $fromAddress, ')
          ..write('toAddresses: $toAddresses, ')
          ..write('ccAddresses: $ccAddresses, ')
          ..write('bccAddresses: $bccAddresses, ')
          ..write('subject: $subject, ')
          ..write('preview: $preview, ')
          ..write('attachmentNames: $attachmentNames, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SenderVerdictRow extends DataClass {
  final String recipientPubkey;
  final String senderKey;
  final String? verdict;
  const SenderVerdictRow({
    required this.recipientPubkey,
    required this.senderKey,
    this.verdict,
  });
  factory SenderVerdictRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SenderVerdictRow(
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      senderKey: serializer.fromJson<String>(json['sender_key']),
      verdict: serializer.fromJson<String?>(json['verdict']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'sender_key': serializer.toJson<String>(senderKey),
      'verdict': serializer.toJson<String?>(verdict),
    };
  }

  SenderVerdictRow copyWith({
    String? recipientPubkey,
    String? senderKey,
    Value<String?> verdict = const Value.absent(),
  }) => SenderVerdictRow(
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    senderKey: senderKey ?? this.senderKey,
    verdict: verdict.present ? verdict.value : this.verdict,
  );
  @override
  String toString() {
    return (StringBuffer('SenderVerdictRow(')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('senderKey: $senderKey, ')
          ..write('verdict: $verdict')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(recipientPubkey, senderKey, verdict);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SenderVerdictRow &&
          other.recipientPubkey == this.recipientPubkey &&
          other.senderKey == this.senderKey &&
          other.verdict == this.verdict);
}

class SenderVerdicts extends ViewInfo<SenderVerdicts, SenderVerdictRow>
    implements HasResultSet {
  final String? _alias;
  @override
  final _$NostrMailDatabase attachedDatabase;
  SenderVerdicts(this.attachedDatabase, [this._alias]);
  @override
  List<GeneratedColumn> get $columns => [recipientPubkey, senderKey, verdict];
  @override
  String get aliasedName => _alias ?? entityName;
  @override
  String get entityName => 'sender_verdicts';
  @override
  Map<SqlDialect, String> get createViewStatements => {
    SqlDialect.sqlite:
        'CREATE VIEW sender_verdicts AS SELECT a.recipient_pubkey, a.sender_key, a.verdict FROM sender_ops AS a WHERE a.is_add AND a.verdict IN (\'allow\', \'block\') AND NOT EXISTS (SELECT 1 FROM sender_ops AS b WHERE b.recipient_pubkey = a.recipient_pubkey AND b.sender_key = a.sender_key AND(b.created_at > a.created_at OR(b.is_add AND b.created_at = a.created_at AND b.event_id < a.event_id)))',
  };
  @override
  SenderVerdicts get asDslTable => this;
  @override
  SenderVerdictRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SenderVerdictRow(
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      senderKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_key'],
      )!,
      verdict: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verdict'],
      ),
    );
  }

  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> senderKey = GeneratedColumn<String>(
    'sender_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> verdict = GeneratedColumn<String>(
    'verdict',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  @override
  SenderVerdicts createAlias(String alias) {
    return SenderVerdicts(attachedDatabase, alias);
  }

  @override
  Query? get query => null;
  @override
  Set<String> get readTables => const {'sender_ops'};
}

class EmailState extends DataClass {
  final String id;
  final String senderPubkey;
  final String senderKey;
  final String recipientPubkey;
  final bool isPublic;
  final bool isBridged;
  final String lightMimeText;
  final String? blossomHash;
  final String? decryptionKey;
  final String? decryptionNonce;
  final int createdAt;
  final int date;
  final String fromAddress;
  final String? fromName;
  final String subject;
  final String bodyPlain;
  final String preview;
  final String toAddresses;
  final String ccAddresses;
  final String bccAddresses;
  final String? mailFrom;
  final int? blobSize;
  final bool downloaded;
  final String folder;
  final bool isRead;
  final bool isStarred;
  const EmailState({
    required this.id,
    required this.senderPubkey,
    required this.senderKey,
    required this.recipientPubkey,
    required this.isPublic,
    required this.isBridged,
    required this.lightMimeText,
    this.blossomHash,
    this.decryptionKey,
    this.decryptionNonce,
    required this.createdAt,
    required this.date,
    required this.fromAddress,
    this.fromName,
    required this.subject,
    required this.bodyPlain,
    required this.preview,
    required this.toAddresses,
    required this.ccAddresses,
    required this.bccAddresses,
    this.mailFrom,
    this.blobSize,
    required this.downloaded,
    required this.folder,
    required this.isRead,
    required this.isStarred,
  });
  factory EmailState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmailState(
      id: serializer.fromJson<String>(json['id']),
      senderPubkey: serializer.fromJson<String>(json['sender_pubkey']),
      senderKey: serializer.fromJson<String>(json['sender_key']),
      recipientPubkey: serializer.fromJson<String>(json['recipient_pubkey']),
      isPublic: serializer.fromJson<bool>(json['is_public']),
      isBridged: serializer.fromJson<bool>(json['is_bridged']),
      lightMimeText: serializer.fromJson<String>(json['light_mime_text']),
      blossomHash: serializer.fromJson<String?>(json['blossom_hash']),
      decryptionKey: serializer.fromJson<String?>(json['decryption_key']),
      decryptionNonce: serializer.fromJson<String?>(json['decryption_nonce']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      date: serializer.fromJson<int>(json['date']),
      fromAddress: serializer.fromJson<String>(json['from_address']),
      fromName: serializer.fromJson<String?>(json['from_name']),
      subject: serializer.fromJson<String>(json['subject']),
      bodyPlain: serializer.fromJson<String>(json['body_plain']),
      preview: serializer.fromJson<String>(json['preview']),
      toAddresses: serializer.fromJson<String>(json['to_addresses']),
      ccAddresses: serializer.fromJson<String>(json['cc_addresses']),
      bccAddresses: serializer.fromJson<String>(json['bcc_addresses']),
      mailFrom: serializer.fromJson<String?>(json['mail_from']),
      blobSize: serializer.fromJson<int?>(json['blob_size']),
      downloaded: serializer.fromJson<bool>(json['downloaded']),
      folder: serializer.fromJson<String>(json['folder']),
      isRead: serializer.fromJson<bool>(json['is_read']),
      isStarred: serializer.fromJson<bool>(json['is_starred']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sender_pubkey': serializer.toJson<String>(senderPubkey),
      'sender_key': serializer.toJson<String>(senderKey),
      'recipient_pubkey': serializer.toJson<String>(recipientPubkey),
      'is_public': serializer.toJson<bool>(isPublic),
      'is_bridged': serializer.toJson<bool>(isBridged),
      'light_mime_text': serializer.toJson<String>(lightMimeText),
      'blossom_hash': serializer.toJson<String?>(blossomHash),
      'decryption_key': serializer.toJson<String?>(decryptionKey),
      'decryption_nonce': serializer.toJson<String?>(decryptionNonce),
      'created_at': serializer.toJson<int>(createdAt),
      'date': serializer.toJson<int>(date),
      'from_address': serializer.toJson<String>(fromAddress),
      'from_name': serializer.toJson<String?>(fromName),
      'subject': serializer.toJson<String>(subject),
      'body_plain': serializer.toJson<String>(bodyPlain),
      'preview': serializer.toJson<String>(preview),
      'to_addresses': serializer.toJson<String>(toAddresses),
      'cc_addresses': serializer.toJson<String>(ccAddresses),
      'bcc_addresses': serializer.toJson<String>(bccAddresses),
      'mail_from': serializer.toJson<String?>(mailFrom),
      'blob_size': serializer.toJson<int?>(blobSize),
      'downloaded': serializer.toJson<bool>(downloaded),
      'folder': serializer.toJson<String>(folder),
      'is_read': serializer.toJson<bool>(isRead),
      'is_starred': serializer.toJson<bool>(isStarred),
    };
  }

  EmailState copyWith({
    String? id,
    String? senderPubkey,
    String? senderKey,
    String? recipientPubkey,
    bool? isPublic,
    bool? isBridged,
    String? lightMimeText,
    Value<String?> blossomHash = const Value.absent(),
    Value<String?> decryptionKey = const Value.absent(),
    Value<String?> decryptionNonce = const Value.absent(),
    int? createdAt,
    int? date,
    String? fromAddress,
    Value<String?> fromName = const Value.absent(),
    String? subject,
    String? bodyPlain,
    String? preview,
    String? toAddresses,
    String? ccAddresses,
    String? bccAddresses,
    Value<String?> mailFrom = const Value.absent(),
    Value<int?> blobSize = const Value.absent(),
    bool? downloaded,
    String? folder,
    bool? isRead,
    bool? isStarred,
  }) => EmailState(
    id: id ?? this.id,
    senderPubkey: senderPubkey ?? this.senderPubkey,
    senderKey: senderKey ?? this.senderKey,
    recipientPubkey: recipientPubkey ?? this.recipientPubkey,
    isPublic: isPublic ?? this.isPublic,
    isBridged: isBridged ?? this.isBridged,
    lightMimeText: lightMimeText ?? this.lightMimeText,
    blossomHash: blossomHash.present ? blossomHash.value : this.blossomHash,
    decryptionKey: decryptionKey.present
        ? decryptionKey.value
        : this.decryptionKey,
    decryptionNonce: decryptionNonce.present
        ? decryptionNonce.value
        : this.decryptionNonce,
    createdAt: createdAt ?? this.createdAt,
    date: date ?? this.date,
    fromAddress: fromAddress ?? this.fromAddress,
    fromName: fromName.present ? fromName.value : this.fromName,
    subject: subject ?? this.subject,
    bodyPlain: bodyPlain ?? this.bodyPlain,
    preview: preview ?? this.preview,
    toAddresses: toAddresses ?? this.toAddresses,
    ccAddresses: ccAddresses ?? this.ccAddresses,
    bccAddresses: bccAddresses ?? this.bccAddresses,
    mailFrom: mailFrom.present ? mailFrom.value : this.mailFrom,
    blobSize: blobSize.present ? blobSize.value : this.blobSize,
    downloaded: downloaded ?? this.downloaded,
    folder: folder ?? this.folder,
    isRead: isRead ?? this.isRead,
    isStarred: isStarred ?? this.isStarred,
  );
  @override
  String toString() {
    return (StringBuffer('EmailState(')
          ..write('id: $id, ')
          ..write('senderPubkey: $senderPubkey, ')
          ..write('senderKey: $senderKey, ')
          ..write('recipientPubkey: $recipientPubkey, ')
          ..write('isPublic: $isPublic, ')
          ..write('isBridged: $isBridged, ')
          ..write('lightMimeText: $lightMimeText, ')
          ..write('blossomHash: $blossomHash, ')
          ..write('decryptionKey: $decryptionKey, ')
          ..write('decryptionNonce: $decryptionNonce, ')
          ..write('createdAt: $createdAt, ')
          ..write('date: $date, ')
          ..write('fromAddress: $fromAddress, ')
          ..write('fromName: $fromName, ')
          ..write('subject: $subject, ')
          ..write('bodyPlain: $bodyPlain, ')
          ..write('preview: $preview, ')
          ..write('toAddresses: $toAddresses, ')
          ..write('ccAddresses: $ccAddresses, ')
          ..write('bccAddresses: $bccAddresses, ')
          ..write('mailFrom: $mailFrom, ')
          ..write('blobSize: $blobSize, ')
          ..write('downloaded: $downloaded, ')
          ..write('folder: $folder, ')
          ..write('isRead: $isRead, ')
          ..write('isStarred: $isStarred')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    senderPubkey,
    senderKey,
    recipientPubkey,
    isPublic,
    isBridged,
    lightMimeText,
    blossomHash,
    decryptionKey,
    decryptionNonce,
    createdAt,
    date,
    fromAddress,
    fromName,
    subject,
    bodyPlain,
    preview,
    toAddresses,
    ccAddresses,
    bccAddresses,
    mailFrom,
    blobSize,
    downloaded,
    folder,
    isRead,
    isStarred,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmailState &&
          other.id == this.id &&
          other.senderPubkey == this.senderPubkey &&
          other.senderKey == this.senderKey &&
          other.recipientPubkey == this.recipientPubkey &&
          other.isPublic == this.isPublic &&
          other.isBridged == this.isBridged &&
          other.lightMimeText == this.lightMimeText &&
          other.blossomHash == this.blossomHash &&
          other.decryptionKey == this.decryptionKey &&
          other.decryptionNonce == this.decryptionNonce &&
          other.createdAt == this.createdAt &&
          other.date == this.date &&
          other.fromAddress == this.fromAddress &&
          other.fromName == this.fromName &&
          other.subject == this.subject &&
          other.bodyPlain == this.bodyPlain &&
          other.preview == this.preview &&
          other.toAddresses == this.toAddresses &&
          other.ccAddresses == this.ccAddresses &&
          other.bccAddresses == this.bccAddresses &&
          other.mailFrom == this.mailFrom &&
          other.blobSize == this.blobSize &&
          other.downloaded == this.downloaded &&
          other.folder == this.folder &&
          other.isRead == this.isRead &&
          other.isStarred == this.isStarred);
}

class EmailStates extends ViewInfo<EmailStates, EmailState>
    implements HasResultSet {
  final String? _alias;
  @override
  final _$NostrMailDatabase attachedDatabase;
  EmailStates(this.attachedDatabase, [this._alias]);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    senderPubkey,
    senderKey,
    recipientPubkey,
    isPublic,
    isBridged,
    lightMimeText,
    blossomHash,
    decryptionKey,
    decryptionNonce,
    createdAt,
    date,
    fromAddress,
    fromName,
    subject,
    bodyPlain,
    preview,
    toAddresses,
    ccAddresses,
    bccAddresses,
    mailFrom,
    blobSize,
    downloaded,
    folder,
    isRead,
    isStarred,
  ];
  @override
  String get aliasedName => _alias ?? entityName;
  @override
  String get entityName => 'email_states';
  @override
  Map<SqlDialect, String> get createViewStatements => {
    SqlDialect.sqlite:
        'CREATE VIEW email_states AS SELECT e.*, COALESCE((SELECT substr(l.label, 8) FROM labels AS l WHERE l.email_id = e.id AND l.recipient_pubkey = e.recipient_pubkey AND l.label LIKE \'folder:%\' ORDER BY l.timestamp DESC LIMIT 1), CASE WHEN e.sender_pubkey <> e.recipient_pubkey THEN CASE (SELECT s.verdict FROM sender_verdicts AS s WHERE s.recipient_pubkey = e.recipient_pubkey AND s.sender_key = e.sender_key) WHEN \'allow\' THEN NULL WHEN \'block\' THEN \'spam\' ELSE \'requests\' END END, (SELECT m.entry_id FROM matches AS m WHERE m.email_id = e.id AND m.is_folder ORDER BY m.rank LIMIT 1), CASE WHEN e.sender_pubkey = e.recipient_pubkey THEN \'sent\' ELSE \'inbox\' END) AS folder, EXISTS (SELECT 1 FROM labels AS l WHERE l.email_id = e.id AND l.recipient_pubkey = e.recipient_pubkey AND l.label = \'state:read\') AS is_read, EXISTS (SELECT 1 FROM labels AS l WHERE l.email_id = e.id AND l.recipient_pubkey = e.recipient_pubkey AND l.label = \'flag:starred\') AS is_starred FROM emails AS e',
  };
  @override
  EmailStates get asDslTable => this;
  @override
  EmailState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmailState(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      senderPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_pubkey'],
      )!,
      senderKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_key'],
      )!,
      recipientPubkey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_pubkey'],
      )!,
      isPublic: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_public'],
      )!,
      isBridged: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_bridged'],
      )!,
      lightMimeText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}light_mime_text'],
      )!,
      blossomHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blossom_hash'],
      ),
      decryptionKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decryption_key'],
      ),
      decryptionNonce: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decryption_nonce'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      fromAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_address'],
      )!,
      fromName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_name'],
      ),
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      bodyPlain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_plain'],
      )!,
      preview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preview'],
      )!,
      toAddresses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_addresses'],
      )!,
      ccAddresses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cc_addresses'],
      )!,
      bccAddresses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bcc_addresses'],
      )!,
      mailFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mail_from'],
      ),
      blobSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}blob_size'],
      ),
      downloaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}downloaded'],
      )!,
      folder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder'],
      )!,
      isRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read'],
      )!,
      isStarred: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_starred'],
      )!,
    );
  }

  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> senderPubkey = GeneratedColumn<String>(
    'sender_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> senderKey = GeneratedColumn<String>(
    'sender_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> recipientPubkey = GeneratedColumn<String>(
    'recipient_pubkey',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<bool> isPublic = GeneratedColumn<bool>(
    'is_public',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_public" IN (0, 1))',
    ),
  );
  late final GeneratedColumn<bool> isBridged = GeneratedColumn<bool>(
    'is_bridged',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_bridged" IN (0, 1))',
    ),
  );
  late final GeneratedColumn<String> lightMimeText = GeneratedColumn<String>(
    'light_mime_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> blossomHash = GeneratedColumn<String>(
    'blossom_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> decryptionKey = GeneratedColumn<String>(
    'decryption_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> decryptionNonce = GeneratedColumn<String>(
    'decryption_nonce',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<String> fromAddress = GeneratedColumn<String>(
    'from_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> fromName = GeneratedColumn<String>(
    'from_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> bodyPlain = GeneratedColumn<String>(
    'body_plain',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> preview = GeneratedColumn<String>(
    'preview',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> toAddresses = GeneratedColumn<String>(
    'to_addresses',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> ccAddresses = GeneratedColumn<String>(
    'cc_addresses',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> bccAddresses = GeneratedColumn<String>(
    'bcc_addresses',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> mailFrom = GeneratedColumn<String>(
    'mail_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> blobSize = GeneratedColumn<int>(
    'blob_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<bool> downloaded = GeneratedColumn<bool>(
    'downloaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("downloaded" IN (0, 1))',
    ),
  );
  late final GeneratedColumn<String> folder = GeneratedColumn<String>(
    'folder',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read" IN (0, 1))',
    ),
  );
  late final GeneratedColumn<bool> isStarred = GeneratedColumn<bool>(
    'is_starred',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_starred" IN (0, 1))',
    ),
  );
  @override
  EmailStates createAlias(String alias) {
    return EmailStates(attachedDatabase, alias);
  }

  @override
  Query? get query => null;
  @override
  Set<String> get readTables => const {
    'emails',
    'labels',
    'matches',
    'sender_ops',
  };
}

class EmailSearch extends Table
    with
        TableInfo<EmailSearch, EmailSearchData>,
        VirtualTableInfo<EmailSearch, EmailSearchData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  EmailSearch(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fromAddressMeta = const VerificationMeta(
    'fromAddress',
  );
  late final GeneratedColumn<String> fromAddress = GeneratedColumn<String>(
    'from_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _bodyPlainMeta = const VerificationMeta(
    'bodyPlain',
  );
  late final GeneratedColumn<String> bodyPlain = GeneratedColumn<String>(
    'body_plain',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [fromAddress, subject, bodyPlain];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'email_search';
  @override
  VerificationContext validateIntegrity(
    Insertable<EmailSearchData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('from_address')) {
      context.handle(
        _fromAddressMeta,
        fromAddress.isAcceptableOrUnknown(
          data['from_address']!,
          _fromAddressMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromAddressMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('body_plain')) {
      context.handle(
        _bodyPlainMeta,
        bodyPlain.isAcceptableOrUnknown(data['body_plain']!, _bodyPlainMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyPlainMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  EmailSearchData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmailSearchData(
      fromAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_address'],
      )!,
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      bodyPlain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_plain'],
      )!,
    );
  }

  @override
  EmailSearch createAlias(String alias) {
    return EmailSearch(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(from_address, subject, body_plain, content=\'emails\', content_rowid=\'rowid\', tokenize=\'unicode61\')';
}

class EmailSearchData extends DataClass implements Insertable<EmailSearchData> {
  final String fromAddress;
  final String subject;
  final String bodyPlain;
  const EmailSearchData({
    required this.fromAddress,
    required this.subject,
    required this.bodyPlain,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['from_address'] = Variable<String>(fromAddress);
    map['subject'] = Variable<String>(subject);
    map['body_plain'] = Variable<String>(bodyPlain);
    return map;
  }

  EmailSearchCompanion toCompanion(bool nullToAbsent) {
    return EmailSearchCompanion(
      fromAddress: Value(fromAddress),
      subject: Value(subject),
      bodyPlain: Value(bodyPlain),
    );
  }

  factory EmailSearchData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmailSearchData(
      fromAddress: serializer.fromJson<String>(json['from_address']),
      subject: serializer.fromJson<String>(json['subject']),
      bodyPlain: serializer.fromJson<String>(json['body_plain']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'from_address': serializer.toJson<String>(fromAddress),
      'subject': serializer.toJson<String>(subject),
      'body_plain': serializer.toJson<String>(bodyPlain),
    };
  }

  EmailSearchData copyWith({
    String? fromAddress,
    String? subject,
    String? bodyPlain,
  }) => EmailSearchData(
    fromAddress: fromAddress ?? this.fromAddress,
    subject: subject ?? this.subject,
    bodyPlain: bodyPlain ?? this.bodyPlain,
  );
  EmailSearchData copyWithCompanion(EmailSearchCompanion data) {
    return EmailSearchData(
      fromAddress: data.fromAddress.present
          ? data.fromAddress.value
          : this.fromAddress,
      subject: data.subject.present ? data.subject.value : this.subject,
      bodyPlain: data.bodyPlain.present ? data.bodyPlain.value : this.bodyPlain,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmailSearchData(')
          ..write('fromAddress: $fromAddress, ')
          ..write('subject: $subject, ')
          ..write('bodyPlain: $bodyPlain')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(fromAddress, subject, bodyPlain);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmailSearchData &&
          other.fromAddress == this.fromAddress &&
          other.subject == this.subject &&
          other.bodyPlain == this.bodyPlain);
}

class EmailSearchCompanion extends UpdateCompanion<EmailSearchData> {
  final Value<String> fromAddress;
  final Value<String> subject;
  final Value<String> bodyPlain;
  final Value<int> rowid;
  const EmailSearchCompanion({
    this.fromAddress = const Value.absent(),
    this.subject = const Value.absent(),
    this.bodyPlain = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmailSearchCompanion.insert({
    required String fromAddress,
    required String subject,
    required String bodyPlain,
    this.rowid = const Value.absent(),
  }) : fromAddress = Value(fromAddress),
       subject = Value(subject),
       bodyPlain = Value(bodyPlain);
  static Insertable<EmailSearchData> custom({
    Expression<String>? fromAddress,
    Expression<String>? subject,
    Expression<String>? bodyPlain,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fromAddress != null) 'from_address': fromAddress,
      if (subject != null) 'subject': subject,
      if (bodyPlain != null) 'body_plain': bodyPlain,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmailSearchCompanion copyWith({
    Value<String>? fromAddress,
    Value<String>? subject,
    Value<String>? bodyPlain,
    Value<int>? rowid,
  }) {
    return EmailSearchCompanion(
      fromAddress: fromAddress ?? this.fromAddress,
      subject: subject ?? this.subject,
      bodyPlain: bodyPlain ?? this.bodyPlain,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fromAddress.present) {
      map['from_address'] = Variable<String>(fromAddress.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (bodyPlain.present) {
      map['body_plain'] = Variable<String>(bodyPlain.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmailSearchCompanion(')
          ..write('fromAddress: $fromAddress, ')
          ..write('subject: $subject, ')
          ..write('bodyPlain: $bodyPlain, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$NostrMailDatabase extends GeneratedDatabase {
  _$NostrMailDatabase(QueryExecutor e) : super(e);
  $NostrMailDatabaseManager get managers => $NostrMailDatabaseManager(this);
  late final Emails emails = Emails(this);
  late final Index emailsRecipientDate = Index(
    'emails_recipient_date',
    'CREATE INDEX emails_recipient_date ON emails (recipient_pubkey, date)',
  );
  late final Index emailsRecipientSenderKey = Index(
    'emails_recipient_sender_key',
    'CREATE INDEX emails_recipient_sender_key ON emails (recipient_pubkey, sender_key)',
  );
  late final Attachments attachments = Attachments(this);
  late final Labels labels = Labels(this);
  late final Index labelsRecipientLabel = Index(
    'labels_recipient_label',
    'CREATE INDEX labels_recipient_label ON labels (recipient_pubkey, label)',
  );
  late final Index labelsEmailRecipient = Index(
    'labels_email_recipient',
    'CREATE INDEX labels_email_recipient ON labels (email_id, recipient_pubkey, label)',
  );
  late final Index labelsWrapId = Index(
    'labels_wrap_id',
    'CREATE INDEX labels_wrap_id ON labels (wrap_id)',
  );
  late final Matches matches = Matches(this);
  late final Index matchesRecipientEntry = Index(
    'matches_recipient_entry',
    'CREATE INDEX matches_recipient_entry ON matches (recipient_pubkey, entry_id)',
  );
  late final GiftWraps giftWraps = GiftWraps(this);
  late final Index giftWrapsRecipientStage = Index(
    'gift_wraps_recipient_stage',
    'CREATE INDEX gift_wraps_recipient_stage ON gift_wraps (recipient_pubkey, stage)',
  );
  late final Unsealed unsealed = Unsealed(this);
  late final Index unsealedRumorId = Index(
    'unsealed_rumor_id',
    'CREATE INDEX unsealed_rumor_id ON unsealed (rumor_id)',
  );
  late final Deliveries deliveries = Deliveries(this);
  late final Index deliveriesSender = Index(
    'deliveries_sender',
    'CREATE INDEX deliveries_sender ON deliveries (sender_pubkey)',
  );
  late final Tombstones tombstones = Tombstones(this);
  late final Settings settings = Settings(this);
  late final SenderListDecryptions senderListDecryptions =
      SenderListDecryptions(this);
  late final SenderOps senderOps = SenderOps(this);
  late final Index senderOpsSender = Index(
    'sender_ops_sender',
    'CREATE INDEX sender_ops_sender ON sender_ops (recipient_pubkey, sender_key, created_at)',
  );
  late final DraftDecryptions draftDecryptions = DraftDecryptions(this);
  late final Drafts drafts = Drafts(this);
  late final SenderVerdicts senderVerdicts = SenderVerdicts(this);
  late final EmailStates emailStates = EmailStates(this);
  late final EmailSearch emailSearch = EmailSearch(this);
  late final Trigger emailsAi = Trigger(
    'CREATE TRIGGER emails_ai AFTER INSERT ON emails BEGIN INSERT INTO email_search ("rowid", from_address, subject, body_plain) VALUES (new."rowid", new.from_address, new.subject, new.body_plain);END',
    'emails_ai',
  );
  late final Trigger emailsAd = Trigger(
    'CREATE TRIGGER emails_ad AFTER DELETE ON emails BEGIN INSERT INTO email_search (email_search, "rowid", from_address, subject, body_plain) VALUES (\'delete\', old."rowid", old.from_address, old.subject, old.body_plain);END',
    'emails_ad',
  );
  late final Trigger emailsAu = Trigger(
    'CREATE TRIGGER emails_au AFTER UPDATE ON emails BEGIN INSERT INTO email_search (email_search, "rowid", from_address, subject, body_plain) VALUES (\'delete\', old."rowid", old.from_address, old.subject, old.body_plain);INSERT INTO email_search ("rowid", from_address, subject, body_plain) VALUES (new."rowid", new.from_address, new.subject, new.body_plain);END',
    'emails_au',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    emails,
    emailsRecipientDate,
    emailsRecipientSenderKey,
    attachments,
    labels,
    labelsRecipientLabel,
    labelsEmailRecipient,
    labelsWrapId,
    matches,
    matchesRecipientEntry,
    giftWraps,
    giftWrapsRecipientStage,
    unsealed,
    unsealedRumorId,
    deliveries,
    deliveriesSender,
    tombstones,
    settings,
    senderListDecryptions,
    senderOps,
    senderOpsSender,
    draftDecryptions,
    drafts,
    senderVerdicts,
    emailStates,
    emailSearch,
    emailsAi,
    emailsAd,
    emailsAu,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'emails',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'emails',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('matches', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'emails',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('email_search', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'emails',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('email_search', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'emails',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('email_search', kind: UpdateKind.insert)],
    ),
  ]);
}

typedef $EmailsCreateCompanionBuilder =
    EmailsCompanion Function({
      required String id,
      required String senderPubkey,
      required String senderKey,
      required String recipientPubkey,
      required bool isPublic,
      required bool isBridged,
      required String lightMimeText,
      Value<String?> blossomHash,
      Value<String?> decryptionKey,
      Value<String?> decryptionNonce,
      required int createdAt,
      required int date,
      required String fromAddress,
      Value<String?> fromName,
      required String subject,
      required String bodyPlain,
      Value<String> preview,
      Value<String> toAddresses,
      Value<String> ccAddresses,
      Value<String> bccAddresses,
      Value<String?> mailFrom,
      Value<int?> blobSize,
      Value<bool> downloaded,
      Value<int> rowid,
    });
typedef $EmailsUpdateCompanionBuilder =
    EmailsCompanion Function({
      Value<String> id,
      Value<String> senderPubkey,
      Value<String> senderKey,
      Value<String> recipientPubkey,
      Value<bool> isPublic,
      Value<bool> isBridged,
      Value<String> lightMimeText,
      Value<String?> blossomHash,
      Value<String?> decryptionKey,
      Value<String?> decryptionNonce,
      Value<int> createdAt,
      Value<int> date,
      Value<String> fromAddress,
      Value<String?> fromName,
      Value<String> subject,
      Value<String> bodyPlain,
      Value<String> preview,
      Value<String> toAddresses,
      Value<String> ccAddresses,
      Value<String> bccAddresses,
      Value<String?> mailFrom,
      Value<int?> blobSize,
      Value<bool> downloaded,
      Value<int> rowid,
    });

final class $EmailsReferences
    extends BaseReferences<_$NostrMailDatabase, Emails, EmailRow> {
  $EmailsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Attachments, List<AttachmentRow>>
  _attachmentsRefsTable(_$NostrMailDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.attachments,
        aliasName: 'emails__id__attachments__email_id',
      );

  $AttachmentsProcessedTableManager get attachmentsRefs {
    final manager = $AttachmentsTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.emailId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Matches, List<MatchRow>> _matchesRefsTable(
    _$NostrMailDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.matches,
    aliasName: 'emails__id__matches__email_id',
  );

  $MatchesProcessedTableManager get matchesRefs {
    final manager = $MatchesTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.emailId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $EmailsFilterComposer extends Composer<_$NostrMailDatabase, Emails> {
  $EmailsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderPubkey => $composableBuilder(
    column: $table.senderPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderKey => $composableBuilder(
    column: $table.senderKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPublic => $composableBuilder(
    column: $table.isPublic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBridged => $composableBuilder(
    column: $table.isBridged,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lightMimeText => $composableBuilder(
    column: $table.lightMimeText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blossomHash => $composableBuilder(
    column: $table.blossomHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decryptionKey => $composableBuilder(
    column: $table.decryptionKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decryptionNonce => $composableBuilder(
    column: $table.decryptionNonce,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromName => $composableBuilder(
    column: $table.fromName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyPlain => $composableBuilder(
    column: $table.bodyPlain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preview => $composableBuilder(
    column: $table.preview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toAddresses => $composableBuilder(
    column: $table.toAddresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ccAddresses => $composableBuilder(
    column: $table.ccAddresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bccAddresses => $composableBuilder(
    column: $table.bccAddresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mailFrom => $composableBuilder(
    column: $table.mailFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get blobSize => $composableBuilder(
    column: $table.blobSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get downloaded => $composableBuilder(
    column: $table.downloaded,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($AttachmentsFilterComposer f) f,
  ) {
    final $AttachmentsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.emailId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AttachmentsFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchesRefs(
    Expression<bool> Function($MatchesFilterComposer f) f,
  ) {
    final $MatchesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.emailId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MatchesFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $EmailsOrderingComposer extends Composer<_$NostrMailDatabase, Emails> {
  $EmailsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderPubkey => $composableBuilder(
    column: $table.senderPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderKey => $composableBuilder(
    column: $table.senderKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPublic => $composableBuilder(
    column: $table.isPublic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBridged => $composableBuilder(
    column: $table.isBridged,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lightMimeText => $composableBuilder(
    column: $table.lightMimeText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blossomHash => $composableBuilder(
    column: $table.blossomHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decryptionKey => $composableBuilder(
    column: $table.decryptionKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decryptionNonce => $composableBuilder(
    column: $table.decryptionNonce,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromName => $composableBuilder(
    column: $table.fromName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyPlain => $composableBuilder(
    column: $table.bodyPlain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preview => $composableBuilder(
    column: $table.preview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toAddresses => $composableBuilder(
    column: $table.toAddresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ccAddresses => $composableBuilder(
    column: $table.ccAddresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bccAddresses => $composableBuilder(
    column: $table.bccAddresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mailFrom => $composableBuilder(
    column: $table.mailFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get blobSize => $composableBuilder(
    column: $table.blobSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get downloaded => $composableBuilder(
    column: $table.downloaded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $EmailsAnnotationComposer extends Composer<_$NostrMailDatabase, Emails> {
  $EmailsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get senderPubkey => $composableBuilder(
    column: $table.senderPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get senderKey =>
      $composableBuilder(column: $table.senderKey, builder: (column) => column);

  GeneratedColumn<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPublic =>
      $composableBuilder(column: $table.isPublic, builder: (column) => column);

  GeneratedColumn<bool> get isBridged =>
      $composableBuilder(column: $table.isBridged, builder: (column) => column);

  GeneratedColumn<String> get lightMimeText => $composableBuilder(
    column: $table.lightMimeText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get blossomHash => $composableBuilder(
    column: $table.blossomHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get decryptionKey => $composableBuilder(
    column: $table.decryptionKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get decryptionNonce => $composableBuilder(
    column: $table.decryptionNonce,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fromName =>
      $composableBuilder(column: $table.fromName, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get bodyPlain =>
      $composableBuilder(column: $table.bodyPlain, builder: (column) => column);

  GeneratedColumn<String> get preview =>
      $composableBuilder(column: $table.preview, builder: (column) => column);

  GeneratedColumn<String> get toAddresses => $composableBuilder(
    column: $table.toAddresses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ccAddresses => $composableBuilder(
    column: $table.ccAddresses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bccAddresses => $composableBuilder(
    column: $table.bccAddresses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mailFrom =>
      $composableBuilder(column: $table.mailFrom, builder: (column) => column);

  GeneratedColumn<int> get blobSize =>
      $composableBuilder(column: $table.blobSize, builder: (column) => column);

  GeneratedColumn<bool> get downloaded => $composableBuilder(
    column: $table.downloaded,
    builder: (column) => column,
  );

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($AttachmentsAnnotationComposer a) f,
  ) {
    final $AttachmentsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.emailId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AttachmentsAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> matchesRefs<T extends Object>(
    Expression<T> Function($MatchesAnnotationComposer a) f,
  ) {
    final $MatchesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.emailId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MatchesAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $EmailsTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          Emails,
          EmailRow,
          $EmailsFilterComposer,
          $EmailsOrderingComposer,
          $EmailsAnnotationComposer,
          $EmailsCreateCompanionBuilder,
          $EmailsUpdateCompanionBuilder,
          (EmailRow, $EmailsReferences),
          EmailRow,
          PrefetchHooks Function({bool attachmentsRefs, bool matchesRefs})
        > {
  $EmailsTableManager(_$NostrMailDatabase db, Emails table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EmailsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EmailsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EmailsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> senderPubkey = const Value.absent(),
                Value<String> senderKey = const Value.absent(),
                Value<String> recipientPubkey = const Value.absent(),
                Value<bool> isPublic = const Value.absent(),
                Value<bool> isBridged = const Value.absent(),
                Value<String> lightMimeText = const Value.absent(),
                Value<String?> blossomHash = const Value.absent(),
                Value<String?> decryptionKey = const Value.absent(),
                Value<String?> decryptionNonce = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> date = const Value.absent(),
                Value<String> fromAddress = const Value.absent(),
                Value<String?> fromName = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> bodyPlain = const Value.absent(),
                Value<String> preview = const Value.absent(),
                Value<String> toAddresses = const Value.absent(),
                Value<String> ccAddresses = const Value.absent(),
                Value<String> bccAddresses = const Value.absent(),
                Value<String?> mailFrom = const Value.absent(),
                Value<int?> blobSize = const Value.absent(),
                Value<bool> downloaded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmailsCompanion(
                id: id,
                senderPubkey: senderPubkey,
                senderKey: senderKey,
                recipientPubkey: recipientPubkey,
                isPublic: isPublic,
                isBridged: isBridged,
                lightMimeText: lightMimeText,
                blossomHash: blossomHash,
                decryptionKey: decryptionKey,
                decryptionNonce: decryptionNonce,
                createdAt: createdAt,
                date: date,
                fromAddress: fromAddress,
                fromName: fromName,
                subject: subject,
                bodyPlain: bodyPlain,
                preview: preview,
                toAddresses: toAddresses,
                ccAddresses: ccAddresses,
                bccAddresses: bccAddresses,
                mailFrom: mailFrom,
                blobSize: blobSize,
                downloaded: downloaded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String senderPubkey,
                required String senderKey,
                required String recipientPubkey,
                required bool isPublic,
                required bool isBridged,
                required String lightMimeText,
                Value<String?> blossomHash = const Value.absent(),
                Value<String?> decryptionKey = const Value.absent(),
                Value<String?> decryptionNonce = const Value.absent(),
                required int createdAt,
                required int date,
                required String fromAddress,
                Value<String?> fromName = const Value.absent(),
                required String subject,
                required String bodyPlain,
                Value<String> preview = const Value.absent(),
                Value<String> toAddresses = const Value.absent(),
                Value<String> ccAddresses = const Value.absent(),
                Value<String> bccAddresses = const Value.absent(),
                Value<String?> mailFrom = const Value.absent(),
                Value<int?> blobSize = const Value.absent(),
                Value<bool> downloaded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmailsCompanion.insert(
                id: id,
                senderPubkey: senderPubkey,
                senderKey: senderKey,
                recipientPubkey: recipientPubkey,
                isPublic: isPublic,
                isBridged: isBridged,
                lightMimeText: lightMimeText,
                blossomHash: blossomHash,
                decryptionKey: decryptionKey,
                decryptionNonce: decryptionNonce,
                createdAt: createdAt,
                date: date,
                fromAddress: fromAddress,
                fromName: fromName,
                subject: subject,
                bodyPlain: bodyPlain,
                preview: preview,
                toAddresses: toAddresses,
                ccAddresses: ccAddresses,
                bccAddresses: bccAddresses,
                mailFrom: mailFrom,
                blobSize: blobSize,
                downloaded: downloaded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Emails, EmailRow>(table),
                  $EmailsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({attachmentsRefs = false, matchesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (attachmentsRefs) db.attachments,
                    if (matchesRefs) db.matches,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (attachmentsRefs)
                        await $_getPrefetchedData<
                          EmailRow,
                          Emails,
                          AttachmentRow
                        >(
                          currentTable: table,
                          referencedTable: $EmailsReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $EmailsReferences(db, table, p0).attachmentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.emailId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (matchesRefs)
                        await $_getPrefetchedData<EmailRow, Emails, MatchRow>(
                          currentTable: table,
                          referencedTable: $EmailsReferences._matchesRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $EmailsReferences(db, table, p0).matchesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.emailId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $EmailsProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      Emails,
      EmailRow,
      $EmailsFilterComposer,
      $EmailsOrderingComposer,
      $EmailsAnnotationComposer,
      $EmailsCreateCompanionBuilder,
      $EmailsUpdateCompanionBuilder,
      (EmailRow, $EmailsReferences),
      EmailRow,
      PrefetchHooks Function({bool attachmentsRefs, bool matchesRefs})
    >;
typedef $AttachmentsCreateCompanionBuilder =
    AttachmentsCompanion Function({
      required String emailId,
      required int position,
      Value<String?> filename,
      required String contentType,
      required int size,
      required String sha256,
      Value<String?> contentId,
      Value<int> rowid,
    });
typedef $AttachmentsUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> emailId,
      Value<int> position,
      Value<String?> filename,
      Value<String> contentType,
      Value<int> size,
      Value<String> sha256,
      Value<String?> contentId,
      Value<int> rowid,
    });

final class $AttachmentsReferences
    extends BaseReferences<_$NostrMailDatabase, Attachments, AttachmentRow> {
  $AttachmentsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Emails _emailIdTable(_$NostrMailDatabase db) =>
      db.emails.createAlias('attachments__email_id__emails__id');

  $EmailsProcessedTableManager get emailId {
    final $_column = $_itemColumn<String>('email_id')!;

    final manager = $EmailsTableManager(
      $_db,
      $_db.emails,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_emailIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $AttachmentsFilterComposer
    extends Composer<_$NostrMailDatabase, Attachments> {
  $AttachmentsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentId => $composableBuilder(
    column: $table.contentId,
    builder: (column) => ColumnFilters(column),
  );

  $EmailsFilterComposer get emailId {
    final $EmailsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emailId,
      referencedTable: $db.emails,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EmailsFilterComposer(
            $db: $db,
            $table: $db.emails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AttachmentsOrderingComposer
    extends Composer<_$NostrMailDatabase, Attachments> {
  $AttachmentsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentId => $composableBuilder(
    column: $table.contentId,
    builder: (column) => ColumnOrderings(column),
  );

  $EmailsOrderingComposer get emailId {
    final $EmailsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emailId,
      referencedTable: $db.emails,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EmailsOrderingComposer(
            $db: $db,
            $table: $db.emails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AttachmentsAnnotationComposer
    extends Composer<_$NostrMailDatabase, Attachments> {
  $AttachmentsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get filename =>
      $composableBuilder(column: $table.filename, builder: (column) => column);

  GeneratedColumn<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get contentId =>
      $composableBuilder(column: $table.contentId, builder: (column) => column);

  $EmailsAnnotationComposer get emailId {
    final $EmailsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emailId,
      referencedTable: $db.emails,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EmailsAnnotationComposer(
            $db: $db,
            $table: $db.emails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AttachmentsTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          Attachments,
          AttachmentRow,
          $AttachmentsFilterComposer,
          $AttachmentsOrderingComposer,
          $AttachmentsAnnotationComposer,
          $AttachmentsCreateCompanionBuilder,
          $AttachmentsUpdateCompanionBuilder,
          (AttachmentRow, $AttachmentsReferences),
          AttachmentRow,
          PrefetchHooks Function({bool emailId})
        > {
  $AttachmentsTableManager(_$NostrMailDatabase db, Attachments table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AttachmentsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AttachmentsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AttachmentsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> emailId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> filename = const Value.absent(),
                Value<String> contentType = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String?> contentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                emailId: emailId,
                position: position,
                filename: filename,
                contentType: contentType,
                size: size,
                sha256: sha256,
                contentId: contentId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String emailId,
                required int position,
                Value<String?> filename = const Value.absent(),
                required String contentType,
                required int size,
                required String sha256,
                Value<String?> contentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                emailId: emailId,
                position: position,
                filename: filename,
                contentType: contentType,
                size: size,
                sha256: sha256,
                contentId: contentId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Attachments, AttachmentRow>(table),
                  $AttachmentsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({emailId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (emailId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.emailId,
                                referencedTable: $AttachmentsReferences
                                    ._emailIdTable(db),
                                referencedColumn: $AttachmentsReferences
                                    ._emailIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $AttachmentsProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      Attachments,
      AttachmentRow,
      $AttachmentsFilterComposer,
      $AttachmentsOrderingComposer,
      $AttachmentsAnnotationComposer,
      $AttachmentsCreateCompanionBuilder,
      $AttachmentsUpdateCompanionBuilder,
      (AttachmentRow, $AttachmentsReferences),
      AttachmentRow,
      PrefetchHooks Function({bool emailId})
    >;
typedef $LabelsCreateCompanionBuilder =
    LabelsCompanion Function({
      required String labelEventId,
      required String emailId,
      required String label,
      Value<String?> wrapId,
      required int timestamp,
      required String recipientPubkey,
      Value<String?> prevFolder,
      Value<int> rowid,
    });
typedef $LabelsUpdateCompanionBuilder =
    LabelsCompanion Function({
      Value<String> labelEventId,
      Value<String> emailId,
      Value<String> label,
      Value<String?> wrapId,
      Value<int> timestamp,
      Value<String> recipientPubkey,
      Value<String?> prevFolder,
      Value<int> rowid,
    });

class $LabelsFilterComposer extends Composer<_$NostrMailDatabase, Labels> {
  $LabelsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get labelEventId => $composableBuilder(
    column: $table.labelEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emailId => $composableBuilder(
    column: $table.emailId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wrapId => $composableBuilder(
    column: $table.wrapId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prevFolder => $composableBuilder(
    column: $table.prevFolder,
    builder: (column) => ColumnFilters(column),
  );
}

class $LabelsOrderingComposer extends Composer<_$NostrMailDatabase, Labels> {
  $LabelsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get labelEventId => $composableBuilder(
    column: $table.labelEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emailId => $composableBuilder(
    column: $table.emailId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wrapId => $composableBuilder(
    column: $table.wrapId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prevFolder => $composableBuilder(
    column: $table.prevFolder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $LabelsAnnotationComposer extends Composer<_$NostrMailDatabase, Labels> {
  $LabelsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get labelEventId => $composableBuilder(
    column: $table.labelEventId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get emailId =>
      $composableBuilder(column: $table.emailId, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get wrapId =>
      $composableBuilder(column: $table.wrapId, builder: (column) => column);

  GeneratedColumn<int> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get prevFolder => $composableBuilder(
    column: $table.prevFolder,
    builder: (column) => column,
  );
}

class $LabelsTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          Labels,
          LabelRow,
          $LabelsFilterComposer,
          $LabelsOrderingComposer,
          $LabelsAnnotationComposer,
          $LabelsCreateCompanionBuilder,
          $LabelsUpdateCompanionBuilder,
          (LabelRow, BaseReferences<_$NostrMailDatabase, Labels, LabelRow>),
          LabelRow,
          PrefetchHooks Function()
        > {
  $LabelsTableManager(_$NostrMailDatabase db, Labels table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $LabelsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $LabelsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $LabelsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> labelEventId = const Value.absent(),
                Value<String> emailId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> wrapId = const Value.absent(),
                Value<int> timestamp = const Value.absent(),
                Value<String> recipientPubkey = const Value.absent(),
                Value<String?> prevFolder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LabelsCompanion(
                labelEventId: labelEventId,
                emailId: emailId,
                label: label,
                wrapId: wrapId,
                timestamp: timestamp,
                recipientPubkey: recipientPubkey,
                prevFolder: prevFolder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String labelEventId,
                required String emailId,
                required String label,
                Value<String?> wrapId = const Value.absent(),
                required int timestamp,
                required String recipientPubkey,
                Value<String?> prevFolder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LabelsCompanion.insert(
                labelEventId: labelEventId,
                emailId: emailId,
                label: label,
                wrapId: wrapId,
                timestamp: timestamp,
                recipientPubkey: recipientPubkey,
                prevFolder: prevFolder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Labels, LabelRow>(table),
                  BaseReferences<_$NostrMailDatabase, Labels, LabelRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $LabelsProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      Labels,
      LabelRow,
      $LabelsFilterComposer,
      $LabelsOrderingComposer,
      $LabelsAnnotationComposer,
      $LabelsCreateCompanionBuilder,
      $LabelsUpdateCompanionBuilder,
      (LabelRow, BaseReferences<_$NostrMailDatabase, Labels, LabelRow>),
      LabelRow,
      PrefetchHooks Function()
    >;
typedef $MatchesCreateCompanionBuilder =
    MatchesCompanion Function({
      required String emailId,
      required String recipientPubkey,
      required String entryId,
      required bool isFolder,
      required int rank,
      Value<int> rowid,
    });
typedef $MatchesUpdateCompanionBuilder =
    MatchesCompanion Function({
      Value<String> emailId,
      Value<String> recipientPubkey,
      Value<String> entryId,
      Value<bool> isFolder,
      Value<int> rank,
      Value<int> rowid,
    });

final class $MatchesReferences
    extends BaseReferences<_$NostrMailDatabase, Matches, MatchRow> {
  $MatchesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Emails _emailIdTable(_$NostrMailDatabase db) =>
      db.emails.createAlias('matches__email_id__emails__id');

  $EmailsProcessedTableManager get emailId {
    final $_column = $_itemColumn<String>('email_id')!;

    final manager = $EmailsTableManager(
      $_db,
      $_db.emails,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_emailIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $MatchesFilterComposer extends Composer<_$NostrMailDatabase, Matches> {
  $MatchesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFolder => $composableBuilder(
    column: $table.isFolder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  $EmailsFilterComposer get emailId {
    final $EmailsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emailId,
      referencedTable: $db.emails,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EmailsFilterComposer(
            $db: $db,
            $table: $db.emails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MatchesOrderingComposer extends Composer<_$NostrMailDatabase, Matches> {
  $MatchesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFolder => $composableBuilder(
    column: $table.isFolder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  $EmailsOrderingComposer get emailId {
    final $EmailsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emailId,
      referencedTable: $db.emails,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EmailsOrderingComposer(
            $db: $db,
            $table: $db.emails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MatchesAnnotationComposer
    extends Composer<_$NostrMailDatabase, Matches> {
  $MatchesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<bool> get isFolder =>
      $composableBuilder(column: $table.isFolder, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  $EmailsAnnotationComposer get emailId {
    final $EmailsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emailId,
      referencedTable: $db.emails,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EmailsAnnotationComposer(
            $db: $db,
            $table: $db.emails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MatchesTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          Matches,
          MatchRow,
          $MatchesFilterComposer,
          $MatchesOrderingComposer,
          $MatchesAnnotationComposer,
          $MatchesCreateCompanionBuilder,
          $MatchesUpdateCompanionBuilder,
          (MatchRow, $MatchesReferences),
          MatchRow,
          PrefetchHooks Function({bool emailId})
        > {
  $MatchesTableManager(_$NostrMailDatabase db, Matches table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MatchesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MatchesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MatchesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> emailId = const Value.absent(),
                Value<String> recipientPubkey = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<bool> isFolder = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchesCompanion(
                emailId: emailId,
                recipientPubkey: recipientPubkey,
                entryId: entryId,
                isFolder: isFolder,
                rank: rank,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String emailId,
                required String recipientPubkey,
                required String entryId,
                required bool isFolder,
                required int rank,
                Value<int> rowid = const Value.absent(),
              }) => MatchesCompanion.insert(
                emailId: emailId,
                recipientPubkey: recipientPubkey,
                entryId: entryId,
                isFolder: isFolder,
                rank: rank,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Matches, MatchRow>(table),
                  $MatchesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({emailId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (emailId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.emailId,
                                referencedTable: $MatchesReferences
                                    ._emailIdTable(db),
                                referencedColumn: $MatchesReferences
                                    ._emailIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $MatchesProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      Matches,
      MatchRow,
      $MatchesFilterComposer,
      $MatchesOrderingComposer,
      $MatchesAnnotationComposer,
      $MatchesCreateCompanionBuilder,
      $MatchesUpdateCompanionBuilder,
      (MatchRow, $MatchesReferences),
      MatchRow,
      PrefetchHooks Function({bool emailId})
    >;
typedef $GiftWrapsCreateCompanionBuilder =
    GiftWrapsCompanion Function({
      required String id,
      required String recipientPubkey,
      Value<String?> event,
      required String stage,
      Value<int> attempts,
      Value<String?> failure,
      Value<int> rowid,
    });
typedef $GiftWrapsUpdateCompanionBuilder =
    GiftWrapsCompanion Function({
      Value<String> id,
      Value<String> recipientPubkey,
      Value<String?> event,
      Value<String> stage,
      Value<int> attempts,
      Value<String?> failure,
      Value<int> rowid,
    });

class $GiftWrapsFilterComposer
    extends Composer<_$NostrMailDatabase, GiftWraps> {
  $GiftWrapsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failure => $composableBuilder(
    column: $table.failure,
    builder: (column) => ColumnFilters(column),
  );
}

class $GiftWrapsOrderingComposer
    extends Composer<_$NostrMailDatabase, GiftWraps> {
  $GiftWrapsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failure => $composableBuilder(
    column: $table.failure,
    builder: (column) => ColumnOrderings(column),
  );
}

class $GiftWrapsAnnotationComposer
    extends Composer<_$NostrMailDatabase, GiftWraps> {
  $GiftWrapsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get event =>
      $composableBuilder(column: $table.event, builder: (column) => column);

  GeneratedColumn<String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get failure =>
      $composableBuilder(column: $table.failure, builder: (column) => column);
}

class $GiftWrapsTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          GiftWraps,
          GiftWrapRow,
          $GiftWrapsFilterComposer,
          $GiftWrapsOrderingComposer,
          $GiftWrapsAnnotationComposer,
          $GiftWrapsCreateCompanionBuilder,
          $GiftWrapsUpdateCompanionBuilder,
          (
            GiftWrapRow,
            BaseReferences<_$NostrMailDatabase, GiftWraps, GiftWrapRow>,
          ),
          GiftWrapRow,
          PrefetchHooks Function()
        > {
  $GiftWrapsTableManager(_$NostrMailDatabase db, GiftWraps table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $GiftWrapsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $GiftWrapsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $GiftWrapsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> recipientPubkey = const Value.absent(),
                Value<String?> event = const Value.absent(),
                Value<String> stage = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> failure = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GiftWrapsCompanion(
                id: id,
                recipientPubkey: recipientPubkey,
                event: event,
                stage: stage,
                attempts: attempts,
                failure: failure,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String recipientPubkey,
                Value<String?> event = const Value.absent(),
                required String stage,
                Value<int> attempts = const Value.absent(),
                Value<String?> failure = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GiftWrapsCompanion.insert(
                id: id,
                recipientPubkey: recipientPubkey,
                event: event,
                stage: stage,
                attempts: attempts,
                failure: failure,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<GiftWraps, GiftWrapRow>(table),
                  BaseReferences<_$NostrMailDatabase, GiftWraps, GiftWrapRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $GiftWrapsProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      GiftWraps,
      GiftWrapRow,
      $GiftWrapsFilterComposer,
      $GiftWrapsOrderingComposer,
      $GiftWrapsAnnotationComposer,
      $GiftWrapsCreateCompanionBuilder,
      $GiftWrapsUpdateCompanionBuilder,
      (
        GiftWrapRow,
        BaseReferences<_$NostrMailDatabase, GiftWraps, GiftWrapRow>,
      ),
      GiftWrapRow,
      PrefetchHooks Function()
    >;
typedef $UnsealedCreateCompanionBuilder =
    UnsealedCompanion Function({
      required String wrapId,
      required String recipientPubkey,
      Value<String?> seal,
      required String rumor,
      required String rumorId,
      Value<int> rowid,
    });
typedef $UnsealedUpdateCompanionBuilder =
    UnsealedCompanion Function({
      Value<String> wrapId,
      Value<String> recipientPubkey,
      Value<String?> seal,
      Value<String> rumor,
      Value<String> rumorId,
      Value<int> rowid,
    });

class $UnsealedFilterComposer extends Composer<_$NostrMailDatabase, Unsealed> {
  $UnsealedFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get wrapId => $composableBuilder(
    column: $table.wrapId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seal => $composableBuilder(
    column: $table.seal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rumor => $composableBuilder(
    column: $table.rumor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rumorId => $composableBuilder(
    column: $table.rumorId,
    builder: (column) => ColumnFilters(column),
  );
}

class $UnsealedOrderingComposer
    extends Composer<_$NostrMailDatabase, Unsealed> {
  $UnsealedOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get wrapId => $composableBuilder(
    column: $table.wrapId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seal => $composableBuilder(
    column: $table.seal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rumor => $composableBuilder(
    column: $table.rumor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rumorId => $composableBuilder(
    column: $table.rumorId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $UnsealedAnnotationComposer
    extends Composer<_$NostrMailDatabase, Unsealed> {
  $UnsealedAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get wrapId =>
      $composableBuilder(column: $table.wrapId, builder: (column) => column);

  GeneratedColumn<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get seal =>
      $composableBuilder(column: $table.seal, builder: (column) => column);

  GeneratedColumn<String> get rumor =>
      $composableBuilder(column: $table.rumor, builder: (column) => column);

  GeneratedColumn<String> get rumorId =>
      $composableBuilder(column: $table.rumorId, builder: (column) => column);
}

class $UnsealedTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          Unsealed,
          UnsealedRow,
          $UnsealedFilterComposer,
          $UnsealedOrderingComposer,
          $UnsealedAnnotationComposer,
          $UnsealedCreateCompanionBuilder,
          $UnsealedUpdateCompanionBuilder,
          (
            UnsealedRow,
            BaseReferences<_$NostrMailDatabase, Unsealed, UnsealedRow>,
          ),
          UnsealedRow,
          PrefetchHooks Function()
        > {
  $UnsealedTableManager(_$NostrMailDatabase db, Unsealed table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $UnsealedFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $UnsealedOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $UnsealedAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> wrapId = const Value.absent(),
                Value<String> recipientPubkey = const Value.absent(),
                Value<String?> seal = const Value.absent(),
                Value<String> rumor = const Value.absent(),
                Value<String> rumorId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnsealedCompanion(
                wrapId: wrapId,
                recipientPubkey: recipientPubkey,
                seal: seal,
                rumor: rumor,
                rumorId: rumorId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String wrapId,
                required String recipientPubkey,
                Value<String?> seal = const Value.absent(),
                required String rumor,
                required String rumorId,
                Value<int> rowid = const Value.absent(),
              }) => UnsealedCompanion.insert(
                wrapId: wrapId,
                recipientPubkey: recipientPubkey,
                seal: seal,
                rumor: rumor,
                rumorId: rumorId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Unsealed, UnsealedRow>(table),
                  BaseReferences<_$NostrMailDatabase, Unsealed, UnsealedRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $UnsealedProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      Unsealed,
      UnsealedRow,
      $UnsealedFilterComposer,
      $UnsealedOrderingComposer,
      $UnsealedAnnotationComposer,
      $UnsealedCreateCompanionBuilder,
      $UnsealedUpdateCompanionBuilder,
      (UnsealedRow, BaseReferences<_$NostrMailDatabase, Unsealed, UnsealedRow>),
      UnsealedRow,
      PrefetchHooks Function()
    >;
typedef $DeliveriesCreateCompanionBuilder =
    DeliveriesCompanion Function({
      required String emailId,
      required String senderPubkey,
      required String recipientPubkey,
      Value<String> smtpAddresses,
      required String eventId,
      required String relays,
      Value<String?> blobSha256,
      Value<int> rowid,
    });
typedef $DeliveriesUpdateCompanionBuilder =
    DeliveriesCompanion Function({
      Value<String> emailId,
      Value<String> senderPubkey,
      Value<String> recipientPubkey,
      Value<String> smtpAddresses,
      Value<String> eventId,
      Value<String> relays,
      Value<String?> blobSha256,
      Value<int> rowid,
    });

class $DeliveriesFilterComposer
    extends Composer<_$NostrMailDatabase, Deliveries> {
  $DeliveriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get emailId => $composableBuilder(
    column: $table.emailId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderPubkey => $composableBuilder(
    column: $table.senderPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smtpAddresses => $composableBuilder(
    column: $table.smtpAddresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relays => $composableBuilder(
    column: $table.relays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blobSha256 => $composableBuilder(
    column: $table.blobSha256,
    builder: (column) => ColumnFilters(column),
  );
}

class $DeliveriesOrderingComposer
    extends Composer<_$NostrMailDatabase, Deliveries> {
  $DeliveriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get emailId => $composableBuilder(
    column: $table.emailId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderPubkey => $composableBuilder(
    column: $table.senderPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smtpAddresses => $composableBuilder(
    column: $table.smtpAddresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relays => $composableBuilder(
    column: $table.relays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blobSha256 => $composableBuilder(
    column: $table.blobSha256,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DeliveriesAnnotationComposer
    extends Composer<_$NostrMailDatabase, Deliveries> {
  $DeliveriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get emailId =>
      $composableBuilder(column: $table.emailId, builder: (column) => column);

  GeneratedColumn<String> get senderPubkey => $composableBuilder(
    column: $table.senderPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get smtpAddresses => $composableBuilder(
    column: $table.smtpAddresses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get relays =>
      $composableBuilder(column: $table.relays, builder: (column) => column);

  GeneratedColumn<String> get blobSha256 => $composableBuilder(
    column: $table.blobSha256,
    builder: (column) => column,
  );
}

class $DeliveriesTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          Deliveries,
          DeliveryRow,
          $DeliveriesFilterComposer,
          $DeliveriesOrderingComposer,
          $DeliveriesAnnotationComposer,
          $DeliveriesCreateCompanionBuilder,
          $DeliveriesUpdateCompanionBuilder,
          (
            DeliveryRow,
            BaseReferences<_$NostrMailDatabase, Deliveries, DeliveryRow>,
          ),
          DeliveryRow,
          PrefetchHooks Function()
        > {
  $DeliveriesTableManager(_$NostrMailDatabase db, Deliveries table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DeliveriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DeliveriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DeliveriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> emailId = const Value.absent(),
                Value<String> senderPubkey = const Value.absent(),
                Value<String> recipientPubkey = const Value.absent(),
                Value<String> smtpAddresses = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> relays = const Value.absent(),
                Value<String?> blobSha256 = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeliveriesCompanion(
                emailId: emailId,
                senderPubkey: senderPubkey,
                recipientPubkey: recipientPubkey,
                smtpAddresses: smtpAddresses,
                eventId: eventId,
                relays: relays,
                blobSha256: blobSha256,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String emailId,
                required String senderPubkey,
                required String recipientPubkey,
                Value<String> smtpAddresses = const Value.absent(),
                required String eventId,
                required String relays,
                Value<String?> blobSha256 = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeliveriesCompanion.insert(
                emailId: emailId,
                senderPubkey: senderPubkey,
                recipientPubkey: recipientPubkey,
                smtpAddresses: smtpAddresses,
                eventId: eventId,
                relays: relays,
                blobSha256: blobSha256,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Deliveries, DeliveryRow>(table),
                  BaseReferences<_$NostrMailDatabase, Deliveries, DeliveryRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $DeliveriesProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      Deliveries,
      DeliveryRow,
      $DeliveriesFilterComposer,
      $DeliveriesOrderingComposer,
      $DeliveriesAnnotationComposer,
      $DeliveriesCreateCompanionBuilder,
      $DeliveriesUpdateCompanionBuilder,
      (
        DeliveryRow,
        BaseReferences<_$NostrMailDatabase, Deliveries, DeliveryRow>,
      ),
      DeliveryRow,
      PrefetchHooks Function()
    >;
typedef $TombstonesCreateCompanionBuilder =
    TombstonesCompanion Function({
      required String eventId,
      required String recipientPubkey,
      required int createdAt,
      Value<int> rowid,
    });
typedef $TombstonesUpdateCompanionBuilder =
    TombstonesCompanion Function({
      Value<String> eventId,
      Value<String> recipientPubkey,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $TombstonesFilterComposer
    extends Composer<_$NostrMailDatabase, Tombstones> {
  $TombstonesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $TombstonesOrderingComposer
    extends Composer<_$NostrMailDatabase, Tombstones> {
  $TombstonesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TombstonesAnnotationComposer
    extends Composer<_$NostrMailDatabase, Tombstones> {
  $TombstonesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $TombstonesTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          Tombstones,
          TombstoneRow,
          $TombstonesFilterComposer,
          $TombstonesOrderingComposer,
          $TombstonesAnnotationComposer,
          $TombstonesCreateCompanionBuilder,
          $TombstonesUpdateCompanionBuilder,
          (
            TombstoneRow,
            BaseReferences<_$NostrMailDatabase, Tombstones, TombstoneRow>,
          ),
          TombstoneRow,
          PrefetchHooks Function()
        > {
  $TombstonesTableManager(_$NostrMailDatabase db, Tombstones table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TombstonesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TombstonesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TombstonesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> recipientPubkey = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TombstonesCompanion(
                eventId: eventId,
                recipientPubkey: recipientPubkey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String recipientPubkey,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TombstonesCompanion.insert(
                eventId: eventId,
                recipientPubkey: recipientPubkey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Tombstones, TombstoneRow>(table),
                  BaseReferences<_$NostrMailDatabase, Tombstones, TombstoneRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TombstonesProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      Tombstones,
      TombstoneRow,
      $TombstonesFilterComposer,
      $TombstonesOrderingComposer,
      $TombstonesAnnotationComposer,
      $TombstonesCreateCompanionBuilder,
      $TombstonesUpdateCompanionBuilder,
      (
        TombstoneRow,
        BaseReferences<_$NostrMailDatabase, Tombstones, TombstoneRow>,
      ),
      TombstoneRow,
      PrefetchHooks Function()
    >;
typedef $SettingsCreateCompanionBuilder =
    SettingsCompanion Function({
      required String pubkey,
      required String json,
      Value<int> rowid,
    });
typedef $SettingsUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> pubkey,
      Value<String> json,
      Value<int> rowid,
    });

class $SettingsFilterComposer extends Composer<_$NostrMailDatabase, Settings> {
  $SettingsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get pubkey => $composableBuilder(
    column: $table.pubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );
}

class $SettingsOrderingComposer
    extends Composer<_$NostrMailDatabase, Settings> {
  $SettingsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get pubkey => $composableBuilder(
    column: $table.pubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SettingsAnnotationComposer
    extends Composer<_$NostrMailDatabase, Settings> {
  $SettingsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get pubkey =>
      $composableBuilder(column: $table.pubkey, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);
}

class $SettingsTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          Settings,
          SettingsRow,
          $SettingsFilterComposer,
          $SettingsOrderingComposer,
          $SettingsAnnotationComposer,
          $SettingsCreateCompanionBuilder,
          $SettingsUpdateCompanionBuilder,
          (
            SettingsRow,
            BaseReferences<_$NostrMailDatabase, Settings, SettingsRow>,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $SettingsTableManager(_$NostrMailDatabase db, Settings table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SettingsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SettingsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SettingsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> pubkey = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(pubkey: pubkey, json: json, rowid: rowid),
          createCompanionCallback:
              ({
                required String pubkey,
                required String json,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                pubkey: pubkey,
                json: json,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Settings, SettingsRow>(table),
                  BaseReferences<_$NostrMailDatabase, Settings, SettingsRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SettingsProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      Settings,
      SettingsRow,
      $SettingsFilterComposer,
      $SettingsOrderingComposer,
      $SettingsAnnotationComposer,
      $SettingsCreateCompanionBuilder,
      $SettingsUpdateCompanionBuilder,
      (SettingsRow, BaseReferences<_$NostrMailDatabase, Settings, SettingsRow>),
      SettingsRow,
      PrefetchHooks Function()
    >;
typedef $SenderListDecryptionsCreateCompanionBuilder =
    SenderListDecryptionsCompanion Function({
      required String eventId,
      required String recipientPubkey,
      Value<String?> plaintext,
      Value<String?> failure,
      Value<int> attempts,
      Value<int> rowid,
    });
typedef $SenderListDecryptionsUpdateCompanionBuilder =
    SenderListDecryptionsCompanion Function({
      Value<String> eventId,
      Value<String> recipientPubkey,
      Value<String?> plaintext,
      Value<String?> failure,
      Value<int> attempts,
      Value<int> rowid,
    });

class $SenderListDecryptionsFilterComposer
    extends Composer<_$NostrMailDatabase, SenderListDecryptions> {
  $SenderListDecryptionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plaintext => $composableBuilder(
    column: $table.plaintext,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failure => $composableBuilder(
    column: $table.failure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );
}

class $SenderListDecryptionsOrderingComposer
    extends Composer<_$NostrMailDatabase, SenderListDecryptions> {
  $SenderListDecryptionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plaintext => $composableBuilder(
    column: $table.plaintext,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failure => $composableBuilder(
    column: $table.failure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SenderListDecryptionsAnnotationComposer
    extends Composer<_$NostrMailDatabase, SenderListDecryptions> {
  $SenderListDecryptionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get plaintext =>
      $composableBuilder(column: $table.plaintext, builder: (column) => column);

  GeneratedColumn<String> get failure =>
      $composableBuilder(column: $table.failure, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);
}

class $SenderListDecryptionsTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          SenderListDecryptions,
          SenderListDecryptionRow,
          $SenderListDecryptionsFilterComposer,
          $SenderListDecryptionsOrderingComposer,
          $SenderListDecryptionsAnnotationComposer,
          $SenderListDecryptionsCreateCompanionBuilder,
          $SenderListDecryptionsUpdateCompanionBuilder,
          (
            SenderListDecryptionRow,
            BaseReferences<
              _$NostrMailDatabase,
              SenderListDecryptions,
              SenderListDecryptionRow
            >,
          ),
          SenderListDecryptionRow,
          PrefetchHooks Function()
        > {
  $SenderListDecryptionsTableManager(
    _$NostrMailDatabase db,
    SenderListDecryptions table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SenderListDecryptionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SenderListDecryptionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SenderListDecryptionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> recipientPubkey = const Value.absent(),
                Value<String?> plaintext = const Value.absent(),
                Value<String?> failure = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SenderListDecryptionsCompanion(
                eventId: eventId,
                recipientPubkey: recipientPubkey,
                plaintext: plaintext,
                failure: failure,
                attempts: attempts,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String recipientPubkey,
                Value<String?> plaintext = const Value.absent(),
                Value<String?> failure = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SenderListDecryptionsCompanion.insert(
                eventId: eventId,
                recipientPubkey: recipientPubkey,
                plaintext: plaintext,
                failure: failure,
                attempts: attempts,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SenderListDecryptions, SenderListDecryptionRow>(
                    table,
                  ),
                  BaseReferences<
                    _$NostrMailDatabase,
                    SenderListDecryptions,
                    SenderListDecryptionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SenderListDecryptionsProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      SenderListDecryptions,
      SenderListDecryptionRow,
      $SenderListDecryptionsFilterComposer,
      $SenderListDecryptionsOrderingComposer,
      $SenderListDecryptionsAnnotationComposer,
      $SenderListDecryptionsCreateCompanionBuilder,
      $SenderListDecryptionsUpdateCompanionBuilder,
      (
        SenderListDecryptionRow,
        BaseReferences<
          _$NostrMailDatabase,
          SenderListDecryptions,
          SenderListDecryptionRow
        >,
      ),
      SenderListDecryptionRow,
      PrefetchHooks Function()
    >;
typedef $SenderOpsCreateCompanionBuilder =
    SenderOpsCompanion Function({
      required String eventId,
      required String recipientPubkey,
      required String senderKey,
      required bool isAdd,
      Value<String?> verdict,
      required int createdAt,
      Value<int> rowid,
    });
typedef $SenderOpsUpdateCompanionBuilder =
    SenderOpsCompanion Function({
      Value<String> eventId,
      Value<String> recipientPubkey,
      Value<String> senderKey,
      Value<bool> isAdd,
      Value<String?> verdict,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $SenderOpsFilterComposer
    extends Composer<_$NostrMailDatabase, SenderOps> {
  $SenderOpsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderKey => $composableBuilder(
    column: $table.senderKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAdd => $composableBuilder(
    column: $table.isAdd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verdict => $composableBuilder(
    column: $table.verdict,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $SenderOpsOrderingComposer
    extends Composer<_$NostrMailDatabase, SenderOps> {
  $SenderOpsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderKey => $composableBuilder(
    column: $table.senderKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAdd => $composableBuilder(
    column: $table.isAdd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verdict => $composableBuilder(
    column: $table.verdict,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SenderOpsAnnotationComposer
    extends Composer<_$NostrMailDatabase, SenderOps> {
  $SenderOpsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get senderKey =>
      $composableBuilder(column: $table.senderKey, builder: (column) => column);

  GeneratedColumn<bool> get isAdd =>
      $composableBuilder(column: $table.isAdd, builder: (column) => column);

  GeneratedColumn<String> get verdict =>
      $composableBuilder(column: $table.verdict, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $SenderOpsTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          SenderOps,
          SenderOpRow,
          $SenderOpsFilterComposer,
          $SenderOpsOrderingComposer,
          $SenderOpsAnnotationComposer,
          $SenderOpsCreateCompanionBuilder,
          $SenderOpsUpdateCompanionBuilder,
          (
            SenderOpRow,
            BaseReferences<_$NostrMailDatabase, SenderOps, SenderOpRow>,
          ),
          SenderOpRow,
          PrefetchHooks Function()
        > {
  $SenderOpsTableManager(_$NostrMailDatabase db, SenderOps table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SenderOpsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SenderOpsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SenderOpsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> recipientPubkey = const Value.absent(),
                Value<String> senderKey = const Value.absent(),
                Value<bool> isAdd = const Value.absent(),
                Value<String?> verdict = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SenderOpsCompanion(
                eventId: eventId,
                recipientPubkey: recipientPubkey,
                senderKey: senderKey,
                isAdd: isAdd,
                verdict: verdict,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String recipientPubkey,
                required String senderKey,
                required bool isAdd,
                Value<String?> verdict = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SenderOpsCompanion.insert(
                eventId: eventId,
                recipientPubkey: recipientPubkey,
                senderKey: senderKey,
                isAdd: isAdd,
                verdict: verdict,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SenderOps, SenderOpRow>(table),
                  BaseReferences<_$NostrMailDatabase, SenderOps, SenderOpRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SenderOpsProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      SenderOps,
      SenderOpRow,
      $SenderOpsFilterComposer,
      $SenderOpsOrderingComposer,
      $SenderOpsAnnotationComposer,
      $SenderOpsCreateCompanionBuilder,
      $SenderOpsUpdateCompanionBuilder,
      (
        SenderOpRow,
        BaseReferences<_$NostrMailDatabase, SenderOps, SenderOpRow>,
      ),
      SenderOpRow,
      PrefetchHooks Function()
    >;
typedef $DraftDecryptionsCreateCompanionBuilder =
    DraftDecryptionsCompanion Function({
      required String eventId,
      required String recipientPubkey,
      Value<String?> plaintext,
      Value<String?> failure,
      Value<int> attempts,
      Value<int> rowid,
    });
typedef $DraftDecryptionsUpdateCompanionBuilder =
    DraftDecryptionsCompanion Function({
      Value<String> eventId,
      Value<String> recipientPubkey,
      Value<String?> plaintext,
      Value<String?> failure,
      Value<int> attempts,
      Value<int> rowid,
    });

class $DraftDecryptionsFilterComposer
    extends Composer<_$NostrMailDatabase, DraftDecryptions> {
  $DraftDecryptionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plaintext => $composableBuilder(
    column: $table.plaintext,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failure => $composableBuilder(
    column: $table.failure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );
}

class $DraftDecryptionsOrderingComposer
    extends Composer<_$NostrMailDatabase, DraftDecryptions> {
  $DraftDecryptionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plaintext => $composableBuilder(
    column: $table.plaintext,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failure => $composableBuilder(
    column: $table.failure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DraftDecryptionsAnnotationComposer
    extends Composer<_$NostrMailDatabase, DraftDecryptions> {
  $DraftDecryptionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get plaintext =>
      $composableBuilder(column: $table.plaintext, builder: (column) => column);

  GeneratedColumn<String> get failure =>
      $composableBuilder(column: $table.failure, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);
}

class $DraftDecryptionsTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          DraftDecryptions,
          DraftDecryptionRow,
          $DraftDecryptionsFilterComposer,
          $DraftDecryptionsOrderingComposer,
          $DraftDecryptionsAnnotationComposer,
          $DraftDecryptionsCreateCompanionBuilder,
          $DraftDecryptionsUpdateCompanionBuilder,
          (
            DraftDecryptionRow,
            BaseReferences<
              _$NostrMailDatabase,
              DraftDecryptions,
              DraftDecryptionRow
            >,
          ),
          DraftDecryptionRow,
          PrefetchHooks Function()
        > {
  $DraftDecryptionsTableManager(_$NostrMailDatabase db, DraftDecryptions table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DraftDecryptionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DraftDecryptionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DraftDecryptionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> recipientPubkey = const Value.absent(),
                Value<String?> plaintext = const Value.absent(),
                Value<String?> failure = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftDecryptionsCompanion(
                eventId: eventId,
                recipientPubkey: recipientPubkey,
                plaintext: plaintext,
                failure: failure,
                attempts: attempts,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String recipientPubkey,
                Value<String?> plaintext = const Value.absent(),
                Value<String?> failure = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftDecryptionsCompanion.insert(
                eventId: eventId,
                recipientPubkey: recipientPubkey,
                plaintext: plaintext,
                failure: failure,
                attempts: attempts,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DraftDecryptions, DraftDecryptionRow>(table),
                  BaseReferences<
                    _$NostrMailDatabase,
                    DraftDecryptions,
                    DraftDecryptionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $DraftDecryptionsProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      DraftDecryptions,
      DraftDecryptionRow,
      $DraftDecryptionsFilterComposer,
      $DraftDecryptionsOrderingComposer,
      $DraftDecryptionsAnnotationComposer,
      $DraftDecryptionsCreateCompanionBuilder,
      $DraftDecryptionsUpdateCompanionBuilder,
      (
        DraftDecryptionRow,
        BaseReferences<
          _$NostrMailDatabase,
          DraftDecryptions,
          DraftDecryptionRow
        >,
      ),
      DraftDecryptionRow,
      PrefetchHooks Function()
    >;
typedef $DraftsCreateCompanionBuilder =
    DraftsCompanion Function({
      required String recipientPubkey,
      required String draftId,
      required String eventId,
      required int createdAt,
      required bool deleted,
      Value<String?> fromAddress,
      Value<String> toAddresses,
      Value<String> ccAddresses,
      Value<String> bccAddresses,
      Value<String> subject,
      Value<String> preview,
      Value<String> attachmentNames,
      Value<int> rowid,
    });
typedef $DraftsUpdateCompanionBuilder =
    DraftsCompanion Function({
      Value<String> recipientPubkey,
      Value<String> draftId,
      Value<String> eventId,
      Value<int> createdAt,
      Value<bool> deleted,
      Value<String?> fromAddress,
      Value<String> toAddresses,
      Value<String> ccAddresses,
      Value<String> bccAddresses,
      Value<String> subject,
      Value<String> preview,
      Value<String> attachmentNames,
      Value<int> rowid,
    });

class $DraftsFilterComposer extends Composer<_$NostrMailDatabase, Drafts> {
  $DraftsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get draftId => $composableBuilder(
    column: $table.draftId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toAddresses => $composableBuilder(
    column: $table.toAddresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ccAddresses => $composableBuilder(
    column: $table.ccAddresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bccAddresses => $composableBuilder(
    column: $table.bccAddresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preview => $composableBuilder(
    column: $table.preview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachmentNames => $composableBuilder(
    column: $table.attachmentNames,
    builder: (column) => ColumnFilters(column),
  );
}

class $DraftsOrderingComposer extends Composer<_$NostrMailDatabase, Drafts> {
  $DraftsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get draftId => $composableBuilder(
    column: $table.draftId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toAddresses => $composableBuilder(
    column: $table.toAddresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ccAddresses => $composableBuilder(
    column: $table.ccAddresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bccAddresses => $composableBuilder(
    column: $table.bccAddresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preview => $composableBuilder(
    column: $table.preview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachmentNames => $composableBuilder(
    column: $table.attachmentNames,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DraftsAnnotationComposer extends Composer<_$NostrMailDatabase, Drafts> {
  $DraftsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get recipientPubkey => $composableBuilder(
    column: $table.recipientPubkey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get draftId =>
      $composableBuilder(column: $table.draftId, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toAddresses => $composableBuilder(
    column: $table.toAddresses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ccAddresses => $composableBuilder(
    column: $table.ccAddresses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bccAddresses => $composableBuilder(
    column: $table.bccAddresses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get preview =>
      $composableBuilder(column: $table.preview, builder: (column) => column);

  GeneratedColumn<String> get attachmentNames => $composableBuilder(
    column: $table.attachmentNames,
    builder: (column) => column,
  );
}

class $DraftsTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          Drafts,
          DraftRow,
          $DraftsFilterComposer,
          $DraftsOrderingComposer,
          $DraftsAnnotationComposer,
          $DraftsCreateCompanionBuilder,
          $DraftsUpdateCompanionBuilder,
          (DraftRow, BaseReferences<_$NostrMailDatabase, Drafts, DraftRow>),
          DraftRow,
          PrefetchHooks Function()
        > {
  $DraftsTableManager(_$NostrMailDatabase db, Drafts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DraftsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DraftsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DraftsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> recipientPubkey = const Value.absent(),
                Value<String> draftId = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String?> fromAddress = const Value.absent(),
                Value<String> toAddresses = const Value.absent(),
                Value<String> ccAddresses = const Value.absent(),
                Value<String> bccAddresses = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> preview = const Value.absent(),
                Value<String> attachmentNames = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion(
                recipientPubkey: recipientPubkey,
                draftId: draftId,
                eventId: eventId,
                createdAt: createdAt,
                deleted: deleted,
                fromAddress: fromAddress,
                toAddresses: toAddresses,
                ccAddresses: ccAddresses,
                bccAddresses: bccAddresses,
                subject: subject,
                preview: preview,
                attachmentNames: attachmentNames,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String recipientPubkey,
                required String draftId,
                required String eventId,
                required int createdAt,
                required bool deleted,
                Value<String?> fromAddress = const Value.absent(),
                Value<String> toAddresses = const Value.absent(),
                Value<String> ccAddresses = const Value.absent(),
                Value<String> bccAddresses = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> preview = const Value.absent(),
                Value<String> attachmentNames = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion.insert(
                recipientPubkey: recipientPubkey,
                draftId: draftId,
                eventId: eventId,
                createdAt: createdAt,
                deleted: deleted,
                fromAddress: fromAddress,
                toAddresses: toAddresses,
                ccAddresses: ccAddresses,
                bccAddresses: bccAddresses,
                subject: subject,
                preview: preview,
                attachmentNames: attachmentNames,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Drafts, DraftRow>(table),
                  BaseReferences<_$NostrMailDatabase, Drafts, DraftRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $DraftsProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      Drafts,
      DraftRow,
      $DraftsFilterComposer,
      $DraftsOrderingComposer,
      $DraftsAnnotationComposer,
      $DraftsCreateCompanionBuilder,
      $DraftsUpdateCompanionBuilder,
      (DraftRow, BaseReferences<_$NostrMailDatabase, Drafts, DraftRow>),
      DraftRow,
      PrefetchHooks Function()
    >;
typedef $EmailSearchCreateCompanionBuilder =
    EmailSearchCompanion Function({
      required String fromAddress,
      required String subject,
      required String bodyPlain,
      Value<int> rowid,
    });
typedef $EmailSearchUpdateCompanionBuilder =
    EmailSearchCompanion Function({
      Value<String> fromAddress,
      Value<String> subject,
      Value<String> bodyPlain,
      Value<int> rowid,
    });

class $EmailSearchFilterComposer
    extends Composer<_$NostrMailDatabase, EmailSearch> {
  $EmailSearchFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyPlain => $composableBuilder(
    column: $table.bodyPlain,
    builder: (column) => ColumnFilters(column),
  );
}

class $EmailSearchOrderingComposer
    extends Composer<_$NostrMailDatabase, EmailSearch> {
  $EmailSearchOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyPlain => $composableBuilder(
    column: $table.bodyPlain,
    builder: (column) => ColumnOrderings(column),
  );
}

class $EmailSearchAnnotationComposer
    extends Composer<_$NostrMailDatabase, EmailSearch> {
  $EmailSearchAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get bodyPlain =>
      $composableBuilder(column: $table.bodyPlain, builder: (column) => column);
}

class $EmailSearchTableManager
    extends
        RootTableManager<
          _$NostrMailDatabase,
          EmailSearch,
          EmailSearchData,
          $EmailSearchFilterComposer,
          $EmailSearchOrderingComposer,
          $EmailSearchAnnotationComposer,
          $EmailSearchCreateCompanionBuilder,
          $EmailSearchUpdateCompanionBuilder,
          (
            EmailSearchData,
            BaseReferences<_$NostrMailDatabase, EmailSearch, EmailSearchData>,
          ),
          EmailSearchData,
          PrefetchHooks Function()
        > {
  $EmailSearchTableManager(_$NostrMailDatabase db, EmailSearch table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EmailSearchFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EmailSearchOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EmailSearchAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> fromAddress = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> bodyPlain = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmailSearchCompanion(
                fromAddress: fromAddress,
                subject: subject,
                bodyPlain: bodyPlain,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String fromAddress,
                required String subject,
                required String bodyPlain,
                Value<int> rowid = const Value.absent(),
              }) => EmailSearchCompanion.insert(
                fromAddress: fromAddress,
                subject: subject,
                bodyPlain: bodyPlain,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<EmailSearch, EmailSearchData>(table),
                  BaseReferences<
                    _$NostrMailDatabase,
                    EmailSearch,
                    EmailSearchData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $EmailSearchProcessedTableManager =
    ProcessedTableManager<
      _$NostrMailDatabase,
      EmailSearch,
      EmailSearchData,
      $EmailSearchFilterComposer,
      $EmailSearchOrderingComposer,
      $EmailSearchAnnotationComposer,
      $EmailSearchCreateCompanionBuilder,
      $EmailSearchUpdateCompanionBuilder,
      (
        EmailSearchData,
        BaseReferences<_$NostrMailDatabase, EmailSearch, EmailSearchData>,
      ),
      EmailSearchData,
      PrefetchHooks Function()
    >;

class $NostrMailDatabaseManager {
  final _$NostrMailDatabase _db;
  $NostrMailDatabaseManager(this._db);
  $EmailsTableManager get emails => $EmailsTableManager(_db, _db.emails);
  $AttachmentsTableManager get attachments =>
      $AttachmentsTableManager(_db, _db.attachments);
  $LabelsTableManager get labels => $LabelsTableManager(_db, _db.labels);
  $MatchesTableManager get matches => $MatchesTableManager(_db, _db.matches);
  $GiftWrapsTableManager get giftWraps =>
      $GiftWrapsTableManager(_db, _db.giftWraps);
  $UnsealedTableManager get unsealed =>
      $UnsealedTableManager(_db, _db.unsealed);
  $DeliveriesTableManager get deliveries =>
      $DeliveriesTableManager(_db, _db.deliveries);
  $TombstonesTableManager get tombstones =>
      $TombstonesTableManager(_db, _db.tombstones);
  $SettingsTableManager get settings =>
      $SettingsTableManager(_db, _db.settings);
  $SenderListDecryptionsTableManager get senderListDecryptions =>
      $SenderListDecryptionsTableManager(_db, _db.senderListDecryptions);
  $SenderOpsTableManager get senderOps =>
      $SenderOpsTableManager(_db, _db.senderOps);
  $DraftDecryptionsTableManager get draftDecryptions =>
      $DraftDecryptionsTableManager(_db, _db.draftDecryptions);
  $DraftsTableManager get drafts => $DraftsTableManager(_db, _db.drafts);
  $EmailSearchTableManager get emailSearch =>
      $EmailSearchTableManager(_db, _db.emailSearch);
}
