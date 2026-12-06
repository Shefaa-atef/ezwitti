<!-- AI-assisted change: Documents the Flutter app, its demo and live modes, and verification for staff branch access and API image paths. -->
# Ezwitti — Flutter application

The app has native Flutter screens that started from `../figma_work_example/` and now follow an ink-on-paper direction: black and white carry the interface, olive green marks availability and success, clay brown marks Ezwitti-original restaurants, and the food photographs supply the colour. It uses the supplied calligraphic logo, offline Tajawal fonts, concise Modern Standard Arabic and RTL layouts. The React reference remains separate and is not embedded in Flutter.

## Design system

| Piece | Where | Notes |
| --- | --- | --- |
| Colours, radii, motion | `lib/core/theme/app_theme.dart` | `AppColors`: ink and paper carry the interface; olive, sage and clay come from the supplied illustrations, each with a soft tint for surfaces and a light tone for figures on ink. Three radii in `AppRadii`, durations and curves in `AppMotion`. `AppMotion.of` returns zero when the system asks for reduced motion. |
| Colour meaning | `lib/core/theme/app_theme.dart`, `RolePalette` in `brand_assets.dart` | Colour is never decoration. Large surfaces stay black and white. Each account type's hue (clay sponsor, olive guest, sage restaurant) appears only in small details: the role badge on avatars (`RoleBadgeAvatar`), the profile header tint and role pill, and the colour a role card fills with while pressed. Olive means available, meals and success; clay means sold out and Ezwitti-original; `danger` red is reserved for deleting the account. Motion carries colour: onboarding progress fills in each step's colour, filter chips fill olive or clay, the selected map pin pulses olive, the allowance ring and scanner sweep are olive, and a sponsorship receipt bursts into coloured sparkles. |
| Page transitions | `InkPageTransitionsBuilder` in the same file | Short slide in the reading direction plus fade on Android, Windows, Linux and web; iOS and macOS keep the Cupertino swipe-back transition. |
| Shared components | `lib/shared/widgets/app_widgets.dart` | `BrandLogo` tints the transparent logo PNG to any colour, `Pressable` gives spring press feedback with a haptic tick, `RoleAvatar` crops the account illustrations into circles, `StatBand` shows real session figures, `RestaurantPhotoCard`/`MealPhotoCard`/`EdgeCarousel` build the photo carousels, `RestaurantCard` is a hairline row, plus `FactRow`, `StatusDot`, `FramedPhoto` and `MotionSize`. |
| Illustration slots | `lib/core/theme/brand_assets.dart` | `BrandPhotos` names the four onboarding illustrations and the three account avatars. Change a path there to swap artwork. |
| Tab bar | `lib/app/home_shell.dart` | Edge-to-edge ink tab bar. Tabs are built on first visit and their tickers pause while hidden. Choosing a role fades from onboarding into the app. |

Signature moments: the onboarding role picker is a sheet drawn up like an invitation card (drag it down to put it back), and every meal or sponsorship code is a black ticket stub with a perforation, a white QR panel and a draining validity bar.

## What works locally

- Four introduction pages and exactly three role choices: عازم، معزوم، مطعم. Choosing a role opens sign-up (`lib/features/auth/presentation/auth_page.dart`): name, email, optional phone, password of at least eight characters, and agreement to the terms and privacy policy. Log-in is email and password. With a profile already on the device it opens in log-in mode. On-device, the form saves name, email and phone to the device profile and never stores the password. In live mode, Supabase Auth owns the account and password, "Forgot password" sends a reset email, and a returning user stays signed in.
- The guest home shows meals left as an olive ring around the count, an "X of Y" line and one plate token per meal.
- Role-specific homes with real session figures and photo carousels, and bottom navigation.
- A complete profile (`lib/features/profile/`): personal information with validation, notification choices, privacy and data (give anonymously for sponsors, share first name for guests, clear activity history, privacy policy), language, help and FAQ, terms of use, privacy policy, about, account-type switching, log out, and account deletion that requires typing a confirmation word. Profile data is stored on the device by `ProfileRepository` and changed only through `ProfileVm`.
- Typed codes as an alternative to scanning: every code carries a six-character `shortCode` (no 0/O or 1/I) printed under its QR. Restaurant staff type the guest's code on the scan tab; sponsors can type the restaurant's confirmation code from "Enter code instead". Typed codes go through the same rules as scans (used, expired, wrong restaurant, wrong purpose).
- A full-screen greyscale OpenStreetMap with a floating search bar and two filters (available now, Ezwitti restaurants). Pins are teardrop markers holding the restaurant photograph, with a coloured stock badge and a ground shadow; the selected pin grows, turns ink, shows a name card (which lets taps through to pins beneath) and pulses olive twice. A draggable sheet rests on a photo-card carousel that shares one selection with the pins (swiping a card flies the camera to its pin) and, pulled up, lists every restaurant. Restaurant details include a small location map. Positions are approximate street positions, and there is no user location. The map zooms out to country scale (`minZoom: 3`) so branches in different countries fit on one screen, and a long camera flight (over 20 km, for example Amman to Samail) pulls back mid-flight and settles in again instead of sliding across at street zoom.
- The two real Ezwitti branches (`lib/features/restaurants/data/demo_restaurant_repository.dart`): **Ezwitti Downtown**, King Hussein Street, Amman (traditional breakfast: tomato qalayet, foul, hummus, falafel, potato mufarakeh; 1 JOD a meal) and **Ezwitti Samail**, Al Madrah Street, Oman (sandwiches, shawarma mutabbaq, luqaimat from its published menu; 1.5 OMR a meal). The file header lists the sources. Coordinates are approximate, prices were set by the product owner, stock is sample data, and the photographs are illustrative food images, not branch photos.
- Each restaurant has its own currency (`Currency` in `lib/features/restaurants/domain/models/restaurant.dart`: JOD with two decimals, OMR with three). `money()` in `app_widgets.dart` formats an amount in its restaurant's currency, and `moneyTotals()` keeps currencies apart ("JOD 3.00 + OMR 1.500") on the profile's sponsored total. `placeLine()` shows "area · distance" only for branches within 100 km of central Amman; farther ones show just their area.
- Restaurant details, one fixed price per restaurant, menus, and guest dish selection.
- Sponsorship quantity and total, then three payment steps: the sponsor pays the restaurant, staff confirm and show a code, and the sponsor scans or types it on the sponsor scanner (`SponsorScanPage`). The sponsor never shows a QR; only the restaurant does (restaurant home, Confirm sponsorship). A recorded sponsorship ends on a receipt with a coloured sparkle burst.
- Guest meal QR, deadline/countdown, renewal, one-use local redemption, allowance and inventory updates.
- Restaurant payment confirmation and a distinct guest-code scan simulation. A guest code from another restaurant is rejected.
- Histories based on actions performed during the current session (on-device) or loaded from the server (live).
- Arabic-first fresh startup; an explicitly chosen English or Arabic language is saved and restored.

The on-screen demo notices were removed at the product owner's request, so this guide is now the place that records the limits. QR images encode `ezwitti:<shortCode>`. On-device they are not secure meal vouchers or payment evidence, and reloading resets the in-memory role, allowance, inventory, history and codes. Language preference persists.

## Two modes: on-device and live

`lib/core/config/app_config.dart` reads `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` and `API_BASE_URL` from `--dart-define` values. `AppConfig.live` is true only when both Supabase values are set.

| | On-device (no keys) | Live (after the setup steps in the [root README](../README.md#setup-steps-each-programmer-once)) |
| --- | --- | --- |
| Backend class | `LocalBackend` wraps `MealFlowVm` and `ProfileVm` | `RemoteBackend` signs in with Supabase Auth and calls the Express API through `ApiClient` |
| Accounts | Saved on the device; password ignored | Supabase email + password; password reset; session restored on start (`sessionRestoreProvider` shows a splash) |
| Restaurants, stock, codes, history | Demo repository and in-memory rules | Server rules; the app loads `/api/me`, `/api/restaurants`, `/api/history` and `/api/meal-codes/active` and applies them with `MealFlowVm.applyServer` |
| Scanning | Demo "scan" buttons | Typed codes only (`TODO(camera)`); a guest ticket and a restaurant confirmation code poll `GET /api/meal-codes/:id` every 4 s and open the receipt once used |
| Clear history | Available | Hidden (history lives on the server) |

Screens never call Supabase or HTTP directly: they call `appBackendProvider` (`lib/app/backend/app_backend.dart`), so both modes share every screen. Server errors arrive with the app's own error names (`expired`, `used`, `wrongRestaurant`, `noAllowance` and so on) and are shown by `showAppError`.

To run live, copy `config/dart_defines.example.json` to `config/dart_defines.json` (git-ignored), fill it in, and add `--dart-define-from-file=config/dart_defines.json` to `flutter run` or `flutter build`.

## Hackathon chat

The real app (`lib/main.dart`) has no assistant. `hackathon/lib/main_hackathon.dart` starts the same app with `assistantEntryProvider` (`lib/app/assistant_slot.dart`) set, which adds a chat button to the app bar. The chat lives in `hackathon/lib/features/ai_assistant/`:

- `presentation/assistant_page.dart`: greeting, suggested questions, bubbles, typing dots and a composer reminding people not to share personal details. Its text is in `assistant_strings.dart`, outside the shared ARB files.
- `data/assistant_repository.dart`: `OnDeviceAssistant` answers from the app's FAQ and live restaurant stock by keyword. `RemoteAssistant` (live mode) posts to `POST /api/assistant/chat` (Gemini) and falls back to the on-device answers while the server has no Gemini key.
- `vm/assistant_vm.dart`, `providers/assistant_providers.dart`: conversation state; failed replies stay visible and are not resent to Gemini.

Run it with `flutter run -d chrome -t hackathon/lib/main_hackathon.dart`.

## Run

The opening tour lives in `lib/features/auth/presentation/welcome_page.dart`.
It has four steps (the platform, the sponsor, the guest, the restaurant).
Each supplied line illustration sits on white paper over a soft grey disc,
with the text on a black panel below; the drawings are black line art on
transparent backgrounds, so they must stay on a light surface. You can swipe
anywhere, including over the text. The disc and the drawing move at two
parallax depths, the drawing settles from a small lift, and the progress
bar, headline and description follow the finger. The last step and Skip
draw up the role sheet, which shows each account avatar; drag it down, tap
outside or press system Back to close it. System Back also steps back
through the tour. Everything follows the reduced-motion setting. The tour
stacks on phones and uses an illustration column plus a text column at
widths of 820 logical pixels or more. To check it, open a fresh session,
swipe and tap through all four steps, use Back and Skip, drag the sheet
closed, then choose a role. Switch languages from the globe icon to check both directions.
An interactive preview is also registered for `flutter widget-preview start`.

The map lives in `lib/features/restaurants/presentation/discovery_page.dart`
(`RestaurantMap`). It needs a network connection for tiles. Without one, an
ink notice appears under the search bar; pins, cards and the sheet's list
keep working. Pull the sheet up to see the full list.

From `flutter_project/`:

```powershell
flutter pub get
flutter gen-l10n
flutter run -d chrome --web-port 8555                                   # real app, on-device
flutter run -d chrome -t hackathon/lib/main_hackathon.dart              # with the chat
flutter run -d chrome --dart-define-from-file=config/dart_defines.json  # live mode
```

The prepared hackathon preview is served locally at **http://127.0.0.1:8571** (hard-refresh with Ctrl+F5 after a rebuild). Port 8443 is the separate React reference, not the Flutter app.

To reproduce a static build:

```powershell
flutter build web -t hackathon/lib/main_hackathon.dart --no-web-resources-cdn
python -m http.server 8571 --bind 127.0.0.1 --directory build/web
```

The web build bundles its rendering resources locally. The same Dart screens remain shared with Android and iOS. Android testing was deferred at the user's request: SDK licenses are not all accepted, and the existing emulator failed to launch. Review/accept the relevant licenses yourself using `flutter doctor --android-licenses`, then use a connected Android device or working emulator with `flutter run`. Android and iOS builds have not been verified in this pass.

## Code map

| Area | Responsibility |
| --- | --- |
| `lib/app/app.dart`, `home_shell.dart` | Localization, native theme, role-specific navigation, the session-restore splash and the optional chat button |
| `lib/app/backend/` | `AppBackend` (the one door screens use for accounts and meal actions), `LocalBackend` (on-device) and `RemoteBackend` (Supabase + Express) |
| `lib/app/assistant_slot.dart` | Empty slot the hackathon entry point fills with the chat; null in the real app |
| `lib/core/config/app_config.dart` | Dart-define settings and the `live` switch |
| `lib/repository/remote/network/api_client.dart` | Bearer-token HTTP client; maps server errors to `FlowFailure` or `ApiException`, and network failures to `offline` |
| `lib/core/theme/app_theme.dart` | Ink-and-paper colours, radii, motion values, Tajawal type, control styles and page transitions |
| `lib/shared/widgets/app_widgets.dart` | Small shared components, display formatting and localized errors |
| `lib/features/auth/` | Onboarding, role choices and account/language UI |
| `lib/features/azem/`, `mazoom/` | Focused sponsor and guest homes |
| `lib/features/restaurants/` | Restaurant/menu models with `fromJson`, the `RestaurantRepository` contract with demo and API versions, discovery, details and restaurant operations |
| `lib/features/meal_sponsorships/` | Riverpod view model, transaction rules, sponsorship screens and the two explicit code purposes |
| `lib/features/meal_redemptions/` | QR display/countdown and transaction receipts |
| `lib/features/history/` | Session histories filtered by role |
| `lib/features/profile/` | Profile model, device repository, view model, and the profile, personal information, notifications, privacy, help and legal screens |
| `lib/l10n/` | Arabic/English ARB catalogs and Flutter-generated localization classes |
| `hackathon/` | Hackathon-only entry point and chat feature; not part of the real app |
| `config/dart_defines.example.json` | Template for the live-mode settings (`TODO(setup)`) |

GetIt owns preferences, the language view model, the restaurant repository (demo or API) and, in live mode, Supabase and the `ApiClient`. Riverpod owns meal-flow state through `MealFlowVm`. Widgets invoke actions through providers; they do not directly mutate inventory or allowance. A transaction changes balances/history once after validation. QR rendering timers are presentation-only; validity is checked against the view model clock. `mealClockProvider` can be replaced in tests without waiting five minutes.

Demo stock and allowance are illustrative repository configuration, not a permanent entitlement or approved price policy. Real operations must use server-authoritative role permissions, payment acknowledgement, expiry, replay protection and atomic inventory/allowance changes. Current client checks demonstrate UX and prevent accidental local duplicate actions; they are not production security. In live mode those guarantees come from the Supabase functions in `../backend_&_ai/supabase/migrations/`.

## Assets and localization disclosure

`assets/images/ezwitti-logo.png`, `jordanian-table.png`, `chicken-rice.png`, `falafel.png` and `storefront.png` are unchanged copies of the imported Figma reference assets. `onboarding-platform.png`, `onboarding-sponsor.png`, `onboarding-guest.png`, `onboarding-restaurant.png` (onboarding steps) and `azem.png`, `mazom.png`, `resturant avatar.png` (account avatars) were supplied by the team and are used unchanged; the avatars have loose marks along their bottom edge, which `RoleAvatar` crops out at render time. None of these files were generated or edited for this task. The branch menus use the team-supplied dish photographs `food-tomato-qalayet.png`, `food-foul-medames.png`, `food-hummus.png`, `food-potato-mufarakeh.png` (Downtown, with `falafel.png`) and `food-chicken-sandwich.png`, `food-falafel-sandwich.png`, `food-egg-sandwich.png`, `food-shawarma-mutabbaq.png`, `food-luqaimat.png` (Samail); the Samail card also uses the chicken-sandwich photo. Binary files cannot carry AI-assistance comments, so their purpose is recorded here.

Tajawal Regular, Medium, Bold and ExtraBold were obtained from the official [Google Fonts repository](https://github.com/google/fonts/tree/main/ofl/tajawal). The original SIL Open Font License is preserved in `assets/fonts/OFL.txt`. Fonts are bundled for offline rendering. `qr_flutter` renders demo QR images; the standard `cupertino_icons` asset package supplies Flutter's adaptive icon font. `flutter_map` and `latlong2` draw the restaurant map from the community OpenStreetMap tile servers, recoloured to greyscale in the app, with the required "© OpenStreetMap contributors" credit. Those servers suit a demo; a production release should move to a tile provider with its own usage agreement (the `_tileUrl` constant is the only place to change). CARTO basemaps were tried first and rejected because browsers receive an "API key required" image. `supabase_flutter` and `http` are used only in live mode. No paid service is used; the hackathon chat can use the free Gemini tier through the backend, never directly from the app.

All new UI labels are in both `app_ar.arb` and `app_en.arb`. Illustrative restaurant/menu content contains Arabic and English fields in the demo repository, as future API content would. ARB files cannot carry comments; their changes are documented here. Run `flutter gen-l10n` after editing catalogs. The branches round added `currencyOmr`. The live-mode round added `errorNotConfigured`, `errorInvalidCredentials`, `errorEmailInUse`, `errorWeakPassword`, `errorConfirmEmail`, `errorTooManyRequests`, `waitingForScan` and `resetEmailSent`. The redesign added `showAllOnMap`, `mapOffline`, `mealsLeftLabel`, `restaurantsCount`, the `stat*` labels, `todayMeals`, `locationLabel`, `recentActivity`, `memberSince` and the `onboardSponsor*`/`onboardRestaurant*` steps. It removed the demo-notice strings (`demoLabel`, `demoDisclaimer`, `backendPending`, `demoMapCaption`) and reworded the `simulate*` buttons as plain actions. The generated `app_localizations.dart`, `app_localizations_ar.dart` and `app_localizations_en.dart` are tool output; do not edit them by hand. `pubspec.lock` is generated by Flutter package resolution. Use directional layout and the locale from MaterialApp rather than manually reversing rows.

## Verify

```powershell
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
```

`test/native_flow_widget_test.dart` exercises restaurant confirmation in a 320 × 640 Arabic viewport. Demo staff use Downtown, including for older saved profiles without a branch ID. Live staff use the branch assigned to their profile. `test/api_client_test.dart` checks that image paths from the current seed resolve to bundled assets.

Tests cover email sign-up, the API client (token header, error mapping, offline), the hackathon assistant (on-device FAQ answers in both languages, the live restaurant list, Gemini history, the fallback without a key, a used-up quota, and the chat screen), onboarding navigation, the draggable role sheet and system Back, map pin/card selection and the pull-up results sheet, language persistence/defaults, rejected payment confirmation, scan-before-credit behavior, one-use redemption, expiry/renewal, wrong restaurant/purpose, exhausted allowance, unavailable meals, closed restaurants, invalid quantities, empty stock, immutable prior balances, and actual native widget flows. The small-screen restaurant test runs at 320×640. Browser screenshots of the real Flutter web rendering are stored locally under ignored `../output/playwright/`.

## Remaining work

Live mode has not been run end to end against a real Supabase project yet: it needs the setup steps in the root README. The database seed (`../backend_&_ai/supabase/migrations/0004_seed.sql`) still holds the four earlier sample Amman restaurants and has no currency column, so live mode shows those restaurants, priced in JOD, until the seed is updated to the two real branches. Still missing: camera scanning (`TODO(camera)`; typed codes work), user location and exact restaurant addresses (`TODO(location)`), restaurant onboarding and menu editing (every restaurant account works for Dar Ezwitti, `TODO(restaurant onboarding)`), support, and internal administration. Push notifications are not needed for now; the profile's notification choices are stored but nothing sends them. The hackathon assistant stays outside the shared app. No volunteer-management application is included.

## Verification — 23 November 2026

Flutter analyzer completed with no issues. The complete suite has 12 passing tests, including the native guest flow through redemption and history, the sponsor flow with quantity 6 through confirmation/scan, and the 320×640 restaurant flow. The production Flutter web build succeeds with local rendering resources. All five copied image hashes match the Figma originals. Arabic native welcome and sponsor screens were visually inspected in a browser. Android/iOS execution remains unverified as noted above.

## Verification — 27 November 2026 (black-and-white redesign)

`flutter analyze` reports no issues and all 15 tests pass, including two new widget tests for the map selection/list toggle and the draggable role sheet with system Back. The release web build was driven with Playwright at 390×844 (Arabic) and 320×640 (English and Arabic) through onboarding, the role sheet, the sponsor home, the map (online and with tile requests blocked), the list, restaurant details, dish selection, the guest ticket, the receipt, and the restaurant home and confirmation screens, with no console errors. Screenshots are in the ignored `../output/playwright/redesign/`. Android and iOS execution remains unverified.

## Verification — 27 November 2026 (illustrations, map sheet, profile)

`flutter analyze` reports no issues and all 15 tests pass. The release web build was driven with Playwright at 390×844 (Arabic) and 320×640 (English) through the four-step onboarding, the role sheet with avatars, the sponsor home, the full-screen map, the profile, the guest home, dish selection, the restaurant location map, the guest ticket and the restaurant home, with no console errors. Android and iOS execution remains unverified.

The terms of use and privacy policy texts describe how this build actually behaves (data stays on the device, payment happens at the restaurant, codes expire after five minutes). They are plain-language summaries, not reviewed legal documents, and need legal review before a public release.

## Verification — 27 November 2026 (profile, typed codes, quieter colour)

`flutter analyze` reports no issues and all 21 tests pass, including unit tests for typed short codes (valid with any case or spacing, used, unknown, wrong restaurant, wrong purpose, expired), sign-out and clearing history, and widget tests where a restaurant types a guest's code to redeem a meal, and where a profile is saved and then deleted after the typed confirmation, returning to onboarding with the stored profile removed. The release web build was driven with Playwright at 390×844 in Arabic through the profile, privacy and data, the delete-account sheet, the guest ticket with its short code, and the restaurant scan tab with typed entry, with no console errors. Android and iOS execution remains unverified.

## Verification — 27 November 2026 (sign-up, sponsor scanner, sparkles, pins)

`flutter analyze` reports no issues and all 21 tests pass. Every widget flow now signs up first; the sponsor test checks that no QR and no payment checkbox appear on the sponsor side and that scanning the restaurant's code records six meals. The release web build was driven with Playwright at 390×844 in Arabic: onboarding progress colour, the role sheet badges, sign-up with typed fields, the map pins mid-pulse, the payment steps, the sponsor scanner, the sparkle burst mid-flight, the receipt, the profile header and the guest meals-left card, with no console errors. Testing caught and fixed two real map issues: a selected pin's enlarged top was outside its tap area, and its name card blocked taps on a neighbouring pin. Android and iOS execution remains unverified.

## Verification — 27 November 2026 (email sign-in, live mode, chat)

`flutter analyze` reports no issues and all 33 Flutter tests pass, including 6 API client tests and 6 hackathon assistant tests; the backend's 36 tests pass (`npm test` in `../backend_&_ai`). The hackathon web build was driven with Playwright at 390×844 in Arabic: email sign-up, the app-bar chat button, a suggested question listing restaurants with meals, and a typed FAQ question, with no console errors. Live mode was checked only by tests against a mocked server; it still needs a real Supabase project. Android and iOS execution remains unverified.

## Verification — 28 November 2026 (real branches, country-scale map)

A teammate's update was trimmed to the map change and the real branch data; unrelated lint settings, an unused import, a `pubspec.lock` reshuffle, nine unreferenced images and a re-compressed `falafel.png` were reverted or removed. `flutter analyze` reports no issues and all 34 tests pass, including a new check that each branch carries its own currency and distance, and a rule test that adds a closed branch and an unavailable dish as fixtures (the real branches are all open with full menus). The app was not yet driven in a browser after this change. Android and iOS execution remains unverified.

The onboarding pager keeps its current slide when switching between desktop and phone widths. In the web demo, advance once, resize across 820 px, and confirm the same slide and its controls remain usable.
