import 'package:game_core/game_core.dart';
import 'package:test/test.dart';

void main() {
  final key = GameProgressKey(gameId: 'puzzle', levelId: '1', revision: 1);
  final now = DateTime.utc(2026, 12, 21, 12);

  test('save keys use all three components', () {
    expect(key, GameProgressKey(gameId: 'puzzle', levelId: '1', revision: 1));
    expect(
      key,
      isNot(GameProgressKey(gameId: 'other', levelId: '1', revision: 1)),
    );
    expect(
      key,
      isNot(GameProgressKey(gameId: 'puzzle', levelId: '2', revision: 1)),
    );
    expect(
      key,
      isNot(GameProgressKey(gameId: 'puzzle', levelId: '1', revision: 2)),
    );
  });

  test('a checkpoint preserves its attempt and immutable payload', () {
    final first = GameProgress(
      key: key,
      attemptId: 'attempt-a',
      stateJson: '{"cells":[0,1]}',
      updatedAt: now,
    );
    final updated = first.copyWith(
      moves: 1,
      activeTime: const Duration(seconds: 8),
      freeHintsUsed: 1,
      status: GameProgressStatus.completed,
    );
    (first.state['cells'] as List<Object?>)[0] = 4;
    expect(first.state['cells'], [0, 1]);
    expect(first.moves, 0);
    expect(updated.key, first.key);
    expect(updated.attemptId, first.attemptId);
    expect(updated.status, GameProgressStatus.completed);
    expect(updated.activeTime, const Duration(seconds: 8));
  });

  test('malformed payload and negative metrics are rejected', () {
    GameProgress progress(String state, {int moves = 0}) => GameProgress(
      key: key,
      attemptId: 'a',
      stateJson: state,
      updatedAt: now,
      moves: moves,
    );
    expect(() => progress('{'), throwsFormatException);
    expect(() => progress('[]'), throwsFormatException);
    expect(() => progress('{}', moves: -1), throwsArgumentError);
  });
}
