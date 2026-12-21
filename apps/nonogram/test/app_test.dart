import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_core/game_core.dart';
import 'package:game_services/game_services.dart';
import 'package:game_ui/game_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nonogram/main.dart';

void main() {
  testWidgets('opens settings, saves theme and text size on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = MemorySettingsStore();
    final progressStore = MemoryGameProgressStore();

    Widget app() => ProviderScope(
      overrides: [
        gameConfigProvider.overrideWithValue(nonogramConfig),
        settingsStoreProvider.overrideWithValue(store),
        gameProgressStoreProvider.overrideWithValue(progressStore),
      ],
      child: const NonogramApp(),
    );

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Японские кроссворды'), findsOneWidget);
    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Музыка'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Тёмная'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('150%'), 150);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('150%'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('150%'));
    await tester.pumpAndSettle();

    final settings = await store.load();
    expect(settings.musicEnabled, isFalse);
    expect(settings.theme, GameThemePreference.dark);
    expect(settings.textSize, GameTextSize.extraLarge);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final menu = tester.element(find.byType(GameMenuScreen));
    expect(Theme.of(menu).brightness, Brightness.dark);
    expect(MediaQuery.textScalerOf(menu).scale(20), 30);
    expect(tester.takeException(), isNull);
  });
}
