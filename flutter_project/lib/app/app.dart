// AI-assisted change: Lets onboarding use the full viewport, keeps role flows in a phone-width frame, and sets a neutral surround for the black-and-white theme.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../l10n/language_vm/language_providers.dart';
import '../core/theme/app_theme.dart';
import '../features/meal_sponsorships/providers/meal_flow_providers.dart';
import 'home_shell.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageVm = ref.watch(languageVmProvider);
    final hasRole = ref.watch(
      mealFlowProvider.select((state) => state.role != null),
    );

    return ListenableBuilder(
      listenable: languageVm,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context)!.app_name,
          theme: buildAppTheme(),
          locale: languageVm.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
          builder: (context, child) => ColoredBox(
            color: AppColors.mist,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: hasRole ? 480 : double.infinity,
                ),
                child: child!,
              ),
            ),
          ),
        );
      },
      child: const HomeShell(),
    );
  }
}
