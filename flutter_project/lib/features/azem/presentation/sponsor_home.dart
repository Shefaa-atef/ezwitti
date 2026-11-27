// AI-assisted change: Sponsor home with an editorial headline over the food photograph, a band of real session figures, and carousels of restaurants and today's dishes.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../meal_sponsorships/domain/models/meal_code.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../../restaurants/presentation/restaurant_page.dart';

class SponsorHome extends ConsumerWidget {
  const SponsorHome({super.key, required this.onDiscover});
  final VoidCallback onDiscover;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final state = ref.watch(mealFlowProvider);
    final all = ref.watch(restaurantRepositoryProvider).restaurants;
    final open = all.where((r) => r.open).toList();
    final given = state.history
        .where((e) => e.purpose == CodePurpose.sponsorship)
        .fold<int>(0, (sum, e) => sum + e.quantity);
    final ready = open.fold<int>(0, (sum, r) => sum + state.inventory[r.id]!);
    final dishes = [
      for (final r in open)
        if (state.inventory[r.id]! > 0)
          for (final m in r.meals.where((m) => m.available)) (r, m),
    ];
    void openRestaurant(int id) => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RestaurantPage(restaurantId: id)),
    );
    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 32),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.helloLabel,
                style: const TextStyle(color: AppColors.muted, fontSize: 16),
              ),
              Text(
                s.inviteMeal,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 18),
              Pressable(
                onTap: onDiscover,
                scale: .985,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.large + 4),
                  child: SizedBox(
                    height: 240,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/jordanian-table.png',
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [.3, 1],
                              colors: [Color(0x00000000), Color(0xD9000000)],
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start: 18,
                          end: 18,
                          bottom: 18,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.welcomeHeading,
                                style: const TextStyle(
                                  color: AppColors.paper,
                                  fontSize: 20,
                                  height: 1.3,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.paper,
                                  foregroundColor: AppColors.ink,
                                  minimumSize: const Size.fromHeight(50),
                                ),
                                onPressed: onDiscover,
                                icon: const Icon(Icons.map_outlined, size: 20),
                                label: Text(s.chooseRestaurant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              StatBand(
                accent: AppColors.oliveLight,
                stats: [
                  (number(context, given), s.statInvited),
                  (number(context, ready), s.statAvailable),
                  (number(context, open.length), s.statRestaurants),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionHeading(
            s.nearbyLabel,
            action: s.viewAll,
            onAction: onDiscover,
          ),
        ),
        const SizedBox(height: 8),
        EdgeCarousel(
          height: 252,
          children: [
            for (final r in open)
              RestaurantPhotoCard(
                restaurant: r,
                available: state.inventory[r.id]!,
                onTap: () => openRestaurant(r.id),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionHeading(s.todayMeals),
        ),
        const SizedBox(height: 8),
        EdgeCarousel(
          height: 232,
          children: [
            for (final (r, m) in dishes)
              MealPhotoCard(
                meal: m,
                restaurant: r,
                onTap: () => openRestaurant(r.id),
              ),
          ],
        ),
      ],
    );
  }
}
