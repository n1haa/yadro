import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'game_settings_screen.dart';
import 'providers.dart';
import 'game_monetization.dart';

/// Shared home layout. Host games supply their own play and resume actions.
class GameMenuScreen extends ConsumerWidget {
  const GameMenuScreen({
    super.key,
    this.actions = const [],
    this.bannerBuilder,
  });

  final List<Widget> actions;
  final WidgetBuilder? bannerBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(gameConfigProvider);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    config.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 32),
                  for (final action in actions) ...[
                    action,
                    const SizedBox(height: 12),
                  ],
                  OutlinedButton.icon(
                    icon: const Icon(Icons.settings_outlined),
                    label: const Text('Настройки'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => const GameSettingsScreen(),
                        ),
                      );
                    },
                  ),
                  if (bannerBuilder != null) ...[
                    const GamePurchaseControls(),
                    GameMenuBannerSlot(builder: bannerBuilder!),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
