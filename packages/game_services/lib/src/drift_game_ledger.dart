import 'package:drift/drift.dart';
import 'package:game_core/game_core.dart';

import 'game_database.dart';

final class DriftGameLedger implements GameLedger {
  DriftGameLedger(this.database);
  final GameDatabase database;

  @override
  Future<T> transaction<T>(
    String gameId,
    Future<T> Function(GameLedgerTransaction entries) action,
  ) => database.transaction(
    () => action(_DriftLedgerTransaction(database, gameId)),
  );
}

class _DriftLedgerTransaction implements GameLedgerTransaction {
  _DriftLedgerTransaction(this.db, this.gameId);
  final GameDatabase db;
  final String gameId;

  @override
  Future<String?> read(String key) async {
    final table = db.gameLedgerEntries;
    final row =
        await (db.select(table)..where(
              (row) => row.gameId.equals(gameId) & row.entryKey.equals(key),
            ))
            .getSingleOrNull();
    return row?.value;
  }

  @override
  Future<bool> putOnce(String key, String value) async {
    final changes = await db.customUpdate(
      'INSERT OR IGNORE INTO game_ledger_entries (game_id, entry_key, value) VALUES (?, ?, ?)',
      variables: [
        Variable.withString(gameId),
        Variable.withString(key),
        Variable.withString(value),
      ],
      updates: {db.gameLedgerEntries},
      updateKind: UpdateKind.insert,
    );
    return changes == 1;
  }

  @override
  Future<void> put(String key, String value) async {
    await db
        .into(db.gameLedgerEntries)
        .insertOnConflictUpdate(
          GameLedgerEntriesCompanion.insert(
            gameId: gameId,
            entryKey: key,
            value: value,
          ),
        );
  }

  @override
  Future<int> countPrefix(String prefix) async {
    final row = await db
        .customSelect(
          'SELECT COUNT(*) AS count FROM game_ledger_entries '
          'WHERE game_id = ? AND substr(entry_key, 1, length(?)) = ?',
          variables: [
            Variable.withString(gameId),
            Variable.withString(prefix),
            Variable.withString(prefix),
          ],
          readsFrom: {db.gameLedgerEntries},
        )
        .getSingle();
    return row.read<int>('count');
  }
}
