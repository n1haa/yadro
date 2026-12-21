import 'game_progress.dart';
import 'game_progress_store.dart';

/// One queue per playing session. Each submitted checkpoint is written in order.
final class GameAutosave {
  GameAutosave({required GameProgressStore store, required this.key})
    : _store = store;

  final GameProgressStore _store;
  final GameProgressKey key;

  Future<void> _tail = Future.value();
  GameProgress? _latest;
  int _submitted = 0;
  int _persisted = 0;

  Future<void> record(GameProgress progress) {
    if (progress.key != key) {
      throw ArgumentError.value(
        progress.key,
        'progress',
        'Unexpected save key',
      );
    }
    _latest = progress;
    return _enqueue(progress, ++_submitted);
  }

  /// Waits for queued writes and retries the latest checkpoint if it failed.
  ///
  /// Newer checkpoints submitted during this call are queued after the flush.
  Future<void> flush() {
    final snapshot = _latest;
    if (snapshot == null) return _tail;
    return _enqueue(snapshot, _submitted);
  }

  Future<void> _enqueue(GameProgress progress, int sequence) {
    final write = _tail.then((_) async {
      if (_persisted >= sequence) return;
      await _store.save(progress);
      _persisted = sequence;
    });

    // Expose the failure to this caller while keeping the queue usable.
    _tail = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }
}
