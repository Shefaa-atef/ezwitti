// AI-assisted change: One menu with its meals. Staff add meals from the restaurant's list (or create one on the spot), remove them, or edit the menu itself.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../data/menu_repository.dart';
import '../domain/models/menu.dart';
import '../providers/menu_providers.dart';
import 'meal_form_page.dart';
import 'menu_form_page.dart';
import 'menu_widgets.dart';

class MenuDetailsPage extends ConsumerStatefulWidget {
  const MenuDetailsPage({
    super.key,
    required this.restaurantId,
    required this.menuId,
  });
  final int restaurantId, menuId;

  @override
  ConsumerState<MenuDetailsPage> createState() => _MenuDetailsPageState();
}

class _MenuDetailsPageState extends ConsumerState<MenuDetailsPage> {
  var _busy = false;

  (int, int) get _ids => (widget.restaurantId, widget.menuId);

  Future<void> _change(
    Future<void> Function(MenuRepository repo) action,
  ) async {
    setState(() => _busy = true);
    try {
      await action(ref.read(menuRepositoryProvider));
      if (mounted) refreshMenus(ref);
    } catch (error) {
      if (mounted) showAppError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(RestaurantMenu menu) async {
    final result = await Navigator.push<MenuFormResult>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            MenuFormPage(restaurantId: widget.restaurantId, menu: menu),
      ),
    );
    if (result == MenuFormResult.deleted && mounted) Navigator.pop(context);
  }

  Future<void> _addMeal(RestaurantMenu menu) async {
    final onMenu = {for (final meal in menu.meals) meal.id};
    final choice = await showModalBottomSheet<_MealChoice>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          _MealPicker(restaurantId: widget.restaurantId, exclude: onMenu),
    );
    if (choice == null || !mounted) return;
    var mealId = choice.mealId;
    if (mealId == null) {
      final created = await Navigator.push<ManagedMeal>(
        context,
        MaterialPageRoute(
          builder: (_) => MealFormPage(restaurantId: widget.restaurantId),
        ),
      );
      if (created == null || !mounted) return;
      mealId = created.id;
    }
    final id = mealId;
    await _change(
      (repo) => repo.addMealToMenu(widget.restaurantId, widget.menuId, id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final lang = language(context);
    final detail = ref.watch(menuDetailProvider(_ids));
    final menu = detail.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(menu?.name(lang) ?? s.menusTitle),
        actions: [
          if (menu != null)
            IconButton(
              tooltip: s.editMenu,
              onPressed: _busy ? null : () => _edit(menu),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      floatingActionButton: menu == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _busy ? null : () => _addMeal(menu),
              icon: const Icon(Icons.add),
              label: Text(s.addMealToMenu),
            ),
      body: AsyncSection(
        value: detail,
        onRetry: () => ref.invalidate(menuDetailProvider(_ids)),
        data: (menu) => RefreshIndicator(
          onRefresh: () => ref.refresh(menuDetailProvider(_ids).future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
            children: [
              if (menu.description(lang).isNotEmpty)
                Text(
                  menu.description(lang),
                  style: const TextStyle(color: AppColors.muted),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: StatusDot(
                  label: menu.isActive ? s.menuActive : s.menuInactive,
                  color: menu.isActive ? AppColors.olive : AppColors.faint,
                ),
              ),
              SectionHeading(s.menuMeals),
              if (menu.meals.isEmpty)
                EmptyState(
                  icon: Icons.no_meals_outlined,
                  title: s.noMenuMealsTitle,
                  message: s.noMenuMealsBody,
                )
              else
                for (final (i, meal) in menu.meals.indexed)
                  ManagedMealRow(
                    meal: meal,
                    divider: i < menu.meals.length - 1,
                    trailing: IconButton(
                      tooltip: s.removeFromMenu,
                      onPressed: _busy
                          ? null
                          : () => _change(
                              (repo) => repo.removeMealFromMenu(
                                widget.restaurantId,
                                widget.menuId,
                                meal.id,
                              ),
                            ),
                      icon: const Icon(Icons.remove_circle_outline),
                      color: AppColors.clay,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the picker returns: an existing meal, or null [mealId] to create one.
class _MealChoice {
  const _MealChoice(this.mealId);
  final int? mealId;
}

class _MealPicker extends ConsumerWidget {
  const _MealPicker({required this.restaurantId, required this.exclude});
  final int restaurantId;
  final Set<int> exclude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final meals = ref.watch(restaurantMealsProvider(restaurantId));
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .75,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.pickMealTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Flexible(
                child: AsyncSection(
                  value: meals,
                  onRetry: () =>
                      ref.invalidate(restaurantMealsProvider(restaurantId)),
                  data: (items) {
                    final available = [
                      for (final meal in items)
                        if (!exclude.contains(meal.id)) meal,
                    ];
                    if (available.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          s.allMealsOnMenu,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      );
                    }
                    return ListView(
                      shrinkWrap: true,
                      children: [
                        for (final (i, meal) in available.indexed)
                          ManagedMealRow(
                            meal: meal,
                            divider: i < available.length - 1,
                            onTap: () =>
                                Navigator.pop(context, _MealChoice(meal.id)),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () =>
                    Navigator.pop(context, const _MealChoice(null)),
                icon: const Icon(Icons.add),
                label: Text(s.createMealInstead),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
