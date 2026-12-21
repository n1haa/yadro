import 'package:game_core/game_core.dart';

final class MemoryGameLedger implements GameLedger {
  final _games = <String, Map<String, String>>{};
  Future<void> _tail = Future.value();

  @override
  Future<T> transaction<T>(
    String gameId,
    Future<T> Function(GameLedgerTransaction) action,
  ) {
    final result = _tail.then((_) async {
      final working = Map<String, String>.of(_games[gameId] ?? {});
      final value = await action(_MemoryLedgerTransaction(working));
      _games[gameId] = working;
      return value;
    });
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}

class _MemoryLedgerTransaction implements GameLedgerTransaction {
  _MemoryLedgerTransaction(this.entries);
  final Map<String, String> entries;

  @override
  Future<String?> read(String key) async => entries[key];

  @override
  Future<bool> putOnce(String key, String value) async {
    if (entries.containsKey(key)) return false;
    entries[key] = value;
    return true;
  }

  @override
  Future<void> put(String key, String value) async {
    entries[key] = value;
  }

  @override
  Future<int> countPrefix(String prefix) async =>
      entries.keys.where((key) => key.startsWith(prefix)).length;
}
