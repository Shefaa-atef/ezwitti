<!-- AI-assisted change: Documents the native Flutter implementation, local demo boundaries, localization, assets and verification. -->
# Ezwitti — Flutter application

The app now has native Flutter screens inspired by `../figma_work_example/`: a minimal warm palette, the supplied logo and food photographs, offline Tajawal fonts, concise Modern Standard Arabic, and RTL layouts. The React reference remains separate and is not embedded in Flutter.

## What works locally

- Three introduction pages and exactly three role choices: عازم، معزوم، مطعم.
- Role-specific homes, bottom navigation, account screen and demo role switching.
- Restaurant search, availability filter, list view and an illustrative interactive map of Amman. This is not a live geographic map.
- Restaurant details, one fixed price per restaurant, menus, and guest dish selection.
- Sponsorship quantity and total calculation, external-payment instructions, explicit mock restaurant receipt confirmation, and a separate sponsorship QR.
- Guest meal QR, deadline/countdown, renewal, one-use local redemption, allowance and inventory updates.
- Restaurant payment confirmation and a distinct guest-code scan simulation. A guest code from another restaurant is rejected.
- Histories based on actions performed during the current demo session.
- Arabic-first fresh startup; an explicitly chosen English or Arabic language is saved and restored.

Every screen identifies the experience as a demo. The QR images are genuine scannable QR encodings with `ezwitti-demo:` payloads; they are not secure meal vouchers or payment evidence. There is no live authentication or backend call. Reloading resets the in-memory role, allowance, inventory, history and codes. Language preference persists.

## Run

From `flutter_project/`:

```powershell
flutter pub get
flutter gen-l10n
flutter run -d chrome --web-port 8555
```

The prepared release preview is served locally at **http://127.0.0.1:8554**. Port 8443 is the separate React reference, not the Flutter app.

To reproduce a static build:

```powershell
flutter build web --no-web-resources-cdn
python -m http.server 8554 --bind 127.0.0.1 --directory build/web
```

The web build bundles its rendering resources locally. The same Dart screens remain shared with Android and iOS. Android testing was deferred at the user's request: SDK licenses are not all accepted, and the existing emulator failed to launch. Review/accept the relevant licenses yourself using `flutter doctor --android-licenses`, then use a connected Android device or working emulator with `flutter run`. Android and iOS builds have not been verified in this pass.

## Code map

| Area | Responsibility |
| --- | --- |
| `lib/app/app.dart`, `home_shell.dart` | Localization, native theme and role-specific navigation |
| `lib/core/theme/app_theme.dart` | Brand colors, Tajawal type and native control styles |
| `lib/shared/widgets/app_widgets.dart` | Small shared components, display formatting and localized errors |
| `lib/features/auth/` | Onboarding, role choices and account/language UI |
| `lib/features/azem/`, `mazoom/` | Focused sponsor and guest homes |
| `lib/features/restaurants/` | Pure restaurant/menu models, demo repository, discovery, details and restaurant operations |
| `lib/features/meal_sponsorships/` | Riverpod view model, transaction rules, sponsorship screens and the two explicit code purposes |
| `lib/features/meal_redemptions/` | QR display/countdown and transaction receipts |
| `lib/features/history/` | Session histories filtered by role |
| `lib/l10n/` | Arabic/English ARB catalogs and Flutter-generated localization classes |

GetIt owns preferences, the existing language view model, and the shared demo repository. Riverpod owns meal-flow state through `MealFlowVm`. Widgets invoke actions through providers; they do not directly mutate inventory or allowance. A transaction changes balances/history once after validation. QR rendering timers are presentation-only; validity is checked against the view model clock. `mealClockProvider` can be replaced in tests without waiting five minutes.

Demo stock and allowance are illustrative repository configuration, not a permanent entitlement or approved price policy. Real operations must use server-authoritative role permissions, payment acknowledgement, expiry, replay protection and atomic inventory/allowance changes. Current client checks demonstrate UX and prevent accidental local duplicate actions; they are not production security.

## Assets and localization disclosure

`assets/images/ezwitti-logo.png`, `jordanian-table.png`, `chicken-rice.png`, `falafel.png` and `storefront.png` are unchanged copies of the imported Figma reference assets. They were not regenerated for this task. Binary files cannot carry AI-assistance comments, so their purpose is recorded here.

Tajawal Regular, Medium, Bold and ExtraBold were obtained from the official [Google Fonts repository](https://github.com/google/fonts/tree/main/ofl/tajawal). The original SIL Open Font License is preserved in `assets/fonts/OFL.txt`. Fonts are bundled for offline rendering. `qr_flutter` renders demo QR images; the standard `cupertino_icons` asset package supplies Flutter's adaptive icon font. No paid service or AI API is used.

All new UI labels are in both `app_ar.arb` and `app_en.arb`. Illustrative restaurant/menu content contains Arabic and English fields in the demo repository, as future API content would. ARB files cannot carry comments; their changes are documented here. Run `flutter gen-l10n` after editing catalogs. The generated `app_localizations.dart`, `app_localizations_ar.dart` and `app_localizations_en.dart` are tool output; do not edit them by hand. `pubspec.lock` is generated by Flutter package resolution. Use directional layout and the locale from MaterialApp rather than manually reversing rows.

## Verify

```powershell
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
```

Tests cover language persistence/defaults, rejected payment confirmation, scan-before-credit behavior, one-use redemption, expiry/renewal, wrong restaurant/purpose, exhausted allowance, unavailable meals, closed restaurants, invalid quantities, empty stock, immutable prior balances, and actual native widget flows. The small-screen restaurant test runs at 320×640. Browser screenshots of the real Flutter web rendering are stored locally under ignored `../output/playwright/`.

## Remaining work

Real account registration/authentication, Supabase/Express integration, server-issued secure tokens, camera scanning, actual geographic maps/location, restaurant approval/menu editing, notifications, support, and internal administration are not implemented yet. The optional hackathon AI assistant remains outside the shared app. No volunteer-management application is included.

## Verification — 23 November 2026

Flutter analyzer completed with no issues. The complete suite has 12 passing tests, including the native guest flow through redemption and history, the sponsor flow with quantity 6 through confirmation/scan, and the 320×640 restaurant flow. The production Flutter web build succeeds with local rendering resources. All five copied image hashes match the Figma originals. Arabic native welcome and sponsor screens were visually inspected in a browser. Android/iOS execution remains unverified as noted above.
