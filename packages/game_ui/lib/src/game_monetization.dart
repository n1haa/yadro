import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_core/game_core.dart';
import 'package:material_ui/material_ui.dart';

import 'game_components.dart';
import 'providers.dart';

/// Used by GameMenuScreen so banners are never mounted on a gameplay route.
class GameMenuBannerSlot extends ConsumerWidget {
  const GameMenuBannerSlot({super.key, required this.builder});
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments = ref.watch(gameModulesProvider).payments;
    if (payments == null || ModalRoute.isCurrentOf(context) == false) {
      return const SizedBox.shrink();
    }
    return StreamBuilder<BannerEntitlement>(
      stream: payments.changes,
      initialData: payments.entitlement,
      builder: (context, _) =>
          payments.bannerAllowed ? builder(context) : const SizedBox.shrink(),
    );
  }
}

class GamePurchaseControls extends ConsumerWidget {
  const GamePurchaseControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(gameConfigProvider);
    final payments = ref.watch(gameModulesProvider).payments;
    if (payments == null ||
        !config.isEnabled(GameFeature.bannerAds) ||
        !config.isEnabled(GameFeature.payments))
      return const SizedBox.shrink();
    return StreamBuilder<BannerEntitlement>(
      stream: payments.changes,
      initialData: payments.entitlement,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (payments.entitlement == BannerEntitlement.owned)
            const Text('Баннеры отключены', textAlign: TextAlign.center)
          else if (payments.entitlement == BannerEntitlement.unknown)
            const Text('Статус покупки уточняется', textAlign: TextAlign.center)
          else
            GameActionButton(
              label: 'Убрать баннеры',
              primary: false,
              onPressed: payments.canPurchase
                  ? () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Убрать баннеры'),
                          content: const Text(
                            'Разовая покупка отключает баннеры. Добровольные видео за подсказки останутся доступны.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Отмена'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Продолжить'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true && context.mounted) {
                        final outcome = await payments.purchase();
                        if (context.mounted) _feedback(context, outcome);
                      }
                    }
                  : null,
            ),
          TextButton(
            onPressed: () async {
              final outcome = await payments.restore();
              if (context.mounted) _feedback(context, outcome);
            },
            child: const Text('Восстановить покупки'),
          ),
        ],
      ),
    );
  }

  void _feedback(BuildContext context, PaymentOutcome outcome) {
    final message = switch (outcome.status) {
      PaymentStatus.confirmed => 'Проверка покупки завершена',
      PaymentStatus.notOwned => 'Покупка не найдена',
      PaymentStatus.cancelled => 'Покупка отменена',
      PaymentStatus.pending => 'Ожидается подтверждение покупки',
      PaymentStatus.unavailable ||
      PaymentStatus.failed => 'Проверка покупки недоступна',
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
