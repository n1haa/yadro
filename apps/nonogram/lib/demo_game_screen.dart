import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_core/game_core.dart';
import 'package:game_ui/game_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'demo_game_data.dart';

/// Demonstrates persistence before the actual nonogram rules are implemented.
class DemoGameScreen extends ConsumerStatefulWidget {
  const DemoGameScreen({super.key, required this.initialProgress});

  final GameProgress initialProgress;

  @override
  ConsumerState<DemoGameScreen> createState() => _DemoGameScreenState();
}

enum _SaveStatus { saving, saved, failed }

class _DemoGameScreenState extends ConsumerState<DemoGameScreen> {
  late GameProgress _progress;
  late final GameAutosave _autosave;
  late final AppLifecycleListener _lifecycle;
  final Stopwatch _activeClock = Stopwatch();
  _SaveStatus _saveStatus = _SaveStatus.saved;
  int _change = 0;
  bool _closing = false;
  bool _allowPop = false;

  bool get _inProgress => _progress.status == GameProgressStatus.inProgress;

  @override
  void initState() {
    super.initState();
    _progress = widget.initialProgress;
    _autosave = GameAutosave(
      store: ref.read(gameProgressStoreProvider),
      key: _progress.key,
    );
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (_inProgress &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed)) {
      _activeClock.start();
    }
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycleChange);
  }

  void _onLifecycleChange(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_inProgress && !_closing) _activeClock.start();
    } else if (_activeClock.isRunning) {
      _activeClock.stop();
      unawaited(_checkpointOnSuspend());
    }
  }

  Future<void> _checkpointOnSuspend() async {
    await _record(_snapshot());
    if (mounted && _saveStatus == _SaveStatus.failed) {
      await _retry();
    }
  }

  GameProgress _snapshot({
    String? stateJson,
    int? moves,
    GameProgressStatus? status,
  }) => _progress.copyWith(
    stateJson: stateJson,
    moves: moves,
    status: status,
    activeTime: widget.initialProgress.activeTime + _activeClock.elapsed,
    updatedAt: DateTime.now(),
  );

  Future<void> _record(GameProgress progress) async {
    final change = ++_change;
    setState(() {
      _progress = progress;
      _saveStatus = _SaveStatus.saving;
    });
    try {
      await _autosave.record(progress);
      if (mounted && change == _change) {
        setState(() => _saveStatus = _SaveStatus.saved);
      }
    } catch (_) {
      if (mounted && change == _change) {
        setState(() => _saveStatus = _SaveStatus.failed);
      }
    }
  }

  void _move(int index) {
    if (_closing || !_inProgress) return;
    final cells = readDemoCells(_progress);
    cells[index] = !cells[index];
    unawaited(
      _record(
        _snapshot(
          stateJson: encodeDemoCells(cells),
          moves: _progress.moves + 1,
        ),
      ),
    );
  }

  void _complete() {
    if (_closing || !_inProgress) return;
    _activeClock.stop();
    unawaited(_record(_snapshot(status: GameProgressStatus.completed)));
  }

  Future<void> _retry() async {
    final change = _change;
    setState(() => _saveStatus = _SaveStatus.saving);
    try {
      await _autosave.flush();
      if (mounted && change == _change) {
        setState(() => _saveStatus = _SaveStatus.saved);
      }
    } catch (_) {
      if (mounted && change == _change) {
        setState(() => _saveStatus = _SaveStatus.failed);
      }
    }
  }

  Future<void> _close() async {
    if (_closing) return;
    setState(() => _closing = true);
    _activeClock.stop();
    await _record(_snapshot());
    try {
      await _autosave.flush();
    } catch (_) {
      if (mounted) {
        if (_inProgress &&
            WidgetsBinding.instance.lifecycleState ==
                AppLifecycleState.resumed) {
          _activeClock.start();
        }
        setState(() {
          _closing = false;
          _saveStatus = _SaveStatus.failed;
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _saveStatus = _SaveStatus.saved;
      _allowPop = true;
    });
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _activeClock.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cells = readDemoCells(_progress);
    return PopScope<void>(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Тестовая партия')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ListView(
                padding: const EdgeInsets.all(24),
                shrinkWrap: true,
                children: [
                  Text('Ходов: ${_progress.moves}'),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    children: [
                      for (var index = 0; index < cells.length; index++)
                        Semantics(
                          selected: cells[index],
                          label: 'Клетка ${index + 1}',
                          child: OutlinedButton(
                            key: ValueKey('demo-cell-$index'),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              backgroundColor: cells[index]
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer
                                  : null,
                            ),
                            onPressed: _closing || !_inProgress
                                ? null
                                : () => _move(index),
                            child: Icon(
                              cells[index] ? Icons.check : Icons.crop_square,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    switch (_saveStatus) {
                      _SaveStatus.saving => 'Сохранение…',
                      _SaveStatus.saved => 'Прогресс сохранён',
                      _SaveStatus.failed => 'Не удалось сохранить прогресс',
                    },
                    key: const ValueKey('save-status'),
                    textAlign: TextAlign.center,
                  ),
                  if (_saveStatus == _SaveStatus.failed)
                    TextButton(
                      onPressed: _closing ? null : _retry,
                      child: const Text('Повторить сохранение'),
                    ),
                  const SizedBox(height: 16),
                  if (_inProgress)
                    FilledButton(
                      onPressed: _closing ? null : _complete,
                      child: const Text('Завершить партию'),
                    )
                  else
                    const Text('Партия завершена', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _closing ? null : _close,
                    child: const Text('В меню'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
