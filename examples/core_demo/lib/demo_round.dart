import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_core/game_core.dart';
import 'package:game_ui/game_ui.dart';
import 'package:material_ui/material_ui.dart';

class DemoRound extends ConsumerStatefulWidget {
  const DemoRound({super.key, required this.initial});
  final GameProgress initial;
  @override
  ConsumerState<DemoRound> createState() => _DemoRoundState();
}

class _DemoRoundState extends ConsumerState<DemoRound> {
  late GameProgress _progress;
  late GameAutosave _autosave;
  late GameModules _modules;
  late AppLifecycleListener _lifecycle;
  final _clock = Stopwatch();
  bool _busy = false;
  bool _closing = false;
  bool _allowPop = false;
  bool _failed = false;
  bool _victoryShown = false;
  bool _paused = false;
  bool? _freeAvailable;
  bool get _playing => _progress.status == GameProgressStatus.inProgress;
  int get _count => _progress.state['count'] as int;
  static const _target = 3;

  @override
  void initState() {
    super.initState();
    _progress = widget.initial;
    _modules = ref.read(gameModulesProvider);
    _autosave = GameAutosave(
      store: ref.read(gameProgressStoreProvider),
      key: _progress.key,
    );
    if (WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      _clock.start();
    }
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (state == AppLifecycleState.resumed &&
            _playing &&
            !_closing &&
            !_paused) {
          _clock.start();
        } else if (_clock.isRunning) {
          _clock.stop();
          if (_playing) unawaited(_checkpoint());
        }
      },
    );
    final audio = _modules.audio;
    if (audio != null) unawaited(audio.selectMusic('audio/music.wav'));
    unawaited(_refreshHint());
  }

  Future<void> _refreshHint() async {
    final available = await _modules.hints?.canUseFree(_progress) ?? false;
    if (mounted) setState(() => _freeAvailable = available);
  }

  GameProgress _snapshot() => _progress.copyWith(
    activeTime: widget.initial.activeTime + _clock.elapsed,
    updatedAt: DateTime.now(),
  );

  Future<void> _persist(GameProgress progress) async {
    if (!mounted) return;
    setState(() {
      _progress = progress;
      _failed = false;
    });
    try {
      await _autosave.record(progress);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
      rethrow;
    }
  }

  Future<void> _checkpoint() async {
    try {
      await _persist(_snapshot());
    } catch (_) {
      await _retry();
    }
  }

  Future<void> _advance(GameProgress checkpoint, {bool move = false}) async {
    final count = _count + 1;
    final won = count >= _target;
    if (won) _clock.stop();
    await _persist(
      checkpoint.copyWith(
        stateJson: jsonEncode({'count': count}),
        moves: checkpoint.moves + (move ? 1 : 0),
        status: won
            ? GameProgressStatus.completed
            : GameProgressStatus.inProgress,
        activeTime: widget.initial.activeTime + _clock.elapsed,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> _move() async {
    if (_busy || !_playing) return;
    setState(() => _busy = true);
    try {
      final audio = _modules.audio;
      if (audio != null) {
        unawaited(audio.playEffect('audio/step.wav'));
        unawaited(audio.vibrate());
      }
      await _advance(_progress, move: true);
      if (!_playing) await _victory();
    } catch (_) {
      // The latest checkpoint remains queued for retry.
    } finally {
      await _refreshHint();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _hint() async {
    final hints = _modules.hints;
    if (hints == null || _busy || !_playing || _freeAvailable == null) return;
    setState(() => _busy = true);
    try {
      final result = await hints.request(
        _progress,
        (checkpoint, _) => _advance(checkpoint),
      );
      if (result == HintResult.applied && !_playing) {
        await _victory();
      } else if (result != HintResult.applied && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Подсказка недоступна')));
      }
    } finally {
      await _refreshHint();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _retry() async {
    try {
      await _autosave.flush();
      if (mounted) setState(() => _failed = false);
      if (!_playing && !_closing && mounted) await _victory();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _victory() async {
    if (!mounted || _victoryShown) return;
    await _autosave.flush();
    if (!mounted || _victoryShown) return;
    _victoryShown = true;
    VictoryResult? result;
    try {
      result = await _modules.retention?.recordVictory(_progress);
    } catch (_) {
      // The completed checkpoint is reconciled on the next launch.
    }
    if (!mounted) return;
    await showGameVictoryDialog(context, progress: _progress, result: result);
    if (!mounted) return;
    await _close();
    final reviews = _modules.reviews;
    if (reviews != null && result?.firstRegistration == true) {
      unawaited(reviews.maybeRequest());
    }
  }

  Future<void> _pause() async {
    if (_busy || !_playing || _paused) return;
    _paused = true;
    _clock.stop();
    await _checkpoint();
    if (!mounted) return;
    final action = await showGamePauseDialog(context);
    if (action == GamePauseAction.menu) {
      await _close();
    } else if (mounted) {
      _paused = false;
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _clock.start();
      }
    }
  }

  Future<void> _close() async {
    if (_closing || !mounted) return;
    setState(() => _closing = true);
    _clock.stop();
    if (_playing) {
      try {
        await _persist(_snapshot());
      } catch (_) {}
    }
    try {
      await _autosave.flush();
    } catch (_) {
      if (mounted)
        setState(() {
          _closing = false;
          _paused = false;
          _failed = true;
        });
      if (_playing &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _clock.start();
      }
      return;
    }
    if (!mounted) return;
    setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _clock.stop();
    final audio = _modules.audio;
    if (audio != null) unawaited(audio.selectMusic(null));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
    canPop: _allowPop,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !_busy) unawaited(_pause());
    },
    child: Scaffold(
      appBar: AppBar(title: Text('Тестовый счёт · ${_progress.key.levelId}')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  '$_count / $_target',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: 16),
                Text(
                  'Ходов: ${_progress.moves} · Подсказок: ${_progress.hintsUsed}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                GameActionButton(
                  label: 'Отметить',
                  onPressed: _busy || !_playing ? null : _move,
                ),
                const SizedBox(height: 8),
                GameActionButton(
                  label: _freeAvailable == true
                      ? 'Бесплатная подсказка'
                      : 'Видео за подсказку',
                  primary: false,
                  onPressed: _busy || !_playing || _freeAvailable == null
                      ? null
                      : _hint,
                ),
                if (_failed) ...[
                  const Text(
                    'Прогресс ожидает сохранения',
                    textAlign: TextAlign.center,
                  ),
                  GameActionButton(
                    label: 'Повторить сохранение',
                    primary: false,
                    onPressed: _retry,
                  ),
                ],
                const SizedBox(height: 8),
                GameActionButton(
                  label: 'Пауза',
                  primary: false,
                  onPressed: _busy ? null : _pause,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
