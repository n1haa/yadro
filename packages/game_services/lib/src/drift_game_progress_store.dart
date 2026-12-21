import 'package:drift/drift.dart';
import 'package:game_core/game_core.dart';

import 'game_database.dart';

final class DriftGameProgressStore implements GameProgressStore {
  DriftGameProgressStore(this._database, {this.onCorruptSave});

  final GameDatabase _database;
  final void Function(CorruptGameProgressException error)? onCorruptSave;

  @override
  Future<void> save(GameProgress progress) async {
    await _database
        .into(_database.gameProgressEntries)
        .insertOnConflictUpdate(
          GameProgressEntriesCompanion.insert(
            gameId: progress.key.gameId,
            levelId: progress.key.levelId,
            revision: progress.key.revision,
            attemptId: progress.attemptId,
            stateJson: progress.stateJson,
            status: progress.status.name,
            activeTimeMicros: progress.activeTime.inMicroseconds,
            moves: progress.moves,
            freeHintsUsed: progress.freeHintsUsed,
            hintsUsed: Value(progress.hintsUsed),
            updatedAtMicros: progress.updatedAt.microsecondsSinceEpoch,
            schemaVersion: Value(progress.schemaVersion),
          ),
        );
  }

  @override
  Future<GameProgress?> load(GameProgressKey key) async {
    final row = await _database
        .customSelect(
          'SELECT * FROM game_progress_entries '
          'WHERE game_id = ? AND level_id = ? AND revision = ?',
          variables: [
            Variable.withString(key.gameId),
            Variable.withString(key.levelId),
            Variable.withInt(key.revision),
          ],
          readsFrom: {_database.gameProgressEntries},
        )
        .getSingleOrNull();
    return row == null ? null : _decode(row.data);
  }

  @override
  Future<GameProgress?> latestInProgress(String gameId) async {
    final rows = await _database
        .customSelect(
          'SELECT * FROM game_progress_entries '
          'WHERE game_id = ? AND status = ? '
          'ORDER BY updated_at_micros DESC, level_id, revision DESC',
          variables: [
            Variable.withString(gameId),
            Variable.withString(GameProgressStatus.inProgress.name),
          ],
          readsFrom: {_database.gameProgressEntries},
        )
        .get();
    for (final row in rows) {
      try {
        return _decode(row.data);
      } on CorruptGameProgressException catch (error) {
        onCorruptSave?.call(error);
      }
    }
    return null;
  }

  @override
  Future<List<GameProgress>> completed(String gameId) async {
    final rows = await _database
        .customSelect(
          'SELECT * FROM game_progress_entries WHERE game_id = ? AND status = ?',
          variables: [
            Variable.withString(gameId),
            Variable.withString(GameProgressStatus.completed.name),
          ],
          readsFrom: {_database.gameProgressEntries},
        )
        .get();
    final result = <GameProgress>[];
    for (final row in rows) {
      try {
        result.add(_decode(row.data));
      } on CorruptGameProgressException catch (error) {
        onCorruptSave?.call(error);
      }
    }
    return result;
  }

  // Decode each row independently so an invalid record cannot hide other saves.
  GameProgress _decode(Map<String, Object?> values) {
    try {
      return GameProgress(
        key: GameProgressKey(
          gameId: values['game_id'] as String,
          levelId: values['level_id'] as String,
          revision: values['revision'] as int,
        ),
        attemptId: values['attempt_id'] as String,
        stateJson: values['state_json'] as String,
        status: GameProgressStatus.values.byName(values['status'] as String),
        schemaVersion: values['schema_version'] as int,
        activeTime: Duration(microseconds: values['active_time_micros'] as int),
        moves: values['moves'] as int,
        freeHintsUsed: values['free_hints_used'] as int,
        hintsUsed: values['hints_used'] as int,
        updatedAt: DateTime.fromMicrosecondsSinceEpoch(
          values['updated_at_micros'] as int,
          isUtc: true,
        ),
      );
    } on FormatException catch (error) {
      throw _corrupt(values, error);
    } on ArgumentError catch (error) {
      throw _corrupt(values, error);
    } on TypeError catch (error) {
      throw _corrupt(values, error);
    }
  }

  CorruptGameProgressException _corrupt(
    Map<String, Object?> values,
    Object error,
  ) => CorruptGameProgressException(
    record: "${values['game_id']}/${values['level_id']}/${values['revision']}",
    cause: error,
  );
}
