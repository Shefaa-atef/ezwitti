// AI-assisted change: Mounts the native role flows with the shared Arabic-first design and persistent language selection.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../l10n/language_vm/language_providers.dart';
import '../core/theme/app_theme.dart';
import 'home_shell.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageVm = ref.watch(languageVmProvider);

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
            color: const Color(0xFFE9E8E3),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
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
