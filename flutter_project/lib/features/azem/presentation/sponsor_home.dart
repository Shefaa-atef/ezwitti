// AI-assisted change: Builds the sponsor's focused native home using the supplied food photography.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../../restaurants/presentation/restaurant_page.dart';

class SponsorHome extends ConsumerWidget {
  const SponsorHome({super.key, required this.onDiscover});
  final VoidCallback onDiscover;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final state = ref.watch(mealFlowProvider);
    final restaurants = ref.watch(restaurantRepositoryProvider).restaurants;
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Text(s.helloLabel, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 22),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              Image.asset(
                'assets/images/jordanian-table.png',
                height: 228,
                width: double.infinity,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: .72),
                      ],
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                start: 22,
                end: 22,
                bottom: 22,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.inviteMeal,
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall!.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: onDiscover,
                      child: Text(s.chooseRestaurant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SectionHeading(s.nearbyLabel, action: s.viewAll, onAction: onDiscover),
        for (final r in restaurants.where((r) => r.open))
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
