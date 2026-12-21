import 'package:game_core/game_core.dart';

final class MemoryGameProgressStore implements GameProgressStore {
  final Map<GameProgressKey, GameProgress> _records = {};

  @override
  Future<GameProgress?> load(GameProgressKey key) async => _records[key];

  @override
  Future<GameProgress?> latestInProgress(String gameId) async {
    final matches =
        _records.values
            .where(
              (record) =>
                  record.key.gameId == gameId &&
                  record.status == GameProgressStatus.inProgress,
            )
            .toList()
          ..sort((a, b) {
            final byTime = b.updatedAt.compareTo(a.updatedAt);
            if (byTime != 0) return byTime;
            final byLevel = a.key.levelId.compareTo(b.key.levelId);
            if (byLevel != 0) return byLevel;
            return b.key.revision.compareTo(a.key.revision);
          });
    return matches.firstOrNull;
  }

  @override
  Future<void> save(GameProgress progress) async {
    _records[progress.key] = progress;
  }

  @override
  Future<List<GameProgress>> completed(String gameId) async => _records.values
      .where(
        (record) =>
            record.key.gameId == gameId &&
            record.status == GameProgressStatus.completed,
      )
      .toList();
}
