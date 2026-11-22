// AI-assisted change: Shows one respectful allowance summary and direct access to available restaurants and the active demo code.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../../meal_redemptions/presentation/meal_code_page.dart';
import '../../restaurants/presentation/restaurant_page.dart';

class GuestHome extends ConsumerWidget {
  const GuestHome({super.key, required this.onDiscover});
  final VoidCallback onDiscover;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final state = ref.watch(mealFlowProvider);
    final restaurants = ref.watch(restaurantRepositoryProvider).restaurants;
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Text(s.chooseMeal, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 22),
        Surface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.remainingCount(number(context, state.allowance)),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Text(
                s.guestAllowanceNote,
                style: const TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: onDiscover, child: Text(s.viewRestaurants)),
        if (state.guestCode != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.qr_code_2),
              label: Text(s.showCode),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MealCodePage(code: state.guestCode!),
                ),
              ),
            ),
          ),
        SectionHeading(s.nearbyLabel),
        for (final r in restaurants.where(
          (r) => r.open && state.inventory[r.id]! > 0,
        ))
          RestaurantCard(
            restaurant: r,
            available: state.inventory[r.id]!,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RestaurantPage(restaurantId: r.id),
              ),
            ),
          ),
      ],
    );
  }
}
