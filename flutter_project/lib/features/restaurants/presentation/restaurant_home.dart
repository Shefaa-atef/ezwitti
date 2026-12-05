// AI-assisted change: Removes the ?? 1 fallback on restaurantId so restaurant staff no longer silently see branch 1's price/stock. When a profile has no linked restaurant (restaurant onboarding is not yet built), a placeholder is shown instead. Re-applies the AI-assisted change note for this modification.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import 'package:intl/intl.dart' show DateFormat;
import '../../meal_sponsorships/domain/models/meal_code.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../../menus/presentation/menus_page.dart';
import 'restaurant_actions_page.dart';

class RestaurantHome extends ConsumerWidget {
  const RestaurantHome({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mealFlowProvider);
    final profile = ref.watch(profileProvider);
    final restaurantId = profile.restaurantId;
    if (restaurantId == null) {
      return _NotLinkedPlaceholder();
    }
    final s = l10n(context);
    final r = ref.watch(restaurantRepositoryProvider).find(restaurantId!);
    final events = state.history
        .where((e) => e.restaurantId == restaurantId)
        .toList();
    final served = events
        .where((e) => e.purpose == CodePurpose.redemption)
        .fold<int>(0, (sum, e) => sum + e.quantity);
    final received = events
        .where((e) => e.purpose == CodePurpose.sponsorship)
        .fold<int>(0, (sum, e) => sum + e.quantity);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          r.name(language(context)),
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        Text(
          r.area(language(context)),
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.only(bottom: 18),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.restaurantBalance,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: (state.inventory[restaurantId] ?? 0).toDouble()),
                      duration: AppMotion.of(context, AppMotion.slow),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => Text(
                        number(context, value.round()),
                        style: const TextStyle(
                          fontSize: 84,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    s.mealPrice,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  Text(
                    money(context, r.price, r.currency),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ],
          ),
        ),
        SectionHeading(s.restaurantActions),
        const SizedBox(height: 8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _ActionTile(
                  icon: Icons.qr_code_scanner,
                  label: s.scanGuestCode,
                  dark: true,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GuestScanPage()),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionTile(
                  icon: Icons.verified_outlined,
                  label: s.confirmSponsorship,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RestaurantConfirmPage(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          button: true,
          child: Pressable(
            onTap: () => Navigator.push(
              context,
                    MaterialPageRoute(builder: (_) => MenusPage(restaurantId: restaurantId)),
            ),
            child: Surface(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.menu_book_outlined, size: 26),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.manageMenu,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          s.manageMenuHint,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.faint,
                    size: 20,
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
            (number(context, served), s.statServed),
            (number(context, received), s.statReceived),
          ],
        ),
        SectionHeading(s.recentActivity),
        if (events.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              s.emptyHistoryHint,
              style: const TextStyle(color: AppColors.muted),
            ),
          ),
        for (final (i, e) in events.take(4).indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: i < events.take(4).length - 1
                  ? const Border(bottom: BorderSide(color: AppColors.line))
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: e.purpose == CodePurpose.sponsorship
                        ? AppColors.claySoft
                        : AppColors.oliveSoft,
                  ),
                  child: Icon(
                    e.purpose == CodePurpose.sponsorship
                        ? Icons.favorite_outline
                        : Icons.restaurant,
                    size: 18,
                    color: e.purpose == CodePurpose.sponsorship
                        ? AppColors.clay
                        : AppColors.olive,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.purpose == CodePurpose.sponsorship
                            ? s.sponsorHistoryLabel
                            : s.mealServed,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        DateFormat.jm(language(context)).format(e.date),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '× ${number(context, e.quantity)}',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 18),
        Text(s.fixedPriceHint, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.dark = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final fg = dark ? AppColors.paper : AppColors.ink;
    final iconColor = fg;
    return Semantics(
      button: true,
      child: Pressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 148),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: dark ? AppColors.ink : AppColors.mist,
            borderRadius: BorderRadius.circular(AppRadii.large),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor, size: 30),
              const SizedBox(height: 24),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 17,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Shown when a restaurant staff profile has no linked restaurant yet.
// Restaurant onboarding is not built, so this is a placeholder until
// staff can be linked to their own branch (TODO(restaurant onboarding)).
class _NotLinkedPlaceholder extends StatelessWidget {
  const _NotLinkedPlaceholder();
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(Icons.restaurant_menu, size: 64, color: AppColors.muted),
        const SizedBox(height: 20),
        Text(
          'Restaurant not linked',
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'Your account isn\'t linked to a restaurant yet. Restaurant onboarding is coming soon.',
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
