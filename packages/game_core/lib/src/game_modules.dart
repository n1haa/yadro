import 'game_ads.dart';
import 'game_analytics.dart';
import 'game_audio.dart';
import 'game_payments.dart';
import 'game_reminders.dart';
import 'game_retention.dart';

/// Optional services assembled independently by each host application.
final class GameModules {
  const GameModules({
    this.audio,
    this.analytics,
    this.hints,
    this.payments,
    this.retention,
    this.reviews,
    this.reminders,
  });
  final GameAudio? audio;
  final GameAnalytics? analytics;
  final GameHints? hints;
  final GamePayments? payments;
  final GameRetention? retention;
  final GameReviews? reviews;
  final GameReminders? reminders;
}
