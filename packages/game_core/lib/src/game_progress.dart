import 'dart:convert';
import 'dart:math' as math;

import 'game_config.dart';

enum GameProgressStatus { inProgress, completed }

/// A separate save for each game, level and content revision.
final class GameProgressKey {
  GameProgressKey({
    required this.gameId,
    required this.levelId,
    required this.revision,
  }) {
    if (!GameConfig.isValidGameId(gameId)) {
      throw ArgumentError.value(gameId, 'gameId', 'Invalid game identifier');
    }
    if (levelId.trim().isEmpty) {
      throw ArgumentError.value(levelId, 'levelId', 'Level ID is required');
    }
    if (revision < 0) {
      throw ArgumentError.value(revision, 'revision', 'Must be non-negative');
    }
  }

  final String gameId;
  final String levelId;
  final int revision;

  @override
  bool operator ==(Object other) =>
      other is GameProgressKey &&
      other.gameId == gameId &&
      other.levelId == levelId &&
      other.revision == revision;

  @override
  int get hashCode => Object.hash(gameId, levelId, revision);

  @override
  String toString() => '$gameId/$levelId/$revision';
}

/// A complete immutable checkpoint. The host game defines its JSON payload.
final class GameProgress {
  GameProgress({
    required this.key,
    required this.attemptId,
    required this.stateJson,
    required DateTime updatedAt,
    this.status = GameProgressStatus.inProgress,
    this.schemaVersion = 1,
    this.activeTime = Duration.zero,
    this.moves = 0,
    this.freeHintsUsed = 0,
    int? hintsUsed,
  }) : hintsUsed = hintsUsed ?? freeHintsUsed,
       updatedAt = updatedAt.toUtc() {
    if (attemptId.trim().isEmpty) {
      throw ArgumentError.value(
        attemptId,
        'attemptId',
        'Attempt ID is required',
      );
    }
    if (schemaVersion < 1) {
      throw ArgumentError.value(
        schemaVersion,
        'schemaVersion',
        'Must be positive',
      );
    }
    if (activeTime.isNegative ||
        moves < 0 ||
        freeHintsUsed < 0 ||
        this.hintsUsed < freeHintsUsed) {
      throw ArgumentError('Progress metrics must be non-negative');
    }
    if (jsonDecode(stateJson) is! Map<String, Object?>) {
      throw const FormatException('Game state must be a JSON object');
    }
  }

  final GameProgressKey key;
  final String attemptId;
  final String stateJson;
  final GameProgressStatus status;

  /// Version of the host game's payload, independent of the SQLite schema.
  final int schemaVersion;
  final Duration activeTime;
  final int moves;
  final int freeHintsUsed;
  final int hintsUsed;
  final DateTime updatedAt;

  Map<String, Object?> get state =>
      Map<String, Object?>.from(jsonDecode(stateJson) as Map<String, Object?>);

  GameProgress copyWith({
    String? stateJson,
    GameProgressStatus? status,
    int? schemaVersion,
    Duration? activeTime,
    int? moves,
    int? freeHintsUsed,
    int? hintsUsed,
    DateTime? updatedAt,
  }) => GameProgress(
    key: key,
    attemptId: attemptId,
    stateJson: stateJson ?? this.stateJson,
    status: status ?? this.status,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    activeTime: activeTime ?? this.activeTime,
    moves: moves ?? this.moves,
    freeHintsUsed: freeHintsUsed ?? this.freeHintsUsed,
    hintsUsed: hintsUsed ?? math.max(this.hintsUsed, freeHintsUsed ?? 0),
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
