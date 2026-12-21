import 'package:flutter/foundation.dart';
import 'package:game_core/game_core.dart';

import 'drift_game_ledger.dart';
import 'drift_game_progress_store.dart';
import 'game_database.dart';
import 'platform_ads.dart';
import 'platform_analytics.dart';
import 'platform_audio.dart';
import 'platform_notifications.dart';
import 'platform_payments.dart';
import 'platform_reviews.dart';
import 'preferences_settings_store.dart';

/// Default production composition for a host game. All feature flags are
/// applied by their respective controllers. No SDK requests happen here.
final class PlatformGameServices {
  PlatformGameServices._(
    this.database,
    this.settings,
    this.progress,
    this.modules,
  );

  factory PlatformGameServices.create(
    GameConfig config, {
    required String appVersion,
    bool checkoutEnabled = false,
    String notificationIcon = 'ic_gamecore_notification',
    void Function(CorruptGameProgressException)? onCorruptSave,
  }) {
    for (final diagnostic in config.diagnostics) {
      debugPrint('GameCore (${config.gameId}): $diagnostic');
    }
    final database = GameDatabase.open();
    final settings = PreferencesSettingsStore(config);
    final progress = DriftGameProgressStore(
      database,
      onCorruptSave: onCorruptSave,
    );
    final ledger = DriftGameLedger(database);
    final analytics = GameAnalytics(
      config: config,
      appVersion: appVersion,
      driver: AppMetricaAnalyticsDriver(config),
    );
    final modules = GameModules(
      audio: GameAudio(
        driver: FlutterAudioDriver(),
        enabled: config.isEnabled(GameFeature.audio),
      ),
      analytics: analytics,
      hints: GameHints(
        GameRewardedAds(
          config,
          YandexRewardedAdDriver(config),
          analytics: analytics,
        ),
        ledger: ledger,
        analytics: analytics,
      ),
      payments: GamePayments(
        config,
        ledger,
        RuStorePaymentDriver(config, checkoutEnabled: checkoutEnabled),
        analytics: analytics,
      ),
      retention: GameRetention(config, ledger, analytics: analytics),
      reviews: GameReviews(config, ledger, RuStoreReviewDriver(config)),
      reminders: GameReminders(
        config,
        settings,
        FlutterReminderDriver(icon: notificationIcon),
      ),
    );
    return PlatformGameServices._(database, settings, progress, modules);
  }

  final GameDatabase database;
  final SettingsStore settings;
  final GameProgressStore progress;
  final GameModules modules;

  Future<void> close() async {
    try {
      await modules.audio?.dispose();
      await modules.payments?.dispose();
    } finally {
      await database.close();
    }
  }
}
