import 'game_settings.dart';

/// One instance is scoped to one game identifier.
abstract interface class SettingsStore {
  Future<GameSettings> load();
  Future<void> save(GameSettings settings);
}
