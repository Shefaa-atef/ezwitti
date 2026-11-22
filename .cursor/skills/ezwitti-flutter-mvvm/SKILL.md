---
name: ezwitti-flutter-mvvm
description: Extends the Ezwitti Flutter scaffold. Use for feature folders, screens, view models, Riverpod providers, GetIt registrations, or English and Arabic localization.
---

# Ezwitti Flutter MVVM

1. Find the feature under flutter_project/lib/features. A role-specific screen belongs in azem, mazoom, or restaurants. Reusable meal workflows belong in their corresponding meal feature.
2. Put widgets in presentation and keep their state and actions in vm. Use providers to compose the view model and repositories. Put domain models in domain/models and transport or repository code in data.
3. Use lib/di/locator.dart for app-wide startup dependencies. The language binding in lib/l10n/language_vm is a working provider example.
4. Add keys in both ARB catalogs, run flutter gen-l10n, and check Arabic layout when changing UI text or alignment.
5. Run flutter analyze from flutter_project. If user-visible behavior changes, exercise its normal entry point.

For example, a meal history screen watches its view model through a Riverpod provider. Its repository fetches history and maps the result to domain models.
