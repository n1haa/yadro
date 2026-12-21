import 'package:game_core/game_core.dart';
import 'package:test/test.dart';

void main() {
  test('game configurations are independent and immutable', () {
    final features = {GameFeature.analytics, GameFeature.achievements};
    final ids = {GameFeature.analytics: 'demo-analytics'};
    final first = GameConfig(
      gameId: 'first',
      title: 'First',
      seedColor: 0xff386a20,
      features: features,
      integrationIds: ids,
    );
    final second = GameConfig(
      gameId: 'second',
      title: 'Second',
      seedColor: 0xff205a80,
    );

    features.clear();
    ids.clear();
    expect(first.isEnabled(GameFeature.analytics), isTrue);
    expect(first.isEnabled(GameFeature.achievements), isTrue);
    expect(second.isEnabled(GameFeature.analytics), isFalse);
    expect(first.seedColor, isNot(second.seedColor));
    expect(() => first.features.clear(), throwsUnsupportedError);
    expect(() => first.integrationIds.clear(), throwsUnsupportedError);
  });

  test('integrations with missing identifiers are disabled', () {
    final config = GameConfig(
      gameId: 'example',
      title: 'Example',
      seedColor: 0xff386a20,
      features: {
        GameFeature.analytics,
        GameFeature.bannerAds,
        GameFeature.reviews,
      },
      integrationIds: {GameFeature.bannerAds: ' '},
    );

    expect(config.isEnabled(GameFeature.analytics), isFalse);
    expect(config.isEnabled(GameFeature.bannerAds), isFalse);
    expect(config.isEnabled(GameFeature.reviews), isTrue);
    expect(config.diagnostics, hasLength(2));
  });

  test('invalid game identifier is rejected', () {
    expect(
      () => GameConfig(gameId: 'bad.id', title: 'Example', seedColor: 0),
      throwsArgumentError,
    );
  });

  test(
    'production configuration refuses test ad identifiers and missing console ID',
    () {
      final config = GameConfig(
        gameId: 'live-game',
        title: 'Live',
        seedColor: 0xff225588,
        environment: GameEnvironment.production,
        features: {
          GameFeature.bannerAds,
          GameFeature.rewardedAds,
          GameFeature.payments,
        },
        integrationIds: {
          GameFeature.bannerAds: 'demo-banner-yandex',
          GameFeature.rewardedAds: 'R-M-123-45',
          GameFeature.payments: 'remove-banners',
        },
      );
      expect(config.isEnabled(GameFeature.bannerAds), isFalse);
      expect(config.isEnabled(GameFeature.rewardedAds), isTrue);
      expect(config.isEnabled(GameFeature.payments), isFalse);
    },
  );
}
