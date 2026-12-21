import 'package:game_core/game_core.dart';
import 'package:material_ui/material_ui.dart';

class GameActionButton extends StatelessWidget {
  const GameActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = true,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) => primary
      ? FilledButton(onPressed: onPressed, child: Text(label))
      : OutlinedButton(onPressed: onPressed, child: Text(label));
}

class GameLoadingView extends StatelessWidget {
  const GameLoadingView({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class GameErrorView extends StatelessWidget {
  const GameErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          GameActionButton(label: 'Повторить', onPressed: onRetry),
        ],
      ),
    ),
  );
}

enum GamePauseAction { resume, menu }

Future<GamePauseAction?> showGamePauseDialog(BuildContext context) =>
    showDialog<GamePauseAction>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Пауза'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GameActionButton(
              label: 'Продолжить',
              onPressed: () => Navigator.pop(context, GamePauseAction.resume),
            ),
            const SizedBox(height: 8),
            GameActionButton(
              label: 'В меню',
              primary: false,
              onPressed: () => Navigator.pop(context, GamePauseAction.menu),
            ),
          ],
        ),
      ),
    );

enum GameVictoryAction { menu, next }

Future<GameVictoryAction?> showGameVictoryDialog(
  BuildContext context, {
  required GameProgress progress,
  VictoryResult? result,
  bool hasNext = false,
}) => showDialog<GameVictoryAction>(
  context: context,
  barrierDismissible: false,
  builder: (context) => AlertDialog(
    title: const Text('Победа!'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Ходов: ${progress.moves}'),
          Text('Время: ${progress.activeTime.inSeconds} с'),
          Text('Подсказок: ${progress.hintsUsed}'),
          for (final achievement in result?.achievements ?? <GameAchievement>{})
            Text(switch (achievement) {
              GameAchievement.firstVictory => 'Награда за первую победу',
              GameAchievement.tenLevels => 'Награда за 10 разных уровней',
            }),
          if (result?.dailyReward == true)
            const Text('Ежедневное задание выполнено'),
          const SizedBox(height: 16),
          if (hasNext) ...[
            GameActionButton(
              label: 'Следующий уровень',
              onPressed: () => Navigator.pop(context, GameVictoryAction.next),
            ),
            const SizedBox(height: 8),
          ],
          GameActionButton(
            label: 'В меню',
            primary: !hasNext,
            onPressed: () => Navigator.pop(context, GameVictoryAction.menu),
          ),
        ],
      ),
    ),
  ),
);
