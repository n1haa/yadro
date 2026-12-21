import 'game_progress.dart';

abstract interface class GameProgressStore {
  /// A corrupt record raises [CorruptGameProgressException].
  Future<GameProgress?> load(GameProgressKey key);

  /// Returns the newest readable unfinished game, or null when none exists.
  Future<GameProgress?> latestInProgress(String gameId);

  /// Completed saves can be reconciled with the victory ledger after restart.
  Future<List<GameProgress>> completed(String gameId);

  /// Atomically replaces the checkpoint identified by [GameProgress.key].
  Future<void> save(GameProgress progress);
}

final class CorruptGameProgressException implements Exception {
  const CorruptGameProgressException({
    required this.record,
    required this.cause,
  });

  final String record;
  final Object cause;

  @override
  String toString() => 'Invalid saved game: $record';
}
