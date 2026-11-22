<!-- AI-assisted change: Documents startup, providers, localization, and verification. -->
# Flutter app

Run from this directory with a Flutter SDK that supports the Dart constraint in [pubspec.yaml](pubspec.yaml) and an Android or iOS target.

```powershell
flutter pub get
flutter gen-l10n
flutter analyze
flutter run
```

| Path | Responsibility |
| --- | --- |
| lib/main.dart and lib/app/ | Bootstrap preferences, initialize dependencies, and mount the app in Riverpod's ProviderScope |
| lib/di/ | Register app-wide dependencies with GetIt |
| lib/l10n/ | English and Arabic ARB catalogs, generated localizations, and the language view model and provider |
| lib/core/ and lib/shared/ | Shared foundations and reusable widgets |
| lib/repository/ | Local preferences and space for shared HTTP infrastructure |
| lib/features/ | Feature folders for auth, Azem, Mazoom, restaurants, meal sponsorships, redemptions, and history |
| hackathon/lib/features/ai_assistant/ | Reserved space for the demo assistant outside the shared app entry point |

Each feature groups screens in **presentation/**, view models in **vm/**, Riverpod bindings in **providers/**, models in **domain/models/**, and repositories or data sources in **data/**.

The current app shows a localized placeholder screen. The locale preference is wired and persisted. Product screens and the Express API connection remain to be implemented.

## How startup and dependency injection work

1. [main.dart](lib/main.dart) initializes Flutter bindings and calls setupLocator before mounting the app under Riverpod's ProviderScope.
2. [locator.dart](lib/di/locator.dart) initializes SharedPreferences and registers it and LanguageVm with GetIt.
3. [language_providers.dart](lib/l10n/language_vm/language_providers.dart) exposes that LanguageVm instance to Flutter widgets. GetIt owns the instance and its disposal. Riverpod supplies it to the widget tree.
4. [app.dart](lib/app/app.dart) watches the provider for the view model and listens to that instance for locale changes. MaterialApp receives the current locale and uses the device's light or dark appearance.

## How localization works

- [LanguageVm](lib/l10n/language_vm/language_vm.dart) first checks the saved language. If it is missing or unsupported, it checks the device's preferred languages in order and falls back to English. It saves only an explicit selection from the starter screen's language menu.
- The [English catalog](lib/l10n/app_en.arb) is the template and the [Arabic catalog](lib/l10n/app_ar.arb) provides the matching translations. Configuration lives in [l10n.yaml](l10n.yaml).
- Add the same key to both catalogs and run flutter gen-l10n from flutter_project. Flutter generates app_localizations.dart, app_localizations_en.dart, and app_localizations_ar.dart. Make translation edits in the catalogs.
- Read strings inside the widget tree with AppLocalizations.of(context) or the context.l10n extension. The localization delegates and supported locale list on MaterialApp apply Arabic right-to-left direction automatically. Use direction-aware layout, such as EdgeInsetsDirectional, when start and end matter.

## Verify the scaffold

Run flutter analyze and flutter test. The startup test checks English and Arabic text, right-to-left direction, preference persistence, and locale fallback. On a device, open the language icon, choose العربية, and restart the app to confirm it remembers the selection.
