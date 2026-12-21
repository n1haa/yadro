// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_database.dart';

// ignore_for_file: type=lint
class $GameProgressEntriesTable extends GameProgressEntries
    with TableInfo<$GameProgressEntriesTable, GameProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameProgressEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelIdMeta = const VerificationMeta(
    'levelId',
  );
  @override
  late final GeneratedColumn<String> levelId = GeneratedColumn<String>(
    'level_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptIdMeta = const VerificationMeta(
    'attemptId',
  );
  @override
  late final GeneratedColumn<String> attemptId = GeneratedColumn<String>(
    'attempt_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateJsonMeta = const VerificationMeta(
    'stateJson',
  );
  @override
  late final GeneratedColumn<String> stateJson = GeneratedColumn<String>(
    'state_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeTimeMicrosMeta = const VerificationMeta(
    'activeTimeMicros',
  );
  @override
  late final GeneratedColumn<int> activeTimeMicros = GeneratedColumn<int>(
    'active_time_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movesMeta = const VerificationMeta('moves');
  @override
  late final GeneratedColumn<int> moves = GeneratedColumn<int>(
    'moves',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _freeHintsUsedMeta = const VerificationMeta(
    'freeHintsUsed',
  );
  @override
  late final GeneratedColumn<int> freeHintsUsed = GeneratedColumn<int>(
    'free_hints_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hintsUsedMeta = const VerificationMeta(
    'hintsUsed',
  );
  @override
  late final GeneratedColumn<int> hintsUsed = GeneratedColumn<int>(
    'hints_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    gameId,
    levelId,
    revision,
    attemptId,
    stateJson,
    status,
    activeTimeMicros,
    moves,
    freeHintsUsed,
    hintsUsed,
    updatedAtMicros,
    schemaVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_progress_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('level_id')) {
      context.handle(
        _levelIdMeta,
        levelId.isAcceptableOrUnknown(data['level_id']!, _levelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_levelIdMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('attempt_id')) {
      context.handle(
        _attemptIdMeta,
        attemptId.isAcceptableOrUnknown(data['attempt_id']!, _attemptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptIdMeta);
    }
    if (data.containsKey('state_json')) {
      context.handle(
        _stateJsonMeta,
        stateJson.isAcceptableOrUnknown(data['state_json']!, _stateJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_stateJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('active_time_micros')) {
      context.handle(
        _activeTimeMicrosMeta,
        activeTimeMicros.isAcceptableOrUnknown(
          data['active_time_micros']!,
          _activeTimeMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activeTimeMicrosMeta);
    }
    if (data.containsKey('moves')) {
      context.handle(
        _movesMeta,
        moves.isAcceptableOrUnknown(data['moves']!, _movesMeta),
      );
    } else if (isInserting) {
      context.missing(_movesMeta);
    }
    if (data.containsKey('free_hints_used')) {
      context.handle(
        _freeHintsUsedMeta,
        freeHintsUsed.isAcceptableOrUnknown(
          data['free_hints_used']!,
          _freeHintsUsedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_freeHintsUsedMeta);
    }
    if (data.containsKey('hints_used')) {
      context.handle(
        _hintsUsedMeta,
        hintsUsed.isAcceptableOrUnknown(data['hints_used']!, _hintsUsedMeta),
      );
    }
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gameId, levelId, revision};
  @override
  GameProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameProgressRow(
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      levelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level_id'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      attemptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attempt_id'],
      )!,
      stateJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      activeTimeMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_time_micros'],
      )!,
      moves: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}moves'],
      )!,
      freeHintsUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}free_hints_used'],
      )!,
      hintsUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hints_used'],
      )!,
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
    );
  }

  @override
  $GameProgressEntriesTable createAlias(String alias) {
    return $GameProgressEntriesTable(attachedDatabase, alias);
  }
}

class GameProgressRow extends DataClass implements Insertable<GameProgressRow> {
  final String gameId;
  final String levelId;
  final int revision;
  final String attemptId;
  final String stateJson;
  final String status;
  final int activeTimeMicros;
  final int moves;
  final int freeHintsUsed;
  final int hintsUsed;
  final int updatedAtMicros;
  final int schemaVersion;
  const GameProgressRow({
    required this.gameId,
    required this.levelId,
    required this.revision,
    required this.attemptId,
    required this.stateJson,
    required this.status,
    required this.activeTimeMicros,
    required this.moves,
    required this.freeHintsUsed,
    required this.hintsUsed,
    required this.updatedAtMicros,
    required this.schemaVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game_id'] = Variable<String>(gameId);
    map['level_id'] = Variable<String>(levelId);
    map['revision'] = Variable<int>(revision);
    map['attempt_id'] = Variable<String>(attemptId);
    map['state_json'] = Variable<String>(stateJson);
    map['status'] = Variable<String>(status);
    map['active_time_micros'] = Variable<int>(activeTimeMicros);
    map['moves'] = Variable<int>(moves);
    map['free_hints_used'] = Variable<int>(freeHintsUsed);
    map['hints_used'] = Variable<int>(hintsUsed);
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    map['schema_version'] = Variable<int>(schemaVersion);
    return map;
  }

  GameProgressEntriesCompanion toCompanion(bool nullToAbsent) {
    return GameProgressEntriesCompanion(
      gameId: Value(gameId),
      levelId: Value(levelId),
      revision: Value(revision),
      attemptId: Value(attemptId),
      stateJson: Value(stateJson),
      status: Value(status),
      activeTimeMicros: Value(activeTimeMicros),
      moves: Value(moves),
      freeHintsUsed: Value(freeHintsUsed),
      hintsUsed: Value(hintsUsed),
      updatedAtMicros: Value(updatedAtMicros),
      schemaVersion: Value(schemaVersion),
    );
  }

  factory GameProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameProgressRow(
      gameId: serializer.fromJson<String>(json['gameId']),
      levelId: serializer.fromJson<String>(json['levelId']),
      revision: serializer.fromJson<int>(json['revision']),
      attemptId: serializer.fromJson<String>(json['attemptId']),
      stateJson: serializer.fromJson<String>(json['stateJson']),
      status: serializer.fromJson<String>(json['status']),
      activeTimeMicros: serializer.fromJson<int>(json['activeTimeMicros']),
      moves: serializer.fromJson<int>(json['moves']),
      freeHintsUsed: serializer.fromJson<int>(json['freeHintsUsed']),
      hintsUsed: serializer.fromJson<int>(json['hintsUsed']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gameId': serializer.toJson<String>(gameId),
      'levelId': serializer.toJson<String>(levelId),
      'revision': serializer.toJson<int>(revision),
      'attemptId': serializer.toJson<String>(attemptId),
      'stateJson': serializer.toJson<String>(stateJson),
      'status': serializer.toJson<String>(status),
      'activeTimeMicros': serializer.toJson<int>(activeTimeMicros),
      'moves': serializer.toJson<int>(moves),
      'freeHintsUsed': serializer.toJson<int>(freeHintsUsed),
      'hintsUsed': serializer.toJson<int>(hintsUsed),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
    };
  }

  GameProgressRow copyWith({
    String? gameId,
    String? levelId,
    int? revision,
    String? attemptId,
    String? stateJson,
    String? status,
    int? activeTimeMicros,
    int? moves,
    int? freeHintsUsed,
    int? hintsUsed,
    int? updatedAtMicros,
    int? schemaVersion,
  }) => GameProgressRow(
    gameId: gameId ?? this.gameId,
    levelId: levelId ?? this.levelId,
    revision: revision ?? this.revision,
    attemptId: attemptId ?? this.attemptId,
    stateJson: stateJson ?? this.stateJson,
    status: status ?? this.status,
    activeTimeMicros: activeTimeMicros ?? this.activeTimeMicros,
    moves: moves ?? this.moves,
    freeHintsUsed: freeHintsUsed ?? this.freeHintsUsed,
    hintsUsed: hintsUsed ?? this.hintsUsed,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    schemaVersion: schemaVersion ?? this.schemaVersion,
  );
  GameProgressRow copyWithCompanion(GameProgressEntriesCompanion data) {
    return GameProgressRow(
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      revision: data.revision.present ? data.revision.value : this.revision,
      attemptId: data.attemptId.present ? data.attemptId.value : this.attemptId,
      stateJson: data.stateJson.present ? data.stateJson.value : this.stateJson,
      status: data.status.present ? data.status.value : this.status,
      activeTimeMicros: data.activeTimeMicros.present
          ? data.activeTimeMicros.value
          : this.activeTimeMicros,
      moves: data.moves.present ? data.moves.value : this.moves,
      freeHintsUsed: data.freeHintsUsed.present
          ? data.freeHintsUsed.value
          : this.freeHintsUsed,
      hintsUsed: data.hintsUsed.present ? data.hintsUsed.value : this.hintsUsed,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameProgressRow(')
          ..write('gameId: $gameId, ')
          ..write('levelId: $levelId, ')
          ..write('revision: $revision, ')
          ..write('attemptId: $attemptId, ')
          ..write('stateJson: $stateJson, ')
          ..write('status: $status, ')
          ..write('activeTimeMicros: $activeTimeMicros, ')
          ..write('moves: $moves, ')
          ..write('freeHintsUsed: $freeHintsUsed, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('schemaVersion: $schemaVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    gameId,
    levelId,
    revision,
    attemptId,
    stateJson,
    status,
    activeTimeMicros,
    moves,
    freeHintsUsed,
    hintsUsed,
    updatedAtMicros,
    schemaVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameProgressRow &&
          other.gameId == this.gameId &&
          other.levelId == this.levelId &&
          other.revision == this.revision &&
          other.attemptId == this.attemptId &&
          other.stateJson == this.stateJson &&
          other.status == this.status &&
          other.activeTimeMicros == this.activeTimeMicros &&
          other.moves == this.moves &&
          other.freeHintsUsed == this.freeHintsUsed &&
          other.hintsUsed == this.hintsUsed &&
          other.updatedAtMicros == this.updatedAtMicros &&
          other.schemaVersion == this.schemaVersion);
}

class GameProgressEntriesCompanion extends UpdateCompanion<GameProgressRow> {
  final Value<String> gameId;
  final Value<String> levelId;
  final Value<int> revision;
  final Value<String> attemptId;
  final Value<String> stateJson;
  final Value<String> status;
  final Value<int> activeTimeMicros;
  final Value<int> moves;
  final Value<int> freeHintsUsed;
  final Value<int> hintsUsed;
  final Value<int> updatedAtMicros;
  final Value<int> schemaVersion;
  final Value<int> rowid;
  const GameProgressEntriesCompanion({
    this.gameId = const Value.absent(),
    this.levelId = const Value.absent(),
    this.revision = const Value.absent(),
    this.attemptId = const Value.absent(),
    this.stateJson = const Value.absent(),
    this.status = const Value.absent(),
    this.activeTimeMicros = const Value.absent(),
    this.moves = const Value.absent(),
    this.freeHintsUsed = const Value.absent(),
    this.hintsUsed = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GameProgressEntriesCompanion.insert({
    required String gameId,
    required String levelId,
    required int revision,
    required String attemptId,
    required String stateJson,
    required String status,
    required int activeTimeMicros,
    required int moves,
    required int freeHintsUsed,
    this.hintsUsed = const Value.absent(),
    required int updatedAtMicros,
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : gameId = Value(gameId),
       levelId = Value(levelId),
       revision = Value(revision),
       attemptId = Value(attemptId),
       stateJson = Value(stateJson),
       status = Value(status),
       activeTimeMicros = Value(activeTimeMicros),
       moves = Value(moves),
       freeHintsUsed = Value(freeHintsUsed),
       updatedAtMicros = Value(updatedAtMicros);
  static Insertable<GameProgressRow> custom({
    Expression<String>? gameId,
    Expression<String>? levelId,
    Expression<int>? revision,
    Expression<String>? attemptId,
    Expression<String>? stateJson,
    Expression<String>? status,
    Expression<int>? activeTimeMicros,
    Expression<int>? moves,
    Expression<int>? freeHintsUsed,
    Expression<int>? hintsUsed,
    Expression<int>? updatedAtMicros,
    Expression<int>? schemaVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gameId != null) 'game_id': gameId,
      if (levelId != null) 'level_id': levelId,
      if (revision != null) 'revision': revision,
      if (attemptId != null) 'attempt_id': attemptId,
      if (stateJson != null) 'state_json': stateJson,
      if (status != null) 'status': status,
      if (activeTimeMicros != null) 'active_time_micros': activeTimeMicros,
      if (moves != null) 'moves': moves,
      if (freeHintsUsed != null) 'free_hints_used': freeHintsUsed,
      if (hintsUsed != null) 'hints_used': hintsUsed,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GameProgressEntriesCompanion copyWith({
    Value<String>? gameId,
    Value<String>? levelId,
    Value<int>? revision,
    Value<String>? attemptId,
    Value<String>? stateJson,
    Value<String>? status,
    Value<int>? activeTimeMicros,
    Value<int>? moves,
    Value<int>? freeHintsUsed,
    Value<int>? hintsUsed,
    Value<int>? updatedAtMicros,
    Value<int>? schemaVersion,
    Value<int>? rowid,
  }) {
    return GameProgressEntriesCompanion(
      gameId: gameId ?? this.gameId,
      levelId: levelId ?? this.levelId,
      revision: revision ?? this.revision,
      attemptId: attemptId ?? this.attemptId,
      stateJson: stateJson ?? this.stateJson,
      status: status ?? this.status,
      activeTimeMicros: activeTimeMicros ?? this.activeTimeMicros,
      moves: moves ?? this.moves,
      freeHintsUsed: freeHintsUsed ?? this.freeHintsUsed,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (levelId.present) {
      map['level_id'] = Variable<String>(levelId.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (attemptId.present) {
      map['attempt_id'] = Variable<String>(attemptId.value);
    }
    if (stateJson.present) {
      map['state_json'] = Variable<String>(stateJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (activeTimeMicros.present) {
      map['active_time_micros'] = Variable<int>(activeTimeMicros.value);
    }
    if (moves.present) {
      map['moves'] = Variable<int>(moves.value);
    }
    if (freeHintsUsed.present) {
      map['free_hints_used'] = Variable<int>(freeHintsUsed.value);
    }
    if (hintsUsed.present) {
      map['hints_used'] = Variable<int>(hintsUsed.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameProgressEntriesCompanion(')
          ..write('gameId: $gameId, ')
          ..write('levelId: $levelId, ')
          ..write('revision: $revision, ')
          ..write('attemptId: $attemptId, ')
          ..write('stateJson: $stateJson, ')
          ..write('status: $status, ')
          ..write('activeTimeMicros: $activeTimeMicros, ')
          ..write('moves: $moves, ')
          ..write('freeHintsUsed: $freeHintsUsed, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GameLedgerEntriesTable extends GameLedgerEntries
    with TableInfo<$GameLedgerEntriesTable, GameLedgerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameLedgerEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryKeyMeta = const VerificationMeta(
    'entryKey',
  );
  @override
  late final GeneratedColumn<String> entryKey = GeneratedColumn<String>(
    'entry_key',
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
  List<GeneratedColumn> get $columns => [gameId, entryKey, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_ledger_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameLedgerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('entry_key')) {
      context.handle(
        _entryKeyMeta,
        entryKey.isAcceptableOrUnknown(data['entry_key']!, _entryKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_entryKeyMeta);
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
  Set<GeneratedColumn> get $primaryKey => {gameId, entryKey};
  @override
  GameLedgerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameLedgerRow(
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      entryKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $GameLedgerEntriesTable createAlias(String alias) {
    return $GameLedgerEntriesTable(attachedDatabase, alias);
  }
}

class GameLedgerRow extends DataClass implements Insertable<GameLedgerRow> {
  final String gameId;
  final String entryKey;
  final String value;
  const GameLedgerRow({
    required this.gameId,
    required this.entryKey,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game_id'] = Variable<String>(gameId);
    map['entry_key'] = Variable<String>(entryKey);
    map['value'] = Variable<String>(value);
    return map;
  }

  GameLedgerEntriesCompanion toCompanion(bool nullToAbsent) {
    return GameLedgerEntriesCompanion(
      gameId: Value(gameId),
      entryKey: Value(entryKey),
      value: Value(value),
    );
  }

  factory GameLedgerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameLedgerRow(
      gameId: serializer.fromJson<String>(json['gameId']),
      entryKey: serializer.fromJson<String>(json['entryKey']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gameId': serializer.toJson<String>(gameId),
      'entryKey': serializer.toJson<String>(entryKey),
      'value': serializer.toJson<String>(value),
    };
  }

  GameLedgerRow copyWith({String? gameId, String? entryKey, String? value}) =>
      GameLedgerRow(
        gameId: gameId ?? this.gameId,
        entryKey: entryKey ?? this.entryKey,
        value: value ?? this.value,
      );
  GameLedgerRow copyWithCompanion(GameLedgerEntriesCompanion data) {
    return GameLedgerRow(
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      entryKey: data.entryKey.present ? data.entryKey.value : this.entryKey,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameLedgerRow(')
          ..write('gameId: $gameId, ')
          ..write('entryKey: $entryKey, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(gameId, entryKey, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameLedgerRow &&
          other.gameId == this.gameId &&
          other.entryKey == this.entryKey &&
          other.value == this.value);
}

class GameLedgerEntriesCompanion extends UpdateCompanion<GameLedgerRow> {
  final Value<String> gameId;
  final Value<String> entryKey;
  final Value<String> value;
  final Value<int> rowid;
  const GameLedgerEntriesCompanion({
    this.gameId = const Value.absent(),
    this.entryKey = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GameLedgerEntriesCompanion.insert({
    required String gameId,
    required String entryKey,
    required String value,
    this.rowid = const Value.absent(),
  }) : gameId = Value(gameId),
       entryKey = Value(entryKey),
       value = Value(value);
  static Insertable<GameLedgerRow> custom({
    Expression<String>? gameId,
    Expression<String>? entryKey,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gameId != null) 'game_id': gameId,
      if (entryKey != null) 'entry_key': entryKey,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GameLedgerEntriesCompanion copyWith({
    Value<String>? gameId,
    Value<String>? entryKey,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return GameLedgerEntriesCompanion(
      gameId: gameId ?? this.gameId,
      entryKey: entryKey ?? this.entryKey,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (entryKey.present) {
      map['entry_key'] = Variable<String>(entryKey.value);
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
    return (StringBuffer('GameLedgerEntriesCompanion(')
          ..write('gameId: $gameId, ')
          ..write('entryKey: $entryKey, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$GameDatabase extends GeneratedDatabase {
  _$GameDatabase(QueryExecutor e) : super(e);
  $GameDatabaseManager get managers => $GameDatabaseManager(this);
  late final $GameProgressEntriesTable gameProgressEntries =
      $GameProgressEntriesTable(this);
  late final $GameLedgerEntriesTable gameLedgerEntries =
      $GameLedgerEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    gameProgressEntries,
    gameLedgerEntries,
  ];
}

typedef $$GameProgressEntriesTableCreateCompanionBuilder =
    GameProgressEntriesCompanion Function({
      required String gameId,
      required String levelId,
      required int revision,
      required String attemptId,
      required String stateJson,
      required String status,
      required int activeTimeMicros,
      required int moves,
      required int freeHintsUsed,
      Value<int> hintsUsed,
      required int updatedAtMicros,
      Value<int> schemaVersion,
      Value<int> rowid,
    });
typedef $$GameProgressEntriesTableUpdateCompanionBuilder =
    GameProgressEntriesCompanion Function({
      Value<String> gameId,
      Value<String> levelId,
      Value<int> revision,
      Value<String> attemptId,
      Value<String> stateJson,
      Value<String> status,
      Value<int> activeTimeMicros,
      Value<int> moves,
      Value<int> freeHintsUsed,
      Value<int> hintsUsed,
      Value<int> updatedAtMicros,
      Value<int> schemaVersion,
      Value<int> rowid,
    });

class $$GameProgressEntriesTableFilterComposer
    extends Composer<_$GameDatabase, $GameProgressEntriesTable> {
  $$GameProgressEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attemptId => $composableBuilder(
    column: $table.attemptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateJson => $composableBuilder(
    column: $table.stateJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeTimeMicros => $composableBuilder(
    column: $table.activeTimeMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get freeHintsUsed => $composableBuilder(
    column: $table.freeHintsUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GameProgressEntriesTableOrderingComposer
    extends Composer<_$GameDatabase, $GameProgressEntriesTable> {
  $$GameProgressEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attemptId => $composableBuilder(
    column: $table.attemptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateJson => $composableBuilder(
    column: $table.stateJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeTimeMicros => $composableBuilder(
    column: $table.activeTimeMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get freeHintsUsed => $composableBuilder(
    column: $table.freeHintsUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GameProgressEntriesTableAnnotationComposer
    extends Composer<_$GameDatabase, $GameProgressEntriesTable> {
  $$GameProgressEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);

  GeneratedColumn<String> get levelId =>
      $composableBuilder(column: $table.levelId, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get attemptId =>
      $composableBuilder(column: $table.attemptId, builder: (column) => column);

  GeneratedColumn<String> get stateJson =>
      $composableBuilder(column: $table.stateJson, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get activeTimeMicros => $composableBuilder(
    column: $table.activeTimeMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get moves =>
      $composableBuilder(column: $table.moves, builder: (column) => column);

  GeneratedColumn<int> get freeHintsUsed => $composableBuilder(
    column: $table.freeHintsUsed,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hintsUsed =>
      $composableBuilder(column: $table.hintsUsed, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );
}

class $$GameProgressEntriesTableTableManager
    extends
        RootTableManager<
          _$GameDatabase,
          $GameProgressEntriesTable,
          GameProgressRow,
          $$GameProgressEntriesTableFilterComposer,
          $$GameProgressEntriesTableOrderingComposer,
          $$GameProgressEntriesTableAnnotationComposer,
          $$GameProgressEntriesTableCreateCompanionBuilder,
          $$GameProgressEntriesTableUpdateCompanionBuilder,
          (
            GameProgressRow,
            BaseReferences<
              _$GameDatabase,
              $GameProgressEntriesTable,
              GameProgressRow
            >,
          ),
          GameProgressRow,
          PrefetchHooks Function()
        > {
  $$GameProgressEntriesTableTableManager(
    _$GameDatabase db,
    $GameProgressEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameProgressEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameProgressEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$GameProgressEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> gameId = const Value.absent(),
                Value<String> levelId = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> attemptId = const Value.absent(),
                Value<String> stateJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> activeTimeMicros = const Value.absent(),
                Value<int> moves = const Value.absent(),
                Value<int> freeHintsUsed = const Value.absent(),
                Value<int> hintsUsed = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameProgressEntriesCompanion(
                gameId: gameId,
                levelId: levelId,
                revision: revision,
                attemptId: attemptId,
                stateJson: stateJson,
                status: status,
                activeTimeMicros: activeTimeMicros,
                moves: moves,
                freeHintsUsed: freeHintsUsed,
                hintsUsed: hintsUsed,
                updatedAtMicros: updatedAtMicros,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gameId,
                required String levelId,
                required int revision,
                required String attemptId,
                required String stateJson,
                required String status,
                required int activeTimeMicros,
                required int moves,
                required int freeHintsUsed,
                Value<int> hintsUsed = const Value.absent(),
                required int updatedAtMicros,
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameProgressEntriesCompanion.insert(
                gameId: gameId,
                levelId: levelId,
                revision: revision,
                attemptId: attemptId,
                stateJson: stateJson,
                status: status,
                activeTimeMicros: activeTimeMicros,
                moves: moves,
                freeHintsUsed: freeHintsUsed,
                hintsUsed: hintsUsed,
                updatedAtMicros: updatedAtMicros,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GameProgressEntriesTable, GameProgressRow>(
                    table,
                  ),
                  BaseReferences<
                    _$GameDatabase,
                    $GameProgressEntriesTable,
                    GameProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GameProgressEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$GameDatabase,
      $GameProgressEntriesTable,
      GameProgressRow,
      $$GameProgressEntriesTableFilterComposer,
      $$GameProgressEntriesTableOrderingComposer,
      $$GameProgressEntriesTableAnnotationComposer,
      $$GameProgressEntriesTableCreateCompanionBuilder,
      $$GameProgressEntriesTableUpdateCompanionBuilder,
      (
        GameProgressRow,
        BaseReferences<
          _$GameDatabase,
          $GameProgressEntriesTable,
          GameProgressRow
        >,
      ),
      GameProgressRow,
      PrefetchHooks Function()
    >;
typedef $$GameLedgerEntriesTableCreateCompanionBuilder =
    GameLedgerEntriesCompanion Function({
      required String gameId,
      required String entryKey,
      required String value,
      Value<int> rowid,
    });
typedef $$GameLedgerEntriesTableUpdateCompanionBuilder =
    GameLedgerEntriesCompanion Function({
      Value<String> gameId,
      Value<String> entryKey,
      Value<String> value,
      Value<int> rowid,
    });

class $$GameLedgerEntriesTableFilterComposer
    extends Composer<_$GameDatabase, $GameLedgerEntriesTable> {
  $$GameLedgerEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryKey => $composableBuilder(
    column: $table.entryKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GameLedgerEntriesTableOrderingComposer
    extends Composer<_$GameDatabase, $GameLedgerEntriesTable> {
  $$GameLedgerEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryKey => $composableBuilder(
    column: $table.entryKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GameLedgerEntriesTableAnnotationComposer
    extends Composer<_$GameDatabase, $GameLedgerEntriesTable> {
  $$GameLedgerEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);

  GeneratedColumn<String> get entryKey =>
      $composableBuilder(column: $table.entryKey, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$GameLedgerEntriesTableTableManager
    extends
        RootTableManager<
          _$GameDatabase,
          $GameLedgerEntriesTable,
          GameLedgerRow,
          $$GameLedgerEntriesTableFilterComposer,
          $$GameLedgerEntriesTableOrderingComposer,
          $$GameLedgerEntriesTableAnnotationComposer,
          $$GameLedgerEntriesTableCreateCompanionBuilder,
          $$GameLedgerEntriesTableUpdateCompanionBuilder,
          (
            GameLedgerRow,
            BaseReferences<
              _$GameDatabase,
              $GameLedgerEntriesTable,
              GameLedgerRow
            >,
          ),
          GameLedgerRow,
          PrefetchHooks Function()
        > {
  $$GameLedgerEntriesTableTableManager(
    _$GameDatabase db,
    $GameLedgerEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameLedgerEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameLedgerEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameLedgerEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> gameId = const Value.absent(),
                Value<String> entryKey = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameLedgerEntriesCompanion(
                gameId: gameId,
                entryKey: entryKey,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gameId,
                required String entryKey,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => GameLedgerEntriesCompanion.insert(
                gameId: gameId,
                entryKey: entryKey,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GameLedgerEntriesTable, GameLedgerRow>(table),
                  BaseReferences<
                    _$GameDatabase,
                    $GameLedgerEntriesTable,
                    GameLedgerRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GameLedgerEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$GameDatabase,
      $GameLedgerEntriesTable,
      GameLedgerRow,
      $$GameLedgerEntriesTableFilterComposer,
      $$GameLedgerEntriesTableOrderingComposer,
      $$GameLedgerEntriesTableAnnotationComposer,
      $$GameLedgerEntriesTableCreateCompanionBuilder,
      $$GameLedgerEntriesTableUpdateCompanionBuilder,
      (
        GameLedgerRow,
        BaseReferences<_$GameDatabase, $GameLedgerEntriesTable, GameLedgerRow>,
      ),
      GameLedgerRow,
      PrefetchHooks Function()
    >;

class $GameDatabaseManager {
  final _$GameDatabase _db;
  $GameDatabaseManager(this._db);
  $$GameProgressEntriesTableTableManager get gameProgressEntries =>
      $$GameProgressEntriesTableTableManager(_db, _db.gameProgressEntries);
  $$GameLedgerEntriesTableTableManager get gameLedgerEntries =>
      $$GameLedgerEntriesTableTableManager(_db, _db.gameLedgerEntries);
}
