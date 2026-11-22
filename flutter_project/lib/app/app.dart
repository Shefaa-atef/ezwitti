// AI-assisted change: Wires the localized starter screen to a language menu
// and lets Material follow the system light or dark theme.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../l10n/language_vm/language_providers.dart';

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
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          locale: languageVm.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        );
      },
      child: const _ScaffoldHome(),
    );
  }
}

class _ScaffoldHome extends ConsumerWidget {
  const _ScaffoldHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final languageVm = ref.watch(languageVmProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.app_name),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            initialValue: Localizations.localeOf(context).languageCode,
            onSelected: languageVm.changeLanguage,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'ar', child: Text('العربية')),
            ],
          ),
        ],
      ),
      body: Center(child: Text(strings.foundation_ready)),
    );
  }
}
