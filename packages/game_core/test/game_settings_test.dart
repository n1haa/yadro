import 'package:game_core/game_core.dart';
import 'package:test/test.dart';

void main() {
  test('settings round trip and copy leave the original untouched', () {
    const original = GameSettings();
    final updated = original.copyWith(
      musicEnabled: false,
      soundEnabled: false,
      vibrationEnabled: false,
      theme: GameThemePreference.dark,
      textSize: GameTextSize.extraLarge,
    );
    expect(GameSettings.fromJson(updated.toJson()).toJson(), updated.toJson());
    expect(original.musicEnabled, isTrue);
    expect(original.theme, GameThemePreference.system);
  });

  test('missing and malformed fields fall back to defaults individually', () {
    final settings = GameSettings.fromJson({
      'musicEnabled': false,
      'soundEnabled': 'off',
      'theme': 'unknown',
      'textSize': null,
    });

    expect(settings.musicEnabled, isFalse);
    expect(settings.soundEnabled, isTrue);
    expect(settings.vibrationEnabled, isTrue);
    expect(settings.theme, GameThemePreference.system);
    expect(settings.textSize, GameTextSize.normal);
  });

  test('reminder time survives serialization and can be disabled', () {
    final settings = const GameSettings().withReminder(
      const ReminderTime(19, 30),
    );
    final restored = GameSettings.fromJson(settings.toJson());
    expect(restored.reminder?.hour, 19);
    expect(restored.reminder?.minute, 30);
    expect(restored.copyWith(soundEnabled: false).reminder?.minute, 30);
    expect(restored.withReminder(null).reminder, isNull);
    expect(
      GameSettings.fromJson({'reminderHour': 25, 'reminderMinute': 0}).reminder,
      isNull,
    );
  });
}
