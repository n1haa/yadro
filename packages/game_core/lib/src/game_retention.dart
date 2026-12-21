import 'dart:async';

import 'game_analytics.dart';
import 'game_config.dart';
import 'game_ledger.dart';
import 'game_progress.dart';
import 'game_progress_store.dart';

enum GameAchievement { firstVictory, tenLevels }

final class DailyTask {
  const DailyTask(this.date, this.levelId, {required this.rewardClaimed});
  final String date;
  final String levelId;
  final bool rewardClaimed;
}

final class VictoryResult {
  const VictoryResult({
    required this.firstRegistration,
    required this.wins,
    required this.distinctLevels,
    required this.achievements,
    required this.dailyReward,
  });
  final bool firstRegistration;
  final int wins;
  final int distinctLevels;
  final Set<GameAchievement> achievements;
  final bool dailyReward;
}

final class RetentionStatus {
  const RetentionStatus(this.wins, this.distinctLevels, this.achievements);
  final int wins;
  final int distinctLevels;
  final Set<GameAchievement> achievements;
}

String localDateKey(DateTime date) {
  final local = date.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}

final class GameRetention {
  GameRetention(
    this.config,
    this.ledger, {
    DateTime Function()? clock,
    this.analytics,
  }) : _clock = clock ?? DateTime.now;

  final GameConfig config;
  final GameLedger ledger;
  final GameAnalytics? analytics;
  final DateTime Function() _clock;

  static const _attemptPrefix = 'win/attempt/';
  static const _levelPrefix = 'win/level/';
  static String _achievementKey(GameAchievement value) =>
      'achievement/${value.name}';

  Future<DailyTask?> dailyTask(Iterable<String> availableLevels) async {
    if (!config.isEnabled(GameFeature.dailyTasks)) return null;
    final levels =
        availableLevels.where((level) => level.isNotEmpty).toSet().toList()
          ..sort();
    if (levels.isEmpty) return null;
    final local = _clock().toLocal();
    final date = localDateKey(local);
    final day = DateTime.utc(
      local.year,
      local.month,
      local.day,
    ).difference(DateTime.utc(1970)).inDays;
    return ledger.transaction(config.gameId, (entries) async {
      final key = 'daily/level/$date';
      await entries.putOnce(key, levels[day % levels.length]);
      return DailyTask(
        date,
        (await entries.read(key))!,
        rewardClaimed: await entries.read('daily/reward/$date') != null,
      );
    });
  }

  Future<VictoryResult> recordVictory(GameProgress progress) async {
    if (progress.key.gameId != config.gameId ||
        progress.status != GameProgressStatus.completed) {
      throw ArgumentError(
        'Expected a completed game belonging to this configuration',
      );
    }
    final date = localDateKey(progress.updatedAt);
    final result = await ledger.transaction(config.gameId, (entries) async {
      final first = await entries.putOnce(
        '$_attemptPrefix${Uri.encodeComponent(progress.attemptId)}',
        progress.key.levelId,
      );
      if (first) {
        await entries.putOnce(
          '$_levelPrefix${Uri.encodeComponent(progress.key.levelId)}',
          progress.attemptId,
        );
      }
      final wins = await entries.countPrefix(_attemptPrefix);
      final levels = await entries.countPrefix(_levelPrefix);
      final awards = <GameAchievement>{};
      if (first && config.isEnabled(GameFeature.achievements)) {
        if (wins >= 1 &&
            await entries.putOnce(
              _achievementKey(GameAchievement.firstVictory),
              '1',
            )) {
          awards.add(GameAchievement.firstVictory);
        }
        if (levels >= 10 &&
            await entries.putOnce(
              _achievementKey(GameAchievement.tenLevels),
              '1',
            )) {
          awards.add(GameAchievement.tenLevels);
        }
      }
      final daily =
          first &&
          config.isEnabled(GameFeature.dailyTasks) &&
          await entries.read('daily/level/$date') == progress.key.levelId &&
          await entries.putOnce('daily/reward/$date', progress.attemptId);
      return VictoryResult(
        firstRegistration: first,
        wins: wins,
        distinctLevels: levels,
        achievements: Set.unmodifiable(awards),
        dailyReward: daily,
      );
    });
    final tracker = analytics;
    if (result.firstRegistration && tracker != null) {
      unawaited(tracker.track(GameEventType.levelComplete, progress: progress));
    }
    return result;
  }

  /// Recovers victories saved before an interrupted ledger update.
  Future<void> reconcile(GameProgressStore store) async {
    for (final progress in await store.completed(config.gameId)) {
      await recordVictory(progress);
    }
  }

  Future<RetentionStatus> status() =>
      ledger.transaction(config.gameId, (entries) async {
        final awards = <GameAchievement>{};
        for (final achievement in GameAchievement.values) {
          if (await entries.read(_achievementKey(achievement)) != null) {
            awards.add(achievement);
          }
        }
        return RetentionStatus(
          await entries.countPrefix(_attemptPrefix),
          await entries.countPrefix(_levelPrefix),
          Set.unmodifiable(awards),
        );
      });
}

abstract interface class ReviewDriver {
  Future<bool> prepare();
  Future<void> show();
}

/// The request is marked before launching the native UI to prevent repeat prompts.
final class GameReviews {
  GameReviews(this.config, this.ledger, this.driver);
  final GameConfig config;
  final GameLedger ledger;
  final ReviewDriver driver;
  bool _busy = false;

  Future<bool> maybeRequest() async {
    if (_busy || !config.isEnabled(GameFeature.reviews)) return false;
    _busy = true;
    try {
      final eligible = await ledger.transaction(
        config.gameId,
        (entries) async =>
            await entries.countPrefix('win/attempt/') >= 3 &&
            await entries.read('review/requested') == null,
      );
      if (!eligible || !await driver.prepare()) return false;
      final claimed = await ledger.transaction(
        config.gameId,
        (entries) => entries.putOnce('review/requested', '1'),
      );
      if (!claimed) return false;
      await driver.show();
      return true;
    } catch (_) {
      return false;
    } finally {
      _busy = false;
    }
  }
}
