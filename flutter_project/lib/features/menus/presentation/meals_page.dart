// AI-assisted change: Every meal the restaurant can put on a menu, with a button to create one and a tap to edit.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/backend/app_backend.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../providers/menu_providers.dart';
import 'meal_form_page.dart';
import 'menu_widgets.dart';

class MealsPage extends ConsumerWidget {
  const MealsPage({super.key, this.restaurantId = managedRestaurantId});
  final int restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final meals = ref.watch(restaurantMealsProvider(restaurantId));
    final live = ref.watch(appBackendProvider).live;
    return Scaffold(
      appBar: AppBar(title: Text(s.mealsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MealFormPage(restaurantId: restaurantId),
          ),
        ),
        icon: const Icon(Icons.add),
        label: Text(s.newMeal),
      ),
      body: AsyncSection(
        value: meals,
        onRetry: () => ref.invalidate(restaurantMealsProvider(restaurantId)),
        data: (items) => RefreshIndicator(
          onRefresh: () =>
              ref.refresh(restaurantMealsProvider(restaurantId).future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
            children: [
              // TODO(backend): remove once the API lists all of a
              // restaurant's meals (see ApiMenuRepository.listMeals).
              if (live)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    s.mealsListLiveNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              if (items.isEmpty)
                EmptyState(
                  icon: Icons.no_meals_outlined,
                  title: s.noMealsTitle,
                  message: s.noMealsBody,
                )
              else
                for (final (i, meal) in items.indexed)
                  ManagedMealRow(
                    meal: meal,
                    divider: i < items.length - 1,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealFormPage(
                          restaurantId: restaurantId,
                          meal: meal,
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
