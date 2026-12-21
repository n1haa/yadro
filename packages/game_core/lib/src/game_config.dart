enum GameFeature {
  audio,
  analytics,
  bannerAds,
  rewardedAds,
  payments,
  reviews,
  achievements,
  dailyTasks,
  notifications,
}

enum GameEnvironment { sandbox, production }

/// Configuration supplied independently by each host application.
final class GameConfig {
  GameConfig({
    required this.gameId,
    required this.title,
    required this.seedColor,
    Set<GameFeature> features = const {},
    Map<GameFeature, String> integrationIds = const {},
    this.environment = GameEnvironment.sandbox,
    this.paymentConsoleId,
  }) : features = Set.unmodifiable(features),
       integrationIds = Map.unmodifiable(integrationIds) {
    if (!isValidGameId(gameId)) {
      throw ArgumentError.value(gameId, 'gameId', 'Invalid game identifier');
    }
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'Title must not be empty');
    }
    if (seedColor < 0 || seedColor > 0xffffffff) {
      throw ArgumentError.value(seedColor, 'seedColor', 'Expected ARGB color');
    }
  }

  final String gameId;
  final String title;
  final int seedColor;
  final Set<GameFeature> features;

  /// Public SDK identifiers supplied by the app, never credentials.
  final Map<GameFeature, String> integrationIds;
  final GameEnvironment environment;
  final String? paymentConsoleId;

  static bool isValidGameId(String value) =>
      RegExp(r'^[a-z0-9][a-z0-9_-]*$').hasMatch(value);

  static const _requiresIdentifier = {
    GameFeature.analytics,
    GameFeature.bannerAds,
    GameFeature.rewardedAds,
    GameFeature.payments,
  };

  bool isEnabled(GameFeature feature) {
    if (!features.contains(feature)) return false;
    if (!_requiresIdentifier.contains(feature)) return true;
    final identifier = integrationIds[feature];
    if (identifier == null || identifier.isEmpty) return false;
    return switch (feature) {
      GameFeature.analytics =>
        (environment == GameEnvironment.sandbox &&
                identifier == 'demo-analytics') ||
            RegExp(
              r'^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$',
            ).hasMatch(identifier),
      GameFeature.bannerAds => _validAd(identifier, 'demo-banner-yandex'),
      GameFeature.rewardedAds => _validAd(identifier, 'demo-rewarded-yandex'),
      GameFeature.payments =>
        RegExp(r'^[a-zA-Z0-9_.-]+$').hasMatch(identifier) &&
            (environment == GameEnvironment.sandbox ||
                (paymentConsoleId != null &&
                    RegExp(r'^\d+$').hasMatch(paymentConsoleId!))),
      _ => true,
    };
  }

  bool _validAd(String id, String demoId) =>
      environment == GameEnvironment.sandbox
      ? id == demoId
      : RegExp(r'^R-M-\d+-\d+$').hasMatch(id);

  List<String> get diagnostics => List.unmodifiable(
    features
        .where((feature) => !isEnabled(feature))
        .map((feature) => '${feature.name}: missing or invalid SDK identifier'),
  );
}
