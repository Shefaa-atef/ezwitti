// AI-assisted change: Exercises the real entry points: onboarding, sign-up, complete meal flows (the sponsor scans the restaurant's code), map/card selection, the pull-up sheet, the draggable role sheet, typed code entry and profile deletion.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ezwitti/app/app.dart';
import 'package:ezwitti/app/home_shell.dart';
import 'package:ezwitti/di/locator.dart';
import 'package:ezwitti/features/auth/domain/models/app_role.dart';
import 'package:ezwitti/features/auth/presentation/auth_page.dart';
import 'package:ezwitti/repository/local/preference_utils.dart';
import 'package:ezwitti/features/meal_sponsorships/providers/meal_flow_providers.dart';
import 'package:ezwitti/features/restaurants/presentation/discovery_page.dart';
import 'package:ezwitti/shared/widgets/app_widgets.dart';

void main() {
  Future<void> start(
    WidgetTester tester, {
    String locale = 'ar',
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'language': locale});
    await PreferenceUtils.init();
    await PreferenceUtils.setString('language', locale);
    await setupLocator();
    // Each test signs up afresh; earlier tests may have saved a profile.
    await locator<SharedPreferences>().remove('profile');
    addTearDown(() => locator.reset());
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();
  }

  Future<void> signUp(
    WidgetTester tester, {
    String name = 'Lina Haddad',
  }) async {
    final form = find.descendant(
      of: find.byType(AuthPage),
      matching: find.byType(Scrollable),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), name);
    await tester.enterText(fields.at(1), 'lina@example.com');
    await tester.enterText(fields.at(2), '0791234567');
    await tester.scrollUntilVisible(fields.at(3), 120, scrollable: form.first);
    await tester.enterText(fields.at(3), 'password123');
    final terms = find.byType(Checkbox);
    await tester.scrollUntilVisible(terms, 120, scrollable: form.first);
    await tester.pumpAndSettle();
    await tester.tap(terms);
    await tester.pumpAndSettle();
    final submit = find.byType(FilledButton);
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String label) async {
    // Names can appear in more than one carousel; the first is enough.
    final matches = find.text(label);
    if (matches.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        matches,
        160,
        scrollable: find.byType(Scrollable).last,
      );
    }
    final target = matches.first;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('Arabic guest selects a dish and redeems one demo meal', (
    tester,
  ) async {
    await start(tester);
    await tapText(tester, 'تجاوز');
    await tapText(tester, 'معزوم');
    await signUp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    );
    await tapText(tester, 'دار عزوتي');
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'اختر وجبتك'))
          .onPressed,
      isNull,
    );
    await tapText(tester, 'دجاج مشوي مع الأرز');
    await tapText(tester, 'إصدار رمز العزومة');
    expect(find.text('رمز عزومتك'), findsOneWidget);
    await tapText(tester, 'تأكيد الاستلام');
    expect(find.text('بالهناء والشفاء'), findsOneWidget);
    expect(container.read(mealFlowProvider).inventory[1], 17);
    expect(container.read(mealFlowProvider).allowance, 1);
    await tapText(tester, 'تم');
    await tapText(tester, 'حسابي');
    await tapText(tester, 'السجل');
    expect(find.text('دجاج مشوي مع الأرز'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'sponsor pays at the restaurant, then scans its code to record the meals',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await start(tester, locale: 'en');
      await tapText(tester, 'Skip');
      await tapText(tester, 'Sponsor');
      await signUp(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      );
      await tapText(tester, 'Dar Ezwitti');
      await tapText(tester, 'Invite someone to a meal');
      await tester.tap(find.byTooltip('Increase'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Continue');
      // The sponsor never shows a code and never confirms their own payment.
      expect(find.byType(CheckboxListTile), findsNothing);
      await tapText(tester, 'Scan restaurant code');
      expect(container.read(mealFlowProvider).inventory[1], 18);
      expect(find.byType(QrImageView), findsNothing);
      await tester.tap(
        find.widgetWithText(FilledButton, 'Scan restaurant code'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sponsorship recorded'), findsOneWidget);
      expect(container.read(mealFlowProvider).inventory[1], 24);
      expect(container.read(mealFlowProvider).history.single.quantity, 6);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'map pins and cards share one selection, and the list view is one tap away',
    (tester) async {
      await start(tester, locale: 'en');
      await tapText(tester, 'Skip');
      await tapText(tester, 'Sponsor');
      await signUp(tester);
      await tester.tap(find.text('Restaurants').last);
      await tester.pumpAndSettle();
      expect(find.byType(RestaurantMap), findsOneWidget);

      // First tap selects the pin, a second tap on the selected pin opens it.
      await tester.tap(find.text('7'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('7'));
      await tester.pumpAndSettle();
      expect(find.text('Mazaq Al Balad'), findsWidgets);
      expect(find.text('Invite someone to a meal'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // The resting sheet shows photo cards; pulling it up reveals the list.
      expect(find.byType(RestaurantPhotoCard), findsWidgets);
      await tester.drag(
        find.text('Participating restaurants · 4'),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nearby restaurants'), findsOneWidget);
      expect(find.byType(RestaurantCard), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('role sheet closes by dragging down and back steps the tour', (
    tester,
  ) async {
    await start(tester, locale: 'en');
    await tapText(tester, 'Next');
    expect(
      find.text('Your invitation reaches someone who needs it'),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back'), findsNothing);

    await tapText(tester, 'Skip');
    expect(find.text('How would you like to join?'), findsOneWidget);
    await tester.drag(
      find.text('How would you like to join?'),
      const Offset(0, 500),
    );
    await tester.pumpAndSettle();
    expect(find.text('How would you like to join?'), findsNothing);
    expect(find.text('Skip'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('restaurant staff can type the guest code instead of scanning', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await start(tester, locale: 'en');
    await tapText(tester, 'Skip');
    await tapText(tester, 'Guest');
    await signUp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    );
    await tapText(tester, 'Dar Ezwitti');
    await tapText(tester, 'Chicken and rice');
    await tapText(tester, 'Get meal code');
    final shortCode = container.read(mealFlowProvider).guestCode!.shortCode;
    // The ticket prints the typeable code under the QR.
    expect(
      find.text('${shortCode.substring(0, 3)} ${shortCode.substring(3)}'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    container.read(mealFlowProvider.notifier).chooseRole(AppRole.restaurant);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    final confirm = find.widgetWithText(FilledButton, 'Confirm code');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byType(TextField), shortCode.toLowerCase());
    await tester.pump();
    await tapText(tester, 'Confirm code');
    expect(find.text('Enjoy your meal'), findsOneWidget);
    expect(container.read(mealFlowProvider).allowance, 1);
    expect(container.read(mealFlowProvider).inventory[1], 17);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'profile saves details and deletes the account after typed confirmation',
    (tester) async {
      await start(tester, locale: 'en');
      await tapText(tester, 'Skip');
      await tapText(tester, 'Sponsor');
      await signUp(tester);
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();

      expect(find.text('Lina Haddad'), findsOneWidget);
      await tapText(tester, 'Personal information');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full name'),
        'Lina Saleh',
      );
      await tapText(tester, 'Save changes');
      // Opening the row scrolled the list; bring the header back.
      await tester.dragUntilVisible(
        find.text('Lina Saleh'),
        find.byType(Scrollable).last,
        const Offset(0, 300),
      );
      expect(find.text('Lina Saleh'), findsOneWidget);
      final preferences = locator<SharedPreferences>();
      expect(preferences.getString('profile'), contains('Lina Saleh'));

      await tapText(tester, 'Delete account');
      expect(find.text('Delete your account?'), findsOneWidget);
      final delete = find.widgetWithText(FilledButton, 'Delete account');
      expect(tester.widget<FilledButton>(delete).onPressed, isNull);
      await tester.enterText(find.byType(TextField).last, 'delete');
      await tester.pump();
      await tester.tap(delete);
      await tester.pumpAndSettle();

      expect(find.text('Skip'), findsOneWidget);
      expect(preferences.getString('profile'), isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('small Arabic viewport keeps the restaurant operations usable', (
    tester,
  ) async {
    await start(tester, size: const Size(320, 640));
    await tapText(tester, 'تجاوز');
    await tapText(tester, 'مطعم');
    await signUp(tester);
    expect(find.text('عمليات المطعم'), findsOneWidget);
    await tapText(tester, 'تأكيد عزومة');
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'تفعيل رمز التأكيد'),
          )
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
