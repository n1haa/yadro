import 'dart:async';

import 'game_analytics.dart';
import 'game_config.dart';
import 'game_ledger.dart';
import 'game_progress.dart';

enum RewardedAdEnd { closed, unavailable, failed }

enum RewardedAdResult { rewarded, closed, unavailable, failed, busy }

enum HintSource { free, rewarded }

enum HintResult { applied, unavailable, failed, busy }

abstract interface class RewardedAdDriver {
  /// Completes after the ad closes or fails. Callbacks are emitted before completion.
  Future<RewardedAdEnd> show({
    required String unitId,
    required void Function() onShown,
    required void Function() onRewarded,
  });
}

final class GameRewardedAds {
  GameRewardedAds(this.config, this.driver, {this.analytics});
  final GameConfig config;
  final RewardedAdDriver driver;
  final GameAnalytics? analytics;
  bool _busy = false;

  Future<RewardedAdResult> showForReward(
    Future<void> Function() grant, {
    GameProgress? progress,
  }) async {
    if (_busy) return RewardedAdResult.busy;
    if (!config.isEnabled(GameFeature.rewardedAds))
      return RewardedAdResult.unavailable;
    _busy = true;
    var active = true;
    var shown = false;
    Future<bool>? reward;
    _event(GameEventType.adRequested, progress);
    try {
      RewardedAdEnd end;
      try {
        end = await driver.show(
          unitId: config.integrationIds[GameFeature.rewardedAds]!,
          onShown: () {
            if (!active || shown) return;
            shown = true;
            _event(GameEventType.adShown, progress);
          },
          onRewarded: () {
            if (!active || reward != null) return;
            _event(GameEventType.adRewarded, progress);
            reward = Future<void>.sync(
              grant,
            ).then((_) => true, onError: (Object _, StackTrace _) => false);
          },
        );
      } catch (_) {
        end = RewardedAdEnd.failed;
      }
      active = false;
      if (reward != null) {
        return await reward!
            ? RewardedAdResult.rewarded
            : RewardedAdResult.failed;
      }
      if (end != RewardedAdEnd.closed) _event(GameEventType.adFailed, progress);
      return switch (end) {
        RewardedAdEnd.closed => RewardedAdResult.closed,
        RewardedAdEnd.unavailable => RewardedAdResult.unavailable,
        RewardedAdEnd.failed => RewardedAdResult.failed,
      };
    } finally {
      active = false;
      _busy = false;
    }
  }

  void _event(GameEventType type, GameProgress? progress) {
    final tracker = analytics;
    if (tracker != null) unawaited(tracker.track(type, progress: progress));
  }
}

/// Supplies a checkpoint containing the updated hint counts to the game.
/// The game applies its own hint logic and saves that checkpoint with its state.
final class GameHints {
  GameHints(this.ads, {required this.ledger, this.analytics});
  final GameRewardedAds ads;
  final GameLedger ledger;
  final GameAnalytics? analytics;
  bool _busy = false;

  static String freeHintKey(GameProgressKey key) =>
      'hint/free/${Uri.encodeComponent(key.levelId)}/${key.revision}';

  bool _eligible(GameProgress progress) =>
      progress.key.gameId == ads.config.gameId &&
      progress.status == GameProgressStatus.inProgress;

  Future<bool> canUseFree(GameProgress progress) async {
    if (!_eligible(progress) || progress.freeHintsUsed != 0) return false;
    try {
      return await ledger.transaction(progress.key.gameId, (tx) async {
        final owner = await tx.read(freeHintKey(progress.key));
        return owner == null || owner == progress.attemptId;
      });
    } catch (_) {
      return false;
    }
  }

  Future<bool> _claimFree(
    GameProgress progress,
  ) => ledger.transaction(progress.key.gameId, (tx) async {
    final key = freeHintKey(progress.key);
    if (progress.freeHintsUsed > 0) {
      await tx.putOnce(key, progress.attemptId);
      return false;
    }
    if (await tx.putOnce(key, progress.attemptId)) return true;
    // The same attempt may retry an interrupted write without losing its free hint.
    return await tx.read(key) == progress.attemptId;
  });

  Future<HintResult> request(
    GameProgress progress,
    Future<void> Function(GameProgress checkpoint, HintSource source) apply,
  ) async {
    if (_busy) return HintResult.busy;
    if (!_eligible(progress)) return HintResult.unavailable;
    _busy = true;
    Future<void> grant(HintSource source) async {
      final checkpoint = progress.copyWith(
        freeHintsUsed:
            progress.freeHintsUsed + (source == HintSource.free ? 1 : 0),
        hintsUsed: progress.hintsUsed + 1,
        updatedAt: DateTime.now(),
      );
      await apply(checkpoint, source);
      final tracker = analytics;
      if (tracker != null)
        unawaited(tracker.track(GameEventType.hintUsed, progress: checkpoint));
    }

    try {
      if (await _claimFree(progress)) {
        await grant(HintSource.free);
        return HintResult.applied;
      }
      final result = await ads.showForReward(
        () => grant(HintSource.rewarded),
        progress: progress,
      );
      return switch (result) {
        RewardedAdResult.rewarded => HintResult.applied,
        RewardedAdResult.failed => HintResult.failed,
        RewardedAdResult.busy => HintResult.busy,
        _ => HintResult.unavailable,
      };
    } catch (_) {
      return HintResult.failed;
    } finally {
      _busy = false;
    }
  }
}
