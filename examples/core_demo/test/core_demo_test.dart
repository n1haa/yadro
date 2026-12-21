import 'package:core_demo/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_core/game_core.dart';
import 'package:game_services/game_services.dart';
import 'package:game_ui/game_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'neutral demo: pause, resume, reward, victory and banner removal on narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final ledger = MemoryGameLedger();
      final storage = MemoryGameProgressStore();
      final settings = MemorySettingsStore(
        const GameSettings(textSize: GameTextSize.extraLarge),
      );
      final audio = GameAudio(driver: RecordingAudioDriver(), enabled: true);
      final adDriver = TestRewardedAdDriver()..duplicateReward = true;
      final analyticsDriver = RecordingAnalyticsDriver();
      final analytics = GameAnalytics(
        config: coreDemoConfig,
        appVersion: 'test',
        driver: analyticsDriver,
      );
      final payments = GamePayments(
        coreDemoConfig,
        ledger,
        TestPaymentDriver(MemoryGameLedger(), coreDemoConfig.gameId),
      );
      final retention = GameRetention(
        coreDemoConfig,
        ledger,
        analytics: analytics,
      );
      final reminderDriver = TestReminderDriver();
      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              gameConfigProvider.overrideWithValue(coreDemoConfig),
              settingsStoreProvider.overrideWithValue(settings),
              gameProgressStoreProvider.overrideWithValue(storage),
              gameModulesProvider.overrideWithValue(
                GameModules(
                  audio: audio,
                  analytics: analytics,
                  payments: payments,
                  hints: GameHints(
                    GameRewardedAds(
                      coreDemoConfig,
                      adDriver,
                      analytics: analytics,
                    ),
                    ledger: ledger,
                    analytics: analytics,
                  ),
                  retention: retention,
                  reminders: GameReminders(
                    coreDemoConfig,
                    settings,
                    reminderDriver,
                  ),
                ),
              ),
            ],
            child: CoreDemoApp(
              bannerBuilder: (_) => const Text('Banner marker'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Banner marker'), findsOneWidget);

        Future<void> tapText(String label) async {
          await tester.ensureVisible(find.text(label));
          await tester.pumpAndSettle();
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
        }

        await tapText('Тестовые уровни');
        await tapText('Уровень 1');
        expect(find.text('Banner marker'), findsNothing);
        await tapText('Бесплатная подсказка');
        expect(find.text('1 / 3'), findsOneWidget);
        expect(
          (await storage.latestInProgress(coreDemoConfig.gameId))!
              .freeHintsUsed,
          1,
        );
        await tapText('Пауза');
        await tapText('В меню');
        expect(find.text('Продолжить'), findsOneWidget);
        await tapText('Продолжить');
        expect(find.text('1 / 3'), findsOneWidget);
        adDriver.reward = false;
        await tapText('Видео за подсказку');
        expect(find.text('1 / 3'), findsOneWidget);
        adDriver.reward = true;
        await tapText('Видео за подсказку');
        expect(find.text('2 / 3'), findsOneWidget);
        await tapText('Отметить');
        expect(find.text('Победа!'), findsOneWidget);
        expect(find.text('Награда за первую победу'), findsOneWidget);
        await tapText('В меню');
        expect((await retention.status()).wins, 1);
        await analytics.track(GameEventType.tutorialComplete);
        expect(
          analyticsDriver.events.where(
            (event) => event.type == GameEventType.levelComplete,
          ),
          hasLength(1),
        );
        expect(find.text('Banner marker'), findsOneWidget);
        await tapText('Убрать баннеры');
        expect(
          find.text(
            'Разовая покупка отключает баннеры. Добровольные видео за подсказки останутся доступны.',
          ),
          findsOneWidget,
        );
        await tapText('Продолжить');
        expect(payments.entitlement, BannerEntitlement.owned);
        expect(find.text('Banner marker'), findsNothing);
        expect(find.text('Баннеры отключены'), findsOneWidget);
        await tapText('Настройки');
        await tapText('Ежедневное напоминание');
        expect(find.byType(TimePickerDialog), findsOneWidget);
        await tester.tap(
          find
              .descendant(
                of: find.byType(TimePickerDialog),
                matching: find.byType(TextButton),
              )
              .last,
        );
        await tester.pumpAndSettle();
        expect((await settings.load()).reminder, isNotNull);
        expect(reminderDriver.scheduled, hasLength(1));
        await tapText('Ежедневное напоминание');
        expect((await settings.load()).reminder, isNull);
        expect(reminderDriver.scheduled, isEmpty);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await payments.dispose();
        await audio.dispose();
      }
    },
  );
}
