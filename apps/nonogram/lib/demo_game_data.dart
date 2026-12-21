import 'dart:convert';
import 'dart:math';

import 'package:game_core/game_core.dart';

const demoLevelId = 'storage-demo';
const demoRevision = 1;
const demoCellCount = 9;

GameProgress newDemoProgress(String gameId) {
  final now = DateTime.now();
  return GameProgress(
    key: GameProgressKey(
      gameId: gameId,
      levelId: demoLevelId,
      revision: demoRevision,
    ),
    attemptId:
        '${now.microsecondsSinceEpoch}-${Random.secure().nextInt(0x7fffffff)}',
    stateJson: encodeDemoCells(List<bool>.filled(demoCellCount, false)),
    updatedAt: now,
  );
}

String encodeDemoCells(List<bool> cells) => jsonEncode({'cells': cells});

List<bool> readDemoCells(GameProgress progress) {
  final cells = progress.state['cells'];
  if (progress.key.levelId != demoLevelId ||
      progress.key.revision != demoRevision ||
      progress.schemaVersion != 1 ||
      cells is! List ||
      cells.length != demoCellCount ||
      cells.any((cell) => cell is! bool)) {
    throw const FormatException('Unsupported demo game state');
  }
  return List<bool>.from(cells);
}
