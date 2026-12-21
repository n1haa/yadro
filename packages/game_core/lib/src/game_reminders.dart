import 'game_config.dart';
import 'game_settings.dart';
import 'settings_store.dart';

abstract interface class ReminderDriver {
  Future<bool> hasPermission();
  Future<bool> requestPermission();
  Future<void> scheduleDaily(
    int id,
    ReminderTime time,
    String title,
    String body,
  );
  Future<void> cancel(int id);
}

final class ReminderPermissionDenied implements Exception {
  const ReminderPermissionDenied();
}

final class GameReminders {
  GameReminders(this.config, this.store, this.driver);
  final GameConfig config;
  final SettingsStore store;
  final ReminderDriver driver;
  Future<void> _tail = Future.value();

  int get notificationId {
    var hash = 2166136261;
    for (final unit in config.gameId.codeUnits) {
      hash = ((hash ^ unit) * 16777619) & 0x7fffffff;
    }
    return hash;
  }

  Future<GameSettings> change(ReminderTime? time) => _serial(() async {
    final previous = await store.load();
    if (time != null) {
      if (!config.isEnabled(GameFeature.notifications) || !time.isValid) {
        throw ArgumentError('Invalid or disabled reminder');
      }
      if (!await driver.requestPermission())
        throw const ReminderPermissionDenied();
    }
    final updated = previous.withReminder(time);
    try {
      if (time != null) {
        await _schedule(time);
      } else {
        await driver.cancel(notificationId);
      }
      await store.save(updated);
    } catch (_) {
      try {
        await _apply(previous);
      } catch (_) {}
      rethrow;
    }
    return updated;
  });

  /// On startup/resume, reschedule in the current local timezone without prompting.
  Future<void> synchronize() => _serial(() async {
    await _apply(await store.load());
  });

  Future<void> _apply(GameSettings settings) async {
    final time = settings.reminder;
    if (!config.isEnabled(GameFeature.notifications)) {
      if (time != null) await driver.cancel(notificationId);
      return;
    }
    if (time != null &&
        config.isEnabled(GameFeature.notifications) &&
        await driver.hasPermission()) {
      await _schedule(time);
    } else {
      await driver.cancel(notificationId);
    }
  }

  Future<void> _schedule(ReminderTime time) => driver.scheduleDaily(
    notificationId,
    time,
    config.title,
    'Пора сыграть в игру',
  );

  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}
