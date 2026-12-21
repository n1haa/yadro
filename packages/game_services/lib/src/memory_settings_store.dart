import 'package:game_core/game_core.dart';

final class MemorySettingsStore implements SettingsStore {
  MemorySettingsStore([this._settings = const GameSettings()]);

  GameSettings _settings;

  @override
  Future<GameSettings> load() async => _settings;

  @override
  Future<void> save(GameSettings settings) async {
    _settings = settings;
  }
}
