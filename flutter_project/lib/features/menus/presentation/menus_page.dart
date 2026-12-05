// AI-assisted change: Restaurant staff see their menus, open one to edit its meals, create a new menu, or go to the full meal list.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../domain/models/menu.dart';
import '../providers/menu_providers.dart';
import 'meals_page.dart';
import 'menu_details_page.dart';
import 'menu_form_page.dart';
import 'menu_widgets.dart';

class MenusPage extends ConsumerWidget {
  const MenusPage({super.key, this.restaurantId = managedRestaurantId});
  final int restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final menus = ref.watch(menusProvider(restaurantId));

    Future<void> newMenu() => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MenuFormPage(restaurantId: restaurantId),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(s.menusTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: newMenu,
        icon: const Icon(Icons.add),
        label: Text(s.newMenu),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(menusProvider(restaurantId).future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
          children: [
            _LinkTile(
              icon: Icons.restaurant_menu,
              title: s.allMeals,
              subtitle: s.allMealsHint,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MealsPage(restaurantId: restaurantId),
                ),
              ),
            ),
            SectionHeading(s.menusTitle),
            AsyncSection(
              value: menus,
              onRetry: () => ref.invalidate(menusProvider(restaurantId)),
              data: (items) => items.isEmpty
                  ? EmptyState(
                      icon: Icons.menu_book_outlined,
                      title: s.noMenusTitle,
                      message: s.noMenusBody,
                    )
                  : Column(
                      children: [
                        for (final (i, menu) in items.indexed)
                          _MenuRow(
                            menu: menu,
                            divider: i < items.length - 1,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MenuDetailsPage(
                                  restaurantId: restaurantId,
                                  menuId: menu.id,
                                ),
                              ),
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

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.menu,
    required this.onTap,
    required this.divider,
  });
  final RestaurantMenu menu;
  final VoidCallback onTap;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final lang = language(context);
    return Semantics(
      button: true,
      child: Pressable(
        onTap: onTap,
        scale: .985,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: divider
                ? const Border(bottom: BorderSide(color: AppColors.line))
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: menu.isActive ? AppColors.oliveSoft : AppColors.mist,
                ),
                child: Icon(
                  Icons.menu_book_outlined,
                  color: menu.isActive ? AppColors.olive : AppColors.muted,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      menu.name(lang),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (menu.description(lang).isNotEmpty)
                      Text(
                        menu.description(lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    const SizedBox(height: 4),
                    StatusDot(
                      label: menu.isActive ? s.menuActive : s.menuInactive,
                      color: menu.isActive ? AppColors.olive : AppColors.faint,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.faint, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// A grey row that opens another screen.
class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Pressable(
      onTap: onTap,
      child: Surface(
        child: Row(
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.faint, size: 20),
          ],
        ),
      ),
    ),
  );
}
