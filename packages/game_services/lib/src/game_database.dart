import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:game_core/game_core.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'game_database.g.dart';

@DataClassName('GameProgressRow')
class GameProgressEntries extends Table {
  TextColumn get gameId => text()();
  TextColumn get levelId => text()();
  IntColumn get revision => integer()();
  TextColumn get attemptId => text()();
  TextColumn get stateJson => text()();
  TextColumn get status => text()();
  IntColumn get activeTimeMicros => integer()();
  IntColumn get moves => integer()();
  IntColumn get freeHintsUsed => integer()();
  IntColumn get hintsUsed => integer().withDefault(const Constant(0))();
  IntColumn get updatedAtMicros => integer()();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {gameId, levelId, revision};
}

@DataClassName('GameLedgerRow')
class GameLedgerEntries extends Table {
  TextColumn get gameId => text()();
  TextColumn get entryKey => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {gameId, entryKey};
}

@DriftDatabase(tables: [GameProgressEntries, GameLedgerEntries])
class GameDatabase extends _$GameDatabase {
  GameDatabase(super.executor);

  /// Keeps SQLite in the application's private storage and off the UI isolate.
  factory GameDatabase.open({Directory? directory}) => GameDatabase(
    LazyDatabase(() async {
      final storageDirectory =
          directory ?? await getApplicationSupportDirectory();
      await storageDirectory.create(recursive: true);
      return NativeDatabase.createInBackground(
        File(p.join(storageDirectory.path, 'gamecore.sqlite')),
        setup: (database) {
          database.execute('PRAGMA busy_timeout = 5000');
          database.execute('PRAGMA journal_mode = WAL');
          database.execute('PRAGMA synchronous = FULL');
        },
      );
    }),
  );

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _createResumeIndex();
    },
    onUpgrade: (migrator, from, to) async {
      await transaction(() async {
        if (from < 2) {
          await migrator.addColumn(
            gameProgressEntries,
            gameProgressEntries.schemaVersion,
          );
          await _createResumeIndex();
        }
        if (from < 3) {
          await migrator.addColumn(
            gameProgressEntries,
            gameProgressEntries.hintsUsed,
          );
          await customStatement(
            'UPDATE game_progress_entries SET hints_used = free_hints_used',
          );
          await migrator.createTable(gameLedgerEntries);
          await _migrateFreeHints();
        }
      });
    },
  );

  Future<void> _createResumeIndex() => customStatement(
    'CREATE INDEX IF NOT EXISTS game_progress_resume '
    'ON game_progress_entries (game_id, status, updated_at_micros DESC)',
  );

  Future<void> _migrateFreeHints() async {
    final rows = await customSelect(
      'SELECT game_id, level_id, revision, attempt_id FROM game_progress_entries '
      'WHERE free_hints_used > 0',
    ).get();
    for (final row in rows) {
      final gameId = row.data['game_id'];
      final levelId = row.data['level_id'];
      final revision = row.data['revision'];
      final attemptId = row.data['attempt_id'];
      if (gameId is! String ||
          !GameConfig.isValidGameId(gameId) ||
          levelId is! String ||
          levelId.trim().isEmpty ||
          revision is! int ||
          revision < 0 ||
          attemptId is! String ||
          attemptId.trim().isEmpty) {
        continue;
      }
      final key = GameProgressKey(
        gameId: gameId,
        levelId: levelId,
        revision: revision,
      );
      await customStatement(
        'INSERT OR IGNORE INTO game_ledger_entries (game_id, entry_key, value) VALUES (?, ?, ?)',
        [gameId, GameHints.freeHintKey(key), attemptId],
      );
    }
  }
}
