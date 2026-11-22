// AI-assisted change: Checks language switching, RTL, persistence, and fallback.

import 'package:ezwitti/app/app.dart';
import 'package:ezwitti/di/locator.dart';
import 'package:ezwitti/l10n/language_vm/language_vm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('switches to Arabic and persists the selection', (tester) async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await setupLocator();
    addTearDown(() => locator.reset());

    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();
    expect(find.text('App scaffold ready'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    final heading = find.text('هيكل التطبيق جاهز');
    expect(heading, findsOneWidget);
    expect(Directionality.of(tester.element(heading)), TextDirection.rtl);
    final preferences = locator<SharedPreferences>();
    expect(preferences.getString('language'), 'ar');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('skips unsupported saved and device languages', () async {
    SharedPreferences.setMockInitialValues({'language': 'fr'});
    final preferences = await SharedPreferences.getInstance();
    final viewModel = LanguageVm(
      preferences,
      deviceLocales: const [Locale('fr'), Locale('ar', 'JO')],
    );
    final fallback = LanguageVm(
      preferences,
      deviceLocales: const [Locale('fr')],
    );
    addTearDown(viewModel.dispose);
    addTearDown(fallback.dispose);

    expect(viewModel.locale, const Locale('ar'));
    expect(fallback.locale, const Locale('en'));
    await viewModel.changeLanguage('fr');
    expect(viewModel.locale, const Locale('ar'));
    expect(preferences.getString('language'), 'fr');
  });
}
