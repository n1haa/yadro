import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_core/game_core.dart';
import 'package:game_services/game_services.dart';
import 'package:sqlite3/sqlite3.dart';

GameProgress progress({
  String gameId = 'nonogram',
  String levelId = 'level-1',
  int revision = 1,
  int moves = 3,
  int schemaVersion = 2,
  GameProgressStatus status = GameProgressStatus.inProgress,
  int timestamp = 0,
}) => GameProgress(
  key: GameProgressKey(gameId: gameId, levelId: levelId, revision: revision),
  attemptId: 'attempt-$gameId-$levelId-$revision',
  stateJson: '{"cells":[0,1,2],"moves":$moves}',
  status: status,
  moves: moves,
  schemaVersion: schemaVersion,
  freeHintsUsed: 1,
  activeTime: const Duration(seconds: 23, milliseconds: 475),
  updatedAt: DateTime.utc(2026, 12, 21).add(Duration(microseconds: timestamp)),
);

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('gamecore-sqlite-');
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  test(
    'all metrics and the last checkpoint survive closing the database',
    () async {
      final file = File('${directory.path}/gamecore.sqlite');
      final initial = progress();
      final firstDb = GameDatabase.open(directory: directory);
      final original = DriftGameProgressStore(firstDb);
      try {
        await original.save(initial);
        await original.save(
          initial.copyWith(moves: 9, stateJson: '{"cells":[1,2,0]}'),
        );
      } finally {
        await firstDb.close();
      }

      expect(await file.exists(), isTrue);
      final reopenedDb = GameDatabase.open(directory: directory);
      addTearDown(reopenedDb.close);
      final reopened = DriftGameProgressStore(reopenedDb);
      final restored = (await reopened.load(initial.key))!;
      expect(restored.key, initial.key);
      expect(restored.attemptId, initial.attemptId);
      expect(restored.state['cells'], [1, 2, 0]);
      expect(restored.moves, 9);
      expect(restored.activeTime, initial.activeTime);
      expect(restored.freeHintsUsed, 1);
      expect(restored.hintsUsed, 1);
      expect(restored.schemaVersion, 2);
      expect(restored.updatedAt, initial.updatedAt);
      expect(restored.status, GameProgressStatus.inProgress);
      final rows = await reopenedDb
          .select(reopenedDb.gameProgressEntries)
          .get();
      expect(rows, hasLength(1));
    },
  );

  test(
    'keys isolate games, levels and revisions; resume skips completed games',
    () async {
      final database = GameDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final store = DriftGameProgressStore(database);
      final first = progress(moves: 1, timestamp: 1);
      final otherGame = progress(gameId: 'other', moves: 2, timestamp: 5);
      final otherLevel = progress(levelId: 'level-2', moves: 3, timestamp: 2);
      final otherRevision = progress(revision: 2, moves: 4, timestamp: 3);
      final completed = progress(
        levelId: 'level-3',
        moves: 5,
        timestamp: 4,
        status: GameProgressStatus.completed,
      );
      for (final record in [
        first,
        otherGame,
        otherLevel,
        otherRevision,
        completed,
      ]) {
        await store.save(record);
      }
      expect((await store.load(first.key))!.moves, 1);
      expect((await store.load(otherGame.key))!.moves, 2);
      expect((await store.load(otherLevel.key))!.moves, 3);
      expect((await store.load(otherRevision.key))!.moves, 4);
      expect(
        (await store.load(completed.key))!.status,
        GameProgressStatus.completed,
      );
      expect(
        (await store.latestInProgress('nonogram'))!.key,
        otherRevision.key,
      );
      expect((await store.latestInProgress('other'))!.key, otherGame.key);
      expect(await store.latestInProgress('unknown'), isNull);
    },
  );

  test(
    'corrupt rows are isolated and healthy saves remain available',
    () async {
      final database = GameDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final errors = <CorruptGameProgressException>[];
      final store = DriftGameProgressStore(database, onCorruptSave: errors.add);
      final healthy = progress(timestamp: 1);
      final corrupt = progress(levelId: 'broken', timestamp: 2);
      final badColumn = progress(levelId: 'wrong-type', timestamp: 3);
      final otherGame = progress(gameId: 'other', timestamp: 4);
      for (final record in [healthy, corrupt, badColumn, otherGame]) {
        await store.save(record);
      }
      await database.customStatement(
        'UPDATE game_progress_entries SET state_json = ? WHERE level_id = ?',
        ['{invalid', 'broken'],
      );
      await database.customStatement(
        'UPDATE game_progress_entries SET moves = ? WHERE level_id = ?',
        ['invalid', 'wrong-type'],
      );
      await expectLater(
        store.load(corrupt.key),
        throwsA(isA<CorruptGameProgressException>()),
      );
      await expectLater(
        store.load(badColumn.key),
        throwsA(isA<CorruptGameProgressException>()),
      );
      expect((await store.latestInProgress('nonogram'))!.key, healthy.key);
      expect(errors, hasLength(2));
      expect((await store.load(otherGame.key))!.moves, otherGame.moves);
      final count = await database
          .customSelect('SELECT COUNT(*) AS count FROM game_progress_entries')
          .getSingle();
      expect(count.read<int>('count'), 4);
    },
  );

  test(
    'a copy of a schema-1 database migrates with all original progress',
    () async {
      final legacyFile = File('${directory.path}/legacy.sqlite');
      final legacy = sqlite3.open(legacyFile.path);
      legacy.execute('''
      CREATE TABLE game_progress_entries (
        game_id TEXT NOT NULL,
        level_id TEXT NOT NULL,
        revision INTEGER NOT NULL,
        attempt_id TEXT NOT NULL,
        state_json TEXT NOT NULL,
        status TEXT NOT NULL,
        active_time_micros INTEGER NOT NULL,
        moves INTEGER NOT NULL,
        free_hints_used INTEGER NOT NULL,
        updated_at_micros INTEGER NOT NULL,
        PRIMARY KEY (game_id, level_id, revision)
      )
    ''');
      legacy.execute(
        'INSERT INTO game_progress_entries VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          'nonogram',
          'old',
          1,
          'old-attempt',
          '{"cells":[1,0]}',
          'inProgress',
          12500000,
          7,
          1,
          1700000000000000,
        ],
      );
      legacy.execute('PRAGMA user_version = 1');
      legacy.close();

      final copy = await legacyFile.copy('${directory.path}/migrated.sqlite');
      final database = GameDatabase(NativeDatabase(copy));
      var databaseClosed = false;
      addTearDown(() async {
        if (!databaseClosed) await database.close();
      });
      final store = DriftGameProgressStore(database);
      final key = GameProgressKey(
        gameId: 'nonogram',
        levelId: 'old',
        revision: 1,
      );
      final restored = (await store.load(key))!;
      expect(restored.attemptId, 'old-attempt');
      expect(restored.state['cells'], [1, 0]);
      expect(restored.schemaVersion, 1);
      expect(restored.moves, 7);
      expect(restored.activeTime, const Duration(milliseconds: 12500));
      expect(restored.freeHintsUsed, 1);
      expect(restored.hintsUsed, 1);
      final schema = await database
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(schema.read<int>('user_version'), 3);
      final index = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE name = 'game_progress_resume'",
          )
          .getSingleOrNull();
      expect(index, isNotNull);
      await store.save(restored.copyWith(moves: 8));
      expect((await store.load(key))!.moves, 8);
      await database.close();
      databaseClosed = true;

      final unchanged = sqlite3.open(legacyFile.path);
      try {
        expect(
          unchanged.select('PRAGMA user_version').single['user_version'],
          1,
        );
      } finally {
        unchanged.close();
      }

      final v2File = await legacyFile.copy('${directory.path}/v2.sqlite');
      final v2 = sqlite3.open(v2File.path);
      v2.execute(
        'ALTER TABLE game_progress_entries ADD COLUMN schema_version INTEGER NOT NULL DEFAULT 1',
      );
      v2.execute('UPDATE game_progress_entries SET schema_version = 4');
      v2.execute('PRAGMA user_version = 2');
      v2.close();
      final upgraded = GameDatabase(NativeDatabase(v2File));
      addTearDown(upgraded.close);
      final v2Restored = (await DriftGameProgressStore(upgraded).load(key))!;
      expect(v2Restored.schemaVersion, 4);
      expect(v2Restored.hintsUsed, 1);
      expect(
        await DriftGameLedger(
          upgraded,
        ).transaction('nonogram', (tx) => tx.read(GameHints.freeHintKey(key))),
        'old-attempt',
      );
      expect(
        await DriftGameLedger(
          upgraded,
        ).transaction('nonogram', (tx) => tx.putOnce('test', '1')),
        isTrue,
      );
    },
  );
}
