// AI-assisted change: Checks language persistence, RTL, and onboarding navigation with reduced motion.

import 'package:ezwitti/app/app.dart';
import 'package:ezwitti/di/locator.dart';
import 'package:ezwitti/l10n/language_vm/language_vm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('onboarding advances, goes back, and opens the role picker', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await setupLocator();
    addTearDown(() => locator.reset());

    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Next'));
    await tap(find.byTooltip('Back'));
    expect(
      find.text('Everyone can invite. Everyone is welcome.'),
      findsOneWidget,
    );
    await tap(find.text('Next'));
    await tap(find.text('Next'));
    await tap(find.text('Next'));
    await tap(find.byType(FilledButton));
    expect(find.byIcon(Icons.favorite_outline), findsOneWidget);
    expect(find.byIcon(Icons.restaurant_outlined), findsOneWidget);
    expect(find.byIcon(Icons.storefront_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('switches to Arabic and persists the selection', (tester) async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await setupLocator();
    addTearDown(() => locator.reset());

    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();
    expect(
      find.text('Everyone can invite. Everyone is welcome.'),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    final heading = find.text('كلنا عازمون، وكلنا معزومون');
    expect(heading, findsOneWidget);
    expect(Directionality.of(tester.element(heading)), TextDirection.rtl);
    final preferences = locator<SharedPreferences>();
    expect(preferences.getString('language'), 'ar');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('uses Arabic first and preserves explicit language selection', () async {
    SharedPreferences.setMockInitialValues({'language': 'fr'});
    final preferences = await SharedPreferences.getInstance();
    final viewModel = LanguageVm(preferences);
    addTearDown(viewModel.dispose);
    expect(viewModel.locale, const Locale('ar'));
    await viewModel.changeLanguage('fr');
    expect(viewModel.locale, const Locale('ar'));
    await viewModel.changeLanguage('en');
    expect(preferences.getString('language'), 'en');
    final restored = LanguageVm(preferences);
    addTearDown(restored.dispose);
    expect(restored.locale, const Locale('en'));
  });
}
