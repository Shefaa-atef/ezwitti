// AI-assisted change: Gives restaurant staff two distinct native actions rather than a crowded dashboard.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import 'restaurant_actions_page.dart';

class RestaurantHome extends ConsumerWidget {
  const RestaurantHome({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mealFlowProvider);
    final s = l10n(context);
    final r = ref.watch(restaurantRepositoryProvider).find(1);
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Text(
          r.name(language(context)),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 22),
        Surface(
          child: Column(
            children: [
              Text(s.restaurantBalance),
              Text(
                number(context, state.inventory[1]!),
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
              Text('${s.mealPrice}: ${money(context, r.price)}'),
            ],
          ),
        ),
        SectionHeading(s.restaurantActions),
        FilledButton.icon(
          icon: const Icon(Icons.qr_code_scanner),
          label: Text(s.scanGuestCode),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const GuestScanPage()),
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          icon: const Icon(Icons.qr_code_2),
          label: Text(s.confirmSponsorship),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RestaurantConfirmPage()),
          ),
        ),
        const SizedBox(height: 26),
        Text(s.fixedPriceHint, style: const TextStyle(color: AppColors.muted)),
      ],
    );
  }
}
