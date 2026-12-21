import 'dart:async';

import 'game_analytics.dart';
import 'game_config.dart';
import 'game_ledger.dart';

enum BannerEntitlement { unknown, notOwned, owned }

enum PaymentStatus {
  confirmed,
  notOwned,
  pending,
  cancelled,
  unavailable,
  failed,
}

final class PurchaseReceipt {
  const PurchaseReceipt(this.id, {required this.needsAcknowledgement});
  final String id;
  final bool needsAcknowledgement;
}

final class PaymentOutcome {
  const PaymentOutcome(this.status) : receipt = null;
  const PaymentOutcome.confirmed(PurchaseReceipt this.receipt)
    : status = PaymentStatus.confirmed;
  final PaymentStatus status;
  final PurchaseReceipt? receipt;
}

abstract interface class PaymentDriver {
  Future<PaymentOutcome> restore(String productId);
  Future<PaymentOutcome> purchase(String productId);
  Future<void> acknowledge(PurchaseReceipt receipt);
}

/// A successful SDK ownership check is required before displaying banners when
/// an ad-removal product is configured. Test and production entitlements differ.
final class GamePayments {
  GamePayments(this.config, this.ledger, this.driver, {this.analytics});

  final GameConfig config;
  final GameLedger ledger;
  final PaymentDriver driver;
  final GameAnalytics? analytics;
  final _changes = StreamController<BannerEntitlement>.broadcast(sync: true);
  BannerEntitlement _state = BannerEntitlement.unknown;
  bool _busy = false;
  bool _closed = false;

  BannerEntitlement get entitlement => _state;
  Stream<BannerEntitlement> get changes => _changes.stream;
  bool get bannerAllowed =>
      config.isEnabled(GameFeature.bannerAds) &&
      _state == BannerEntitlement.notOwned;
  bool get canPurchase =>
      !_busy && bannerAllowed && config.isEnabled(GameFeature.payments);
  String get _cacheKey =>
      'entitlement/${config.environment.name}/remove-banners';

  Future<PaymentOutcome> restore() async {
    if (_busy || _closed) return const PaymentOutcome(PaymentStatus.pending);
    final previous = _state;
    _busy = true;
    _set(BannerEntitlement.unknown);
    try {
      if (!config.features.contains(GameFeature.payments)) {
        final cached = await ledger.transaction(
          config.gameId,
          (tx) => tx.read(_cacheKey),
        );
        _set(
          cached == 'owned'
              ? BannerEntitlement.owned
              : config.integrationIds.containsKey(GameFeature.payments)
              ? BannerEntitlement.unknown
              : BannerEntitlement.notOwned,
        );
        return const PaymentOutcome(PaymentStatus.unavailable);
      }
      if (!config.isEnabled(GameFeature.payments))
        return const PaymentOutcome(PaymentStatus.unavailable);
      final result = await driver.restore(
        config.integrationIds[GameFeature.payments]!,
      );
      final applied = await _apply(result);
      if (applied.status == PaymentStatus.confirmed &&
          previous != BannerEntitlement.owned)
        _event(GameEventType.purchaseRestored);
      return applied;
    } catch (_) {
      return const PaymentOutcome(PaymentStatus.failed);
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<PaymentOutcome> purchase() async {
    if (!canPurchase || _closed)
      return const PaymentOutcome(PaymentStatus.unavailable);
    _busy = true;
    _set(BannerEntitlement.unknown);
    _event(GameEventType.purchaseStarted);
    try {
      final product = config.integrationIds[GameFeature.payments]!;
      final result = await driver.purchase(product);
      final applied = await _apply(result);
      switch (applied.status) {
        case PaymentStatus.confirmed:
          _event(GameEventType.purchaseCompleted);
        case PaymentStatus.cancelled:
          _event(GameEventType.purchaseCancelled);
          try {
            await _apply(await driver.restore(product));
          } catch (_) {}
        case PaymentStatus.failed:
        case PaymentStatus.unavailable:
          _event(GameEventType.purchaseFailed);
        case PaymentStatus.pending:
        case PaymentStatus.notOwned:
          break;
      }
      return applied;
    } catch (_) {
      _event(GameEventType.purchaseFailed);
      return const PaymentOutcome(PaymentStatus.failed);
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<PaymentOutcome> _apply(PaymentOutcome outcome) async {
    if (outcome.status == PaymentStatus.confirmed && outcome.receipt == null) {
      _set(BannerEntitlement.unknown);
      return const PaymentOutcome(PaymentStatus.pending);
    }
    if (outcome.status == PaymentStatus.confirmed && outcome.receipt != null) {
      // Grant and persist the non-consumable entitlement before acknowledging delivery.
      try {
        await ledger.transaction(
          config.gameId,
          (tx) => tx.put(_cacheKey, 'owned'),
        );
      } catch (_) {
        _set(BannerEntitlement.unknown);
        return const PaymentOutcome(PaymentStatus.pending);
      }
      _set(BannerEntitlement.owned);
      final receipt = outcome.receipt!;
      if (receipt.needsAcknowledgement) {
        try {
          await driver.acknowledge(receipt);
        } catch (_) {
          // A confirmed purchase remains granted. Restore retries acknowledgement.
        }
      }
    } else if (outcome.status == PaymentStatus.notOwned) {
      await ledger.transaction(
        config.gameId,
        (tx) => tx.put(_cacheKey, 'not-owned'),
      );
      _set(BannerEntitlement.notOwned);
    } else {
      _set(BannerEntitlement.unknown);
    }
    return outcome;
  }

  void _set(BannerEntitlement state) {
    _state = state;
    _notify();
  }

  void _notify() {
    if (!_closed) _changes.add(_state);
  }

  void _event(GameEventType type) {
    final tracker = analytics;
    if (tracker != null) unawaited(tracker.track(type));
  }

  Future<void> dispose() async {
    _closed = true;
    await _changes.close();
  }
}
