import 'package:appmetrica_plugin/appmetrica_plugin.dart';
import 'package:game_core/game_core.dart';

final class AppMetricaAnalyticsDriver implements AnalyticsDriver {
  AppMetricaAnalyticsDriver(this.config);
  final GameConfig config;
  Future<void>? _activation;

  @override
  Future<void> report(GameAnalyticsEvent event) async {
    if (!config.isEnabled(GameFeature.analytics)) return;
    final id = config.integrationIds[GameFeature.analytics]!;
    if (id == 'demo-analytics') return;
    try {
      await (_activation ??= AppMetrica.activate(
        AppMetricaConfig(
          id,
          locationTracking: false,
          advIdentifiersTracking: false,
          revenueAutoTrackingEnabled: false,
          crashReporting: false,
          flutterCrashReporting: false,
          nativeCrashReporting: false,
          appOpenTrackingEnabled: false,
          appVersion: event.parameters['app_version'] as String?,
        ),
      ));
    } catch (_) {
      _activation = null;
      rethrow;
    }
    await AppMetrica.reportEventWithMap(event.type.eventName, event.parameters);
  }
}
