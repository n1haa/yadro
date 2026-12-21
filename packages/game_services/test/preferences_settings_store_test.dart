import 'package:flutter_test/flutter_test.dart';
import 'package:game_core/game_core.dart';
import 'package:game_services/game_services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

GameConfig config(String id) =>
    GameConfig(gameId: id, title: id, seedColor: 0xff386a20);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  tearDown(() {
    SharedPreferencesAsyncPlatform.instance = null;
  });

  test(
    'new repository reads saved settings and games have separate keys',
    () async {
      final first = PreferencesSettingsStore(config('first'));
      final second = PreferencesSettingsStore(config('second'));
      const settings = GameSettings(
        musicEnabled: false,
        vibrationEnabled: false,
        theme: GameThemePreference.dark,
        textSize: GameTextSize.extraLarge,
      );

      await first.save(settings);
      final reopened = PreferencesSettingsStore(config('first'));

      expect((await reopened.load()).toJson(), settings.toJson());
      expect((await second.load()).toJson(), const GameSettings().toJson());
    },
  );

  test('corrupt preferences do not reset a different game', () async {
    final preferences = SharedPreferencesAsync();
    final first = PreferencesSettingsStore(config('first'));
    final second = PreferencesSettingsStore(config('second'));
    final secondSettings = const GameSettings(soundEnabled: false);

    await second.save(secondSettings);
    await preferences.setString('gamecore.first.settings.v1', '{bad json');
    expect((await first.load()).toJson(), const GameSettings().toJson());
    expect((await second.load()).toJson(), secondSettings.toJson());

    await preferences.setInt('gamecore.first.settings.v1', 42);
    expect((await first.load()).toJson(), const GameSettings().toJson());
  });
}
