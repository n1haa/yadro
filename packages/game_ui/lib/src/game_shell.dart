import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_core/game_core.dart';
import 'package:material_ui/material_ui.dart';

import 'providers.dart';

class GameShell extends ConsumerStatefulWidget {
  const GameShell({super.key, required this.home});

  final Widget home;

  @override
  ConsumerState<GameShell> createState() => _GameShellState();
}

class _GameShellState extends ConsumerState<GameShell> {
  late final AppLifecycleListener _lifecycle;
  late final GameModules _modules;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    _modules = ref.read(gameModulesProvider);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        final foreground = state == AppLifecycleState.resumed;
        if (foreground == _foreground) return;
        _foreground = foreground;
        final audio = _modules.audio;
        if (audio != null) unawaited(audio.setForeground(foreground));
        if (foreground) _refreshServices();
      },
    );
    final audio = _modules.audio;
    if (audio != null) unawaited(audio.setForeground(_foreground));
    ref.listenManual(settingsProvider, (previous, next) {
      final settings = next.asData?.value;
      if (settings != null && audio != null)
        unawaited(audio.updateSettings(settings));
    }, fireImmediately: true);
    if (_foreground) _refreshServices();
  }

  void _refreshServices() {
    final payments = _modules.payments;
    if (payments != null) unawaited(payments.restore());
    final reminders = _modules.reminders;
    if (reminders != null)
      unawaited(reminders.synchronize().catchError((Object _) {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(gameConfigProvider);
    final settings =
        ref.watch(settingsProvider).asData?.value ?? const GameSettings();
    final themeMode = switch (settings.theme) {
      GameThemePreference.system => ThemeMode.system,
      GameThemePreference.light => ThemeMode.light,
      GameThemePreference.dark => ThemeMode.dark,
    };

    return MaterialApp(
      title: config.title,
      debugShowCheckedModeBanner: false,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _theme(config, Brightness.light),
      darkTheme: _theme(config, Brightness.dark),
      themeMode: themeMode,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: settings.textSize.scale,
            ),
          ),
          child: child!,
        );
      },
      home: widget.home,
    );
  }

  ThemeData _theme(GameConfig config, Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Color(config.seedColor),
        brightness: brightness,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
    );
  }
}
