import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_core/game_core.dart';
import 'package:game_services/game_services.dart';
import 'package:game_ui/game_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'demo_round.dart';

final demoLevels = List<String>.generate(12, (index) => 'level-${index + 1}');

final class DemoDrivers {
  const DemoDrivers(
    this.analytics,
    this.ads,
    this.payments,
    this.reminders,
    this.reviews,
  );
  final RecordingAnalyticsDriver analytics;
  final TestRewardedAdDriver? ads;
  final TestPaymentDriver payments;
  final TestReminderDriver? reminders;
  final TestReviewDriver reviews;
}

final demoDriversProvider = Provider<DemoDrivers?>((ref) => null);

class _Overview {
  const _Overview(this.latest, this.retention, this.daily);
  final GameProgress? latest;
  final RetentionStatus? retention;
  final DailyTask? daily;
}

final _overview = FutureProvider<_Overview>((ref) async {
  final game = ref.watch(gameConfigProvider);
  final store = ref.watch(gameProgressStoreProvider);
  final modules = ref.watch(gameModulesProvider);
  final retention = modules.retention;
  await retention?.reconcile(store);
  return _Overview(
    await store.latestInProgress(game.gameId),
    await retention?.status(),
    await retention?.dailyTask(demoLevels),
  );
});

class DemoHome extends ConsumerStatefulWidget {
  const DemoHome({super.key, this.bannerBuilder});
  final WidgetBuilder? bannerBuilder;
  @override
  ConsumerState<DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends ConsumerState<DemoHome> {
  bool _opening = false;
  late String _date;
  late final Timer _dayTimer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _date = localDateKey(DateTime.now());
    _dayTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _refreshDate(),
    );
    _lifecycle = AppLifecycleListener(onResume: _refreshDate);
  }

  void _refreshDate() {
    final date = localDateKey(DateTime.now());
    if (date != _date && mounted) {
      _date = date;
      ref.invalidate(_overview);
    }
  }

  @override
  void dispose() {
    _dayTimer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _open(String level) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final game = ref.read(gameConfigProvider);
      final store = ref.read(gameProgressStoreProvider);
      final modules = ref.read(gameModulesProvider);
      final key = GameProgressKey(
        gameId: game.gameId,
        levelId: level,
        revision: 1,
      );
      final saved = await store.load(key);
      final resume = saved?.status == GameProgressStatus.inProgress;
      final progress = resume
          ? saved!
          : GameProgress(
              key: key,
              attemptId:
                  '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(0x7fffffff)}',
              stateJson: '{"count":0}',
              updatedAt: DateTime.now(),
            );
      if (!resume) {
        if (saved?.status == GameProgressStatus.completed) {
          await modules.retention?.recordVictory(saved!);
        }
        await store.save(progress);
      }
      if (modules.analytics != null)
        unawaited(
          modules.analytics!.track(
            resume ? GameEventType.levelResume : GameEventType.levelStart,
            progress: progress,
          ),
        );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => DemoRound(initial: progress)),
      );
      if (mounted) ref.invalidate(_overview);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось открыть тестовую партию')),
        );
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _chooseLevel() async {
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Тестовые уровни'),
        children: [
          for (var index = 0; index < demoLevels.length; index++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, demoLevels[index]),
              child: Text('Уровень ${index + 1}'),
            ),
        ],
      ),
    );
    if (chosen != null && mounted) await _open(chosen);
  }

  Future<void> _tutorial() async {
    final analytics = ref.read(gameModulesProvider).analytics;
    if (analytics != null)
      unawaited(analytics.track(GameEventType.tutorialStart));
    final completed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Как проверить ядро'),
        content: const Text(
          'Сделайте три отметки. Каждый ход сохраняется автоматически. Можно использовать одну бесплатную подсказку и тестовое видео.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
    if (completed == true && analytics != null) {
      unawaited(analytics.track(GameEventType.tutorialComplete));
    }
  }

  Future<void> _sdkControls(DemoDrivers drivers) => showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: const Text('Тестовые сервисы'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (drivers.ads != null)
                SwitchListTile(
                  title: const Text('Видео с наградой'),
                  value: drivers.ads!.reward,
                  onChanged: (value) =>
                      setDialogState(() => drivers.ads!.reward = value),
                ),
              SwitchListTile(
                title: const Text('Магазин недоступен'),
                value: drivers.payments.offline,
                onChanged: (value) =>
                    setDialogState(() => drivers.payments.offline = value),
              ),
              ListTile(
                title: const Text('Следующая покупка'),
                subtitle: Text(
                  drivers.payments.nextPurchase?.name ?? 'confirmed',
                ),
                onTap: () async {
                  final status = await showDialog<PaymentStatus>(
                    context: context,
                    builder: (context) => SimpleDialog(
                      title: const Text('Результат покупки'),
                      children: [
                        for (final value in [
                          PaymentStatus.confirmed,
                          PaymentStatus.cancelled,
                          PaymentStatus.pending,
                          PaymentStatus.failed,
                        ])
                          SimpleDialogOption(
                            onPressed: () => Navigator.pop(context, value),
                            child: Text(switch (value) {
                              PaymentStatus.confirmed => 'Подтверждена',
                              PaymentStatus.cancelled => 'Отменена',
                              PaymentStatus.pending => 'Ожидает подтверждения',
                              _ => 'Ошибка',
                            }),
                          ),
                      ],
                    ),
                  );
                  if (status != null && context.mounted)
                    setDialogState(
                      () => drivers.payments.nextPurchase = status,
                    );
                },
              ),
              if (drivers.reminders != null)
                SwitchListTile(
                  title: const Text('Разрешение уведомлений'),
                  value: drivers.reminders!.permitted,
                  onChanged: (value) => setDialogState(
                    () => drivers.reminders!.permitted = value,
                  ),
                ),
              SwitchListTile(
                title: const Text('Доступность оценки'),
                value: drivers.reviews.available,
                onChanged: (value) =>
                    setDialogState(() => drivers.reviews.available = value),
              ),
              Text('Запросов оценки: ${drivers.reviews.shown}'),
              const Divider(),
              Text('Событий аналитики: ${drivers.analytics.events.length}'),
              for (final event in drivers.analytics.events.reversed.take(12))
                Text(event.type.eventName),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Готово'),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(_overview);
    final drivers = ref.watch(demoDriversProvider);
    return GameMenuScreen(
      bannerBuilder: widget.bannerBuilder,
      actions: [
        data.when(
          skipLoadingOnRefresh: false,
          loading: () => const GameLoadingView(),
          error: (_, _) => GameErrorView(
            message: 'Не удалось загрузить прогресс',
            onRetry: () => ref.invalidate(_overview),
          ),
          data: (overview) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (overview.retention != null) ...[
                Text(
                  'Побед: ${overview.retention!.wins} · Уровней: ${overview.retention!.distinctLevels}',
                  textAlign: TextAlign.center,
                ),
                Text(
                  'Достижения: ${overview.retention!.achievements.length}/2',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
              ],
              if (overview.latest != null) ...[
                GameActionButton(
                  label: 'Продолжить',
                  onPressed: _opening
                      ? null
                      : () => _open(overview.latest!.key.levelId),
                ),
                const SizedBox(height: 8),
              ],
              GameActionButton(
                label: 'Тестовые уровни',
                onPressed: _opening ? null : _chooseLevel,
              ),
              if (overview.daily != null) ...[
                const SizedBox(height: 8),
                GameActionButton(
                  label: overview.daily!.rewardClaimed
                      ? 'Задание дня выполнено'
                      : 'Задание дня',
                  primary: false,
                  onPressed: _opening
                      ? null
                      : () => _open(overview.daily!.levelId),
                ),
              ],
            ],
          ),
        ),
        GameActionButton(
          label: 'Обучение',
          primary: false,
          onPressed: _tutorial,
        ),
        if (drivers != null)
          GameActionButton(
            label: 'Проверка SDK',
            primary: false,
            onPressed: () => _sdkControls(drivers),
          ),
      ],
    );
  }
}
