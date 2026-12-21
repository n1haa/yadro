import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_core/game_core.dart';
import 'package:material_ui/material_ui.dart';

import 'providers.dart';
import 'game_components.dart';

class GameSettingsScreen extends ConsumerStatefulWidget {
  const GameSettingsScreen({super.key});

  @override
  ConsumerState<GameSettingsScreen> createState() => _GameSettingsScreenState();
}

class _GameSettingsScreenState extends ConsumerState<GameSettingsScreen> {
  bool _saving = false;

  Future<void> _save(GameSettings settings) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(settingsProvider.notifier).save(settings);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось сохранить настройки')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changeReminder(ReminderTime? time) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(settingsProvider.notifier).changeReminder(time);
    } on ReminderPermissionDenied {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Разрешение на уведомления не предоставлено'),
          ),
        );
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось изменить напоминание')),
        );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickReminder(ReminderTime? current) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: current?.hour ?? 19,
        minute: current?.minute ?? 0,
      ),
    );
    if (time != null && mounted)
      await _changeReminder(ReminderTime(time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(settingsProvider);
    final config = ref.watch(gameConfigProvider);
    final reminders = ref.watch(gameModulesProvider).reminders;

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: SafeArea(
        child: data.when(
          loading: () => const GameLoadingView(),
          error: (_, _) => GameErrorView(
            message: 'Не удалось загрузить настройки',
            onRetry: () => ref.invalidate(settingsProvider),
          ),
          data: (settings) => ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              if (config.isEnabled(GameFeature.audio)) ...[
                SwitchListTile(
                  title: const Text('Музыка'),
                  value: settings.musicEnabled,
                  onChanged: _saving
                      ? null
                      : (value) =>
                            _save(settings.copyWith(musicEnabled: value)),
                ),
                SwitchListTile(
                  title: const Text('Звуковые эффекты'),
                  value: settings.soundEnabled,
                  onChanged: _saving
                      ? null
                      : (value) =>
                            _save(settings.copyWith(soundEnabled: value)),
                ),
              ],
              SwitchListTile(
                title: const Text('Вибрация'),
                value: settings.vibrationEnabled,
                onChanged: _saving
                    ? null
                    : (value) =>
                          _save(settings.copyWith(vibrationEnabled: value)),
              ),
              if (config.isEnabled(GameFeature.notifications) &&
                  reminders != null) ...[
                const Divider(),
                SwitchListTile(
                  title: const Text('Ежедневное напоминание'),
                  value: settings.reminder != null,
                  onChanged: _saving
                      ? null
                      : (enabled) {
                          if (enabled) {
                            _pickReminder(settings.reminder);
                          } else {
                            _changeReminder(null);
                          }
                        },
                ),
                if (settings.reminder != null)
                  ListTile(
                    title: const Text('Время напоминания'),
                    subtitle: Text(
                      TimeOfDay(
                        hour: settings.reminder!.hour,
                        minute: settings.reminder!.minute,
                      ).format(context),
                    ),
                    onTap: _saving
                        ? null
                        : () => _pickReminder(settings.reminder),
                  ),
              ],
              const Divider(),
              const ListTile(title: Text('Тема')),
              RadioGroup<GameThemePreference>(
                groupValue: settings.theme,
                onChanged: (value) {
                  if (value != null) _save(settings.copyWith(theme: value));
                },
                child: Column(
                  children: [
                    for (final preference in GameThemePreference.values)
                      RadioListTile<GameThemePreference>(
                        title: Text(switch (preference) {
                          GameThemePreference.system => 'Как в системе',
                          GameThemePreference.light => 'Светлая',
                          GameThemePreference.dark => 'Тёмная',
                        }),
                        value: preference,
                        enabled: !_saving,
                      ),
                  ],
                ),
              ),
              const Divider(),
              const ListTile(title: Text('Размер текста')),
              RadioGroup<GameTextSize>(
                groupValue: settings.textSize,
                onChanged: (value) {
                  if (value != null) _save(settings.copyWith(textSize: value));
                },
                child: Column(
                  children: [
                    for (final size in GameTextSize.values)
                      RadioListTile<GameTextSize>(
                        title: Text('${(size.scale * 100).round()}%'),
                        value: size,
                        enabled: !_saving,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
