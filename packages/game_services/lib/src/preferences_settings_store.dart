import 'dart:convert';

import 'package:game_core/game_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class PreferencesSettingsStore implements SettingsStore {
  PreferencesSettingsStore(
    GameConfig config, {
    SharedPreferencesAsync? preferences,
  }) : _key = 'gamecore.${config.gameId}.settings.v1',
       _preferences = preferences ?? SharedPreferencesAsync();

  final String _key;
  final SharedPreferencesAsync _preferences;

  @override
  Future<GameSettings> load() async {
    final values = await _preferences.getAll(allowList: {_key});
    final raw = values[_key];
    if (raw is! String) return const GameSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) {
        return GameSettings.fromJson(decoded);
      }
    } on FormatException {
      // One corrupt settings entry must not affect the other games.
    }
    return const GameSettings();
  }

  @override
  Future<void> save(GameSettings settings) {
    return _preferences.setString(_key, jsonEncode(settings.toJson()));
  }
}
