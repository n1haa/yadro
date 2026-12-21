import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_core/game_core.dart';

final gameConfigProvider = Provider<GameConfig>(
  (ref) => throw StateError('GameConfig must be provided by the host app'),
);

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => throw StateError('SettingsStore must be provided by the host app'),
);

final gameProgressStoreProvider = Provider<GameProgressStore>(
  (ref) =>
      throw StateError('GameProgressStore must be provided by the host app'),
);

final gameModulesProvider = Provider<GameModules>((ref) => const GameModules());

final latestGameProgressProvider = FutureProvider<GameProgress?>((ref) {
  final gameId = ref.watch(gameConfigProvider).gameId;
  return ref.watch(gameProgressStoreProvider).latestInProgress(gameId);
});

final settingsProvider =
    AsyncNotifierProvider<SettingsController, GameSettings>(
      SettingsController.new,
    );

class SettingsController extends AsyncNotifier<GameSettings> {
  @override
  Future<GameSettings> build() => ref.watch(settingsStoreProvider).load();

  Future<void> save(GameSettings settings) async {
    await ref.read(settingsStoreProvider).save(settings);
    if (ref.mounted) state = AsyncData(settings);
  }

  Future<void> changeReminder(ReminderTime? time) async {
    final service = ref.read(gameModulesProvider).reminders;
    if (service == null) throw StateError('Reminder service is unavailable');
    final settings = await service.change(time);
    if (ref.mounted) state = AsyncData(settings);
  }
}
