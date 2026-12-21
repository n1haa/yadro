import 'package:game_core/game_core.dart';

final class RecordingAnalyticsDriver implements AnalyticsDriver {
  final events = <GameAnalyticsEvent>[];
  bool fail = false;
  @override
  Future<void> report(GameAnalyticsEvent event) async {
    if (fail) throw StateError('Test analytics failure');
    events.add(event);
  }
}

final class RecordingAudioDriver implements AudioDriver {
  final operations = <String>[];
  @override
  Future<void> startMusic(String asset) async {
    operations.add('music:$asset');
  }

  @override
  Future<void> stopMusic() async {
    operations.add('stopMusic');
  }

  @override
  Future<void> playEffect(String asset) async {
    operations.add('effect:$asset');
  }

  @override
  Future<void> stopEffects() async {
    operations.add('stopEffects');
  }

  @override
  Future<void> vibrate() async {
    operations.add('vibrate');
  }

  @override
  Future<void> dispose() async {
    operations.add('dispose');
  }
}

final class TestRewardedAdDriver implements RewardedAdDriver {
  bool reward = true;
  bool duplicateReward = false;
  RewardedAdEnd end = RewardedAdEnd.closed;
  int shows = 0;

  @override
  Future<RewardedAdEnd> show({
    required String unitId,
    required void Function() onShown,
    required void Function() onRewarded,
  }) async {
    shows++;
    if (end != RewardedAdEnd.closed) return end;
    onShown();
    if (reward) onRewarded();
    if (reward && duplicateReward) onRewarded();
    return end;
  }
}

/// Uses its own ledger namespace to simulate the payment provider's records.
final class TestPaymentDriver implements PaymentDriver {
  TestPaymentDriver(this.market, String gameId)
    : _marketId = 'test-market_$gameId';
  final GameLedger market;
  final String _marketId;
  PaymentStatus? nextPurchase;
  bool offline = false;
  bool failAcknowledgement = false;
  int acknowledgements = 0;

  @override
  Future<PaymentOutcome> restore(String productId) async {
    if (offline) return const PaymentOutcome(PaymentStatus.unavailable);
    return market.transaction(_marketId, (tx) async {
      final receipt = await tx.read('product/$productId');
      if (receipt == null) return const PaymentOutcome(PaymentStatus.notOwned);
      return PaymentOutcome.confirmed(
        PurchaseReceipt(
          receipt,
          needsAcknowledgement: await tx.read('ack/$receipt') == null,
        ),
      );
    });
  }

  @override
  Future<PaymentOutcome> purchase(String productId) async {
    if (offline) return const PaymentOutcome(PaymentStatus.unavailable);
    final next = nextPurchase;
    nextPurchase = null;
    if (next != null && next != PaymentStatus.confirmed)
      return PaymentOutcome(next);
    await market.transaction(
      _marketId,
      (tx) => tx.putOnce('product/$productId', 'test-$productId'),
    );
    return restore(productId);
  }

  @override
  Future<void> acknowledge(PurchaseReceipt receipt) async {
    if (failAcknowledgement) throw StateError('Test acknowledgement failure');
    acknowledgements++;
    await market.transaction(
      _marketId,
      (tx) => tx.put('ack/${receipt.id}', '1'),
    );
  }
}

final class TestReviewDriver implements ReviewDriver {
  bool available = true;
  int shown = 0;
  @override
  Future<bool> prepare() async => available;
  @override
  Future<void> show() async {
    shown++;
  }
}

final class TestReminderDriver implements ReminderDriver {
  bool permitted = true;
  int permissionRequests = 0;
  final scheduled = <int, ReminderTime>{};
  @override
  Future<bool> hasPermission() async => permitted;
  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permitted;
  }

  @override
  Future<void> scheduleDaily(
    int id,
    ReminderTime time,
    String title,
    String body,
  ) async {
    scheduled[id] = time;
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
  }
}
