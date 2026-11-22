// AI-assisted change: Exercises the actual native entry points and complete demo meal flows, not just standalone widgets.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ezwitti/app/app.dart';
import 'package:ezwitti/app/home_shell.dart';
import 'package:ezwitti/di/locator.dart';
import 'package:ezwitti/repository/local/preference_utils.dart';
import 'package:ezwitti/features/meal_sponsorships/providers/meal_flow_providers.dart';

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
    addTearDown(() => locator.reset());
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String label) async {
    final target = find.text(label);
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        target,
        160,
        scrollable: find.byType(Scrollable).last,
      );
    }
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
    await tapText(tester, 'محاكاة استلام الوجبة');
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
    'sponsor quantity reaches the receipt only after payment confirmation and scan',
    (tester) async {
      await start(tester, locale: 'en');
      await tapText(tester, 'Skip');
      await tapText(tester, 'Sponsor');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      );
      await tapText(tester, 'Dar Ezwitti');
      await tapText(tester, 'Invite someone to a meal');
      await tester.tap(find.byTooltip('Increase'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Continue');
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Activate confirmation code'),
            )
            .onPressed,
        isNull,
      );
      await tester.ensureVisible(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tapText(tester, 'Activate confirmation code');
      expect(container.read(mealFlowProvider).inventory[1], 18);
      await tapText(tester, 'Simulate sponsor scan');
      expect(find.text('Sponsorship recorded'), findsOneWidget);
      expect(container.read(mealFlowProvider).inventory[1], 24);
      expect(container.read(mealFlowProvider).history.single.quantity, 6);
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
