import 'package:flutter/foundation.dart';
import 'package:flutter_rustore_pay/api/flutter_rustore_pay_client.dart';
import 'package:flutter_rustore_pay/model/acknowledgement_state.dart';
import 'package:flutter_rustore_pay/model/preferred_purchase_type.dart';
import 'package:flutter_rustore_pay/model/product_type.dart';
import 'package:flutter_rustore_pay/model/purchase.dart';
import 'package:flutter_rustore_pay/model/purchase_availability.dart';
import 'package:flutter_rustore_pay/model/ru_store_exception.dart';
import 'package:flutter_rustore_pay/model/user_authorization_status.dart';
import 'package:game_core/game_core.dart';

/// The host must configure the same console application ID and payment return
/// scheme in its Android manifest. Checkout is explicitly enabled by the host.
final class RuStorePaymentDriver implements PaymentDriver {
  RuStorePaymentDriver(this.config, {this.checkoutEnabled = false});

  final GameConfig config;
  final bool checkoutEnabled;

  bool get _configured =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      config.isEnabled(GameFeature.payments) &&
      config.paymentConsoleId != null &&
      RegExp(r'^\d+$').hasMatch(config.paymentConsoleId!);

  bool get _sandbox => config.environment == GameEnvironment.sandbox;
  bool _matchesProduct(String productId) =>
      productId == config.integrationIds[GameFeature.payments];

  Future<bool> _available() async {
    if (!_configured) return false;
    final client = RuStorePayClient.instance;
    return await client.purchaseInteractor.getPurchaseAvailability()
            is Available &&
        await client.userInteractor.getUserAuthorizationStatus() is Authorized;
  }

  @override
  Future<PaymentOutcome> restore(String productId) async {
    if (!_matchesProduct(productId) || !await _available()) {
      return const PaymentOutcome(PaymentStatus.unavailable);
    }
    final purchases = await RuStorePayClient.instance.purchaseInteractor
        .getPurchases(productType: ProductType.nonConsumable);
    var pending = false;
    for (final purchase in purchases.whereType<ProductPurchase>()) {
      if (purchase.productId != productId || purchase.sandbox != _sandbox)
        continue;
      final result = _verify(purchase, productId);
      if (result.status == PaymentStatus.confirmed) return result;
      if (result.status == PaymentStatus.pending) pending = true;
    }
    return PaymentOutcome(
      pending ? PaymentStatus.pending : PaymentStatus.notOwned,
    );
  }

  @override
  Future<PaymentOutcome> purchase(String productId) async {
    if (!checkoutEnabled ||
        !_matchesProduct(productId) ||
        !await _available()) {
      return const PaymentOutcome(PaymentStatus.unavailable);
    }
    final client = RuStorePayClient.instance;
    try {
      final products = await client.productInteractor.getProducts([productId]);
      if (!products.any(
        (product) =>
            product.productId == productId &&
            product.type == ProductType.nonConsumable,
      )) {
        return const PaymentOutcome(PaymentStatus.unavailable);
      }
      final checkout = await client.purchaseInteractor.purchase(
        productId,
        preferredPurchaseType: PreferredPurchaseType.oneStep,
      );
      if (checkout.productId != productId ||
          checkout.sandbox != _sandbox ||
          checkout.productType != ProductType.nonConsumable) {
        return const PaymentOutcome(PaymentStatus.pending);
      }
      final purchase = await client.purchaseInteractor.getPurchase(
        checkout.purchaseId,
      );
      return purchase is ProductPurchase
          ? _verify(purchase, productId)
          : const PaymentOutcome(PaymentStatus.pending);
    } on RuStorePurchaseCancelledException {
      return const PaymentOutcome(PaymentStatus.cancelled);
    } catch (_) {
      return const PaymentOutcome(PaymentStatus.failed);
    }
  }

  PaymentOutcome _verify(ProductPurchase purchase, String productId) {
    if (purchase.productId != productId ||
        purchase.sandbox != _sandbox ||
        purchase.productType != ProductType.nonConsumable ||
        purchase.purchaseId.isEmpty) {
      return const PaymentOutcome(PaymentStatus.pending);
    }
    return switch (purchase.status) {
      ProductPurchaseStatus.confirmed => PaymentOutcome.confirmed(
        PurchaseReceipt(
          purchase.purchaseId,
          needsAcknowledgement:
              purchase.acknowledgementState !=
              AcknowledgementState.acknowledged,
        ),
      ),
      ProductPurchaseStatus.cancelled ||
      ProductPurchaseStatus.rejected ||
      ProductPurchaseStatus.refunded ||
      ProductPurchaseStatus.expired ||
      ProductPurchaseStatus.reversed => const PaymentOutcome(
        PaymentStatus.notOwned,
      ),
      _ => const PaymentOutcome(PaymentStatus.pending),
    };
  }

  @override
  Future<void> acknowledge(PurchaseReceipt receipt) async {
    if (!_configured) throw StateError('Pay SDK unavailable');
    final status = await RuStorePayClient.instance.purchaseInteractor
        .updateAcknowledgementState(
          receipt.id,
          AcknowledgementState.acknowledged,
        );
    if (status != AcknowledgementState.acknowledged) {
      throw StateError('Delivery acknowledgement remains pending');
    }
  }
}
