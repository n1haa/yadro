import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_core/game_core.dart';
import 'package:game_services/game_services.dart';
import 'package:game_ui/game_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nonogram/demo_game_data.dart';
import 'package:nonogram/main.dart';

class RecordingProgressStore implements GameProgressStore {
  final _delegate = MemoryGameProgressStore();
  final writes = <GameProgress>[];
  bool failNext = false;

  @override
  Future<GameProgress?> load(GameProgressKey key) => _delegate.load(key);

  @override
  Future<GameProgress?> latestInProgress(String gameId) =>
      _delegate.latestInProgress(gameId);

  @override
  Future<List<GameProgress>> completed(String gameId) =>
      _delegate.completed(gameId);

  @override
  Future<void> save(GameProgress progress) async {
    writes.add(progress);
    if (failNext) {
      failNext = false;
      throw StateError('Temporary write error');
    }
    await _delegate.save(progress);
  }
}

void main() {
  testWidgets(
    'moves and background checkpoint survive restart and completion',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = RecordingProgressStore();

      Widget app() => ProviderScope(
        overrides: [
          gameConfigProvider.overrideWithValue(nonogramConfig),
          settingsStoreProvider.overrideWithValue(MemorySettingsStore()),
          gameProgressStoreProvider.overrideWithValue(store),
        ],
        child: const NonogramApp(),
      );

      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Начать тестовую партию'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('demo-cell-0')));
      await tester.tap(find.byKey(const ValueKey('demo-cell-4')));
      await tester.pumpAndSettle();
      final saved = (await store.latestInProgress(nonogramConfig.gameId))!;
      expect(saved.moves, 2);
      expect(readDemoCells(saved), [
        true,
        false,
        false,
        false,
        true,
        false,
        false,
        false,
        false,
      ]);
      expect(store.writes, hasLength(3));

      store.failNext = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      await tester.pump();
      expect(store.writes, hasLength(5));
      expect(store.writes.last.moves, 2);
      expect(
        store.writes.last.activeTime,
        greaterThanOrEqualTo(saved.activeTime),
      );
      expect(
        (await store.latestInProgress(nonogramConfig.gameId))!.updatedAt,
        store.writes.last.updatedAt,
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('В меню'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('В меню'));
      await tester.pumpAndSettle();
      expect(find.text('Продолжить'), findsOneWidget);

      // Recreate the application while retaining the persistent store.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Продолжить'));
      await tester.pumpAndSettle();
      expect(find.text('Ходов: 2'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNWidgets(2));
      await tester.tap(find.byKey(const ValueKey('demo-cell-0')));
      await tester.pumpAndSettle();
      final resumed = (await store.latestInProgress(nonogramConfig.gameId))!;
      expect(resumed.attemptId, saved.attemptId);
      expect(resumed.moves, 3);
      expect(readDemoCells(resumed)[0], isFalse);

      await tester.ensureVisible(find.text('Завершить партию'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Завершить партию'));
      await tester.pumpAndSettle();
      expect(await store.latestInProgress(nonogramConfig.gameId), isNull);
      expect(
        (await store.load(saved.key))!.status,
        GameProgressStatus.completed,
      );
      await tester.ensureVisible(find.text('В меню'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('В меню'));
      await tester.pumpAndSettle();
      expect(find.text('Начать тестовую партию'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
