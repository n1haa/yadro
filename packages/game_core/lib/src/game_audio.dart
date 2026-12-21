import 'game_settings.dart';

abstract interface class AudioDriver {
  Future<void> startMusic(String asset);
  Future<void> stopMusic();
  Future<void> playEffect(String asset);
  Future<void> stopEffects();
  Future<void> vibrate();
  Future<void> dispose();
}

/// Serializes audio operations and remembers the selected track across pauses.
final class GameAudio {
  GameAudio({required AudioDriver driver, required this.enabled})
    : _driver = driver;
  final AudioDriver _driver;
  final bool enabled;
  GameSettings _settings = const GameSettings(
    musicEnabled: false,
    soundEnabled: false,
    vibrationEnabled: false,
  );
  bool _foreground = true;
  String? _music;
  String? _playing;
  bool _disposed = false;
  Future<void> _tail = Future.value();

  Future<void> updateSettings(GameSettings settings) {
    _settings = settings;
    return _enqueue(_reconcile);
  }

  Future<void> setForeground(bool foreground) {
    _foreground = foreground;
    return _enqueue(_reconcile);
  }

  Future<void> selectMusic(String? asset) {
    _music = asset;
    return _enqueue(_reconcile);
  }

  Future<void> playEffect(String asset) => _enqueue(() async {
    if (enabled && _foreground && _settings.soundEnabled) {
      await _driver.playEffect(asset);
    }
  });

  Future<void> vibrate() => _enqueue(() async {
    if (enabled && _foreground && _settings.vibrationEnabled) {
      await _driver.vibrate();
    }
  });

  Future<void> _reconcile() async {
    final available = enabled && _foreground;
    if (!available || !_settings.soundEnabled) {
      try {
        await _driver.stopEffects();
      } catch (_) {}
    }
    final wanted = available && _settings.musicEnabled ? _music : null;
    if (wanted == null) {
      await _driver.stopMusic();
      _playing = null;
    } else if (_playing != wanted) {
      if (_playing != null) {
        await _driver.stopMusic();
        _playing = null;
      }
      await _driver.startMusic(wanted);
      _playing = wanted;
    }
  }

  Future<void> _enqueue(Future<void> Function() action) {
    if (_disposed) return Future.value();
    final result = _tail.then((_) async {
      if (_disposed) return;
      try {
        await action();
      } catch (_) {
        // Audio and haptics are optional feedback.
      }
    });
    _tail = result;
    return result;
  }

  Future<void> dispose() async {
    _disposed = true;
    await _tail;
    try {
      await _driver.dispose();
    } catch (_) {}
  }
}
