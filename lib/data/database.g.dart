// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ApplicationsTable extends Applications
    with TableInfo<$ApplicationsTable, ApplicationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ApplicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _executablePathMeta = const VerificationMeta(
    'executablePath',
  );
  @override
  late final GeneratedColumn<String> executablePath = GeneratedColumn<String>(
    'executable_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _processNameMeta = const VerificationMeta(
    'processName',
  );
  @override
  late final GeneratedColumn<String> processName = GeneratedColumn<String>(
    'process_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isExcludedMeta = const VerificationMeta(
    'isExcluded',
  );
  @override
  late final GeneratedColumn<bool> isExcluded = GeneratedColumn<bool>(
    'is_excluded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_excluded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _firstSeenAtMeta = const VerificationMeta(
    'firstSeenAt',
  );
  @override
  late final GeneratedColumn<int> firstSeenAt = GeneratedColumn<int>(
    'first_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<int> lastSeenAt = GeneratedColumn<int>(
    'last_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    executablePath,
    processName,
    displayName,
    isExcluded,
    firstSeenAt,
    lastSeenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'applications';
  @override
  VerificationContext validateIntegrity(
    Insertable<ApplicationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('executable_path')) {
      context.handle(
        _executablePathMeta,
        executablePath.isAcceptableOrUnknown(
          data['executable_path']!,
          _executablePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_executablePathMeta);
    }
    if (data.containsKey('process_name')) {
      context.handle(
        _processNameMeta,
        processName.isAcceptableOrUnknown(
          data['process_name']!,
          _processNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_processNameMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('is_excluded')) {
      context.handle(
        _isExcludedMeta,
        isExcluded.isAcceptableOrUnknown(data['is_excluded']!, _isExcludedMeta),
      );
    }
    if (data.containsKey('first_seen_at')) {
      context.handle(
        _firstSeenAtMeta,
        firstSeenAt.isAcceptableOrUnknown(
          data['first_seen_at']!,
          _firstSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstSeenAtMeta);
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ApplicationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ApplicationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      executablePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}executable_path'],
      )!,
      processName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}process_name'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      isExcluded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_excluded'],
      )!,
      firstSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_seen_at'],
      )!,
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen_at'],
      )!,
    );
  }

  @override
  $ApplicationsTable createAlias(String alias) {
    return $ApplicationsTable(attachedDatabase, alias);
  }
}

class ApplicationRow extends DataClass implements Insertable<ApplicationRow> {
  final int id;
  final String executablePath;
  final String processName;
  final String displayName;
  final bool isExcluded;
  final int firstSeenAt;
  final int lastSeenAt;
  const ApplicationRow({
    required this.id,
    required this.executablePath,
    required this.processName,
    required this.displayName,
    required this.isExcluded,
    required this.firstSeenAt,
    required this.lastSeenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['executable_path'] = Variable<String>(executablePath);
    map['process_name'] = Variable<String>(processName);
    map['display_name'] = Variable<String>(displayName);
    map['is_excluded'] = Variable<bool>(isExcluded);
    map['first_seen_at'] = Variable<int>(firstSeenAt);
    map['last_seen_at'] = Variable<int>(lastSeenAt);
    return map;
  }

  ApplicationsCompanion toCompanion(bool nullToAbsent) {
    return ApplicationsCompanion(
      id: Value(id),
      executablePath: Value(executablePath),
      processName: Value(processName),
      displayName: Value(displayName),
      isExcluded: Value(isExcluded),
      firstSeenAt: Value(firstSeenAt),
      lastSeenAt: Value(lastSeenAt),
    );
  }

  factory ApplicationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ApplicationRow(
      id: serializer.fromJson<int>(json['id']),
      executablePath: serializer.fromJson<String>(json['executablePath']),
      processName: serializer.fromJson<String>(json['processName']),
      displayName: serializer.fromJson<String>(json['displayName']),
      isExcluded: serializer.fromJson<bool>(json['isExcluded']),
      firstSeenAt: serializer.fromJson<int>(json['firstSeenAt']),
      lastSeenAt: serializer.fromJson<int>(json['lastSeenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'executablePath': serializer.toJson<String>(executablePath),
      'processName': serializer.toJson<String>(processName),
      'displayName': serializer.toJson<String>(displayName),
      'isExcluded': serializer.toJson<bool>(isExcluded),
      'firstSeenAt': serializer.toJson<int>(firstSeenAt),
      'lastSeenAt': serializer.toJson<int>(lastSeenAt),
    };
  }

  ApplicationRow copyWith({
    int? id,
    String? executablePath,
    String? processName,
    String? displayName,
    bool? isExcluded,
    int? firstSeenAt,
    int? lastSeenAt,
  }) => ApplicationRow(
    id: id ?? this.id,
    executablePath: executablePath ?? this.executablePath,
    processName: processName ?? this.processName,
    displayName: displayName ?? this.displayName,
    isExcluded: isExcluded ?? this.isExcluded,
    firstSeenAt: firstSeenAt ?? this.firstSeenAt,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
  );
  ApplicationRow copyWithCompanion(ApplicationsCompanion data) {
    return ApplicationRow(
      id: data.id.present ? data.id.value : this.id,
      executablePath: data.executablePath.present
          ? data.executablePath.value
          : this.executablePath,
      processName: data.processName.present
          ? data.processName.value
          : this.processName,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      isExcluded: data.isExcluded.present
          ? data.isExcluded.value
          : this.isExcluded,
      firstSeenAt: data.firstSeenAt.present
          ? data.firstSeenAt.value
          : this.firstSeenAt,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ApplicationRow(')
          ..write('id: $id, ')
          ..write('executablePath: $executablePath, ')
          ..write('processName: $processName, ')
          ..write('displayName: $displayName, ')
          ..write('isExcluded: $isExcluded, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    executablePath,
    processName,
    displayName,
    isExcluded,
    firstSeenAt,
    lastSeenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ApplicationRow &&
          other.id == this.id &&
          other.executablePath == this.executablePath &&
          other.processName == this.processName &&
          other.displayName == this.displayName &&
          other.isExcluded == this.isExcluded &&
          other.firstSeenAt == this.firstSeenAt &&
          other.lastSeenAt == this.lastSeenAt);
}

class ApplicationsCompanion extends UpdateCompanion<ApplicationRow> {
  final Value<int> id;
  final Value<String> executablePath;
  final Value<String> processName;
  final Value<String> displayName;
  final Value<bool> isExcluded;
  final Value<int> firstSeenAt;
  final Value<int> lastSeenAt;
  const ApplicationsCompanion({
    this.id = const Value.absent(),
    this.executablePath = const Value.absent(),
    this.processName = const Value.absent(),
    this.displayName = const Value.absent(),
    this.isExcluded = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
  });
  ApplicationsCompanion.insert({
    this.id = const Value.absent(),
    required String executablePath,
    required String processName,
    required String displayName,
    this.isExcluded = const Value.absent(),
    required int firstSeenAt,
    required int lastSeenAt,
  }) : executablePath = Value(executablePath),
       processName = Value(processName),
       displayName = Value(displayName),
       firstSeenAt = Value(firstSeenAt),
       lastSeenAt = Value(lastSeenAt);
  static Insertable<ApplicationRow> custom({
    Expression<int>? id,
    Expression<String>? executablePath,
    Expression<String>? processName,
    Expression<String>? displayName,
    Expression<bool>? isExcluded,
    Expression<int>? firstSeenAt,
    Expression<int>? lastSeenAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (executablePath != null) 'executable_path': executablePath,
      if (processName != null) 'process_name': processName,
      if (displayName != null) 'display_name': displayName,
      if (isExcluded != null) 'is_excluded': isExcluded,
      if (firstSeenAt != null) 'first_seen_at': firstSeenAt,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
    });
  }

  ApplicationsCompanion copyWith({
    Value<int>? id,
    Value<String>? executablePath,
    Value<String>? processName,
    Value<String>? displayName,
    Value<bool>? isExcluded,
    Value<int>? firstSeenAt,
    Value<int>? lastSeenAt,
  }) {
    return ApplicationsCompanion(
      id: id ?? this.id,
      executablePath: executablePath ?? this.executablePath,
      processName: processName ?? this.processName,
      displayName: displayName ?? this.displayName,
      isExcluded: isExcluded ?? this.isExcluded,
      firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (executablePath.present) {
      map['executable_path'] = Variable<String>(executablePath.value);
    }
    if (processName.present) {
      map['process_name'] = Variable<String>(processName.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (isExcluded.present) {
      map['is_excluded'] = Variable<bool>(isExcluded.value);
    }
    if (firstSeenAt.present) {
      map['first_seen_at'] = Variable<int>(firstSeenAt.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<int>(lastSeenAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ApplicationsCompanion(')
          ..write('id: $id, ')
          ..write('executablePath: $executablePath, ')
          ..write('processName: $processName, ')
          ..write('displayName: $displayName, ')
          ..write('isExcluded: $isExcluded, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wallClockMsMeta = const VerificationMeta(
    'wallClockMs',
  );
  @override
  late final GeneratedColumn<int> wallClockMs = GeneratedColumn<int>(
    'wall_clock_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activeTypingMsMeta = const VerificationMeta(
    'activeTypingMs',
  );
  @override
  late final GeneratedColumn<int> activeTypingMs = GeneratedColumn<int>(
    'active_typing_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalPressesMeta = const VerificationMeta(
    'totalPresses',
  );
  @override
  late final GeneratedColumn<int> totalPresses = GeneratedColumn<int>(
    'total_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _characterLikePressesMeta =
      const VerificationMeta('characterLikePresses');
  @override
  late final GeneratedColumn<int> characterLikePresses = GeneratedColumn<int>(
    'character_like_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctionPressesMeta = const VerificationMeta(
    'correctionPresses',
  );
  @override
  late final GeneratedColumn<int> correctionPresses = GeneratedColumn<int>(
    'correction_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _closeReasonMeta = const VerificationMeta(
    'closeReason',
  );
  @override
  late final GeneratedColumn<String> closeReason = GeneratedColumn<String>(
    'close_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    endedAt,
    dateKey,
    wallClockMs,
    activeTypingMs,
    totalPresses,
    characterLikePresses,
    correctionPresses,
    closeReason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('wall_clock_ms')) {
      context.handle(
        _wallClockMsMeta,
        wallClockMs.isAcceptableOrUnknown(
          data['wall_clock_ms']!,
          _wallClockMsMeta,
        ),
      );
    }
    if (data.containsKey('active_typing_ms')) {
      context.handle(
        _activeTypingMsMeta,
        activeTypingMs.isAcceptableOrUnknown(
          data['active_typing_ms']!,
          _activeTypingMsMeta,
        ),
      );
    }
    if (data.containsKey('total_presses')) {
      context.handle(
        _totalPressesMeta,
        totalPresses.isAcceptableOrUnknown(
          data['total_presses']!,
          _totalPressesMeta,
        ),
      );
    }
    if (data.containsKey('character_like_presses')) {
      context.handle(
        _characterLikePressesMeta,
        characterLikePresses.isAcceptableOrUnknown(
          data['character_like_presses']!,
          _characterLikePressesMeta,
        ),
      );
    }
    if (data.containsKey('correction_presses')) {
      context.handle(
        _correctionPressesMeta,
        correctionPresses.isAcceptableOrUnknown(
          data['correction_presses']!,
          _correctionPressesMeta,
        ),
      );
    }
    if (data.containsKey('close_reason')) {
      context.handle(
        _closeReasonMeta,
        closeReason.isAcceptableOrUnknown(
          data['close_reason']!,
          _closeReasonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at'],
      ),
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      wallClockMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wall_clock_ms'],
      )!,
      activeTypingMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_typing_ms'],
      )!,
      totalPresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_presses'],
      )!,
      characterLikePresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}character_like_presses'],
      )!,
      correctionPresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correction_presses'],
      )!,
      closeReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}close_reason'],
      ),
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final int id;

  /// UTC epoch milliseconds.
  final int startedAt;
  final int? endedAt;

  /// Local date of the session start, `YYYY-MM-DD`. Assigned at write time and
  /// never recomputed, so travelling across timezones cannot rewrite history
  /// (PRD §10.3).
  final String dateKey;
  final int wallClockMs;
  final int activeTypingMs;
  final int totalPresses;
  final int characterLikePresses;
  final int correctionPresses;

  /// idle · lock · suspend · shutdown · pause · exit · crash
  final String? closeReason;
  const SessionRow({
    required this.id,
    required this.startedAt,
    this.endedAt,
    required this.dateKey,
    required this.wallClockMs,
    required this.activeTypingMs,
    required this.totalPresses,
    required this.characterLikePresses,
    required this.correctionPresses,
    this.closeReason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['started_at'] = Variable<int>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<int>(endedAt);
    }
    map['date_key'] = Variable<String>(dateKey);
    map['wall_clock_ms'] = Variable<int>(wallClockMs);
    map['active_typing_ms'] = Variable<int>(activeTypingMs);
    map['total_presses'] = Variable<int>(totalPresses);
    map['character_like_presses'] = Variable<int>(characterLikePresses);
    map['correction_presses'] = Variable<int>(correctionPresses);
    if (!nullToAbsent || closeReason != null) {
      map['close_reason'] = Variable<String>(closeReason);
    }
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      dateKey: Value(dateKey),
      wallClockMs: Value(wallClockMs),
      activeTypingMs: Value(activeTypingMs),
      totalPresses: Value(totalPresses),
      characterLikePresses: Value(characterLikePresses),
      correctionPresses: Value(correctionPresses),
      closeReason: closeReason == null && nullToAbsent
          ? const Value.absent()
          : Value(closeReason),
    );
  }

  factory SessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<int>(json['id']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      endedAt: serializer.fromJson<int?>(json['endedAt']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      wallClockMs: serializer.fromJson<int>(json['wallClockMs']),
      activeTypingMs: serializer.fromJson<int>(json['activeTypingMs']),
      totalPresses: serializer.fromJson<int>(json['totalPresses']),
      characterLikePresses: serializer.fromJson<int>(
        json['characterLikePresses'],
      ),
      correctionPresses: serializer.fromJson<int>(json['correctionPresses']),
      closeReason: serializer.fromJson<String?>(json['closeReason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startedAt': serializer.toJson<int>(startedAt),
      'endedAt': serializer.toJson<int?>(endedAt),
      'dateKey': serializer.toJson<String>(dateKey),
      'wallClockMs': serializer.toJson<int>(wallClockMs),
      'activeTypingMs': serializer.toJson<int>(activeTypingMs),
      'totalPresses': serializer.toJson<int>(totalPresses),
      'characterLikePresses': serializer.toJson<int>(characterLikePresses),
      'correctionPresses': serializer.toJson<int>(correctionPresses),
      'closeReason': serializer.toJson<String?>(closeReason),
    };
  }

  SessionRow copyWith({
    int? id,
    int? startedAt,
    Value<int?> endedAt = const Value.absent(),
    String? dateKey,
    int? wallClockMs,
    int? activeTypingMs,
    int? totalPresses,
    int? characterLikePresses,
    int? correctionPresses,
    Value<String?> closeReason = const Value.absent(),
  }) => SessionRow(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    dateKey: dateKey ?? this.dateKey,
    wallClockMs: wallClockMs ?? this.wallClockMs,
    activeTypingMs: activeTypingMs ?? this.activeTypingMs,
    totalPresses: totalPresses ?? this.totalPresses,
    characterLikePresses: characterLikePresses ?? this.characterLikePresses,
    correctionPresses: correctionPresses ?? this.correctionPresses,
    closeReason: closeReason.present ? closeReason.value : this.closeReason,
  );
  SessionRow copyWithCompanion(SessionsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      wallClockMs: data.wallClockMs.present
          ? data.wallClockMs.value
          : this.wallClockMs,
      activeTypingMs: data.activeTypingMs.present
          ? data.activeTypingMs.value
          : this.activeTypingMs,
      totalPresses: data.totalPresses.present
          ? data.totalPresses.value
          : this.totalPresses,
      characterLikePresses: data.characterLikePresses.present
          ? data.characterLikePresses.value
          : this.characterLikePresses,
      correctionPresses: data.correctionPresses.present
          ? data.correctionPresses.value
          : this.correctionPresses,
      closeReason: data.closeReason.present
          ? data.closeReason.value
          : this.closeReason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('dateKey: $dateKey, ')
          ..write('wallClockMs: $wallClockMs, ')
          ..write('activeTypingMs: $activeTypingMs, ')
          ..write('totalPresses: $totalPresses, ')
          ..write('characterLikePresses: $characterLikePresses, ')
          ..write('correctionPresses: $correctionPresses, ')
          ..write('closeReason: $closeReason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedAt,
    endedAt,
    dateKey,
    wallClockMs,
    activeTypingMs,
    totalPresses,
    characterLikePresses,
    correctionPresses,
    closeReason,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.dateKey == this.dateKey &&
          other.wallClockMs == this.wallClockMs &&
          other.activeTypingMs == this.activeTypingMs &&
          other.totalPresses == this.totalPresses &&
          other.characterLikePresses == this.characterLikePresses &&
          other.correctionPresses == this.correctionPresses &&
          other.closeReason == this.closeReason);
}

class SessionsCompanion extends UpdateCompanion<SessionRow> {
  final Value<int> id;
  final Value<int> startedAt;
  final Value<int?> endedAt;
  final Value<String> dateKey;
  final Value<int> wallClockMs;
  final Value<int> activeTypingMs;
  final Value<int> totalPresses;
  final Value<int> characterLikePresses;
  final Value<int> correctionPresses;
  final Value<String?> closeReason;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.wallClockMs = const Value.absent(),
    this.activeTypingMs = const Value.absent(),
    this.totalPresses = const Value.absent(),
    this.characterLikePresses = const Value.absent(),
    this.correctionPresses = const Value.absent(),
    this.closeReason = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    required int startedAt,
    this.endedAt = const Value.absent(),
    required String dateKey,
    this.wallClockMs = const Value.absent(),
    this.activeTypingMs = const Value.absent(),
    this.totalPresses = const Value.absent(),
    this.characterLikePresses = const Value.absent(),
    this.correctionPresses = const Value.absent(),
    this.closeReason = const Value.absent(),
  }) : startedAt = Value(startedAt),
       dateKey = Value(dateKey);
  static Insertable<SessionRow> custom({
    Expression<int>? id,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<String>? dateKey,
    Expression<int>? wallClockMs,
    Expression<int>? activeTypingMs,
    Expression<int>? totalPresses,
    Expression<int>? characterLikePresses,
    Expression<int>? correctionPresses,
    Expression<String>? closeReason,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (dateKey != null) 'date_key': dateKey,
      if (wallClockMs != null) 'wall_clock_ms': wallClockMs,
      if (activeTypingMs != null) 'active_typing_ms': activeTypingMs,
      if (totalPresses != null) 'total_presses': totalPresses,
      if (characterLikePresses != null)
        'character_like_presses': characterLikePresses,
      if (correctionPresses != null) 'correction_presses': correctionPresses,
      if (closeReason != null) 'close_reason': closeReason,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<int>? startedAt,
    Value<int?>? endedAt,
    Value<String>? dateKey,
    Value<int>? wallClockMs,
    Value<int>? activeTypingMs,
    Value<int>? totalPresses,
    Value<int>? characterLikePresses,
    Value<int>? correctionPresses,
    Value<String?>? closeReason,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      dateKey: dateKey ?? this.dateKey,
      wallClockMs: wallClockMs ?? this.wallClockMs,
      activeTypingMs: activeTypingMs ?? this.activeTypingMs,
      totalPresses: totalPresses ?? this.totalPresses,
      characterLikePresses: characterLikePresses ?? this.characterLikePresses,
      correctionPresses: correctionPresses ?? this.correctionPresses,
      closeReason: closeReason ?? this.closeReason,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (wallClockMs.present) {
      map['wall_clock_ms'] = Variable<int>(wallClockMs.value);
    }
    if (activeTypingMs.present) {
      map['active_typing_ms'] = Variable<int>(activeTypingMs.value);
    }
    if (totalPresses.present) {
      map['total_presses'] = Variable<int>(totalPresses.value);
    }
    if (characterLikePresses.present) {
      map['character_like_presses'] = Variable<int>(characterLikePresses.value);
    }
    if (correctionPresses.present) {
      map['correction_presses'] = Variable<int>(correctionPresses.value);
    }
    if (closeReason.present) {
      map['close_reason'] = Variable<String>(closeReason.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('dateKey: $dateKey, ')
          ..write('wallClockMs: $wallClockMs, ')
          ..write('activeTypingMs: $activeTypingMs, ')
          ..write('totalPresses: $totalPresses, ')
          ..write('characterLikePresses: $characterLikePresses, ')
          ..write('correctionPresses: $correctionPresses, ')
          ..write('closeReason: $closeReason')
          ..write(')'))
        .toString();
  }
}

class $SessionSegmentsTable extends SessionSegments
    with TableInfo<$SessionSegmentsTable, SessionSegmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionSegmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _applicationIdMeta = const VerificationMeta(
    'applicationId',
  );
  @override
  late final GeneratedColumn<int> applicationId = GeneratedColumn<int>(
    'application_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES applications (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeTypingMsMeta = const VerificationMeta(
    'activeTypingMs',
  );
  @override
  late final GeneratedColumn<int> activeTypingMs = GeneratedColumn<int>(
    'active_typing_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalPressesMeta = const VerificationMeta(
    'totalPresses',
  );
  @override
  late final GeneratedColumn<int> totalPresses = GeneratedColumn<int>(
    'total_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _characterLikePressesMeta =
      const VerificationMeta('characterLikePresses');
  @override
  late final GeneratedColumn<int> characterLikePresses = GeneratedColumn<int>(
    'character_like_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctionPressesMeta = const VerificationMeta(
    'correctionPresses',
  );
  @override
  late final GeneratedColumn<int> correctionPresses = GeneratedColumn<int>(
    'correction_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    applicationId,
    startedAt,
    endedAt,
    dateKey,
    activeTypingMs,
    totalPresses,
    characterLikePresses,
    correctionPresses,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_segments';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionSegmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('application_id')) {
      context.handle(
        _applicationIdMeta,
        applicationId.isAcceptableOrUnknown(
          data['application_id']!,
          _applicationIdMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('active_typing_ms')) {
      context.handle(
        _activeTypingMsMeta,
        activeTypingMs.isAcceptableOrUnknown(
          data['active_typing_ms']!,
          _activeTypingMsMeta,
        ),
      );
    }
    if (data.containsKey('total_presses')) {
      context.handle(
        _totalPressesMeta,
        totalPresses.isAcceptableOrUnknown(
          data['total_presses']!,
          _totalPressesMeta,
        ),
      );
    }
    if (data.containsKey('character_like_presses')) {
      context.handle(
        _characterLikePressesMeta,
        characterLikePresses.isAcceptableOrUnknown(
          data['character_like_presses']!,
          _characterLikePressesMeta,
        ),
      );
    }
    if (data.containsKey('correction_presses')) {
      context.handle(
        _correctionPressesMeta,
        correctionPresses.isAcceptableOrUnknown(
          data['correction_presses']!,
          _correctionPressesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionSegmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionSegmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      applicationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}application_id'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at'],
      ),
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      activeTypingMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_typing_ms'],
      )!,
      totalPresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_presses'],
      )!,
      characterLikePresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}character_like_presses'],
      )!,
      correctionPresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correction_presses'],
      )!,
    );
  }

  @override
  $SessionSegmentsTable createAlias(String alias) {
    return $SessionSegmentsTable(attachedDatabase, alias);
  }
}

class SessionSegmentRow extends DataClass
    implements Insertable<SessionSegmentRow> {
  final int id;
  final int sessionId;

  /// Null in Private mode, where no application is ever written to disk.
  final int? applicationId;
  final int startedAt;
  final int? endedAt;
  final String dateKey;
  final int activeTypingMs;
  final int totalPresses;
  final int characterLikePresses;
  final int correctionPresses;
  const SessionSegmentRow({
    required this.id,
    required this.sessionId,
    this.applicationId,
    required this.startedAt,
    this.endedAt,
    required this.dateKey,
    required this.activeTypingMs,
    required this.totalPresses,
    required this.characterLikePresses,
    required this.correctionPresses,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    if (!nullToAbsent || applicationId != null) {
      map['application_id'] = Variable<int>(applicationId);
    }
    map['started_at'] = Variable<int>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<int>(endedAt);
    }
    map['date_key'] = Variable<String>(dateKey);
    map['active_typing_ms'] = Variable<int>(activeTypingMs);
    map['total_presses'] = Variable<int>(totalPresses);
    map['character_like_presses'] = Variable<int>(characterLikePresses);
    map['correction_presses'] = Variable<int>(correctionPresses);
    return map;
  }

  SessionSegmentsCompanion toCompanion(bool nullToAbsent) {
    return SessionSegmentsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      applicationId: applicationId == null && nullToAbsent
          ? const Value.absent()
          : Value(applicationId),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      dateKey: Value(dateKey),
      activeTypingMs: Value(activeTypingMs),
      totalPresses: Value(totalPresses),
      characterLikePresses: Value(characterLikePresses),
      correctionPresses: Value(correctionPresses),
    );
  }

  factory SessionSegmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionSegmentRow(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      applicationId: serializer.fromJson<int?>(json['applicationId']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      endedAt: serializer.fromJson<int?>(json['endedAt']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      activeTypingMs: serializer.fromJson<int>(json['activeTypingMs']),
      totalPresses: serializer.fromJson<int>(json['totalPresses']),
      characterLikePresses: serializer.fromJson<int>(
        json['characterLikePresses'],
      ),
      correctionPresses: serializer.fromJson<int>(json['correctionPresses']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'applicationId': serializer.toJson<int?>(applicationId),
      'startedAt': serializer.toJson<int>(startedAt),
      'endedAt': serializer.toJson<int?>(endedAt),
      'dateKey': serializer.toJson<String>(dateKey),
      'activeTypingMs': serializer.toJson<int>(activeTypingMs),
      'totalPresses': serializer.toJson<int>(totalPresses),
      'characterLikePresses': serializer.toJson<int>(characterLikePresses),
      'correctionPresses': serializer.toJson<int>(correctionPresses),
    };
  }

  SessionSegmentRow copyWith({
    int? id,
    int? sessionId,
    Value<int?> applicationId = const Value.absent(),
    int? startedAt,
    Value<int?> endedAt = const Value.absent(),
    String? dateKey,
    int? activeTypingMs,
    int? totalPresses,
    int? characterLikePresses,
    int? correctionPresses,
  }) => SessionSegmentRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    applicationId: applicationId.present
        ? applicationId.value
        : this.applicationId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    dateKey: dateKey ?? this.dateKey,
    activeTypingMs: activeTypingMs ?? this.activeTypingMs,
    totalPresses: totalPresses ?? this.totalPresses,
    characterLikePresses: characterLikePresses ?? this.characterLikePresses,
    correctionPresses: correctionPresses ?? this.correctionPresses,
  );
  SessionSegmentRow copyWithCompanion(SessionSegmentsCompanion data) {
    return SessionSegmentRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      applicationId: data.applicationId.present
          ? data.applicationId.value
          : this.applicationId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      activeTypingMs: data.activeTypingMs.present
          ? data.activeTypingMs.value
          : this.activeTypingMs,
      totalPresses: data.totalPresses.present
          ? data.totalPresses.value
          : this.totalPresses,
      characterLikePresses: data.characterLikePresses.present
          ? data.characterLikePresses.value
          : this.characterLikePresses,
      correctionPresses: data.correctionPresses.present
          ? data.correctionPresses.value
          : this.correctionPresses,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionSegmentRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('applicationId: $applicationId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('dateKey: $dateKey, ')
          ..write('activeTypingMs: $activeTypingMs, ')
          ..write('totalPresses: $totalPresses, ')
          ..write('characterLikePresses: $characterLikePresses, ')
          ..write('correctionPresses: $correctionPresses')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    applicationId,
    startedAt,
    endedAt,
    dateKey,
    activeTypingMs,
    totalPresses,
    characterLikePresses,
    correctionPresses,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionSegmentRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.applicationId == this.applicationId &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.dateKey == this.dateKey &&
          other.activeTypingMs == this.activeTypingMs &&
          other.totalPresses == this.totalPresses &&
          other.characterLikePresses == this.characterLikePresses &&
          other.correctionPresses == this.correctionPresses);
}

class SessionSegmentsCompanion extends UpdateCompanion<SessionSegmentRow> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int?> applicationId;
  final Value<int> startedAt;
  final Value<int?> endedAt;
  final Value<String> dateKey;
  final Value<int> activeTypingMs;
  final Value<int> totalPresses;
  final Value<int> characterLikePresses;
  final Value<int> correctionPresses;
  const SessionSegmentsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.applicationId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.activeTypingMs = const Value.absent(),
    this.totalPresses = const Value.absent(),
    this.characterLikePresses = const Value.absent(),
    this.correctionPresses = const Value.absent(),
  });
  SessionSegmentsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    this.applicationId = const Value.absent(),
    required int startedAt,
    this.endedAt = const Value.absent(),
    required String dateKey,
    this.activeTypingMs = const Value.absent(),
    this.totalPresses = const Value.absent(),
    this.characterLikePresses = const Value.absent(),
    this.correctionPresses = const Value.absent(),
  }) : sessionId = Value(sessionId),
       startedAt = Value(startedAt),
       dateKey = Value(dateKey);
  static Insertable<SessionSegmentRow> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? applicationId,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<String>? dateKey,
    Expression<int>? activeTypingMs,
    Expression<int>? totalPresses,
    Expression<int>? characterLikePresses,
    Expression<int>? correctionPresses,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (applicationId != null) 'application_id': applicationId,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (dateKey != null) 'date_key': dateKey,
      if (activeTypingMs != null) 'active_typing_ms': activeTypingMs,
      if (totalPresses != null) 'total_presses': totalPresses,
      if (characterLikePresses != null)
        'character_like_presses': characterLikePresses,
      if (correctionPresses != null) 'correction_presses': correctionPresses,
    });
  }

  SessionSegmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<int?>? applicationId,
    Value<int>? startedAt,
    Value<int?>? endedAt,
    Value<String>? dateKey,
    Value<int>? activeTypingMs,
    Value<int>? totalPresses,
    Value<int>? characterLikePresses,
    Value<int>? correctionPresses,
  }) {
    return SessionSegmentsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      applicationId: applicationId ?? this.applicationId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      dateKey: dateKey ?? this.dateKey,
      activeTypingMs: activeTypingMs ?? this.activeTypingMs,
      totalPresses: totalPresses ?? this.totalPresses,
      characterLikePresses: characterLikePresses ?? this.characterLikePresses,
      correctionPresses: correctionPresses ?? this.correctionPresses,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (applicationId.present) {
      map['application_id'] = Variable<int>(applicationId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (activeTypingMs.present) {
      map['active_typing_ms'] = Variable<int>(activeTypingMs.value);
    }
    if (totalPresses.present) {
      map['total_presses'] = Variable<int>(totalPresses.value);
    }
    if (characterLikePresses.present) {
      map['character_like_presses'] = Variable<int>(characterLikePresses.value);
    }
    if (correctionPresses.present) {
      map['correction_presses'] = Variable<int>(correctionPresses.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionSegmentsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('applicationId: $applicationId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('dateKey: $dateKey, ')
          ..write('activeTypingMs: $activeTypingMs, ')
          ..write('totalPresses: $totalPresses, ')
          ..write('characterLikePresses: $characterLikePresses, ')
          ..write('correctionPresses: $correctionPresses')
          ..write(')'))
        .toString();
  }
}

class $SegmentKeyCountsTable extends SegmentKeyCounts
    with TableInfo<$SegmentKeyCountsTable, SegmentKeyCountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SegmentKeyCountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _segmentIdMeta = const VerificationMeta(
    'segmentId',
  );
  @override
  late final GeneratedColumn<int> segmentId = GeneratedColumn<int>(
    'segment_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES session_segments (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _keyIdMeta = const VerificationMeta('keyId');
  @override
  late final GeneratedColumn<String> keyId = GeneratedColumn<String>(
    'key_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pressCountMeta = const VerificationMeta(
    'pressCount',
  );
  @override
  late final GeneratedColumn<int> pressCount = GeneratedColumn<int>(
    'press_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _repeatCountMeta = const VerificationMeta(
    'repeatCount',
  );
  @override
  late final GeneratedColumn<int> repeatCount = GeneratedColumn<int>(
    'repeat_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _holdMsTotalMeta = const VerificationMeta(
    'holdMsTotal',
  );
  @override
  late final GeneratedColumn<int> holdMsTotal = GeneratedColumn<int>(
    'hold_ms_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    segmentId,
    keyId,
    pressCount,
    repeatCount,
    holdMsTotal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'segment_key_counts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SegmentKeyCountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('segment_id')) {
      context.handle(
        _segmentIdMeta,
        segmentId.isAcceptableOrUnknown(data['segment_id']!, _segmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_segmentIdMeta);
    }
    if (data.containsKey('key_id')) {
      context.handle(
        _keyIdMeta,
        keyId.isAcceptableOrUnknown(data['key_id']!, _keyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_keyIdMeta);
    }
    if (data.containsKey('press_count')) {
      context.handle(
        _pressCountMeta,
        pressCount.isAcceptableOrUnknown(data['press_count']!, _pressCountMeta),
      );
    }
    if (data.containsKey('repeat_count')) {
      context.handle(
        _repeatCountMeta,
        repeatCount.isAcceptableOrUnknown(
          data['repeat_count']!,
          _repeatCountMeta,
        ),
      );
    }
    if (data.containsKey('hold_ms_total')) {
      context.handle(
        _holdMsTotalMeta,
        holdMsTotal.isAcceptableOrUnknown(
          data['hold_ms_total']!,
          _holdMsTotalMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {segmentId, keyId};
  @override
  SegmentKeyCountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SegmentKeyCountRow(
      segmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}segment_id'],
      )!,
      keyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key_id'],
      )!,
      pressCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}press_count'],
      )!,
      repeatCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_count'],
      )!,
      holdMsTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hold_ms_total'],
      )!,
    );
  }

  @override
  $SegmentKeyCountsTable createAlias(String alias) {
    return $SegmentKeyCountsTable(attachedDatabase, alias);
  }
}

class SegmentKeyCountRow extends DataClass
    implements Insertable<SegmentKeyCountRow> {
  final int segmentId;
  final String keyId;
  final int pressCount;

  /// Auto-repeat events observed while the key was held. Collapsed out of
  /// [pressCount] but retained here so nothing is lost (PRD §9.2).
  final int repeatCount;
  final int holdMsTotal;
  const SegmentKeyCountRow({
    required this.segmentId,
    required this.keyId,
    required this.pressCount,
    required this.repeatCount,
    required this.holdMsTotal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['segment_id'] = Variable<int>(segmentId);
    map['key_id'] = Variable<String>(keyId);
    map['press_count'] = Variable<int>(pressCount);
    map['repeat_count'] = Variable<int>(repeatCount);
    map['hold_ms_total'] = Variable<int>(holdMsTotal);
    return map;
  }

  SegmentKeyCountsCompanion toCompanion(bool nullToAbsent) {
    return SegmentKeyCountsCompanion(
      segmentId: Value(segmentId),
      keyId: Value(keyId),
      pressCount: Value(pressCount),
      repeatCount: Value(repeatCount),
      holdMsTotal: Value(holdMsTotal),
    );
  }

  factory SegmentKeyCountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SegmentKeyCountRow(
      segmentId: serializer.fromJson<int>(json['segmentId']),
      keyId: serializer.fromJson<String>(json['keyId']),
      pressCount: serializer.fromJson<int>(json['pressCount']),
      repeatCount: serializer.fromJson<int>(json['repeatCount']),
      holdMsTotal: serializer.fromJson<int>(json['holdMsTotal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'segmentId': serializer.toJson<int>(segmentId),
      'keyId': serializer.toJson<String>(keyId),
      'pressCount': serializer.toJson<int>(pressCount),
      'repeatCount': serializer.toJson<int>(repeatCount),
      'holdMsTotal': serializer.toJson<int>(holdMsTotal),
    };
  }

  SegmentKeyCountRow copyWith({
    int? segmentId,
    String? keyId,
    int? pressCount,
    int? repeatCount,
    int? holdMsTotal,
  }) => SegmentKeyCountRow(
    segmentId: segmentId ?? this.segmentId,
    keyId: keyId ?? this.keyId,
    pressCount: pressCount ?? this.pressCount,
    repeatCount: repeatCount ?? this.repeatCount,
    holdMsTotal: holdMsTotal ?? this.holdMsTotal,
  );
  SegmentKeyCountRow copyWithCompanion(SegmentKeyCountsCompanion data) {
    return SegmentKeyCountRow(
      segmentId: data.segmentId.present ? data.segmentId.value : this.segmentId,
      keyId: data.keyId.present ? data.keyId.value : this.keyId,
      pressCount: data.pressCount.present
          ? data.pressCount.value
          : this.pressCount,
      repeatCount: data.repeatCount.present
          ? data.repeatCount.value
          : this.repeatCount,
      holdMsTotal: data.holdMsTotal.present
          ? data.holdMsTotal.value
          : this.holdMsTotal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SegmentKeyCountRow(')
          ..write('segmentId: $segmentId, ')
          ..write('keyId: $keyId, ')
          ..write('pressCount: $pressCount, ')
          ..write('repeatCount: $repeatCount, ')
          ..write('holdMsTotal: $holdMsTotal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(segmentId, keyId, pressCount, repeatCount, holdMsTotal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SegmentKeyCountRow &&
          other.segmentId == this.segmentId &&
          other.keyId == this.keyId &&
          other.pressCount == this.pressCount &&
          other.repeatCount == this.repeatCount &&
          other.holdMsTotal == this.holdMsTotal);
}

class SegmentKeyCountsCompanion extends UpdateCompanion<SegmentKeyCountRow> {
  final Value<int> segmentId;
  final Value<String> keyId;
  final Value<int> pressCount;
  final Value<int> repeatCount;
  final Value<int> holdMsTotal;
  final Value<int> rowid;
  const SegmentKeyCountsCompanion({
    this.segmentId = const Value.absent(),
    this.keyId = const Value.absent(),
    this.pressCount = const Value.absent(),
    this.repeatCount = const Value.absent(),
    this.holdMsTotal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SegmentKeyCountsCompanion.insert({
    required int segmentId,
    required String keyId,
    this.pressCount = const Value.absent(),
    this.repeatCount = const Value.absent(),
    this.holdMsTotal = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : segmentId = Value(segmentId),
       keyId = Value(keyId);
  static Insertable<SegmentKeyCountRow> custom({
    Expression<int>? segmentId,
    Expression<String>? keyId,
    Expression<int>? pressCount,
    Expression<int>? repeatCount,
    Expression<int>? holdMsTotal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (segmentId != null) 'segment_id': segmentId,
      if (keyId != null) 'key_id': keyId,
      if (pressCount != null) 'press_count': pressCount,
      if (repeatCount != null) 'repeat_count': repeatCount,
      if (holdMsTotal != null) 'hold_ms_total': holdMsTotal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SegmentKeyCountsCompanion copyWith({
    Value<int>? segmentId,
    Value<String>? keyId,
    Value<int>? pressCount,
    Value<int>? repeatCount,
    Value<int>? holdMsTotal,
    Value<int>? rowid,
  }) {
    return SegmentKeyCountsCompanion(
      segmentId: segmentId ?? this.segmentId,
      keyId: keyId ?? this.keyId,
      pressCount: pressCount ?? this.pressCount,
      repeatCount: repeatCount ?? this.repeatCount,
      holdMsTotal: holdMsTotal ?? this.holdMsTotal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (segmentId.present) {
      map['segment_id'] = Variable<int>(segmentId.value);
    }
    if (keyId.present) {
      map['key_id'] = Variable<String>(keyId.value);
    }
    if (pressCount.present) {
      map['press_count'] = Variable<int>(pressCount.value);
    }
    if (repeatCount.present) {
      map['repeat_count'] = Variable<int>(repeatCount.value);
    }
    if (holdMsTotal.present) {
      map['hold_ms_total'] = Variable<int>(holdMsTotal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SegmentKeyCountsCompanion(')
          ..write('segmentId: $segmentId, ')
          ..write('keyId: $keyId, ')
          ..write('pressCount: $pressCount, ')
          ..write('repeatCount: $repeatCount, ')
          ..write('holdMsTotal: $holdMsTotal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyKeyCountsTable extends DailyKeyCounts
    with TableInfo<$DailyKeyCountsTable, DailyKeyCountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyKeyCountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyIdMeta = const VerificationMeta('keyId');
  @override
  late final GeneratedColumn<String> keyId = GeneratedColumn<String>(
    'key_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pressCountMeta = const VerificationMeta(
    'pressCount',
  );
  @override
  late final GeneratedColumn<int> pressCount = GeneratedColumn<int>(
    'press_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [dateKey, keyId, pressCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_key_counts';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyKeyCountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('key_id')) {
      context.handle(
        _keyIdMeta,
        keyId.isAcceptableOrUnknown(data['key_id']!, _keyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_keyIdMeta);
    }
    if (data.containsKey('press_count')) {
      context.handle(
        _pressCountMeta,
        pressCount.isAcceptableOrUnknown(data['press_count']!, _pressCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey, keyId};
  @override
  DailyKeyCountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyKeyCountRow(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      keyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key_id'],
      )!,
      pressCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}press_count'],
      )!,
    );
  }

  @override
  $DailyKeyCountsTable createAlias(String alias) {
    return $DailyKeyCountsTable(attachedDatabase, alias);
  }
}

class DailyKeyCountRow extends DataClass
    implements Insertable<DailyKeyCountRow> {
  final String dateKey;
  final String keyId;
  final int pressCount;
  const DailyKeyCountRow({
    required this.dateKey,
    required this.keyId,
    required this.pressCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['key_id'] = Variable<String>(keyId);
    map['press_count'] = Variable<int>(pressCount);
    return map;
  }

  DailyKeyCountsCompanion toCompanion(bool nullToAbsent) {
    return DailyKeyCountsCompanion(
      dateKey: Value(dateKey),
      keyId: Value(keyId),
      pressCount: Value(pressCount),
    );
  }

  factory DailyKeyCountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyKeyCountRow(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      keyId: serializer.fromJson<String>(json['keyId']),
      pressCount: serializer.fromJson<int>(json['pressCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'keyId': serializer.toJson<String>(keyId),
      'pressCount': serializer.toJson<int>(pressCount),
    };
  }

  DailyKeyCountRow copyWith({
    String? dateKey,
    String? keyId,
    int? pressCount,
  }) => DailyKeyCountRow(
    dateKey: dateKey ?? this.dateKey,
    keyId: keyId ?? this.keyId,
    pressCount: pressCount ?? this.pressCount,
  );
  DailyKeyCountRow copyWithCompanion(DailyKeyCountsCompanion data) {
    return DailyKeyCountRow(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      keyId: data.keyId.present ? data.keyId.value : this.keyId,
      pressCount: data.pressCount.present
          ? data.pressCount.value
          : this.pressCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyKeyCountRow(')
          ..write('dateKey: $dateKey, ')
          ..write('keyId: $keyId, ')
          ..write('pressCount: $pressCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dateKey, keyId, pressCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyKeyCountRow &&
          other.dateKey == this.dateKey &&
          other.keyId == this.keyId &&
          other.pressCount == this.pressCount);
}

class DailyKeyCountsCompanion extends UpdateCompanion<DailyKeyCountRow> {
  final Value<String> dateKey;
  final Value<String> keyId;
  final Value<int> pressCount;
  final Value<int> rowid;
  const DailyKeyCountsCompanion({
    this.dateKey = const Value.absent(),
    this.keyId = const Value.absent(),
    this.pressCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyKeyCountsCompanion.insert({
    required String dateKey,
    required String keyId,
    this.pressCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey),
       keyId = Value(keyId);
  static Insertable<DailyKeyCountRow> custom({
    Expression<String>? dateKey,
    Expression<String>? keyId,
    Expression<int>? pressCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (keyId != null) 'key_id': keyId,
      if (pressCount != null) 'press_count': pressCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyKeyCountsCompanion copyWith({
    Value<String>? dateKey,
    Value<String>? keyId,
    Value<int>? pressCount,
    Value<int>? rowid,
  }) {
    return DailyKeyCountsCompanion(
      dateKey: dateKey ?? this.dateKey,
      keyId: keyId ?? this.keyId,
      pressCount: pressCount ?? this.pressCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (keyId.present) {
      map['key_id'] = Variable<String>(keyId.value);
    }
    if (pressCount.present) {
      map['press_count'] = Variable<int>(pressCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyKeyCountsCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('keyId: $keyId, ')
          ..write('pressCount: $pressCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LifetimeKeyCountsTable extends LifetimeKeyCounts
    with TableInfo<$LifetimeKeyCountsTable, LifetimeKeyCountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LifetimeKeyCountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyIdMeta = const VerificationMeta('keyId');
  @override
  late final GeneratedColumn<String> keyId = GeneratedColumn<String>(
    'key_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pressCountMeta = const VerificationMeta(
    'pressCount',
  );
  @override
  late final GeneratedColumn<int> pressCount = GeneratedColumn<int>(
    'press_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [keyId, pressCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lifetime_key_counts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LifetimeKeyCountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key_id')) {
      context.handle(
        _keyIdMeta,
        keyId.isAcceptableOrUnknown(data['key_id']!, _keyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_keyIdMeta);
    }
    if (data.containsKey('press_count')) {
      context.handle(
        _pressCountMeta,
        pressCount.isAcceptableOrUnknown(data['press_count']!, _pressCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {keyId};
  @override
  LifetimeKeyCountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LifetimeKeyCountRow(
      keyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key_id'],
      )!,
      pressCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}press_count'],
      )!,
    );
  }

  @override
  $LifetimeKeyCountsTable createAlias(String alias) {
    return $LifetimeKeyCountsTable(attachedDatabase, alias);
  }
}

class LifetimeKeyCountRow extends DataClass
    implements Insertable<LifetimeKeyCountRow> {
  final String keyId;
  final int pressCount;
  const LifetimeKeyCountRow({required this.keyId, required this.pressCount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key_id'] = Variable<String>(keyId);
    map['press_count'] = Variable<int>(pressCount);
    return map;
  }

  LifetimeKeyCountsCompanion toCompanion(bool nullToAbsent) {
    return LifetimeKeyCountsCompanion(
      keyId: Value(keyId),
      pressCount: Value(pressCount),
    );
  }

  factory LifetimeKeyCountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LifetimeKeyCountRow(
      keyId: serializer.fromJson<String>(json['keyId']),
      pressCount: serializer.fromJson<int>(json['pressCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'keyId': serializer.toJson<String>(keyId),
      'pressCount': serializer.toJson<int>(pressCount),
    };
  }

  LifetimeKeyCountRow copyWith({String? keyId, int? pressCount}) =>
      LifetimeKeyCountRow(
        keyId: keyId ?? this.keyId,
        pressCount: pressCount ?? this.pressCount,
      );
  LifetimeKeyCountRow copyWithCompanion(LifetimeKeyCountsCompanion data) {
    return LifetimeKeyCountRow(
      keyId: data.keyId.present ? data.keyId.value : this.keyId,
      pressCount: data.pressCount.present
          ? data.pressCount.value
          : this.pressCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LifetimeKeyCountRow(')
          ..write('keyId: $keyId, ')
          ..write('pressCount: $pressCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(keyId, pressCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LifetimeKeyCountRow &&
          other.keyId == this.keyId &&
          other.pressCount == this.pressCount);
}

class LifetimeKeyCountsCompanion extends UpdateCompanion<LifetimeKeyCountRow> {
  final Value<String> keyId;
  final Value<int> pressCount;
  final Value<int> rowid;
  const LifetimeKeyCountsCompanion({
    this.keyId = const Value.absent(),
    this.pressCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LifetimeKeyCountsCompanion.insert({
    required String keyId,
    this.pressCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : keyId = Value(keyId);
  static Insertable<LifetimeKeyCountRow> custom({
    Expression<String>? keyId,
    Expression<int>? pressCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (keyId != null) 'key_id': keyId,
      if (pressCount != null) 'press_count': pressCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LifetimeKeyCountsCompanion copyWith({
    Value<String>? keyId,
    Value<int>? pressCount,
    Value<int>? rowid,
  }) {
    return LifetimeKeyCountsCompanion(
      keyId: keyId ?? this.keyId,
      pressCount: pressCount ?? this.pressCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (keyId.present) {
      map['key_id'] = Variable<String>(keyId.value);
    }
    if (pressCount.present) {
      map['press_count'] = Variable<int>(pressCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LifetimeKeyCountsCompanion(')
          ..write('keyId: $keyId, ')
          ..write('pressCount: $pressCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyStatsTable extends DailyStats
    with TableInfo<$DailyStatsTable, DailyStatRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalPressesMeta = const VerificationMeta(
    'totalPresses',
  );
  @override
  late final GeneratedColumn<int> totalPresses = GeneratedColumn<int>(
    'total_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _characterLikePressesMeta =
      const VerificationMeta('characterLikePresses');
  @override
  late final GeneratedColumn<int> characterLikePresses = GeneratedColumn<int>(
    'character_like_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctionPressesMeta = const VerificationMeta(
    'correctionPresses',
  );
  @override
  late final GeneratedColumn<int> correctionPresses = GeneratedColumn<int>(
    'correction_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activeTypingMsMeta = const VerificationMeta(
    'activeTypingMs',
  );
  @override
  late final GeneratedColumn<int> activeTypingMs = GeneratedColumn<int>(
    'active_typing_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sessionsCountMeta = const VerificationMeta(
    'sessionsCount',
  );
  @override
  late final GeneratedColumn<int> sessionsCount = GeneratedColumn<int>(
    'sessions_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    dateKey,
    totalPresses,
    characterLikePresses,
    correctionPresses,
    activeTypingMs,
    sessionsCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyStatRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('total_presses')) {
      context.handle(
        _totalPressesMeta,
        totalPresses.isAcceptableOrUnknown(
          data['total_presses']!,
          _totalPressesMeta,
        ),
      );
    }
    if (data.containsKey('character_like_presses')) {
      context.handle(
        _characterLikePressesMeta,
        characterLikePresses.isAcceptableOrUnknown(
          data['character_like_presses']!,
          _characterLikePressesMeta,
        ),
      );
    }
    if (data.containsKey('correction_presses')) {
      context.handle(
        _correctionPressesMeta,
        correctionPresses.isAcceptableOrUnknown(
          data['correction_presses']!,
          _correctionPressesMeta,
        ),
      );
    }
    if (data.containsKey('active_typing_ms')) {
      context.handle(
        _activeTypingMsMeta,
        activeTypingMs.isAcceptableOrUnknown(
          data['active_typing_ms']!,
          _activeTypingMsMeta,
        ),
      );
    }
    if (data.containsKey('sessions_count')) {
      context.handle(
        _sessionsCountMeta,
        sessionsCount.isAcceptableOrUnknown(
          data['sessions_count']!,
          _sessionsCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey};
  @override
  DailyStatRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyStatRow(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      totalPresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_presses'],
      )!,
      characterLikePresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}character_like_presses'],
      )!,
      correctionPresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correction_presses'],
      )!,
      activeTypingMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_typing_ms'],
      )!,
      sessionsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sessions_count'],
      )!,
    );
  }

  @override
  $DailyStatsTable createAlias(String alias) {
    return $DailyStatsTable(attachedDatabase, alias);
  }
}

class DailyStatRow extends DataClass implements Insertable<DailyStatRow> {
  final String dateKey;
  final int totalPresses;
  final int characterLikePresses;
  final int correctionPresses;
  final int activeTypingMs;
  final int sessionsCount;
  const DailyStatRow({
    required this.dateKey,
    required this.totalPresses,
    required this.characterLikePresses,
    required this.correctionPresses,
    required this.activeTypingMs,
    required this.sessionsCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['total_presses'] = Variable<int>(totalPresses);
    map['character_like_presses'] = Variable<int>(characterLikePresses);
    map['correction_presses'] = Variable<int>(correctionPresses);
    map['active_typing_ms'] = Variable<int>(activeTypingMs);
    map['sessions_count'] = Variable<int>(sessionsCount);
    return map;
  }

  DailyStatsCompanion toCompanion(bool nullToAbsent) {
    return DailyStatsCompanion(
      dateKey: Value(dateKey),
      totalPresses: Value(totalPresses),
      characterLikePresses: Value(characterLikePresses),
      correctionPresses: Value(correctionPresses),
      activeTypingMs: Value(activeTypingMs),
      sessionsCount: Value(sessionsCount),
    );
  }

  factory DailyStatRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyStatRow(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      totalPresses: serializer.fromJson<int>(json['totalPresses']),
      characterLikePresses: serializer.fromJson<int>(
        json['characterLikePresses'],
      ),
      correctionPresses: serializer.fromJson<int>(json['correctionPresses']),
      activeTypingMs: serializer.fromJson<int>(json['activeTypingMs']),
      sessionsCount: serializer.fromJson<int>(json['sessionsCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'totalPresses': serializer.toJson<int>(totalPresses),
      'characterLikePresses': serializer.toJson<int>(characterLikePresses),
      'correctionPresses': serializer.toJson<int>(correctionPresses),
      'activeTypingMs': serializer.toJson<int>(activeTypingMs),
      'sessionsCount': serializer.toJson<int>(sessionsCount),
    };
  }

  DailyStatRow copyWith({
    String? dateKey,
    int? totalPresses,
    int? characterLikePresses,
    int? correctionPresses,
    int? activeTypingMs,
    int? sessionsCount,
  }) => DailyStatRow(
    dateKey: dateKey ?? this.dateKey,
    totalPresses: totalPresses ?? this.totalPresses,
    characterLikePresses: characterLikePresses ?? this.characterLikePresses,
    correctionPresses: correctionPresses ?? this.correctionPresses,
    activeTypingMs: activeTypingMs ?? this.activeTypingMs,
    sessionsCount: sessionsCount ?? this.sessionsCount,
  );
  DailyStatRow copyWithCompanion(DailyStatsCompanion data) {
    return DailyStatRow(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      totalPresses: data.totalPresses.present
          ? data.totalPresses.value
          : this.totalPresses,
      characterLikePresses: data.characterLikePresses.present
          ? data.characterLikePresses.value
          : this.characterLikePresses,
      correctionPresses: data.correctionPresses.present
          ? data.correctionPresses.value
          : this.correctionPresses,
      activeTypingMs: data.activeTypingMs.present
          ? data.activeTypingMs.value
          : this.activeTypingMs,
      sessionsCount: data.sessionsCount.present
          ? data.sessionsCount.value
          : this.sessionsCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyStatRow(')
          ..write('dateKey: $dateKey, ')
          ..write('totalPresses: $totalPresses, ')
          ..write('characterLikePresses: $characterLikePresses, ')
          ..write('correctionPresses: $correctionPresses, ')
          ..write('activeTypingMs: $activeTypingMs, ')
          ..write('sessionsCount: $sessionsCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    dateKey,
    totalPresses,
    characterLikePresses,
    correctionPresses,
    activeTypingMs,
    sessionsCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyStatRow &&
          other.dateKey == this.dateKey &&
          other.totalPresses == this.totalPresses &&
          other.characterLikePresses == this.characterLikePresses &&
          other.correctionPresses == this.correctionPresses &&
          other.activeTypingMs == this.activeTypingMs &&
          other.sessionsCount == this.sessionsCount);
}

class DailyStatsCompanion extends UpdateCompanion<DailyStatRow> {
  final Value<String> dateKey;
  final Value<int> totalPresses;
  final Value<int> characterLikePresses;
  final Value<int> correctionPresses;
  final Value<int> activeTypingMs;
  final Value<int> sessionsCount;
  final Value<int> rowid;
  const DailyStatsCompanion({
    this.dateKey = const Value.absent(),
    this.totalPresses = const Value.absent(),
    this.characterLikePresses = const Value.absent(),
    this.correctionPresses = const Value.absent(),
    this.activeTypingMs = const Value.absent(),
    this.sessionsCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyStatsCompanion.insert({
    required String dateKey,
    this.totalPresses = const Value.absent(),
    this.characterLikePresses = const Value.absent(),
    this.correctionPresses = const Value.absent(),
    this.activeTypingMs = const Value.absent(),
    this.sessionsCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey);
  static Insertable<DailyStatRow> custom({
    Expression<String>? dateKey,
    Expression<int>? totalPresses,
    Expression<int>? characterLikePresses,
    Expression<int>? correctionPresses,
    Expression<int>? activeTypingMs,
    Expression<int>? sessionsCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (totalPresses != null) 'total_presses': totalPresses,
      if (characterLikePresses != null)
        'character_like_presses': characterLikePresses,
      if (correctionPresses != null) 'correction_presses': correctionPresses,
      if (activeTypingMs != null) 'active_typing_ms': activeTypingMs,
      if (sessionsCount != null) 'sessions_count': sessionsCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyStatsCompanion copyWith({
    Value<String>? dateKey,
    Value<int>? totalPresses,
    Value<int>? characterLikePresses,
    Value<int>? correctionPresses,
    Value<int>? activeTypingMs,
    Value<int>? sessionsCount,
    Value<int>? rowid,
  }) {
    return DailyStatsCompanion(
      dateKey: dateKey ?? this.dateKey,
      totalPresses: totalPresses ?? this.totalPresses,
      characterLikePresses: characterLikePresses ?? this.characterLikePresses,
      correctionPresses: correctionPresses ?? this.correctionPresses,
      activeTypingMs: activeTypingMs ?? this.activeTypingMs,
      sessionsCount: sessionsCount ?? this.sessionsCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (totalPresses.present) {
      map['total_presses'] = Variable<int>(totalPresses.value);
    }
    if (characterLikePresses.present) {
      map['character_like_presses'] = Variable<int>(characterLikePresses.value);
    }
    if (correctionPresses.present) {
      map['correction_presses'] = Variable<int>(correctionPresses.value);
    }
    if (activeTypingMs.present) {
      map['active_typing_ms'] = Variable<int>(activeTypingMs.value);
    }
    if (sessionsCount.present) {
      map['sessions_count'] = Variable<int>(sessionsCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyStatsCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('totalPresses: $totalPresses, ')
          ..write('characterLikePresses: $characterLikePresses, ')
          ..write('correctionPresses: $correctionPresses, ')
          ..write('activeTypingMs: $activeTypingMs, ')
          ..write('sessionsCount: $sessionsCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppDailyStatsTable extends AppDailyStats
    with TableInfo<$AppDailyStatsTable, AppDailyStatRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppDailyStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _applicationIdMeta = const VerificationMeta(
    'applicationId',
  );
  @override
  late final GeneratedColumn<int> applicationId = GeneratedColumn<int>(
    'application_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES applications (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _totalPressesMeta = const VerificationMeta(
    'totalPresses',
  );
  @override
  late final GeneratedColumn<int> totalPresses = GeneratedColumn<int>(
    'total_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _characterLikePressesMeta =
      const VerificationMeta('characterLikePresses');
  @override
  late final GeneratedColumn<int> characterLikePresses = GeneratedColumn<int>(
    'character_like_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctionPressesMeta = const VerificationMeta(
    'correctionPresses',
  );
  @override
  late final GeneratedColumn<int> correctionPresses = GeneratedColumn<int>(
    'correction_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activeTypingMsMeta = const VerificationMeta(
    'activeTypingMs',
  );
  @override
  late final GeneratedColumn<int> activeTypingMs = GeneratedColumn<int>(
    'active_typing_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    dateKey,
    applicationId,
    totalPresses,
    characterLikePresses,
    correctionPresses,
    activeTypingMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_daily_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppDailyStatRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('application_id')) {
      context.handle(
        _applicationIdMeta,
        applicationId.isAcceptableOrUnknown(
          data['application_id']!,
          _applicationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_applicationIdMeta);
    }
    if (data.containsKey('total_presses')) {
      context.handle(
        _totalPressesMeta,
        totalPresses.isAcceptableOrUnknown(
          data['total_presses']!,
          _totalPressesMeta,
        ),
      );
    }
    if (data.containsKey('character_like_presses')) {
      context.handle(
        _characterLikePressesMeta,
        characterLikePresses.isAcceptableOrUnknown(
          data['character_like_presses']!,
          _characterLikePressesMeta,
        ),
      );
    }
    if (data.containsKey('correction_presses')) {
      context.handle(
        _correctionPressesMeta,
        correctionPresses.isAcceptableOrUnknown(
          data['correction_presses']!,
          _correctionPressesMeta,
        ),
      );
    }
    if (data.containsKey('active_typing_ms')) {
      context.handle(
        _activeTypingMsMeta,
        activeTypingMs.isAcceptableOrUnknown(
          data['active_typing_ms']!,
          _activeTypingMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey, applicationId};
  @override
  AppDailyStatRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppDailyStatRow(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      applicationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}application_id'],
      )!,
      totalPresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_presses'],
      )!,
      characterLikePresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}character_like_presses'],
      )!,
      correctionPresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correction_presses'],
      )!,
      activeTypingMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_typing_ms'],
      )!,
    );
  }

  @override
  $AppDailyStatsTable createAlias(String alias) {
    return $AppDailyStatsTable(attachedDatabase, alias);
  }
}

class AppDailyStatRow extends DataClass implements Insertable<AppDailyStatRow> {
  final String dateKey;
  final int applicationId;
  final int totalPresses;
  final int characterLikePresses;
  final int correctionPresses;
  final int activeTypingMs;
  const AppDailyStatRow({
    required this.dateKey,
    required this.applicationId,
    required this.totalPresses,
    required this.characterLikePresses,
    required this.correctionPresses,
    required this.activeTypingMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['application_id'] = Variable<int>(applicationId);
    map['total_presses'] = Variable<int>(totalPresses);
    map['character_like_presses'] = Variable<int>(characterLikePresses);
    map['correction_presses'] = Variable<int>(correctionPresses);
    map['active_typing_ms'] = Variable<int>(activeTypingMs);
    return map;
  }

  AppDailyStatsCompanion toCompanion(bool nullToAbsent) {
    return AppDailyStatsCompanion(
      dateKey: Value(dateKey),
      applicationId: Value(applicationId),
      totalPresses: Value(totalPresses),
      characterLikePresses: Value(characterLikePresses),
      correctionPresses: Value(correctionPresses),
      activeTypingMs: Value(activeTypingMs),
    );
  }

  factory AppDailyStatRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppDailyStatRow(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      applicationId: serializer.fromJson<int>(json['applicationId']),
      totalPresses: serializer.fromJson<int>(json['totalPresses']),
      characterLikePresses: serializer.fromJson<int>(
        json['characterLikePresses'],
      ),
      correctionPresses: serializer.fromJson<int>(json['correctionPresses']),
      activeTypingMs: serializer.fromJson<int>(json['activeTypingMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'applicationId': serializer.toJson<int>(applicationId),
      'totalPresses': serializer.toJson<int>(totalPresses),
      'characterLikePresses': serializer.toJson<int>(characterLikePresses),
      'correctionPresses': serializer.toJson<int>(correctionPresses),
      'activeTypingMs': serializer.toJson<int>(activeTypingMs),
    };
  }

  AppDailyStatRow copyWith({
    String? dateKey,
    int? applicationId,
    int? totalPresses,
    int? characterLikePresses,
    int? correctionPresses,
    int? activeTypingMs,
  }) => AppDailyStatRow(
    dateKey: dateKey ?? this.dateKey,
    applicationId: applicationId ?? this.applicationId,
    totalPresses: totalPresses ?? this.totalPresses,
    characterLikePresses: characterLikePresses ?? this.characterLikePresses,
    correctionPresses: correctionPresses ?? this.correctionPresses,
    activeTypingMs: activeTypingMs ?? this.activeTypingMs,
  );
  AppDailyStatRow copyWithCompanion(AppDailyStatsCompanion data) {
    return AppDailyStatRow(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      applicationId: data.applicationId.present
          ? data.applicationId.value
          : this.applicationId,
      totalPresses: data.totalPresses.present
          ? data.totalPresses.value
          : this.totalPresses,
      characterLikePresses: data.characterLikePresses.present
          ? data.characterLikePresses.value
          : this.characterLikePresses,
      correctionPresses: data.correctionPresses.present
          ? data.correctionPresses.value
          : this.correctionPresses,
      activeTypingMs: data.activeTypingMs.present
          ? data.activeTypingMs.value
          : this.activeTypingMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppDailyStatRow(')
          ..write('dateKey: $dateKey, ')
          ..write('applicationId: $applicationId, ')
          ..write('totalPresses: $totalPresses, ')
          ..write('characterLikePresses: $characterLikePresses, ')
          ..write('correctionPresses: $correctionPresses, ')
          ..write('activeTypingMs: $activeTypingMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    dateKey,
    applicationId,
    totalPresses,
    characterLikePresses,
    correctionPresses,
    activeTypingMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppDailyStatRow &&
          other.dateKey == this.dateKey &&
          other.applicationId == this.applicationId &&
          other.totalPresses == this.totalPresses &&
          other.characterLikePresses == this.characterLikePresses &&
          other.correctionPresses == this.correctionPresses &&
          other.activeTypingMs == this.activeTypingMs);
}

class AppDailyStatsCompanion extends UpdateCompanion<AppDailyStatRow> {
  final Value<String> dateKey;
  final Value<int> applicationId;
  final Value<int> totalPresses;
  final Value<int> characterLikePresses;
  final Value<int> correctionPresses;
  final Value<int> activeTypingMs;
  final Value<int> rowid;
  const AppDailyStatsCompanion({
    this.dateKey = const Value.absent(),
    this.applicationId = const Value.absent(),
    this.totalPresses = const Value.absent(),
    this.characterLikePresses = const Value.absent(),
    this.correctionPresses = const Value.absent(),
    this.activeTypingMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppDailyStatsCompanion.insert({
    required String dateKey,
    required int applicationId,
    this.totalPresses = const Value.absent(),
    this.characterLikePresses = const Value.absent(),
    this.correctionPresses = const Value.absent(),
    this.activeTypingMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey),
       applicationId = Value(applicationId);
  static Insertable<AppDailyStatRow> custom({
    Expression<String>? dateKey,
    Expression<int>? applicationId,
    Expression<int>? totalPresses,
    Expression<int>? characterLikePresses,
    Expression<int>? correctionPresses,
    Expression<int>? activeTypingMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (applicationId != null) 'application_id': applicationId,
      if (totalPresses != null) 'total_presses': totalPresses,
      if (characterLikePresses != null)
        'character_like_presses': characterLikePresses,
      if (correctionPresses != null) 'correction_presses': correctionPresses,
      if (activeTypingMs != null) 'active_typing_ms': activeTypingMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppDailyStatsCompanion copyWith({
    Value<String>? dateKey,
    Value<int>? applicationId,
    Value<int>? totalPresses,
    Value<int>? characterLikePresses,
    Value<int>? correctionPresses,
    Value<int>? activeTypingMs,
    Value<int>? rowid,
  }) {
    return AppDailyStatsCompanion(
      dateKey: dateKey ?? this.dateKey,
      applicationId: applicationId ?? this.applicationId,
      totalPresses: totalPresses ?? this.totalPresses,
      characterLikePresses: characterLikePresses ?? this.characterLikePresses,
      correctionPresses: correctionPresses ?? this.correctionPresses,
      activeTypingMs: activeTypingMs ?? this.activeTypingMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (applicationId.present) {
      map['application_id'] = Variable<int>(applicationId.value);
    }
    if (totalPresses.present) {
      map['total_presses'] = Variable<int>(totalPresses.value);
    }
    if (characterLikePresses.present) {
      map['character_like_presses'] = Variable<int>(characterLikePresses.value);
    }
    if (correctionPresses.present) {
      map['correction_presses'] = Variable<int>(correctionPresses.value);
    }
    if (activeTypingMs.present) {
      map['active_typing_ms'] = Variable<int>(activeTypingMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppDailyStatsCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('applicationId: $applicationId, ')
          ..write('totalPresses: $totalPresses, ')
          ..write('characterLikePresses: $characterLikePresses, ')
          ..write('correctionPresses: $correctionPresses, ')
          ..write('activeTypingMs: $activeTypingMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HourlyStatsTable extends HourlyStats
    with TableInfo<$HourlyStatsTable, HourlyStatRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HourlyStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalPressesMeta = const VerificationMeta(
    'totalPresses',
  );
  @override
  late final GeneratedColumn<int> totalPresses = GeneratedColumn<int>(
    'total_presses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [dateKey, hour, totalPresses];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hourly_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<HourlyStatRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    } else if (isInserting) {
      context.missing(_hourMeta);
    }
    if (data.containsKey('total_presses')) {
      context.handle(
        _totalPressesMeta,
        totalPresses.isAcceptableOrUnknown(
          data['total_presses']!,
          _totalPressesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey, hour};
  @override
  HourlyStatRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HourlyStatRow(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      totalPresses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_presses'],
      )!,
    );
  }

  @override
  $HourlyStatsTable createAlias(String alias) {
    return $HourlyStatsTable(attachedDatabase, alias);
  }
}

class HourlyStatRow extends DataClass implements Insertable<HourlyStatRow> {
  final String dateKey;
  final int hour;
  final int totalPresses;
  const HourlyStatRow({
    required this.dateKey,
    required this.hour,
    required this.totalPresses,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['hour'] = Variable<int>(hour);
    map['total_presses'] = Variable<int>(totalPresses);
    return map;
  }

  HourlyStatsCompanion toCompanion(bool nullToAbsent) {
    return HourlyStatsCompanion(
      dateKey: Value(dateKey),
      hour: Value(hour),
      totalPresses: Value(totalPresses),
    );
  }

  factory HourlyStatRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HourlyStatRow(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      hour: serializer.fromJson<int>(json['hour']),
      totalPresses: serializer.fromJson<int>(json['totalPresses']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'hour': serializer.toJson<int>(hour),
      'totalPresses': serializer.toJson<int>(totalPresses),
    };
  }

  HourlyStatRow copyWith({String? dateKey, int? hour, int? totalPresses}) =>
      HourlyStatRow(
        dateKey: dateKey ?? this.dateKey,
        hour: hour ?? this.hour,
        totalPresses: totalPresses ?? this.totalPresses,
      );
  HourlyStatRow copyWithCompanion(HourlyStatsCompanion data) {
    return HourlyStatRow(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      hour: data.hour.present ? data.hour.value : this.hour,
      totalPresses: data.totalPresses.present
          ? data.totalPresses.value
          : this.totalPresses,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HourlyStatRow(')
          ..write('dateKey: $dateKey, ')
          ..write('hour: $hour, ')
          ..write('totalPresses: $totalPresses')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dateKey, hour, totalPresses);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HourlyStatRow &&
          other.dateKey == this.dateKey &&
          other.hour == this.hour &&
          other.totalPresses == this.totalPresses);
}

class HourlyStatsCompanion extends UpdateCompanion<HourlyStatRow> {
  final Value<String> dateKey;
  final Value<int> hour;
  final Value<int> totalPresses;
  final Value<int> rowid;
  const HourlyStatsCompanion({
    this.dateKey = const Value.absent(),
    this.hour = const Value.absent(),
    this.totalPresses = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HourlyStatsCompanion.insert({
    required String dateKey,
    required int hour,
    this.totalPresses = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey),
       hour = Value(hour);
  static Insertable<HourlyStatRow> custom({
    Expression<String>? dateKey,
    Expression<int>? hour,
    Expression<int>? totalPresses,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (hour != null) 'hour': hour,
      if (totalPresses != null) 'total_presses': totalPresses,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HourlyStatsCompanion copyWith({
    Value<String>? dateKey,
    Value<int>? hour,
    Value<int>? totalPresses,
    Value<int>? rowid,
  }) {
    return HourlyStatsCompanion(
      dateKey: dateKey ?? this.dateKey,
      hour: hour ?? this.hour,
      totalPresses: totalPresses ?? this.totalPresses,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (totalPresses.present) {
      map['total_presses'] = Variable<int>(totalPresses.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HourlyStatsCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('hour: $hour, ')
          ..write('totalPresses: $totalPresses, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChordDailyCountsTable extends ChordDailyCounts
    with TableInfo<$ChordDailyCountsTable, ChordDailyCountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChordDailyCountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chordIdMeta = const VerificationMeta(
    'chordId',
  );
  @override
  late final GeneratedColumn<String> chordId = GeneratedColumn<String>(
    'chord_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [dateKey, chordId, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chord_daily_counts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChordDailyCountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('chord_id')) {
      context.handle(
        _chordIdMeta,
        chordId.isAcceptableOrUnknown(data['chord_id']!, _chordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chordIdMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey, chordId};
  @override
  ChordDailyCountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChordDailyCountRow(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      chordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chord_id'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $ChordDailyCountsTable createAlias(String alias) {
    return $ChordDailyCountsTable(attachedDatabase, alias);
  }
}

class ChordDailyCountRow extends DataClass
    implements Insertable<ChordDailyCountRow> {
  final String dateKey;
  final String chordId;
  final int count;
  const ChordDailyCountRow({
    required this.dateKey,
    required this.chordId,
    required this.count,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['chord_id'] = Variable<String>(chordId);
    map['count'] = Variable<int>(count);
    return map;
  }

  ChordDailyCountsCompanion toCompanion(bool nullToAbsent) {
    return ChordDailyCountsCompanion(
      dateKey: Value(dateKey),
      chordId: Value(chordId),
      count: Value(count),
    );
  }

  factory ChordDailyCountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChordDailyCountRow(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      chordId: serializer.fromJson<String>(json['chordId']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'chordId': serializer.toJson<String>(chordId),
      'count': serializer.toJson<int>(count),
    };
  }

  ChordDailyCountRow copyWith({String? dateKey, String? chordId, int? count}) =>
      ChordDailyCountRow(
        dateKey: dateKey ?? this.dateKey,
        chordId: chordId ?? this.chordId,
        count: count ?? this.count,
      );
  ChordDailyCountRow copyWithCompanion(ChordDailyCountsCompanion data) {
    return ChordDailyCountRow(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      chordId: data.chordId.present ? data.chordId.value : this.chordId,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChordDailyCountRow(')
          ..write('dateKey: $dateKey, ')
          ..write('chordId: $chordId, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dateKey, chordId, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChordDailyCountRow &&
          other.dateKey == this.dateKey &&
          other.chordId == this.chordId &&
          other.count == this.count);
}

class ChordDailyCountsCompanion extends UpdateCompanion<ChordDailyCountRow> {
  final Value<String> dateKey;
  final Value<String> chordId;
  final Value<int> count;
  final Value<int> rowid;
  const ChordDailyCountsCompanion({
    this.dateKey = const Value.absent(),
    this.chordId = const Value.absent(),
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChordDailyCountsCompanion.insert({
    required String dateKey,
    required String chordId,
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey),
       chordId = Value(chordId);
  static Insertable<ChordDailyCountRow> custom({
    Expression<String>? dateKey,
    Expression<String>? chordId,
    Expression<int>? count,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (chordId != null) 'chord_id': chordId,
      if (count != null) 'count': count,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChordDailyCountsCompanion copyWith({
    Value<String>? dateKey,
    Value<String>? chordId,
    Value<int>? count,
    Value<int>? rowid,
  }) {
    return ChordDailyCountsCompanion(
      dateKey: dateKey ?? this.dateKey,
      chordId: chordId ?? this.chordId,
      count: count ?? this.count,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (chordId.present) {
      map['chord_id'] = Variable<String>(chordId.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChordDailyCountsCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('chordId: $chordId, ')
          ..write('count: $count, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$KeySenseDatabase extends GeneratedDatabase {
  _$KeySenseDatabase(QueryExecutor e) : super(e);
  $KeySenseDatabaseManager get managers => $KeySenseDatabaseManager(this);
  late final $ApplicationsTable applications = $ApplicationsTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $SessionSegmentsTable sessionSegments = $SessionSegmentsTable(
    this,
  );
  late final $SegmentKeyCountsTable segmentKeyCounts = $SegmentKeyCountsTable(
    this,
  );
  late final $DailyKeyCountsTable dailyKeyCounts = $DailyKeyCountsTable(this);
  late final $LifetimeKeyCountsTable lifetimeKeyCounts =
      $LifetimeKeyCountsTable(this);
  late final $DailyStatsTable dailyStats = $DailyStatsTable(this);
  late final $AppDailyStatsTable appDailyStats = $AppDailyStatsTable(this);
  late final $HourlyStatsTable hourlyStats = $HourlyStatsTable(this);
  late final $ChordDailyCountsTable chordDailyCounts = $ChordDailyCountsTable(
    this,
  );
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    applications,
    sessions,
    sessionSegments,
    segmentKeyCounts,
    dailyKeyCounts,
    lifetimeKeyCounts,
    dailyStats,
    appDailyStats,
    hourlyStats,
    chordDailyCounts,
    settings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_segments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'applications',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_segments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'session_segments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('segment_key_counts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'applications',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('app_daily_stats', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ApplicationsTableCreateCompanionBuilder =
    ApplicationsCompanion Function({
      Value<int> id,
      required String executablePath,
      required String processName,
      required String displayName,
      Value<bool> isExcluded,
      required int firstSeenAt,
      required int lastSeenAt,
    });
typedef $$ApplicationsTableUpdateCompanionBuilder =
    ApplicationsCompanion Function({
      Value<int> id,
      Value<String> executablePath,
      Value<String> processName,
      Value<String> displayName,
      Value<bool> isExcluded,
      Value<int> firstSeenAt,
      Value<int> lastSeenAt,
    });

final class $$ApplicationsTableReferences
    extends
        BaseReferences<_$KeySenseDatabase, $ApplicationsTable, ApplicationRow> {
  $$ApplicationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SessionSegmentsTable, List<SessionSegmentRow>>
  _sessionSegmentsRefsTable(_$KeySenseDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionSegments,
        aliasName: 'applications__id__session_segments__application_id',
      );

  $$SessionSegmentsTableProcessedTableManager get sessionSegmentsRefs {
    final manager = $$SessionSegmentsTableTableManager(
      $_db,
      $_db.sessionSegments,
    ).filter((f) => f.applicationId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionSegmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AppDailyStatsTable, List<AppDailyStatRow>>
  _appDailyStatsRefsTable(_$KeySenseDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.appDailyStats,
        aliasName: 'applications__id__app_daily_stats__application_id',
      );

  $$AppDailyStatsTableProcessedTableManager get appDailyStatsRefs {
    final manager = $$AppDailyStatsTableTableManager(
      $_db,
      $_db.appDailyStats,
    ).filter((f) => f.applicationId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_appDailyStatsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ApplicationsTableFilterComposer
    extends Composer<_$KeySenseDatabase, $ApplicationsTable> {
  $$ApplicationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get executablePath => $composableBuilder(
    column: $table.executablePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get processName => $composableBuilder(
    column: $table.processName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isExcluded => $composableBuilder(
    column: $table.isExcluded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionSegmentsRefs(
    Expression<bool> Function($$SessionSegmentsTableFilterComposer f) f,
  ) {
    final $$SessionSegmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSegments,
      getReferencedColumn: (t) => t.applicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSegmentsTableFilterComposer(
            $db: $db,
            $table: $db.sessionSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> appDailyStatsRefs(
    Expression<bool> Function($$AppDailyStatsTableFilterComposer f) f,
  ) {
    final $$AppDailyStatsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appDailyStats,
      getReferencedColumn: (t) => t.applicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppDailyStatsTableFilterComposer(
            $db: $db,
            $table: $db.appDailyStats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ApplicationsTableOrderingComposer
    extends Composer<_$KeySenseDatabase, $ApplicationsTable> {
  $$ApplicationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get executablePath => $composableBuilder(
    column: $table.executablePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get processName => $composableBuilder(
    column: $table.processName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isExcluded => $composableBuilder(
    column: $table.isExcluded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ApplicationsTableAnnotationComposer
    extends Composer<_$KeySenseDatabase, $ApplicationsTable> {
  $$ApplicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get executablePath => $composableBuilder(
    column: $table.executablePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get processName => $composableBuilder(
    column: $table.processName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isExcluded => $composableBuilder(
    column: $table.isExcluded,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );

  Expression<T> sessionSegmentsRefs<T extends Object>(
    Expression<T> Function($$SessionSegmentsTableAnnotationComposer a) f,
  ) {
    final $$SessionSegmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSegments,
      getReferencedColumn: (t) => t.applicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSegmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> appDailyStatsRefs<T extends Object>(
    Expression<T> Function($$AppDailyStatsTableAnnotationComposer a) f,
  ) {
    final $$AppDailyStatsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appDailyStats,
      getReferencedColumn: (t) => t.applicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppDailyStatsTableAnnotationComposer(
            $db: $db,
            $table: $db.appDailyStats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ApplicationsTableTableManager
    extends
        RootTableManager<
          _$KeySenseDatabase,
          $ApplicationsTable,
          ApplicationRow,
          $$ApplicationsTableFilterComposer,
          $$ApplicationsTableOrderingComposer,
          $$ApplicationsTableAnnotationComposer,
          $$ApplicationsTableCreateCompanionBuilder,
          $$ApplicationsTableUpdateCompanionBuilder,
          (ApplicationRow, $$ApplicationsTableReferences),
          ApplicationRow,
          PrefetchHooks Function({
            bool sessionSegmentsRefs,
            bool appDailyStatsRefs,
          })
        > {
  $$ApplicationsTableTableManager(
    _$KeySenseDatabase db,
    $ApplicationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ApplicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ApplicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ApplicationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> executablePath = const Value.absent(),
                Value<String> processName = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<bool> isExcluded = const Value.absent(),
                Value<int> firstSeenAt = const Value.absent(),
                Value<int> lastSeenAt = const Value.absent(),
              }) => ApplicationsCompanion(
                id: id,
                executablePath: executablePath,
                processName: processName,
                displayName: displayName,
                isExcluded: isExcluded,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String executablePath,
                required String processName,
                required String displayName,
                Value<bool> isExcluded = const Value.absent(),
                required int firstSeenAt,
                required int lastSeenAt,
              }) => ApplicationsCompanion.insert(
                id: id,
                executablePath: executablePath,
                processName: processName,
                displayName: displayName,
                isExcluded: isExcluded,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ApplicationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sessionSegmentsRefs = false, appDailyStatsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionSegmentsRefs) db.sessionSegments,
                    if (appDailyStatsRefs) db.appDailyStats,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionSegmentsRefs)
                        await $_getPrefetchedData<
                          ApplicationRow,
                          $ApplicationsTable,
                          SessionSegmentRow
                        >(
                          currentTable: table,
                          referencedTable: $$ApplicationsTableReferences
                              ._sessionSegmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ApplicationsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionSegmentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.applicationId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (appDailyStatsRefs)
                        await $_getPrefetchedData<
                          ApplicationRow,
                          $ApplicationsTable,
                          AppDailyStatRow
                        >(
                          currentTable: table,
                          referencedTable: $$ApplicationsTableReferences
                              ._appDailyStatsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ApplicationsTableReferences(
                                db,
                                table,
                                p0,
                              ).appDailyStatsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.applicationId == item.id,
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

typedef $$ApplicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$KeySenseDatabase,
      $ApplicationsTable,
      ApplicationRow,
      $$ApplicationsTableFilterComposer,
      $$ApplicationsTableOrderingComposer,
      $$ApplicationsTableAnnotationComposer,
      $$ApplicationsTableCreateCompanionBuilder,
      $$ApplicationsTableUpdateCompanionBuilder,
      (ApplicationRow, $$ApplicationsTableReferences),
      ApplicationRow,
      PrefetchHooks Function({bool sessionSegmentsRefs, bool appDailyStatsRefs})
    >;
typedef $$SessionsTableCreateCompanionBuilder =
    SessionsCompanion Function({
      Value<int> id,
      required int startedAt,
      Value<int?> endedAt,
      required String dateKey,
      Value<int> wallClockMs,
      Value<int> activeTypingMs,
      Value<int> totalPresses,
      Value<int> characterLikePresses,
      Value<int> correctionPresses,
      Value<String?> closeReason,
    });
typedef $$SessionsTableUpdateCompanionBuilder =
    SessionsCompanion Function({
      Value<int> id,
      Value<int> startedAt,
      Value<int?> endedAt,
      Value<String> dateKey,
      Value<int> wallClockMs,
      Value<int> activeTypingMs,
      Value<int> totalPresses,
      Value<int> characterLikePresses,
      Value<int> correctionPresses,
      Value<String?> closeReason,
    });

final class $$SessionsTableReferences
    extends BaseReferences<_$KeySenseDatabase, $SessionsTable, SessionRow> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SessionSegmentsTable, List<SessionSegmentRow>>
  _sessionSegmentsRefsTable(_$KeySenseDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionSegments,
        aliasName: 'sessions__id__session_segments__session_id',
      );

  $$SessionSegmentsTableProcessedTableManager get sessionSegmentsRefs {
    final manager = $$SessionSegmentsTableTableManager(
      $_db,
      $_db.sessionSegments,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionSegmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$KeySenseDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wallClockMs => $composableBuilder(
    column: $table.wallClockMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeTypingMs => $composableBuilder(
    column: $table.activeTypingMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get characterLikePresses => $composableBuilder(
    column: $table.characterLikePresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctionPresses => $composableBuilder(
    column: $table.correctionPresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closeReason => $composableBuilder(
    column: $table.closeReason,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionSegmentsRefs(
    Expression<bool> Function($$SessionSegmentsTableFilterComposer f) f,
  ) {
    final $$SessionSegmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSegments,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSegmentsTableFilterComposer(
            $db: $db,
            $table: $db.sessionSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$KeySenseDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wallClockMs => $composableBuilder(
    column: $table.wallClockMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeTypingMs => $composableBuilder(
    column: $table.activeTypingMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get characterLikePresses => $composableBuilder(
    column: $table.characterLikePresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctionPresses => $composableBuilder(
    column: $table.correctionPresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closeReason => $composableBuilder(
    column: $table.closeReason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$KeySenseDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get wallClockMs => $composableBuilder(
    column: $table.wallClockMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeTypingMs => $composableBuilder(
    column: $table.activeTypingMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get characterLikePresses => $composableBuilder(
    column: $table.characterLikePresses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctionPresses => $composableBuilder(
    column: $table.correctionPresses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get closeReason => $composableBuilder(
    column: $table.closeReason,
    builder: (column) => column,
  );

  Expression<T> sessionSegmentsRefs<T extends Object>(
    Expression<T> Function($$SessionSegmentsTableAnnotationComposer a) f,
  ) {
    final $$SessionSegmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSegments,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSegmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$KeySenseDatabase,
          $SessionsTable,
          SessionRow,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (SessionRow, $$SessionsTableReferences),
          SessionRow,
          PrefetchHooks Function({bool sessionSegmentsRefs})
        > {
  $$SessionsTableTableManager(_$KeySenseDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<String> dateKey = const Value.absent(),
                Value<int> wallClockMs = const Value.absent(),
                Value<int> activeTypingMs = const Value.absent(),
                Value<int> totalPresses = const Value.absent(),
                Value<int> characterLikePresses = const Value.absent(),
                Value<int> correctionPresses = const Value.absent(),
                Value<String?> closeReason = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                dateKey: dateKey,
                wallClockMs: wallClockMs,
                activeTypingMs: activeTypingMs,
                totalPresses: totalPresses,
                characterLikePresses: characterLikePresses,
                correctionPresses: correctionPresses,
                closeReason: closeReason,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int startedAt,
                Value<int?> endedAt = const Value.absent(),
                required String dateKey,
                Value<int> wallClockMs = const Value.absent(),
                Value<int> activeTypingMs = const Value.absent(),
                Value<int> totalPresses = const Value.absent(),
                Value<int> characterLikePresses = const Value.absent(),
                Value<int> correctionPresses = const Value.absent(),
                Value<String?> closeReason = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                dateKey: dateKey,
                wallClockMs: wallClockMs,
                activeTypingMs: activeTypingMs,
                totalPresses: totalPresses,
                characterLikePresses: characterLikePresses,
                correctionPresses: correctionPresses,
                closeReason: closeReason,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionSegmentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sessionSegmentsRefs) db.sessionSegments,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionSegmentsRefs)
                    await $_getPrefetchedData<
                      SessionRow,
                      $SessionsTable,
                      SessionSegmentRow
                    >(
                      currentTable: table,
                      referencedTable: $$SessionsTableReferences
                          ._sessionSegmentsRefsTable(db),
                      managerFromTypedResult: (p0) => $$SessionsTableReferences(
                        db,
                        table,
                        p0,
                      ).sessionSegmentsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.sessionId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$KeySenseDatabase,
      $SessionsTable,
      SessionRow,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (SessionRow, $$SessionsTableReferences),
      SessionRow,
      PrefetchHooks Function({bool sessionSegmentsRefs})
    >;
typedef $$SessionSegmentsTableCreateCompanionBuilder =
    SessionSegmentsCompanion Function({
      Value<int> id,
      required int sessionId,
      Value<int?> applicationId,
      required int startedAt,
      Value<int?> endedAt,
      required String dateKey,
      Value<int> activeTypingMs,
      Value<int> totalPresses,
      Value<int> characterLikePresses,
      Value<int> correctionPresses,
    });
typedef $$SessionSegmentsTableUpdateCompanionBuilder =
    SessionSegmentsCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<int?> applicationId,
      Value<int> startedAt,
      Value<int?> endedAt,
      Value<String> dateKey,
      Value<int> activeTypingMs,
      Value<int> totalPresses,
      Value<int> characterLikePresses,
      Value<int> correctionPresses,
    });

final class $$SessionSegmentsTableReferences
    extends
        BaseReferences<
          _$KeySenseDatabase,
          $SessionSegmentsTable,
          SessionSegmentRow
        > {
  $$SessionSegmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$KeySenseDatabase db) =>
      db.sessions.createAlias('session_segments__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ApplicationsTable _applicationIdTable(_$KeySenseDatabase db) => db
      .applications
      .createAlias('session_segments__application_id__applications__id');

  $$ApplicationsTableProcessedTableManager? get applicationId {
    final $_column = $_itemColumn<int>('application_id');
    if ($_column == null) return null;
    final manager = $$ApplicationsTableTableManager(
      $_db,
      $_db.applications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_applicationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SegmentKeyCountsTable, List<SegmentKeyCountRow>>
  _segmentKeyCountsRefsTable(_$KeySenseDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.segmentKeyCounts,
        aliasName: 'session_segments__id__segment_key_counts__segment_id',
      );

  $$SegmentKeyCountsTableProcessedTableManager get segmentKeyCountsRefs {
    final manager = $$SegmentKeyCountsTableTableManager(
      $_db,
      $_db.segmentKeyCounts,
    ).filter((f) => f.segmentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _segmentKeyCountsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionSegmentsTableFilterComposer
    extends Composer<_$KeySenseDatabase, $SessionSegmentsTable> {
  $$SessionSegmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeTypingMs => $composableBuilder(
    column: $table.activeTypingMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get characterLikePresses => $composableBuilder(
    column: $table.characterLikePresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctionPresses => $composableBuilder(
    column: $table.correctionPresses,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ApplicationsTableFilterComposer get applicationId {
    final $$ApplicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableFilterComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> segmentKeyCountsRefs(
    Expression<bool> Function($$SegmentKeyCountsTableFilterComposer f) f,
  ) {
    final $$SegmentKeyCountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.segmentKeyCounts,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentKeyCountsTableFilterComposer(
            $db: $db,
            $table: $db.segmentKeyCounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionSegmentsTableOrderingComposer
    extends Composer<_$KeySenseDatabase, $SessionSegmentsTable> {
  $$SessionSegmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeTypingMs => $composableBuilder(
    column: $table.activeTypingMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get characterLikePresses => $composableBuilder(
    column: $table.characterLikePresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctionPresses => $composableBuilder(
    column: $table.correctionPresses,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ApplicationsTableOrderingComposer get applicationId {
    final $$ApplicationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableOrderingComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionSegmentsTableAnnotationComposer
    extends Composer<_$KeySenseDatabase, $SessionSegmentsTable> {
  $$SessionSegmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get activeTypingMs => $composableBuilder(
    column: $table.activeTypingMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get characterLikePresses => $composableBuilder(
    column: $table.characterLikePresses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctionPresses => $composableBuilder(
    column: $table.correctionPresses,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ApplicationsTableAnnotationComposer get applicationId {
    final $$ApplicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> segmentKeyCountsRefs<T extends Object>(
    Expression<T> Function($$SegmentKeyCountsTableAnnotationComposer a) f,
  ) {
    final $$SegmentKeyCountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.segmentKeyCounts,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentKeyCountsTableAnnotationComposer(
            $db: $db,
            $table: $db.segmentKeyCounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionSegmentsTableTableManager
    extends
        RootTableManager<
          _$KeySenseDatabase,
          $SessionSegmentsTable,
          SessionSegmentRow,
          $$SessionSegmentsTableFilterComposer,
          $$SessionSegmentsTableOrderingComposer,
          $$SessionSegmentsTableAnnotationComposer,
          $$SessionSegmentsTableCreateCompanionBuilder,
          $$SessionSegmentsTableUpdateCompanionBuilder,
          (SessionSegmentRow, $$SessionSegmentsTableReferences),
          SessionSegmentRow,
          PrefetchHooks Function({
            bool sessionId,
            bool applicationId,
            bool segmentKeyCountsRefs,
          })
        > {
  $$SessionSegmentsTableTableManager(
    _$KeySenseDatabase db,
    $SessionSegmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionSegmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionSegmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionSegmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<int?> applicationId = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<String> dateKey = const Value.absent(),
                Value<int> activeTypingMs = const Value.absent(),
                Value<int> totalPresses = const Value.absent(),
                Value<int> characterLikePresses = const Value.absent(),
                Value<int> correctionPresses = const Value.absent(),
              }) => SessionSegmentsCompanion(
                id: id,
                sessionId: sessionId,
                applicationId: applicationId,
                startedAt: startedAt,
                endedAt: endedAt,
                dateKey: dateKey,
                activeTypingMs: activeTypingMs,
                totalPresses: totalPresses,
                characterLikePresses: characterLikePresses,
                correctionPresses: correctionPresses,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                Value<int?> applicationId = const Value.absent(),
                required int startedAt,
                Value<int?> endedAt = const Value.absent(),
                required String dateKey,
                Value<int> activeTypingMs = const Value.absent(),
                Value<int> totalPresses = const Value.absent(),
                Value<int> characterLikePresses = const Value.absent(),
                Value<int> correctionPresses = const Value.absent(),
              }) => SessionSegmentsCompanion.insert(
                id: id,
                sessionId: sessionId,
                applicationId: applicationId,
                startedAt: startedAt,
                endedAt: endedAt,
                dateKey: dateKey,
                activeTypingMs: activeTypingMs,
                totalPresses: totalPresses,
                characterLikePresses: characterLikePresses,
                correctionPresses: correctionPresses,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SessionSegmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessionId = false,
                applicationId = false,
                segmentKeyCountsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (segmentKeyCountsRefs) db.segmentKeyCounts,
                  ],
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
                        if (sessionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.sessionId,
                                    referencedTable:
                                        $$SessionSegmentsTableReferences
                                            ._sessionIdTable(db),
                                    referencedColumn:
                                        $$SessionSegmentsTableReferences
                                            ._sessionIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (applicationId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.applicationId,
                                    referencedTable:
                                        $$SessionSegmentsTableReferences
                                            ._applicationIdTable(db),
                                    referencedColumn:
                                        $$SessionSegmentsTableReferences
                                            ._applicationIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (segmentKeyCountsRefs)
                        await $_getPrefetchedData<
                          SessionSegmentRow,
                          $SessionSegmentsTable,
                          SegmentKeyCountRow
                        >(
                          currentTable: table,
                          referencedTable: $$SessionSegmentsTableReferences
                              ._segmentKeyCountsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionSegmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).segmentKeyCountsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.segmentId == item.id,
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

typedef $$SessionSegmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$KeySenseDatabase,
      $SessionSegmentsTable,
      SessionSegmentRow,
      $$SessionSegmentsTableFilterComposer,
      $$SessionSegmentsTableOrderingComposer,
      $$SessionSegmentsTableAnnotationComposer,
      $$SessionSegmentsTableCreateCompanionBuilder,
      $$SessionSegmentsTableUpdateCompanionBuilder,
      (SessionSegmentRow, $$SessionSegmentsTableReferences),
      SessionSegmentRow,
      PrefetchHooks Function({
        bool sessionId,
        bool applicationId,
        bool segmentKeyCountsRefs,
      })
    >;
typedef $$SegmentKeyCountsTableCreateCompanionBuilder =
    SegmentKeyCountsCompanion Function({
      required int segmentId,
      required String keyId,
      Value<int> pressCount,
      Value<int> repeatCount,
      Value<int> holdMsTotal,
      Value<int> rowid,
    });
typedef $$SegmentKeyCountsTableUpdateCompanionBuilder =
    SegmentKeyCountsCompanion Function({
      Value<int> segmentId,
      Value<String> keyId,
      Value<int> pressCount,
      Value<int> repeatCount,
      Value<int> holdMsTotal,
      Value<int> rowid,
    });

final class $$SegmentKeyCountsTableReferences
    extends
        BaseReferences<
          _$KeySenseDatabase,
          $SegmentKeyCountsTable,
          SegmentKeyCountRow
        > {
  $$SegmentKeyCountsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionSegmentsTable _segmentIdTable(_$KeySenseDatabase db) => db
      .sessionSegments
      .createAlias('segment_key_counts__segment_id__session_segments__id');

  $$SessionSegmentsTableProcessedTableManager get segmentId {
    final $_column = $_itemColumn<int>('segment_id')!;

    final manager = $$SessionSegmentsTableTableManager(
      $_db,
      $_db.sessionSegments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_segmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SegmentKeyCountsTableFilterComposer
    extends Composer<_$KeySenseDatabase, $SegmentKeyCountsTable> {
  $$SegmentKeyCountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get keyId => $composableBuilder(
    column: $table.keyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pressCount => $composableBuilder(
    column: $table.pressCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get holdMsTotal => $composableBuilder(
    column: $table.holdMsTotal,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionSegmentsTableFilterComposer get segmentId {
    final $$SessionSegmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.sessionSegments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSegmentsTableFilterComposer(
            $db: $db,
            $table: $db.sessionSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentKeyCountsTableOrderingComposer
    extends Composer<_$KeySenseDatabase, $SegmentKeyCountsTable> {
  $$SegmentKeyCountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get keyId => $composableBuilder(
    column: $table.keyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pressCount => $composableBuilder(
    column: $table.pressCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get holdMsTotal => $composableBuilder(
    column: $table.holdMsTotal,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionSegmentsTableOrderingComposer get segmentId {
    final $$SessionSegmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.sessionSegments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSegmentsTableOrderingComposer(
            $db: $db,
            $table: $db.sessionSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentKeyCountsTableAnnotationComposer
    extends Composer<_$KeySenseDatabase, $SegmentKeyCountsTable> {
  $$SegmentKeyCountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get keyId =>
      $composableBuilder(column: $table.keyId, builder: (column) => column);

  GeneratedColumn<int> get pressCount => $composableBuilder(
    column: $table.pressCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get holdMsTotal => $composableBuilder(
    column: $table.holdMsTotal,
    builder: (column) => column,
  );

  $$SessionSegmentsTableAnnotationComposer get segmentId {
    final $$SessionSegmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.sessionSegments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSegmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentKeyCountsTableTableManager
    extends
        RootTableManager<
          _$KeySenseDatabase,
          $SegmentKeyCountsTable,
          SegmentKeyCountRow,
          $$SegmentKeyCountsTableFilterComposer,
          $$SegmentKeyCountsTableOrderingComposer,
          $$SegmentKeyCountsTableAnnotationComposer,
          $$SegmentKeyCountsTableCreateCompanionBuilder,
          $$SegmentKeyCountsTableUpdateCompanionBuilder,
          (SegmentKeyCountRow, $$SegmentKeyCountsTableReferences),
          SegmentKeyCountRow,
          PrefetchHooks Function({bool segmentId})
        > {
  $$SegmentKeyCountsTableTableManager(
    _$KeySenseDatabase db,
    $SegmentKeyCountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SegmentKeyCountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SegmentKeyCountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SegmentKeyCountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> segmentId = const Value.absent(),
                Value<String> keyId = const Value.absent(),
                Value<int> pressCount = const Value.absent(),
                Value<int> repeatCount = const Value.absent(),
                Value<int> holdMsTotal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SegmentKeyCountsCompanion(
                segmentId: segmentId,
                keyId: keyId,
                pressCount: pressCount,
                repeatCount: repeatCount,
                holdMsTotal: holdMsTotal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int segmentId,
                required String keyId,
                Value<int> pressCount = const Value.absent(),
                Value<int> repeatCount = const Value.absent(),
                Value<int> holdMsTotal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SegmentKeyCountsCompanion.insert(
                segmentId: segmentId,
                keyId: keyId,
                pressCount: pressCount,
                repeatCount: repeatCount,
                holdMsTotal: holdMsTotal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SegmentKeyCountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({segmentId = false}) {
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
                    if (segmentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.segmentId,
                                referencedTable:
                                    $$SegmentKeyCountsTableReferences
                                        ._segmentIdTable(db),
                                referencedColumn:
                                    $$SegmentKeyCountsTableReferences
                                        ._segmentIdTable(db)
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

typedef $$SegmentKeyCountsTableProcessedTableManager =
    ProcessedTableManager<
      _$KeySenseDatabase,
      $SegmentKeyCountsTable,
      SegmentKeyCountRow,
      $$SegmentKeyCountsTableFilterComposer,
      $$SegmentKeyCountsTableOrderingComposer,
      $$SegmentKeyCountsTableAnnotationComposer,
      $$SegmentKeyCountsTableCreateCompanionBuilder,
      $$SegmentKeyCountsTableUpdateCompanionBuilder,
      (SegmentKeyCountRow, $$SegmentKeyCountsTableReferences),
      SegmentKeyCountRow,
      PrefetchHooks Function({bool segmentId})
    >;
typedef $$DailyKeyCountsTableCreateCompanionBuilder =
    DailyKeyCountsCompanion Function({
      required String dateKey,
      required String keyId,
      Value<int> pressCount,
      Value<int> rowid,
    });
typedef $$DailyKeyCountsTableUpdateCompanionBuilder =
    DailyKeyCountsCompanion Function({
      Value<String> dateKey,
      Value<String> keyId,
      Value<int> pressCount,
      Value<int> rowid,
    });

class $$DailyKeyCountsTableFilterComposer
    extends Composer<_$KeySenseDatabase, $DailyKeyCountsTable> {
  $$DailyKeyCountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keyId => $composableBuilder(
    column: $table.keyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pressCount => $composableBuilder(
    column: $table.pressCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyKeyCountsTableOrderingComposer
    extends Composer<_$KeySenseDatabase, $DailyKeyCountsTable> {
  $$DailyKeyCountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keyId => $composableBuilder(
    column: $table.keyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pressCount => $composableBuilder(
    column: $table.pressCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyKeyCountsTableAnnotationComposer
    extends Composer<_$KeySenseDatabase, $DailyKeyCountsTable> {
  $$DailyKeyCountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get keyId =>
      $composableBuilder(column: $table.keyId, builder: (column) => column);

  GeneratedColumn<int> get pressCount => $composableBuilder(
    column: $table.pressCount,
    builder: (column) => column,
  );
}

class $$DailyKeyCountsTableTableManager
    extends
        RootTableManager<
          _$KeySenseDatabase,
          $DailyKeyCountsTable,
          DailyKeyCountRow,
          $$DailyKeyCountsTableFilterComposer,
          $$DailyKeyCountsTableOrderingComposer,
          $$DailyKeyCountsTableAnnotationComposer,
          $$DailyKeyCountsTableCreateCompanionBuilder,
          $$DailyKeyCountsTableUpdateCompanionBuilder,
          (
            DailyKeyCountRow,
            BaseReferences<
              _$KeySenseDatabase,
              $DailyKeyCountsTable,
              DailyKeyCountRow
            >,
          ),
          DailyKeyCountRow,
          PrefetchHooks Function()
        > {
  $$DailyKeyCountsTableTableManager(
    _$KeySenseDatabase db,
    $DailyKeyCountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyKeyCountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyKeyCountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyKeyCountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<String> keyId = const Value.absent(),
                Value<int> pressCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyKeyCountsCompanion(
                dateKey: dateKey,
                keyId: keyId,
                pressCount: pressCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                required String keyId,
                Value<int> pressCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyKeyCountsCompanion.insert(
                dateKey: dateKey,
                keyId: keyId,
                pressCount: pressCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyKeyCountsTableProcessedTableManager =
    ProcessedTableManager<
      _$KeySenseDatabase,
      $DailyKeyCountsTable,
      DailyKeyCountRow,
      $$DailyKeyCountsTableFilterComposer,
      $$DailyKeyCountsTableOrderingComposer,
      $$DailyKeyCountsTableAnnotationComposer,
      $$DailyKeyCountsTableCreateCompanionBuilder,
      $$DailyKeyCountsTableUpdateCompanionBuilder,
      (
        DailyKeyCountRow,
        BaseReferences<
          _$KeySenseDatabase,
          $DailyKeyCountsTable,
          DailyKeyCountRow
        >,
      ),
      DailyKeyCountRow,
      PrefetchHooks Function()
    >;
typedef $$LifetimeKeyCountsTableCreateCompanionBuilder =
    LifetimeKeyCountsCompanion Function({
      required String keyId,
      Value<int> pressCount,
      Value<int> rowid,
    });
typedef $$LifetimeKeyCountsTableUpdateCompanionBuilder =
    LifetimeKeyCountsCompanion Function({
      Value<String> keyId,
      Value<int> pressCount,
      Value<int> rowid,
    });

class $$LifetimeKeyCountsTableFilterComposer
    extends Composer<_$KeySenseDatabase, $LifetimeKeyCountsTable> {
  $$LifetimeKeyCountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get keyId => $composableBuilder(
    column: $table.keyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pressCount => $composableBuilder(
    column: $table.pressCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LifetimeKeyCountsTableOrderingComposer
    extends Composer<_$KeySenseDatabase, $LifetimeKeyCountsTable> {
  $$LifetimeKeyCountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get keyId => $composableBuilder(
    column: $table.keyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pressCount => $composableBuilder(
    column: $table.pressCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LifetimeKeyCountsTableAnnotationComposer
    extends Composer<_$KeySenseDatabase, $LifetimeKeyCountsTable> {
  $$LifetimeKeyCountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get keyId =>
      $composableBuilder(column: $table.keyId, builder: (column) => column);

  GeneratedColumn<int> get pressCount => $composableBuilder(
    column: $table.pressCount,
    builder: (column) => column,
  );
}

class $$LifetimeKeyCountsTableTableManager
    extends
        RootTableManager<
          _$KeySenseDatabase,
          $LifetimeKeyCountsTable,
          LifetimeKeyCountRow,
          $$LifetimeKeyCountsTableFilterComposer,
          $$LifetimeKeyCountsTableOrderingComposer,
          $$LifetimeKeyCountsTableAnnotationComposer,
          $$LifetimeKeyCountsTableCreateCompanionBuilder,
          $$LifetimeKeyCountsTableUpdateCompanionBuilder,
          (
            LifetimeKeyCountRow,
            BaseReferences<
              _$KeySenseDatabase,
              $LifetimeKeyCountsTable,
              LifetimeKeyCountRow
            >,
          ),
          LifetimeKeyCountRow,
          PrefetchHooks Function()
        > {
  $$LifetimeKeyCountsTableTableManager(
    _$KeySenseDatabase db,
    $LifetimeKeyCountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LifetimeKeyCountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LifetimeKeyCountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LifetimeKeyCountsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> keyId = const Value.absent(),
                Value<int> pressCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LifetimeKeyCountsCompanion(
                keyId: keyId,
                pressCount: pressCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String keyId,
                Value<int> pressCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LifetimeKeyCountsCompanion.insert(
                keyId: keyId,
                pressCount: pressCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LifetimeKeyCountsTableProcessedTableManager =
    ProcessedTableManager<
      _$KeySenseDatabase,
      $LifetimeKeyCountsTable,
      LifetimeKeyCountRow,
      $$LifetimeKeyCountsTableFilterComposer,
      $$LifetimeKeyCountsTableOrderingComposer,
      $$LifetimeKeyCountsTableAnnotationComposer,
      $$LifetimeKeyCountsTableCreateCompanionBuilder,
      $$LifetimeKeyCountsTableUpdateCompanionBuilder,
      (
        LifetimeKeyCountRow,
        BaseReferences<
          _$KeySenseDatabase,
          $LifetimeKeyCountsTable,
          LifetimeKeyCountRow
        >,
      ),
      LifetimeKeyCountRow,
      PrefetchHooks Function()
    >;
typedef $$DailyStatsTableCreateCompanionBuilder =
    DailyStatsCompanion Function({
      required String dateKey,
      Value<int> totalPresses,
      Value<int> characterLikePresses,
      Value<int> correctionPresses,
      Value<int> activeTypingMs,
      Value<int> sessionsCount,
      Value<int> rowid,
    });
typedef $$DailyStatsTableUpdateCompanionBuilder =
    DailyStatsCompanion Function({
      Value<String> dateKey,
      Value<int> totalPresses,
      Value<int> characterLikePresses,
      Value<int> correctionPresses,
      Value<int> activeTypingMs,
      Value<int> sessionsCount,
      Value<int> rowid,
    });

class $$DailyStatsTableFilterComposer
    extends Composer<_$KeySenseDatabase, $DailyStatsTable> {
  $$DailyStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get characterLikePresses => $composableBuilder(
    column: $table.characterLikePresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctionPresses => $composableBuilder(
    column: $table.correctionPresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeTypingMs => $composableBuilder(
    column: $table.activeTypingMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionsCount => $composableBuilder(
    column: $table.sessionsCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyStatsTableOrderingComposer
    extends Composer<_$KeySenseDatabase, $DailyStatsTable> {
  $$DailyStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get characterLikePresses => $composableBuilder(
    column: $table.characterLikePresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctionPresses => $composableBuilder(
    column: $table.correctionPresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeTypingMs => $composableBuilder(
    column: $table.activeTypingMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionsCount => $composableBuilder(
    column: $table.sessionsCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyStatsTableAnnotationComposer
    extends Composer<_$KeySenseDatabase, $DailyStatsTable> {
  $$DailyStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get characterLikePresses => $composableBuilder(
    column: $table.characterLikePresses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctionPresses => $composableBuilder(
    column: $table.correctionPresses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeTypingMs => $composableBuilder(
    column: $table.activeTypingMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sessionsCount => $composableBuilder(
    column: $table.sessionsCount,
    builder: (column) => column,
  );
}

class $$DailyStatsTableTableManager
    extends
        RootTableManager<
          _$KeySenseDatabase,
          $DailyStatsTable,
          DailyStatRow,
          $$DailyStatsTableFilterComposer,
          $$DailyStatsTableOrderingComposer,
          $$DailyStatsTableAnnotationComposer,
          $$DailyStatsTableCreateCompanionBuilder,
          $$DailyStatsTableUpdateCompanionBuilder,
          (
            DailyStatRow,
            BaseReferences<_$KeySenseDatabase, $DailyStatsTable, DailyStatRow>,
          ),
          DailyStatRow,
          PrefetchHooks Function()
        > {
  $$DailyStatsTableTableManager(_$KeySenseDatabase db, $DailyStatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyStatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<int> totalPresses = const Value.absent(),
                Value<int> characterLikePresses = const Value.absent(),
                Value<int> correctionPresses = const Value.absent(),
                Value<int> activeTypingMs = const Value.absent(),
                Value<int> sessionsCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyStatsCompanion(
                dateKey: dateKey,
                totalPresses: totalPresses,
                characterLikePresses: characterLikePresses,
                correctionPresses: correctionPresses,
                activeTypingMs: activeTypingMs,
                sessionsCount: sessionsCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                Value<int> totalPresses = const Value.absent(),
                Value<int> characterLikePresses = const Value.absent(),
                Value<int> correctionPresses = const Value.absent(),
                Value<int> activeTypingMs = const Value.absent(),
                Value<int> sessionsCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyStatsCompanion.insert(
                dateKey: dateKey,
                totalPresses: totalPresses,
                characterLikePresses: characterLikePresses,
                correctionPresses: correctionPresses,
                activeTypingMs: activeTypingMs,
                sessionsCount: sessionsCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$KeySenseDatabase,
      $DailyStatsTable,
      DailyStatRow,
      $$DailyStatsTableFilterComposer,
      $$DailyStatsTableOrderingComposer,
      $$DailyStatsTableAnnotationComposer,
      $$DailyStatsTableCreateCompanionBuilder,
      $$DailyStatsTableUpdateCompanionBuilder,
      (
        DailyStatRow,
        BaseReferences<_$KeySenseDatabase, $DailyStatsTable, DailyStatRow>,
      ),
      DailyStatRow,
      PrefetchHooks Function()
    >;
typedef $$AppDailyStatsTableCreateCompanionBuilder =
    AppDailyStatsCompanion Function({
      required String dateKey,
      required int applicationId,
      Value<int> totalPresses,
      Value<int> characterLikePresses,
      Value<int> correctionPresses,
      Value<int> activeTypingMs,
      Value<int> rowid,
    });
typedef $$AppDailyStatsTableUpdateCompanionBuilder =
    AppDailyStatsCompanion Function({
      Value<String> dateKey,
      Value<int> applicationId,
      Value<int> totalPresses,
      Value<int> characterLikePresses,
      Value<int> correctionPresses,
      Value<int> activeTypingMs,
      Value<int> rowid,
    });

final class $$AppDailyStatsTableReferences
    extends
        BaseReferences<
          _$KeySenseDatabase,
          $AppDailyStatsTable,
          AppDailyStatRow
        > {
  $$AppDailyStatsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ApplicationsTable _applicationIdTable(_$KeySenseDatabase db) => db
      .applications
      .createAlias('app_daily_stats__application_id__applications__id');

  $$ApplicationsTableProcessedTableManager get applicationId {
    final $_column = $_itemColumn<int>('application_id')!;

    final manager = $$ApplicationsTableTableManager(
      $_db,
      $_db.applications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_applicationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AppDailyStatsTableFilterComposer
    extends Composer<_$KeySenseDatabase, $AppDailyStatsTable> {
  $$AppDailyStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get characterLikePresses => $composableBuilder(
    column: $table.characterLikePresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctionPresses => $composableBuilder(
    column: $table.correctionPresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeTypingMs => $composableBuilder(
    column: $table.activeTypingMs,
    builder: (column) => ColumnFilters(column),
  );

  $$ApplicationsTableFilterComposer get applicationId {
    final $$ApplicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableFilterComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppDailyStatsTableOrderingComposer
    extends Composer<_$KeySenseDatabase, $AppDailyStatsTable> {
  $$AppDailyStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get characterLikePresses => $composableBuilder(
    column: $table.characterLikePresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctionPresses => $composableBuilder(
    column: $table.correctionPresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeTypingMs => $composableBuilder(
    column: $table.activeTypingMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$ApplicationsTableOrderingComposer get applicationId {
    final $$ApplicationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableOrderingComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppDailyStatsTableAnnotationComposer
    extends Composer<_$KeySenseDatabase, $AppDailyStatsTable> {
  $$AppDailyStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get characterLikePresses => $composableBuilder(
    column: $table.characterLikePresses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctionPresses => $composableBuilder(
    column: $table.correctionPresses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeTypingMs => $composableBuilder(
    column: $table.activeTypingMs,
    builder: (column) => column,
  );

  $$ApplicationsTableAnnotationComposer get applicationId {
    final $$ApplicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppDailyStatsTableTableManager
    extends
        RootTableManager<
          _$KeySenseDatabase,
          $AppDailyStatsTable,
          AppDailyStatRow,
          $$AppDailyStatsTableFilterComposer,
          $$AppDailyStatsTableOrderingComposer,
          $$AppDailyStatsTableAnnotationComposer,
          $$AppDailyStatsTableCreateCompanionBuilder,
          $$AppDailyStatsTableUpdateCompanionBuilder,
          (AppDailyStatRow, $$AppDailyStatsTableReferences),
          AppDailyStatRow,
          PrefetchHooks Function({bool applicationId})
        > {
  $$AppDailyStatsTableTableManager(
    _$KeySenseDatabase db,
    $AppDailyStatsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppDailyStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppDailyStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppDailyStatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<int> applicationId = const Value.absent(),
                Value<int> totalPresses = const Value.absent(),
                Value<int> characterLikePresses = const Value.absent(),
                Value<int> correctionPresses = const Value.absent(),
                Value<int> activeTypingMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppDailyStatsCompanion(
                dateKey: dateKey,
                applicationId: applicationId,
                totalPresses: totalPresses,
                characterLikePresses: characterLikePresses,
                correctionPresses: correctionPresses,
                activeTypingMs: activeTypingMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                required int applicationId,
                Value<int> totalPresses = const Value.absent(),
                Value<int> characterLikePresses = const Value.absent(),
                Value<int> correctionPresses = const Value.absent(),
                Value<int> activeTypingMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppDailyStatsCompanion.insert(
                dateKey: dateKey,
                applicationId: applicationId,
                totalPresses: totalPresses,
                characterLikePresses: characterLikePresses,
                correctionPresses: correctionPresses,
                activeTypingMs: activeTypingMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AppDailyStatsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({applicationId = false}) {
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
                    if (applicationId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.applicationId,
                                referencedTable: $$AppDailyStatsTableReferences
                                    ._applicationIdTable(db),
                                referencedColumn: $$AppDailyStatsTableReferences
                                    ._applicationIdTable(db)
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

typedef $$AppDailyStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$KeySenseDatabase,
      $AppDailyStatsTable,
      AppDailyStatRow,
      $$AppDailyStatsTableFilterComposer,
      $$AppDailyStatsTableOrderingComposer,
      $$AppDailyStatsTableAnnotationComposer,
      $$AppDailyStatsTableCreateCompanionBuilder,
      $$AppDailyStatsTableUpdateCompanionBuilder,
      (AppDailyStatRow, $$AppDailyStatsTableReferences),
      AppDailyStatRow,
      PrefetchHooks Function({bool applicationId})
    >;
typedef $$HourlyStatsTableCreateCompanionBuilder =
    HourlyStatsCompanion Function({
      required String dateKey,
      required int hour,
      Value<int> totalPresses,
      Value<int> rowid,
    });
typedef $$HourlyStatsTableUpdateCompanionBuilder =
    HourlyStatsCompanion Function({
      Value<String> dateKey,
      Value<int> hour,
      Value<int> totalPresses,
      Value<int> rowid,
    });

class $$HourlyStatsTableFilterComposer
    extends Composer<_$KeySenseDatabase, $HourlyStatsTable> {
  $$HourlyStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HourlyStatsTableOrderingComposer
    extends Composer<_$KeySenseDatabase, $HourlyStatsTable> {
  $$HourlyStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HourlyStatsTableAnnotationComposer
    extends Composer<_$KeySenseDatabase, $HourlyStatsTable> {
  $$HourlyStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get totalPresses => $composableBuilder(
    column: $table.totalPresses,
    builder: (column) => column,
  );
}

class $$HourlyStatsTableTableManager
    extends
        RootTableManager<
          _$KeySenseDatabase,
          $HourlyStatsTable,
          HourlyStatRow,
          $$HourlyStatsTableFilterComposer,
          $$HourlyStatsTableOrderingComposer,
          $$HourlyStatsTableAnnotationComposer,
          $$HourlyStatsTableCreateCompanionBuilder,
          $$HourlyStatsTableUpdateCompanionBuilder,
          (
            HourlyStatRow,
            BaseReferences<
              _$KeySenseDatabase,
              $HourlyStatsTable,
              HourlyStatRow
            >,
          ),
          HourlyStatRow,
          PrefetchHooks Function()
        > {
  $$HourlyStatsTableTableManager(_$KeySenseDatabase db, $HourlyStatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HourlyStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HourlyStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HourlyStatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> totalPresses = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HourlyStatsCompanion(
                dateKey: dateKey,
                hour: hour,
                totalPresses: totalPresses,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                required int hour,
                Value<int> totalPresses = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HourlyStatsCompanion.insert(
                dateKey: dateKey,
                hour: hour,
                totalPresses: totalPresses,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HourlyStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$KeySenseDatabase,
      $HourlyStatsTable,
      HourlyStatRow,
      $$HourlyStatsTableFilterComposer,
      $$HourlyStatsTableOrderingComposer,
      $$HourlyStatsTableAnnotationComposer,
      $$HourlyStatsTableCreateCompanionBuilder,
      $$HourlyStatsTableUpdateCompanionBuilder,
      (
        HourlyStatRow,
        BaseReferences<_$KeySenseDatabase, $HourlyStatsTable, HourlyStatRow>,
      ),
      HourlyStatRow,
      PrefetchHooks Function()
    >;
typedef $$ChordDailyCountsTableCreateCompanionBuilder =
    ChordDailyCountsCompanion Function({
      required String dateKey,
      required String chordId,
      Value<int> count,
      Value<int> rowid,
    });
typedef $$ChordDailyCountsTableUpdateCompanionBuilder =
    ChordDailyCountsCompanion Function({
      Value<String> dateKey,
      Value<String> chordId,
      Value<int> count,
      Value<int> rowid,
    });

class $$ChordDailyCountsTableFilterComposer
    extends Composer<_$KeySenseDatabase, $ChordDailyCountsTable> {
  $$ChordDailyCountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chordId => $composableBuilder(
    column: $table.chordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChordDailyCountsTableOrderingComposer
    extends Composer<_$KeySenseDatabase, $ChordDailyCountsTable> {
  $$ChordDailyCountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chordId => $composableBuilder(
    column: $table.chordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChordDailyCountsTableAnnotationComposer
    extends Composer<_$KeySenseDatabase, $ChordDailyCountsTable> {
  $$ChordDailyCountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get chordId =>
      $composableBuilder(column: $table.chordId, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);
}

class $$ChordDailyCountsTableTableManager
    extends
        RootTableManager<
          _$KeySenseDatabase,
          $ChordDailyCountsTable,
          ChordDailyCountRow,
          $$ChordDailyCountsTableFilterComposer,
          $$ChordDailyCountsTableOrderingComposer,
          $$ChordDailyCountsTableAnnotationComposer,
          $$ChordDailyCountsTableCreateCompanionBuilder,
          $$ChordDailyCountsTableUpdateCompanionBuilder,
          (
            ChordDailyCountRow,
            BaseReferences<
              _$KeySenseDatabase,
              $ChordDailyCountsTable,
              ChordDailyCountRow
            >,
          ),
          ChordDailyCountRow,
          PrefetchHooks Function()
        > {
  $$ChordDailyCountsTableTableManager(
    _$KeySenseDatabase db,
    $ChordDailyCountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChordDailyCountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChordDailyCountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChordDailyCountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<String> chordId = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChordDailyCountsCompanion(
                dateKey: dateKey,
                chordId: chordId,
                count: count,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                required String chordId,
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChordDailyCountsCompanion.insert(
                dateKey: dateKey,
                chordId: chordId,
                count: count,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChordDailyCountsTableProcessedTableManager =
    ProcessedTableManager<
      _$KeySenseDatabase,
      $ChordDailyCountsTable,
      ChordDailyCountRow,
      $$ChordDailyCountsTableFilterComposer,
      $$ChordDailyCountsTableOrderingComposer,
      $$ChordDailyCountsTableAnnotationComposer,
      $$ChordDailyCountsTableCreateCompanionBuilder,
      $$ChordDailyCountsTableUpdateCompanionBuilder,
      (
        ChordDailyCountRow,
        BaseReferences<
          _$KeySenseDatabase,
          $ChordDailyCountsTable,
          ChordDailyCountRow
        >,
      ),
      ChordDailyCountRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$KeySenseDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$KeySenseDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$KeySenseDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$KeySenseDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$KeySenseDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$KeySenseDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$KeySenseDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$KeySenseDatabase, $SettingsTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;

class $KeySenseDatabaseManager {
  final _$KeySenseDatabase _db;
  $KeySenseDatabaseManager(this._db);
  $$ApplicationsTableTableManager get applications =>
      $$ApplicationsTableTableManager(_db, _db.applications);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$SessionSegmentsTableTableManager get sessionSegments =>
      $$SessionSegmentsTableTableManager(_db, _db.sessionSegments);
  $$SegmentKeyCountsTableTableManager get segmentKeyCounts =>
      $$SegmentKeyCountsTableTableManager(_db, _db.segmentKeyCounts);
  $$DailyKeyCountsTableTableManager get dailyKeyCounts =>
      $$DailyKeyCountsTableTableManager(_db, _db.dailyKeyCounts);
  $$LifetimeKeyCountsTableTableManager get lifetimeKeyCounts =>
      $$LifetimeKeyCountsTableTableManager(_db, _db.lifetimeKeyCounts);
  $$DailyStatsTableTableManager get dailyStats =>
      $$DailyStatsTableTableManager(_db, _db.dailyStats);
  $$AppDailyStatsTableTableManager get appDailyStats =>
      $$AppDailyStatsTableTableManager(_db, _db.appDailyStats);
  $$HourlyStatsTableTableManager get hourlyStats =>
      $$HourlyStatsTableTableManager(_db, _db.hourlyStats);
  $$ChordDailyCountsTableTableManager get chordDailyCounts =>
      $$ChordDailyCountsTableTableManager(_db, _db.chordDailyCounts);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
