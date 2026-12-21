import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_core/game_core.dart';
import 'package:game_ui/game_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'demo_game_data.dart';
import 'demo_game_screen.dart';

class DemoHomeScreen extends ConsumerStatefulWidget {
  const DemoHomeScreen({super.key});

  @override
  ConsumerState<DemoHomeScreen> createState() => _DemoHomeScreenState();
}

class _DemoHomeScreenState extends ConsumerState<DemoHomeScreen> {
  bool _opening = false;

  Future<void> _open(GameProgress? saved) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final store = ref.read(gameProgressStoreProvider);
      final progress =
          saved ?? newDemoProgress(ref.read(gameConfigProvider).gameId);
      readDemoCells(progress);
      if (saved == null) await store.save(progress);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DemoGameScreen(initialProgress: progress),
        ),
      );
      if (mounted) ref.invalidate(latestGameProgressProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось открыть партию')),
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final latest = ref.watch(latestGameProgressProvider);
    return GameMenuScreen(
      actions: [
        latest.when(
          skipLoadingOnRefresh: false,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Column(
            children: [
              const Text('Не удалось загрузить сохранение'),
              TextButton(
                onPressed: () => ref.invalidate(latestGameProgressProvider),
                child: const Text('Повторить'),
              ),
            ],
          ),
          data: (saved) {
            var resume = saved;
            if (resume != null) {
              try {
                readDemoCells(resume);
              } on FormatException {
                resume = null;
              }
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (saved != null && resume == null)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text('Не удалось восстановить сохранённое поле'),
                  ),
                FilledButton(
                  onPressed: _opening ? null : () => _open(resume),
                  child: Text(
                    resume == null ? 'Начать тестовую партию' : 'Продолжить',
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
