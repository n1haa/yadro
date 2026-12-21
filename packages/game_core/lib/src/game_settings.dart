enum GameThemePreference { system, light, dark }

enum GameTextSize {
  normal(1.0),
  large(1.25),
  extraLarge(1.5);

  const GameTextSize(this.scale);

  final double scale;
}

final class ReminderTime {
  const ReminderTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);
  final int hour;
  final int minute;

  bool get isValid => hour >= 0 && hour < 24 && minute >= 0 && minute < 60;

  static ReminderTime? fromJson(Object? hour, Object? minute) =>
      hour is int &&
          minute is int &&
          hour >= 0 &&
          hour < 24 &&
          minute >= 0 &&
          minute < 60
      ? ReminderTime(hour, minute)
      : null;
}

final class GameSettings {
  const GameSettings({
    this.musicEnabled = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.theme = GameThemePreference.system,
    this.textSize = GameTextSize.normal,
    this.reminder,
  });

  factory GameSettings.fromJson(Map<String, Object?> json) {
    return GameSettings(
      musicEnabled: json['musicEnabled'] is bool
          ? json['musicEnabled'] as bool
          : true,
      soundEnabled: json['soundEnabled'] is bool
          ? json['soundEnabled'] as bool
          : true,
      vibrationEnabled: json['vibrationEnabled'] is bool
          ? json['vibrationEnabled'] as bool
          : true,
      theme: GameThemePreference.values.firstWhere(
        (value) => value.name == json['theme'],
        orElse: () => GameThemePreference.system,
      ),
      textSize: GameTextSize.values.firstWhere(
        (value) => value.name == json['textSize'],
        orElse: () => GameTextSize.normal,
      ),
      reminder: ReminderTime.fromJson(
        json['reminderHour'],
        json['reminderMinute'],
      ),
    );
  }

  final bool musicEnabled;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final GameThemePreference theme;
  final GameTextSize textSize;
  final ReminderTime? reminder;

  GameSettings copyWith({
    bool? musicEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
    GameThemePreference? theme,
    GameTextSize? textSize,
  }) => GameSettings(
    musicEnabled: musicEnabled ?? this.musicEnabled,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    theme: theme ?? this.theme,
    textSize: textSize ?? this.textSize,
    reminder: reminder,
  );

  GameSettings withReminder(ReminderTime? value) => GameSettings(
    musicEnabled: musicEnabled,
    soundEnabled: soundEnabled,
    vibrationEnabled: vibrationEnabled,
    theme: theme,
    textSize: textSize,
    reminder: value,
  );

  Map<String, Object?> toJson() => {
    'musicEnabled': musicEnabled,
    'soundEnabled': soundEnabled,
    'vibrationEnabled': vibrationEnabled,
    'theme': theme.name,
    'textSize': textSize.name,
    'reminderHour': reminder?.hour,
    'reminderMinute': reminder?.minute,
  };
}
