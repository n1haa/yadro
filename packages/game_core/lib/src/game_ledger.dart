/// A persistent ledger scoped by game identifier.
abstract interface class GameLedger {
  Future<T> transaction<T>(
    String gameId,
    Future<T> Function(GameLedgerTransaction entries) action,
  );
}

abstract interface class GameLedgerTransaction {
  Future<String?> read(String key);
  Future<bool> putOnce(String key, String value);
  Future<void> put(String key, String value);
  Future<int> countPrefix(String prefix);
}
