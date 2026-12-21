import 'game_config.dart';
import 'game_progress.dart';

enum GameEventType {
  tutorialStart('tutorial_start'),
  tutorialComplete('tutorial_complete'),
  levelStart('level_start'),
  levelResume('level_resume'),
  levelComplete('level_complete'),
  hintUsed('hint_used'),
  adRequested('ad_requested'),
  adShown('ad_shown'),
  adRewarded('ad_rewarded'),
  adFailed('ad_failed'),
  purchaseStarted('purchase_started'),
  purchaseCompleted('purchase_completed'),
  purchaseCancelled('purchase_cancelled'),
  purchaseFailed('purchase_failed'),
  purchaseRestored('purchase_restored');

  const GameEventType(this.eventName);
  final String eventName;
}

final class GameAnalyticsEvent {
  GameAnalyticsEvent(this.type, Map<String, Object> parameters)
    : parameters = Map.unmodifiable(parameters);
  final GameEventType type;
  final Map<String, Object> parameters;
}

abstract interface class AnalyticsDriver {
  Future<void> report(GameAnalyticsEvent event);
}

final class GameAnalytics {
  GameAnalytics({
    required this.config,
    required this.appVersion,
    required AnalyticsDriver driver,
  }) : _driver = driver;

  final GameConfig config;
  final String appVersion;
  final AnalyticsDriver _driver;
  Future<void> _tail = Future.value();

  /// Only the specified event metadata is sent, never the serialized game state.
  Future<void> track(GameEventType type, {GameProgress? progress}) async {
    if (!config.isEnabled(GameFeature.analytics)) return;
    if (progress != null && progress.key.gameId != config.gameId) return;
    final parameters = <String, Object>{
      'game_id': config.gameId,
      'app_version': appVersion,
      if (progress != null) ...{
        'level_id': progress.key.levelId,
        'attempt_id': progress.attemptId,
        if (type == GameEventType.levelComplete) ...{
          'duration_sec': progress.activeTime.inSeconds,
          'moves': progress.moves,
          'hints': progress.hintsUsed,
        },
      },
    };
    final event = GameAnalyticsEvent(type, parameters);
    final result = _tail.then((_) async {
      try {
        await _driver.report(event).timeout(const Duration(seconds: 5));
      } catch (_) {
        // Analytics is best-effort and must not interrupt gameplay.
      }
    });
    _tail = result;
    await result;
  }
}
