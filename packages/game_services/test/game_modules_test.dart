import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_core/game_core.dart';
import 'package:game_services/game_services.dart';

GameConfig configuration({String id = 'test-game', Set<GameFeature>? flags}) =>
    GameConfig(
      gameId: id,
      title: 'Test',
      seedColor: 0xff225588,
      features: flags ?? GameFeature.values.toSet(),
      integrationIds: const {
        GameFeature.analytics: 'demo-analytics',
        GameFeature.bannerAds: 'demo-banner-yandex',
        GameFeature.rewardedAds: 'demo-rewarded-yandex',
        GameFeature.payments: 'remove-banners',
      },
    );

GameProgress progress({
  String game = 'test-game',
  String level = 'one',
  String attempt = 'attempt',
  GameProgressStatus status = GameProgressStatus.inProgress,
  DateTime? date,
}) => GameProgress(
  key: GameProgressKey(gameId: game, levelId: level, revision: 1),
  attemptId: attempt,
  stateJson: '{"secret_game_payload":42}',
  updatedAt: date ?? DateTime.now(),
  status: status,
  activeTime: const Duration(seconds: 21),
  moves: 8,
);

void main() {
  test(
    'analytics is ordered, isolated, contains required metadata and tolerates failure',
    () async {
      final driver = RecordingAnalyticsDriver();
      final tracker = GameAnalytics(
        config: configuration(),
        appVersion: '1.2.3',
        driver: driver,
      );
      final saved = progress().copyWith(hintsUsed: 2);
      await Future.wait([
        tracker.track(GameEventType.levelStart, progress: saved),
        tracker.track(GameEventType.levelResume, progress: saved),
        tracker.track(GameEventType.levelComplete, progress: saved),
      ]);
      expect(driver.events.map((event) => event.type), [
        GameEventType.levelStart,
        GameEventType.levelResume,
        GameEventType.levelComplete,
      ]);
      expect(driver.events.last.parameters, {
        'game_id': 'test-game',
        'app_version': '1.2.3',
        'level_id': 'one',
        'attempt_id': 'attempt',
        'duration_sec': 21,
        'moves': 8,
        'hints': 2,
      });
      driver.fail = true;
      await tracker.track(GameEventType.hintUsed, progress: saved);
      driver.fail = false;
      await tracker.track(GameEventType.tutorialComplete);
      await tracker.track(
        GameEventType.levelStart,
        progress: progress(game: 'other'),
      );
      expect(driver.events, hasLength(4));
    },
  );

  test(
    'audio settings apply independently and background stops sound',
    () async {
      final driver = RecordingAudioDriver();
      final audio = GameAudio(driver: driver, enabled: true);
      addTearDown(audio.dispose);
      await audio.updateSettings(const GameSettings());
      await audio.selectMusic('music.wav');
      await audio.playEffect('step.wav');
      await audio.vibrate();
      expect(
        driver.operations,
        containsAll(['music:music.wav', 'effect:step.wav', 'vibrate']),
      );
      await audio.setForeground(false);
      expect(driver.operations, containsAll(['stopMusic', 'stopEffects']));
      final before = driver.operations.length;
      await audio.playEffect('step.wav');
      await audio.vibrate();
      expect(driver.operations, hasLength(before));
      await audio.setForeground(true);
      expect(
        driver.operations.where((op) => op == 'music:music.wav'),
        hasLength(2),
      );
      await audio.updateSettings(
        const GameSettings(
          musicEnabled: false,
          soundEnabled: true,
          vibrationEnabled: false,
        ),
      );
      final count = driver.operations.where((op) => op == 'vibrate').length;
      await audio.playEffect('step.wav');
      await audio.vibrate();
      expect(
        driver.operations.where((op) => op == 'vibrate'),
        hasLength(count),
      );
      expect(driver.operations.last, 'effect:step.wav');
    },
  );

  test(
    'one free hint per level, duplicate reward events and closed ads are handled',
    () async {
      final config = configuration();
      final driver = TestRewardedAdDriver()..duplicateReward = true;
      final analytics = RecordingAnalyticsDriver();
      final tracker = GameAnalytics(
        config: config,
        appVersion: '1',
        driver: analytics,
      );
      final ledger = MemoryGameLedger();
      final hints = GameHints(
        GameRewardedAds(config, driver, analytics: tracker),
        ledger: ledger,
        analytics: tracker,
      );
      var saved = progress();
      var grants = 0;
      Future<void> apply(GameProgress checkpoint, HintSource source) async {
        saved = checkpoint;
        grants++;
      }

      expect(await hints.canUseFree(saved), isTrue);
      expect(await hints.request(saved, apply), HintResult.applied);
      expect(grants, 1);
      expect(saved.freeHintsUsed, 1);
      expect(driver.shows, 0);
      expect(await hints.request(saved, apply), HintResult.applied);
      expect(grants, 2);
      expect(saved.hintsUsed, 2);
      expect(saved.freeHintsUsed, 1);
      driver.reward = false;
      expect(await hints.request(saved, apply), HintResult.unavailable);
      expect(grants, 2);
      driver.end = RewardedAdEnd.failed;
      expect(await hints.request(saved, apply), HintResult.failed);
      expect(grants, 2);
      expect(await hints.canUseFree(progress(attempt: 'new-attempt')), isFalse);
      expect(await hints.canUseFree(progress(level: 'two')), isTrue);
      await tracker.track(
        GameEventType.tutorialComplete,
      ); // drain the event queue.
      expect(
        analytics.events.where(
          (event) => event.type == GameEventType.adRewarded,
        ),
        hasLength(1),
      );
    },
  );

  test('a failed free hint can be retried by the original attempt', () async {
    final hints = GameHints(
      GameRewardedAds(configuration(), TestRewardedAdDriver()),
      ledger: MemoryGameLedger(),
    );
    final save = progress();
    expect(
      await hints.request(save, (_, _) async => throw StateError('disk error')),
      HintResult.failed,
    );
    expect(await hints.canUseFree(save), isTrue);
    expect(await hints.request(save, (_, _) async {}), HintResult.applied);
    expect(await hints.canUseFree(progress(attempt: 'another')), isFalse);
  });

  test(
    'pending, cancelled and offline purchases never grant or show uncertain banners',
    () async {
      final config = configuration();
      final market = MemoryGameLedger();
      final driver = TestPaymentDriver(market, config.gameId);
      final analytics = RecordingAnalyticsDriver();
      final tracker = GameAnalytics(
        config: config,
        appVersion: '1',
        driver: analytics,
      );
      final payments = GamePayments(
        config,
        MemoryGameLedger(),
        driver,
        analytics: tracker,
      );
      addTearDown(payments.dispose);
      expect(payments.bannerAllowed, isFalse);
      expect((await payments.restore()).status, PaymentStatus.notOwned);
      expect(payments.bannerAllowed, isTrue);
      driver.nextPurchase = PaymentStatus.cancelled;
      expect((await payments.purchase()).status, PaymentStatus.cancelled);
      expect(payments.entitlement, BannerEntitlement.notOwned);
      driver.nextPurchase = PaymentStatus.pending;
      expect((await payments.purchase()).status, PaymentStatus.pending);
      expect(payments.bannerAllowed, isFalse);
      expect(payments.canPurchase, isFalse);
      driver.offline = true;
      expect((await payments.restore()).status, PaymentStatus.unavailable);
      expect(payments.bannerAllowed, isFalse);
      await tracker.track(GameEventType.tutorialComplete);
      expect(
        analytics.events.where(
          (e) => e.type == GameEventType.purchaseCancelled,
        ),
        hasLength(1),
      );
      expect(
        analytics.events.where(
          (e) => e.type == GameEventType.purchaseCompleted,
        ),
        isEmpty,
      );
    },
  );

  test(
    'confirmed removal survives restart, restore and interrupted acknowledgement',
    () async {
      final config = configuration();
      final market = MemoryGameLedger();
      final driver = TestPaymentDriver(market, config.gameId)
        ..failAcknowledgement = true;
      final local = MemoryGameLedger();
      final payments = GamePayments(config, local, driver);
      await payments.restore();
      expect((await payments.purchase()).status, PaymentStatus.confirmed);
      expect(payments.entitlement, BannerEntitlement.owned);
      expect(payments.bannerAllowed, isFalse);
      expect(driver.acknowledgements, 0);
      await payments.dispose();

      // A new local ledger represents a fresh installation; the provider retains ownership.
      final reinstalled = GamePayments(config, MemoryGameLedger(), driver);
      addTearDown(reinstalled.dispose);
      driver.failAcknowledgement = false;
      expect(reinstalled.bannerAllowed, isFalse);
      expect((await reinstalled.restore()).status, PaymentStatus.confirmed);
      expect(reinstalled.entitlement, BannerEntitlement.owned);
      expect(driver.acknowledgements, 1);
      await reinstalled.restore();
      expect(driver.acknowledgements, 1);
      driver.offline = true;
      await reinstalled.restore();
      expect(reinstalled.entitlement, BannerEntitlement.unknown);
      expect(reinstalled.bannerAllowed, isFalse);
    },
  );

  test(
    'SQLite ledger persists achievements and claims only one daily reward per date',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'gamecore-ledger-',
      );
      final database = GameDatabase.open(directory: directory);
      var today = DateTime(2026, 12, 21, 12);
      final config = configuration();
      final ledger = DriftGameLedger(database);
      final retention = GameRetention(config, ledger, clock: () => today);
      try {
        final daily = (await retention.dailyTask(['one', 'two', 'three']))!;
        expect(
          (await retention.dailyTask(['three', 'one', 'two']))!.levelId,
          daily.levelId,
        );
        final completed = progress(
          level: daily.levelId,
          date: today,
          status: GameProgressStatus.completed,
        );
        final results = await Future.wait([
          retention.recordVictory(completed),
          retention.recordVictory(completed),
        ]);
        expect(
          results.where((result) => result.firstRegistration),
          hasLength(1),
        );
        expect(results.where((result) => result.dailyReward), hasLength(1));
        expect(results.expand((result) => result.achievements), [
          GameAchievement.firstVictory,
        ]);
        final repeat = await retention.recordVictory(
          progress(
            level: daily.levelId,
            attempt: 'new',
            date: today,
            status: GameProgressStatus.completed,
          ),
        );
        expect(repeat.dailyReward, isFalse);
        for (var index = 0; index < 9; index++) {
          await retention.recordVictory(
            progress(
              level: 'different-$index',
              attempt: 'attempt-$index',
              date: today,
              status: GameProgressStatus.completed,
            ),
          );
        }
        final status = await retention.status();
        expect(status.distinctLevels, 10);
        expect(status.achievements, containsAll(GameAchievement.values));
        today = today.add(const Duration(days: 1));
        final tomorrow = (await retention.dailyTask(['one', 'two', 'three']))!;
        expect(tomorrow.date, isNot(daily.date));
        expect(tomorrow.rewardClaimed, isFalse);
        expect(
          (await retention.recordVictory(
            progress(
              level: tomorrow.levelId,
              attempt: 'tomorrow',
              date: today,
              status: GameProgressStatus.completed,
            ),
          )).dailyReward,
          isTrue,
        );
        final other = GameRetention(configuration(id: 'other-game'), ledger);
        expect((await other.status()).wins, 0);
      } finally {
        await database.close();
      }
      final reopened = GameDatabase.open(directory: directory);
      try {
        final restored = GameRetention(
          config,
          DriftGameLedger(reopened),
          clock: () => today,
        );
        expect(
          (await restored.status()).achievements,
          containsAll(GameAchievement.values),
        );
        expect(
          (await restored.dailyTask(['one', 'two', 'three']))!.rewardClaimed,
          isTrue,
        );
      } finally {
        await reopened.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test(
    'review is shown after third victory only once and can wait for availability',
    () async {
      final config = configuration();
      final ledger = MemoryGameLedger();
      final retention = GameRetention(config, ledger);
      final driver = TestReviewDriver()..available = false;
      final reviews = GameReviews(config, ledger, driver);
      for (var i = 0; i < 2; i++) {
        await retention.recordVictory(
          progress(attempt: 'win-$i', status: GameProgressStatus.completed),
        );
      }
      expect(await reviews.maybeRequest(), isFalse);
      await retention.recordVictory(
        progress(attempt: 'win-2', status: GameProgressStatus.completed),
      );
      expect(await reviews.maybeRequest(), isFalse);
      driver.available = true;
      expect(await reviews.maybeRequest(), isTrue);
      final reopened = GameReviews(config, ledger, driver);
      expect(await reopened.maybeRequest(), isFalse);
      expect(driver.shown, 1);
    },
  );

  test(
    'reminders request permission only on opt-in, reschedule and cancel',
    () async {
      final settings = MemorySettingsStore();
      final driver = TestReminderDriver()..permitted = false;
      final reminders = GameReminders(configuration(), settings, driver);
      await expectLater(
        reminders.change(const ReminderTime(18, 30)),
        throwsA(isA<ReminderPermissionDenied>()),
      );
      expect((await settings.load()).reminder, isNull);
      expect(driver.scheduled, isEmpty);
      driver.permitted = true;
      await reminders.change(const ReminderTime(18, 30));
      expect((await settings.load()).reminder?.hour, 18);
      expect(driver.scheduled[reminders.notificationId]?.minute, 30);
      final reopened = GameReminders(configuration(), settings, driver);
      await reopened.synchronize();
      expect(driver.permissionRequests, 2);
      await reopened.change(null);
      expect(driver.scheduled, isEmpty);
      expect((await settings.load()).reminder, isNull);
    },
  );

  test('an app without ad banners cannot sell their removal', () async {
    final config = configuration(flags: {GameFeature.payments});
    final ledger = MemoryGameLedger();
    final payments = GamePayments(
      config,
      ledger,
      TestPaymentDriver(ledger, config.gameId),
    );
    addTearDown(payments.dispose);
    await payments.restore();
    expect(payments.bannerAllowed, isFalse);
    expect(payments.canPurchase, isFalse);
  });
}
