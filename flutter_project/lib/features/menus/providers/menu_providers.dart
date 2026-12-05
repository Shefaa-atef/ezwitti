// AI-assisted change: Riverpod providers for the restaurant's menus and meals, refreshed after every change.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/backend/app_backend.dart';
import '../data/menu_repository.dart';
import '../domain/models/menu.dart';

// TODO(restaurant onboarding): every restaurant account works for restaurant
// 1, as on the other restaurant screens. Read `restaurantId` from the
// profile once staff are linked to their own restaurant.
const managedRestaurantId = 1;

// Failures are shown with a retry button, so Riverpod should not retry on
// its own in the background.
Duration? _noRetry(int _, Object _) => null;

final menusProvider = FutureProvider.autoDispose
    .family<List<RestaurantMenu>, int>(
      (ref, restaurantId) =>
          ref.watch(menuRepositoryProvider).listMenus(restaurantId),
      retry: _noRetry,
    );

final menuDetailProvider = FutureProvider.autoDispose
    .family<RestaurantMenu, (int, int)>(
      (ref, ids) => ref.watch(menuRepositoryProvider).getMenu(ids.$1, ids.$2),
      retry: _noRetry,
    );

final restaurantMealsProvider = FutureProvider.autoDispose
    .family<List<ManagedMeal>, int>(
      (ref, restaurantId) =>
          ref.watch(menuRepositoryProvider).listMeals(restaurantId),
      retry: _noRetry,
    );

/// Reloads every menu and meal list after a change. In live mode it also
/// reloads the restaurant catalog, so guests' dish lists pick up the change.
void refreshMenus(WidgetRef ref) {
  ref
    ..invalidate(menusProvider)
    ..invalidate(menuDetailProvider)
    ..invalidate(restaurantMealsProvider);
  final backend = ref.read(appBackendProvider);
  if (backend.live) {
    backend.refresh().catchError((Object _) {});
  }
}
