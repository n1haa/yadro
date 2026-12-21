import 'package:flutter/foundation.dart';
import 'package:flutter_rustore_review/flutter_rustore_review.dart';
import 'package:game_core/game_core.dart';

final class RuStoreReviewDriver implements ReviewDriver {
  RuStoreReviewDriver(this.config);
  final GameConfig config;

  @override
  Future<bool> prepare() async {
    if (kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android ||
        !config.isEnabled(GameFeature.reviews))
      return false;
    try {
      await RustoreReviewClient.initialize();
      await RustoreReviewClient.request();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> show() => RustoreReviewClient.review();
}
