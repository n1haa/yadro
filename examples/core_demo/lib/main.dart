import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_core/game_core.dart';
import 'package:game_services/game_services.dart';
import 'package:game_ui/game_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'demo_home.dart';

final coreDemoConfig = GameConfig(
  gameId: 'core-demo',
  title: 'GameCore Demo',
  seedColor: 0xff694e9c,
  features: GameFeature.values.toSet(),
  integrationIds: const {
    GameFeature.analytics: 'demo-analytics',
    GameFeature.bannerAds: 'demo-banner-yandex',
    GameFeature.rewardedAds: 'demo-rewarded-yandex',
    GameFeature.payments: 'test-remove-banners',
  },
);

const _nativeTestAds = bool.fromEnvironment('GAMECORE_NATIVE_TEST_ADS');
const _nativeReminders = bool.fromEnvironment('GAMECORE_NATIVE_REMINDERS');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final database = GameDatabase.open();
  final ledger = DriftGameLedger(database);
  final settings = PreferencesSettingsStore(coreDemoConfig);
  final analyticsDriver = RecordingAnalyticsDriver();
  final analytics = GameAnalytics(
    config: coreDemoConfig,
    appVersion: '0.1.0',
    driver: analyticsDriver,
  );
  final testAds = TestRewardedAdDriver();
  final testPayments = TestPaymentDriver(ledger, coreDemoConfig.gameId);
  final testReviews = TestReviewDriver();
  final testReminders = TestReminderDriver();
  final audio = GameAudio(driver: FlutterAudioDriver(), enabled: true);
  final payments = GamePayments(
    coreDemoConfig,
    ledger,
    testPayments,
    analytics: analytics,
  );
  final modules = GameModules(
    audio: audio,
    analytics: analytics,
    hints: GameHints(
      GameRewardedAds(
        coreDemoConfig,
        _nativeTestAds ? YandexRewardedAdDriver(coreDemoConfig) : testAds,
        analytics: analytics,
      ),
      ledger: ledger,
      analytics: analytics,
    ),
    payments: payments,
    retention: GameRetention(coreDemoConfig, ledger, analytics: analytics),
    reviews: GameReviews(coreDemoConfig, ledger, testReviews),
    reminders: GameReminders(
      coreDemoConfig,
      settings,
      _nativeReminders ? FlutterReminderDriver() : testReminders,
    ),
  );
  runApp(
    ProviderScope(
      overrides: [
        gameConfigProvider.overrideWithValue(coreDemoConfig),
        settingsStoreProvider.overrideWithValue(settings),
        gameProgressStoreProvider.overrideWith((ref) {
          ref.onDispose(() => unawaited(database.close()));
          return DriftGameProgressStore(
            database,
            onCorruptSave: (error) => debugPrint(error.toString()),
          );
        }),
        gameModulesProvider.overrideWith((ref) {
          ref.onDispose(() {
            unawaited(audio.dispose());
            unawaited(payments.dispose());
          });
          return modules;
        }),
        demoDriversProvider.overrideWithValue(
          DemoDrivers(
            analyticsDriver,
            _nativeTestAds ? null : testAds,
            testPayments,
            _nativeReminders ? null : testReminders,
            testReviews,
          ),
        ),
      ],
      child: CoreDemoApp(
        bannerBuilder: (context) => _nativeTestAds
            ? YandexMenuBanner(config: coreDemoConfig)
            : const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: Text('Тестовый баннер')),
              ),
      ),
    ),
  );
}

class CoreDemoApp extends StatelessWidget {
  const CoreDemoApp({super.key, this.bannerBuilder});
  final WidgetBuilder? bannerBuilder;
  @override
  Widget build(BuildContext context) =>
      GameShell(home: DemoHome(bannerBuilder: bannerBuilder));
}
