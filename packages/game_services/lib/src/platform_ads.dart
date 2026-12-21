import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:game_core/game_core.dart';
import 'package:yandex_mobileads/mobile_ads.dart';

bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

final class YandexRewardedAdDriver implements RewardedAdDriver {
  YandexRewardedAdDriver(this.config);
  final GameConfig config;

  @override
  Future<RewardedAdEnd> show({
    required String unitId,
    required void Function() onShown,
    required void Function() onRewarded,
  }) async {
    if (!_android ||
        !config.isEnabled(GameFeature.rewardedAds) ||
        unitId != config.integrationIds[GameFeature.rewardedAds]) {
      return RewardedAdEnd.unavailable;
    }
    RewardedAdLoader? loader;
    RewardedAd? ad;
    final end = Completer<RewardedAdEnd>();
    var active = true;
    void finish(RewardedAdEnd result) {
      if (!end.isCompleted) end.complete(result);
    }

    try {
      await YandexAds.initialize().timeout(const Duration(seconds: 10));
      loader = RewardedAdLoader();
      ad = await loader
          .loadAd(adRequest: AdRequest(adUnitId: unitId))
          .timeout(const Duration(seconds: 25));
      await ad.setAdEventListener(
        eventListener: RewardedAdEventListener(
          onAdShown: () {
            if (active && !end.isCompleted) onShown();
          },
          onRewarded: (_) {
            if (active && !end.isCompleted) onRewarded();
          },
          onAdDismissed: () => finish(RewardedAdEnd.closed),
          onAdFailedToShow: (_) => finish(RewardedAdEnd.failed),
        ),
      );
      await ad.show().timeout(const Duration(seconds: 25));
      return await end.future.timeout(
        const Duration(minutes: 3),
        onTimeout: () => RewardedAdEnd.failed,
      );
    } catch (_) {
      return RewardedAdEnd.failed;
    } finally {
      active = false;
      try {
        loader?.destroy();
      } catch (_) {}
      try {
        await ad?.destroy();
      } catch (_) {}
    }
  }
}

/// Mount this widget only in the common menu banner slot.
class YandexMenuBanner extends StatefulWidget {
  const YandexMenuBanner({super.key, required this.config});
  final GameConfig config;
  @override
  State<YandexMenuBanner> createState() => _YandexMenuBannerState();
}

class _YandexMenuBannerState extends State<YandexMenuBanner> {
  BannerAd? _ad;
  StreamSubscription<BannerAdLoadState>? _subscription;
  int? _width;
  bool _failed = false;
  int _generation = 0;

  Future<void> _load(int width) async {
    final generation = ++_generation;
    final previous = _ad;
    setState(() {
      _ad = null;
    });
    await _subscription?.cancel();
    try {
      await previous?.destroy();
    } catch (_) {}
    if (!mounted || generation != _generation) return;
    try {
      await YandexAds.initialize().timeout(const Duration(seconds: 10));
      if (!mounted || generation != _generation) return;
      final ad = BannerAd(adSize: BannerAdSize.sticky(width: width));
      _subscription = ad.loadStateStream.listen((state) {
        if (mounted &&
            generation == _generation &&
            state is BannerAdLoadStateError) {
          setState(() => _failed = true);
        }
      });
      setState(() {
        _ad = ad;
        _failed = false;
      });
      await ad.load(
        AdRequest(
          adUnitId: widget.config.integrationIds[GameFeature.bannerAds]!,
        ),
      );
    } catch (_) {
      if (mounted && generation == _generation) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_android || !widget.config.isEnabled(GameFeature.bannerAds)) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.floor();
        if (width > 0 && _width != width) {
          _width = width;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _width == width) unawaited(_load(width));
          });
        }
        final ad = _ad;
        return ad == null || _failed
            ? const SizedBox.shrink()
            : AdWidget(bannerAd: ad);
      },
    );
  }

  @override
  void dispose() {
    _generation++;
    unawaited(_subscription?.cancel() ?? Future<void>.value());
    final ad = _ad;
    if (ad != null) unawaited(ad.destroy().catchError((Object _) {}));
    super.dispose();
  }
}
