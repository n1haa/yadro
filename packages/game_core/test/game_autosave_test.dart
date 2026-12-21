import 'dart:async';

import 'package:game_core/game_core.dart';
import 'package:test/test.dart';

class ControlledStore implements GameProgressStore {
  final writes = <GameProgress>[];
  final pending = <Completer<void>>[];

  @override
  Future<void> save(GameProgress progress) {
    writes.add(progress);
    final completer = Completer<void>();
    pending.add(completer);
    return completer.future;
  }

  @override
  Future<GameProgress?> load(GameProgressKey key) async => null;

  @override
  Future<GameProgress?> latestInProgress(String gameId) async => null;
  @override
  Future<List<GameProgress>> completed(String gameId) async => [];
}

void main() {
  final key = GameProgressKey(gameId: 'puzzle', levelId: 'demo', revision: 1);

  GameProgress snapshot(int moves) => GameProgress(
    key: key,
    attemptId: 'attempt',
    stateJson: '{"moves":$moves}',
    updatedAt: DateTime.utc(2026, 12, 21, 12, 0, moves),
    moves: moves,
  );

  Future<void> nextTurn() => Future<void>.delayed(Duration.zero);

  test('rapid moves persist in submission order without overlap', () async {
    final store = ControlledStore();
    final autosave = GameAutosave(store: store, key: key);
    final first = autosave.record(snapshot(1));
    final second = autosave.record(snapshot(2));
    final third = autosave.record(snapshot(3));
    final flush = autosave.flush();

    await nextTurn();
    expect(store.writes.map((p) => p.moves), [1]);
    store.pending[0].complete();
    await first;
    await nextTurn();
    expect(store.writes.map((p) => p.moves), [1, 2]);
    store.pending[1].complete();
    await second;
    await nextTurn();
    expect(store.writes.map((p) => p.moves), [1, 2, 3]);
    store.pending[2].complete();
    await third;
    await flush;
    expect(store.writes, hasLength(3));
  });

  test('flush retries the failed checkpoint before later moves', () async {
    final store = ControlledStore();
    final autosave = GameAutosave(store: store, key: key);
    final first = autosave.record(snapshot(1));
    final failed = expectLater(first, throwsStateError);
    final flush = autosave.flush();
    final second = autosave.record(snapshot(2));

    await nextTurn();
    store.pending[0].completeError(StateError('disk error'));
    await failed;
    await nextTurn();
    expect(store.writes.map((p) => p.moves), [1, 1]);
    store.pending[1].complete();
    await flush;
    await nextTurn();
    expect(store.writes.map((p) => p.moves), [1, 1, 2]);
    store.pending[2].complete();
    await second;
  });

  test('a later move recovers from a previous failed save', () async {
    final store = ControlledStore();
    final autosave = GameAutosave(store: store, key: key);
    final first = autosave.record(snapshot(1));
    final failed = expectLater(first, throwsStateError);
    final second = autosave.record(snapshot(2));
    await nextTurn();
    store.pending[0].completeError(StateError('disk error'));
    await failed;
    await nextTurn();
    store.pending[1].complete();
    await second;
    await autosave.flush();
    expect(store.writes.map((p) => p.moves), [1, 2]);
  });
}
