// AI-assisted change: Guest home with a meals-left card (olive ring, X of Y, one plate token per meal), a carousel of today's available dishes, and nearby restaurants.
import 'dart:math' as math;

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
    final restaurants = ref
        .watch(restaurantRepositoryProvider)
        .restaurants
        .where((r) => r.open && state.inventory[r.id]! > 0)
        .toList();
    final dishes = [
      for (final r in restaurants)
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
                s.chooseMeal,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 16),
              _AllowanceCard(
                left: state.allowance,
                total: ref.watch(restaurantRepositoryProvider).initialAllowance,
              ),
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
            ],
          ),
        ),
        if (dishes.isNotEmpty) ...[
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeading(
                s.nearbyLabel,
                action: s.viewAll,
                onAction: onDiscover,
              ),
              if (restaurants.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    s.noMeals,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              for (final (i, r) in restaurants.indexed)
                RestaurantCard(
                  restaurant: r,
                  available: state.inventory[r.id]!,
                  divider: i < restaurants.length - 1,
                  onTap: () => openRestaurant(r.id),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Meals left this period: an olive ring around the count, the "X of Y"
/// line, and one plate token per meal that empties as meals are used.
class _AllowanceCard extends StatelessWidget {
  const _AllowanceCard({required this.left, required this.total});
  final int left, total;
  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final duration = AppMotion.of(context, AppMotion.slow);
    final share = total == 0 ? 0.0 : (left / total).clamp(0.0, 1.0);
    return Semantics(
      container: true,
      label:
          '${s.mealsLeftLabel}: ${s.allowanceOf(number(context, left), number(context, total))}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(AppRadii.large + 4),
        ),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 96,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: share),
                duration: duration,
                curve: Curves.easeOutCubic,
                builder: (context, value, child) =>
                    CustomPaint(painter: _RingPainter(value), child: child),
                child: Center(
                  child: Text(
                    number(context, left),
                    style: const TextStyle(
                      color: AppColors.paper,
                      fontSize: 38,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.mealsLeftLabel,
                    style: const TextStyle(
                      color: AppColors.paper,
                      fontSize: 17,
                      height: 1.3,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.allowanceOf(
                      number(context, left),
                      number(context, total),
                    ),
                    style: const TextStyle(
                      color: AppColors.oliveLight,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < total; i++)
                        AnimatedContainer(
                          duration: duration,
                          curve: Curves.easeOutCubic,
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i < left
                                ? AppColors.oliveLight
                                : Colors.transparent,
                            border: Border.all(
                              color: i < left
                                  ? AppColors.oliveLight
                                  : const Color(0x40FFFFFF),
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            Icons.restaurant,
                            size: 16,
                            color: i < left
                                ? AppColors.ink
                                : const Color(0x40FFFFFF),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.guestAllowanceNote,
                    style: const TextStyle(
                      color: Color(0xFFA9A9A3),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value);
  final double value;
  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = const Color(0x26FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (value <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..color = AppColors.oliveLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => oldDelegate.value != value;
}
