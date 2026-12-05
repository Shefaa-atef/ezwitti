// AI-assisted change: Restaurant menu and meal management. Live mode calls the menus endpoints; on-device mode keeps an in-memory copy seeded from the demo branches, so the screens work without a server.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../di/locator.dart';
import '../../../repository/remote/network/api_client.dart';
import '../../restaurants/data/demo_restaurant_repository.dart';
import '../../restaurants/domain/models/restaurant.dart';
import '../domain/models/menu.dart';

abstract class MenuRepository {
  Future<List<RestaurantMenu>> listMenus(int restaurantId);

  /// The menu with its meals.
  Future<RestaurantMenu> getMenu(int restaurantId, int menuId);
  Future<RestaurantMenu> createMenu(int restaurantId, MenuDraft draft);
  Future<RestaurantMenu> updateMenu(
    int restaurantId,
    int menuId,
    MenuDraft draft,
  );
  Future<void> deleteMenu(int restaurantId, int menuId);
  Future<void> addMealToMenu(int restaurantId, int menuId, int mealId);
  Future<void> removeMealFromMenu(int restaurantId, int menuId, int mealId);

  /// Every meal the restaurant can put on a menu.
  Future<List<ManagedMeal>> listMeals(int restaurantId);
  Future<ManagedMeal> createMeal(int restaurantId, MealDraft draft);
  Future<ManagedMeal> updateMeal(int mealId, MealDraft draft);
  Future<void> deleteMeal(int mealId);
}

final menuRepositoryProvider = Provider<MenuRepository>(
  (ref) => AppConfig.live
      ? ApiMenuRepository(locator<ApiClient>())
      : LocalMenuRepository(),
);

/// Live mode: `/api/restaurants/:id/menus` and `/api/meals/:id`.
class ApiMenuRepository implements MenuRepository {
  ApiMenuRepository(this._api);
  final ApiClient _api;

  String _menus(int restaurantId) => '/api/restaurants/$restaurantId/menus';

  @override
  Future<List<RestaurantMenu>> listMenus(int restaurantId) async => [
    for (final item in await _api.get(_menus(restaurantId)) as List)
      RestaurantMenu.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<RestaurantMenu> getMenu(int restaurantId, int menuId) async =>
      RestaurantMenu.fromJson(
        await _api.get('${_menus(restaurantId)}/$menuId')
            as Map<String, dynamic>,
      );

  @override
  Future<RestaurantMenu> createMenu(int restaurantId, MenuDraft draft) async {
    // The create endpoint ignores is_active, so an inactive menu needs a
    // follow-up update.
    final created = RestaurantMenu.fromJson(
      await _api.post(_menus(restaurantId), draft.toJson())
          as Map<String, dynamic>,
    );
    if (draft.isActive == created.isActive) return created;
    return updateMenu(restaurantId, created.id, draft);
  }

  @override
  Future<RestaurantMenu> updateMenu(
    int restaurantId,
    int menuId,
    MenuDraft draft,
  ) async => RestaurantMenu.fromJson(
    await _api.put('${_menus(restaurantId)}/$menuId', draft.toJson())
        as Map<String, dynamic>,
  );

  @override
  Future<void> deleteMenu(int restaurantId, int menuId) =>
      _api.delete('${_menus(restaurantId)}/$menuId');

  @override
  Future<void> addMealToMenu(int restaurantId, int menuId, int mealId) =>
      _api.post('${_menus(restaurantId)}/$menuId/meals', {'mealId': mealId});

  @override
  Future<void> removeMealFromMenu(int restaurantId, int menuId, int mealId) =>
      _api.delete('${_menus(restaurantId)}/$menuId/meals/$mealId');

  // TODO(backend): there is no `GET /api/restaurants/:id/meals` yet, and
  // `GET /api/restaurants` returns meals by slug without their numeric id.
  // Until one of them changes, this collects the meals found on the
  // restaurant's menus plus the ones created during this session, so a meal
  // that is on no menu disappears from the list after a restart.
  final Map<int, ManagedMeal> _created = {};

  @override
  Future<List<ManagedMeal>> listMeals(int restaurantId) async {
    final found = <int, ManagedMeal>{};
    for (final menu in await listMenus(restaurantId)) {
      for (final meal in (await getMenu(restaurantId, menu.id)).meals) {
        found[meal.id] = meal;
      }
    }
    for (final meal in _created.values) {
      found.putIfAbsent(meal.id, () => meal);
    }
    return found.values.toList()..sort((a, b) => a.id.compareTo(b.id));
  }

  @override
  Future<ManagedMeal> createMeal(int restaurantId, MealDraft draft) async {
    final meal = ManagedMeal.fromJson(
      await _api.post('/api/restaurants/$restaurantId/meals', draft.toJson())
          as Map<String, dynamic>,
    );
    _created[meal.id] = meal;
    return meal;
  }

  @override
  Future<ManagedMeal> updateMeal(int mealId, MealDraft draft) async {
    final meal = ManagedMeal.fromJson(
      await _api.put('/api/meals/$mealId', draft.toJson())
          as Map<String, dynamic>,
    );
    if (_created.containsKey(mealId)) _created[mealId] = meal;
    return meal;
  }

  @override
  Future<void> deleteMeal(int mealId) async {
    await _api.delete('/api/meals/$mealId');
    _created.remove(mealId);
  }
}

/// On-device mode: the same rules as the API, kept in memory for the session.
/// Changes here do not reach the guest's dish list, which reads the fixed
/// demo branches.
class LocalMenuRepository implements MenuRepository {
  LocalMenuRepository({
    List<Restaurant> restaurants = DemoRestaurantRepository.branches,
  }) {
    for (final restaurant in restaurants) {
      final ids = <int>[];
      for (final meal in restaurant.meals) {
        final id = _nextMealId++;
        ids.add(id);
        _meals[id] = (
          restaurant.id,
          ManagedMeal(
            id: id,
            slug: meal.id,
            nameAr: meal.nameAr,
            nameEn: meal.nameEn,
            descriptionAr: meal.descriptionAr,
            descriptionEn: meal.descriptionEn,
            imageKey: meal.image.split('/').last,
            available: meal.available,
          ),
        );
      }
      final menuId = _nextMenuId++;
      _menus[menuId] = RestaurantMenu(
        id: menuId,
        restaurantId: restaurant.id,
        nameAr: 'المنيو الرئيسي',
        nameEn: 'Main menu',
      );
      _links[menuId] = ids;
    }
  }

  var _nextMealId = 1, _nextMenuId = 1;
  final Map<int, (int, ManagedMeal)> _meals = {};
  final Map<int, RestaurantMenu> _menus = {};
  final Map<int, List<int>> _links = {};

  RestaurantMenu _menu(int restaurantId, int menuId) {
    final menu = _menus[menuId];
    if (menu == null || menu.restaurantId != restaurantId) {
      throw const ApiException('notFound', status: 404);
    }
    return menu;
  }

  (int, ManagedMeal) _meal(int mealId) =>
      _meals[mealId] ?? (throw const ApiException('notFound', status: 404));

  void _validateMenu(MenuDraft draft) {
    if (draft.nameAr.trim().isEmpty || draft.nameEn.trim().isEmpty) {
      throw const ApiException('validation', status: 400);
    }
  }

  void _validateMeal(MealDraft draft) {
    if ([
      draft.slug,
      draft.nameAr,
      draft.nameEn,
      draft.descriptionAr,
      draft.descriptionEn,
      draft.imageKey,
    ].any((v) => v.trim().isEmpty)) {
      throw const ApiException('validation', status: 400);
    }
  }

  @override
  Future<List<RestaurantMenu>> listMenus(int restaurantId) async => [
    for (final menu in _menus.values)
      if (menu.restaurantId == restaurantId) menu,
  ];

  @override
  Future<RestaurantMenu> getMenu(int restaurantId, int menuId) async =>
      _menu(restaurantId, menuId).copyWith(
        meals: [
          for (final id in _links[menuId] ?? const <int>[])
            if (_meals[id] case (_, final meal)) meal,
        ],
      );

  @override
  Future<RestaurantMenu> createMenu(int restaurantId, MenuDraft draft) async {
    _validateMenu(draft);
    final menu = RestaurantMenu(
      id: _nextMenuId++,
      restaurantId: restaurantId,
      nameAr: draft.nameAr.trim(),
      nameEn: draft.nameEn.trim(),
      descriptionAr: draft.descriptionAr.trim(),
      descriptionEn: draft.descriptionEn.trim(),
      isActive: draft.isActive,
    );
    _menus[menu.id] = menu;
    _links[menu.id] = [];
    return menu;
  }

  @override
  Future<RestaurantMenu> updateMenu(
    int restaurantId,
    int menuId,
    MenuDraft draft,
  ) async {
    _validateMenu(draft);
    final menu = _menu(restaurantId, menuId).copyWith(
      nameAr: draft.nameAr.trim(),
      nameEn: draft.nameEn.trim(),
      descriptionAr: draft.descriptionAr.trim(),
      descriptionEn: draft.descriptionEn.trim(),
      isActive: draft.isActive,
    );
    _menus[menuId] = menu;
    return menu;
  }

  @override
  Future<void> deleteMenu(int restaurantId, int menuId) async {
    _menu(restaurantId, menuId);
    _menus.remove(menuId);
    _links.remove(menuId);
  }

  @override
  Future<void> addMealToMenu(int restaurantId, int menuId, int mealId) async {
    _menu(restaurantId, menuId);
    final (owner, _) = _meal(mealId);
    if (owner != restaurantId) {
      throw const ApiException('notFound', status: 404);
    }
    final links = _links[menuId]!;
    if (links.contains(mealId)) {
      throw const ApiException('alreadyOnMenu', status: 409);
    }
    links.add(mealId);
  }

  @override
  Future<void> removeMealFromMenu(
    int restaurantId,
    int menuId,
    int mealId,
  ) async {
    _menu(restaurantId, menuId);
    if (!(_links[menuId]?.remove(mealId) ?? false)) {
      throw const ApiException('notFound', status: 404);
    }
  }

  @override
  Future<List<ManagedMeal>> listMeals(int restaurantId) async => [
    for (final (owner, meal) in _meals.values)
      if (owner == restaurantId) meal,
  ];

  @override
  Future<ManagedMeal> createMeal(int restaurantId, MealDraft draft) async {
    _validateMeal(draft);
    final meal = ManagedMeal(
      id: _nextMealId++,
      slug: draft.slug.trim(),
      nameAr: draft.nameAr.trim(),
      nameEn: draft.nameEn.trim(),
      descriptionAr: draft.descriptionAr.trim(),
      descriptionEn: draft.descriptionEn.trim(),
      imageKey: draft.imageKey,
      available: draft.available,
    );
    _meals[meal.id] = (restaurantId, meal);
    return meal;
  }

  @override
  Future<ManagedMeal> updateMeal(int mealId, MealDraft draft) async {
    _validateMeal(draft);
    final (owner, meal) = _meal(mealId);
    final updated = meal.copyWith(
      slug: draft.slug.trim(),
      nameAr: draft.nameAr.trim(),
      nameEn: draft.nameEn.trim(),
      descriptionAr: draft.descriptionAr.trim(),
      descriptionEn: draft.descriptionEn.trim(),
      imageKey: draft.imageKey,
      available: draft.available,
    );
    _meals[mealId] = (owner, updated);
    return updated;
  }

  @override
  Future<void> deleteMeal(int mealId) async {
    _meal(mealId);
    _meals.remove(mealId);
    for (final links in _links.values) {
      links.remove(mealId);
    }
  }
}
