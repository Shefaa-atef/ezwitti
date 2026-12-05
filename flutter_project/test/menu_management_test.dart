// AI-assisted change: Covers restaurant menu management: the on-device repository rules, the live API paths and JSON, and the screens from the menu list through creating a menu, editing its meals and creating a meal.
import 'dart:convert';

import 'package:ezwitti/core/theme/app_theme.dart';
import 'package:ezwitti/features/menus/data/menu_repository.dart';
import 'package:ezwitti/features/menus/domain/models/menu.dart';
import 'package:ezwitti/features/menus/presentation/meal_form_page.dart';
import 'package:ezwitti/features/menus/presentation/menus_page.dart';
import 'package:ezwitti/l10n/app_localizations.dart';
import 'package:ezwitti/repository/remote/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _draftMeal = MealDraft(
  slug: 'manakish',
  nameAr: 'مناقيش',
  nameEn: 'Manakish',
  descriptionAr: 'زعتر وزيت',
  descriptionEn: 'Thyme and oil',
  imageKey: 'falafel.png',
  available: true,
);

Matcher _apiError(String code) =>
    isA<ApiException>().having((e) => e.code, 'code', code);

void main() {
  group('LocalMenuRepository', () {
    late LocalMenuRepository repo;
    setUp(() => repo = LocalMenuRepository());

    test('starts with one main menu per branch holding its meals', () async {
      final menus = await repo.listMenus(1);
      expect(menus, hasLength(1));
      final menu = await repo.getMenu(1, menus.single.id);
      expect(menu.meals.map((m) => m.slug), contains('falafel'));
      expect(menu.meals.first.imageKey, isNot(contains('/')));
      expect(await repo.listMeals(2), hasLength(5));
    });

    test('creates, updates and deletes a menu', () async {
      final created = await repo.createMenu(
        1,
        const MenuDraft(
          nameAr: 'فطور',
          nameEn: 'Breakfast',
          descriptionAr: '',
          descriptionEn: '',
          isActive: false,
        ),
      );
      expect(created.isActive, isFalse);
      expect(await repo.listMenus(1), hasLength(2));
      final updated = await repo.updateMenu(
        1,
        created.id,
        const MenuDraft(
          nameAr: 'فطور',
          nameEn: 'Morning',
          descriptionAr: '',
          descriptionEn: '',
          isActive: true,
        ),
      );
      expect(updated.nameEn, 'Morning');
      await repo.deleteMenu(1, created.id);
      expect(await repo.listMenus(1), hasLength(1));
    });

    test('rejects empty names', () {
      expect(
        () => repo.createMenu(
          1,
          const MenuDraft(
            nameAr: ' ',
            nameEn: 'X',
            descriptionAr: '',
            descriptionEn: '',
            isActive: true,
          ),
        ),
        throwsA(_apiError('validation')),
      );
    });

    test('a menu belongs to its restaurant only', () async {
      final menuOfBranch1 = (await repo.listMenus(1)).single.id;
      expect(
        () => repo.getMenu(2, menuOfBranch1),
        throwsA(_apiError('notFound')),
      );
      final mealOfBranch2 = (await repo.listMeals(2)).first.id;
      expect(
        () => repo.addMealToMenu(1, menuOfBranch1, mealOfBranch2),
        throwsA(_apiError('notFound')),
      );
    });

    test('adds and removes meals, refusing duplicates', () async {
      final menuId = (await repo.listMenus(1)).single.id;
      final meal = await repo.createMeal(1, _draftMeal);
      await repo.addMealToMenu(1, menuId, meal.id);
      expect(
        () => repo.addMealToMenu(1, menuId, meal.id),
        throwsA(_apiError('alreadyOnMenu')),
      );
      await repo.removeMealFromMenu(1, menuId, meal.id);
      expect(
        (await repo.getMenu(1, menuId)).meals.map((m) => m.id),
        isNot(contains(meal.id)),
      );
    });

    test('deleting a meal removes it from every menu', () async {
      final menuId = (await repo.listMenus(1)).single.id;
      final first = (await repo.getMenu(1, menuId)).meals.first;
      await repo.deleteMeal(first.id);
      expect(
        (await repo.getMenu(1, menuId)).meals.map((m) => m.id),
        isNot(contains(first.id)),
      );
      expect(
        (await repo.listMeals(1)).map((m) => m.id),
        isNot(contains(first.id)),
      );
    });

    test('meals need both descriptions, as the API does', () {
      expect(
        () => repo.createMeal(
          1,
          const MealDraft(
            slug: 'x',
            nameAr: 'س',
            nameEn: 'X',
            descriptionAr: '',
            descriptionEn: 'd',
            imageKey: 'falafel.png',
            available: true,
          ),
        ),
        throwsA(_apiError('validation')),
      );
    });
  });

  group('ApiMenuRepository', () {
    late List<http.Request> requests;
    late Map<String, Object?> responses;

    ApiMenuRepository build() => ApiMenuRepository(
      ApiClient(
        baseUrl: 'https://api.test',
        token: () => 'token',
        httpClient: MockClient((request) async {
          requests.add(request);
          final key = '${request.method} ${request.url.path}';
          if (!responses.containsKey(key)) {
            return http.Response(jsonEncode({'error': 'notFound'}), 404);
          }
          final body = responses[key];
          return http.Response.bytes(
            body == null ? const [] : utf8.encode(jsonEncode(body)),
            body == null ? 204 : 200,
          );
        }),
      ),
    );

    Map<String, Object?> menuJson(int id, {bool active = true}) => {
      'id': id,
      'restaurant_id': 1,
      'name_ar': 'رئيسي',
      'name_en': 'Main',
      'description_ar': null,
      'description_en': null,
      'is_active': active,
    };

    Map<String, Object?> mealJson(int id) => {
      'id': id,
      'slug': 'meal-$id',
      'name_ar': 'وجبة',
      'name_en': 'Meal $id',
      'description_ar': 'و',
      'description_en': 'd',
      'image': 'falafel.png',
      'available': true,
    };

    setUp(() {
      requests = [];
      responses = {};
    });

    test('reads menus and a menu with its meals', () async {
      responses['GET /api/restaurants/1/menus'] = [menuJson(4)];
      responses['GET /api/restaurants/1/menus/4'] = {
        ...menuJson(4),
        'meals': [mealJson(7)],
      };
      final repo = build();
      final menus = await repo.listMenus(1);
      expect(menus.single.descriptionEn, '');
      final menu = await repo.getMenu(1, 4);
      expect(menu.meals.single.id, 7);
      expect(menu.meals.single.imageAsset, 'assets/images/falafel.png');
      expect(requests.first.headers['authorization'], 'Bearer token');
    });

    test('a hidden new menu is created, then updated to hidden', () async {
      responses['POST /api/restaurants/1/menus'] = menuJson(5);
      responses['PUT /api/restaurants/1/menus/5'] = menuJson(5, active: false);
      final menu = await build().createMenu(
        1,
        const MenuDraft(
          nameAr: 'رئيسي',
          nameEn: 'Main',
          descriptionAr: '',
          descriptionEn: '',
          isActive: false,
        ),
      );
      expect(menu.isActive, isFalse);
      expect(requests.map((r) => r.method), ['POST', 'PUT']);
      expect(jsonDecode(requests.last.body)['is_active'], isFalse);
    });

    test('links meals by numeric id', () async {
      responses['POST /api/restaurants/1/menus/4/meals'] = {
        'menuId': 4,
        'mealId': 7,
      };
      responses['DELETE /api/restaurants/1/menus/4/meals/7'] = null;
      final repo = build();
      await repo.addMealToMenu(1, 4, 7);
      expect(jsonDecode(requests.single.body), {'mealId': 7});
      await repo.removeMealFromMenu(1, 4, 7);
      expect(requests.last.method, 'DELETE');
    });

    test('meal list joins menu meals with meals created now', () async {
      responses['GET /api/restaurants/1/menus'] = [menuJson(4)];
      responses['GET /api/restaurants/1/menus/4'] = {
        ...menuJson(4),
        'meals': [mealJson(7)],
      };
      responses['POST /api/restaurants/1/meals'] = mealJson(9);
      final repo = build();
      final created = await repo.createMeal(1, _draftMeal);
      expect(created.id, 9);
      expect(jsonDecode(requests.single.body), _draftMeal.toJson());
      expect((await repo.listMeals(1)).map((m) => m.id), [7, 9]);
    });

    test('a meal with activity reports mealHasActivity', () async {
      final repo = ApiMenuRepository(
        ApiClient(
          baseUrl: 'https://api.test',
          token: () => null,
          httpClient: MockClient(
            (_) async =>
                http.Response(jsonEncode({'error': 'mealHasActivity'}), 409),
          ),
        ),
      );
      expect(
        () => repo.updateMeal(7, _draftMeal),
        throwsA(_apiError('mealHasActivity')),
      );
    });
  });

  test('slugFrom turns an English name into a short code', () {
    expect(slugFrom('Falafel Wrap!'), 'falafel-wrap');
    expect(slugFrom('  2 Eggs & Toast '), '2-eggs-toast');
  });

  group('screens', () {
    Future<void> pumpMenus(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            menuRepositoryProvider.overrideWithValue(LocalMenuRepository()),
          ],
          child: MaterialApp(
            theme: buildAppTheme(),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const MenusPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> fill(WidgetTester tester, String label, String text) async {
      final field = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(field);
      await tester.enterText(field, text);
      await tester.pump();
    }

    testWidgets('creates a menu and edits the meals on it', (tester) async {
      await pumpMenus(tester);
      expect(find.text('Main menu'), findsOneWidget);

      // New menu: the form refuses empty names, then saves.
      await tap(tester, find.text('New menu'));
      await tap(tester, find.text('Save'));
      expect(find.text('Required'), findsNWidgets(2));
      await fill(tester, 'Name in Arabic', 'فطور');
      await fill(tester, 'Name in English', 'Breakfast');
      await tap(tester, find.text('Save'));
      expect(find.text('Breakfast'), findsOneWidget);

      // The new menu starts empty; add a meal from the picker.
      await tap(tester, find.text('Breakfast'));
      expect(find.text('This menu is empty'), findsOneWidget);
      await tap(tester, find.text('Add meal'));
      expect(find.text('Choose a meal'), findsOneWidget);
      await tap(tester, find.text('Hummus'));
      expect(find.text('Hummus'), findsOneWidget);
      expect(find.text('This menu is empty'), findsNothing);

      // Remove it again.
      await tap(tester, find.byTooltip('Remove from menu'));
      expect(find.text('This menu is empty'), findsOneWidget);

      // Delete the menu from its edit form.
      await tap(tester, find.byTooltip('Edit menu'));
      await tap(tester, find.text('Delete menu'));
      await tap(tester, find.widgetWithText(TextButton, 'Delete'));
      expect(find.text('Breakfast'), findsNothing);
      expect(find.text('Main menu'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('creates and pauses a meal', (tester) async {
      await pumpMenus(tester);
      await tap(tester, find.text('All meals'));
      expect(find.text('Falafel'), findsOneWidget);

      await tap(tester, find.text('New meal'));
      await fill(tester, 'Name in Arabic', 'مناقيش');
      await fill(tester, 'Name in English', 'Cheese Manakish');
      // The short code follows the English name.
      expect(find.text('cheese-manakish'), findsOneWidget);
      await fill(tester, 'Description in Arabic', 'جبنة');
      await fill(tester, 'Description in English', 'With cheese');
      await tap(tester, find.text('Save'));
      expect(find.text('Cheese Manakish'), findsOneWidget);

      // Edit it: mark it unavailable.
      await tap(tester, find.text('Cheese Manakish'));
      await tap(tester, find.byType(Switch));
      await tap(tester, find.text('Save'));
      expect(find.text('Not available'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a bad short code is refused', (tester) async {
      await pumpMenus(tester);
      await tap(tester, find.text('All meals'));
      await tap(tester, find.text('New meal'));
      await fill(tester, 'Short code', 'Bad Code');
      await tap(tester, find.text('Save'));
      expect(
        find.text('Use lower-case English letters, numbers and dashes only.'),
        findsOneWidget,
      );
      expect(find.text('Edit meal'), findsNothing);
      expect(find.text('New meal'), findsWidgets);
    });
  });
}
