import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_core/game_core.dart';
import 'package:game_services/game_services.dart';
import 'package:game_ui/game_ui.dart';

import 'demo_home_screen.dart';

final nonogramConfig = GameConfig(
  gameId: 'nonogram',
  title: 'Японские кроссворды',
  seedColor: 0xff355e57,
  features: {GameFeature.audio},
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  for (final diagnostic in nonogramConfig.diagnostics) {
    debugPrint(diagnostic);
  }
  runApp(
    ProviderScope(
      overrides: [
        gameConfigProvider.overrideWithValue(nonogramConfig),
        settingsStoreProvider.overrideWithValue(
          PreferencesSettingsStore(nonogramConfig),
        ),
        gameProgressStoreProvider.overrideWith((ref) {
          final database = GameDatabase.open();
          ref.onDispose(() => unawaited(database.close()));
          return DriftGameProgressStore(
            database,
            onCorruptSave: (error) => debugPrint(error.toString()),
          );
        }),
      ],
      child: const NonogramApp(),
    ),
  );
}

class NonogramApp extends StatelessWidget {
  const NonogramApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const GameShell(home: DemoHomeScreen());
  }
}
