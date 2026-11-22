// AI-assisted change: Presents one fixed restaurant price and makes the guest select an available dish before generating a code.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../auth/domain/models/app_role.dart';
import '../../meal_sponsorships/domain/models/meal_code.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../../meal_sponsorships/presentation/sponsorship_page.dart';
import '../../meal_redemptions/presentation/meal_code_page.dart';

class RestaurantPage extends ConsumerStatefulWidget {
  const RestaurantPage({super.key, required this.restaurantId});
  final int restaurantId;
  @override
  ConsumerState<RestaurantPage> createState() => _RestaurantPageState();
}

class _RestaurantPageState extends ConsumerState<RestaurantPage> {
  String? selected;
  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final state = ref.watch(mealFlowProvider);
    final r = ref.watch(restaurantRepositoryProvider).find(widget.restaurantId);
    final isGuest = state.role == AppRole.guest;
    final canAct =
        r.open &&
        (!isGuest ||
            ((state.inventory[r.id] ?? 0) > 0 &&
                state.allowance > 0 &&
                selected != null));
    return Scaffold(
      appBar: AppBar(title: Text(r.name(language(context)))),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const DemoNote(),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              r.image,
              width: double.infinity,
              height: 210,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            r.name(language(context)),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            '${r.area(language(context))} · ${number(context, r.distanceKm)} ${s.kilometers}',
          ),
          const SizedBox(height: 20),
          Surface(
            child: Wrap(
              spacing: 30,
              runSpacing: 14,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.mealPrice),
                    Text(
                      money(context, r.price),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.restaurantBalance),
                    Text(
                      number(context, state.inventory[r.id]!),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                Text(
                  r.open ? s.openNow : s.closedNow,
                  style: const TextStyle(color: AppColors.green),
                ),
              ],
            ),
          ),
          SectionHeading(s.menuTitle),
          Text(s.uniformPrice),
          const SizedBox(height: 14),
          for (final meal in r.meals)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: selected == meal.id
                    ? AppColors.sage.withValues(alpha: .3)
                    : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: selected == meal.id
                        ? AppColors.green
                        : Colors.transparent,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: isGuest && meal.available && r.open
                      ? () => setState(() => selected = meal.id)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                meal.name(language(context)),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                meal.description(language(context)),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.muted,
                                ),
                              ),
                              if (!meal.available)
                                Text(
                                  s.unavailableMeal,
                                  style: const TextStyle(color: AppColors.wood),
                                ),
                              if (isGuest && meal.available)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    selected == meal.id
                                        ? s.selectedMeal
                                        : s.chooseMeal,
                                    style: const TextStyle(
                                      color: AppColors.green,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Opacity(
                            opacity: meal.available ? 1 : .4,
                            child: Image.asset(
                              meal.image,
                              width: 78,
                              height: 86,
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(20),
        child: FilledButton(
          onPressed: canAct
              ? () {
                  if (!isGuest) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SponsorshipPage(restaurantId: r.id),
                      ),
                    );
                    return;
                  }
                  try {
                    final code = ref
                        .read(mealFlowProvider.notifier)
                        .issueGuestCode(r.id, selected!);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealCodePage(code: code),
                      ),
                    );
                  } on FlowFailure catch (error) {
                    showFlowError(context, error);
                  }
                }
              : null,
          child: Text(
            !r.open
                ? s.closedNow
                : isGuest
                ? selected == null
                      ? s.chooseMeal
                      : s.issueCode
                : s.inviteMeal,
          ),
        ),
      ),
    );
  }
}
