<!-- AI-assisted change: New team guide summarising what is built, the languages, tools and services used, what is left, and how to do each remaining task. Written 28 November 2026; keep it current when work lands. -->
# Ezwitti — project status

Status as of **28 November 2026**. This page is the overview. Exact setup steps live in the [root README](../README.md), and code details are in the [Flutter guide](../flutter_project/README.md) and the [backend guide](../backend_%26_ai/README.md).

Ezwitti connects three kinds of account:
- **Azem (عازم):** a sponsor who pays for meals.
- **Mazoom (معزوم):** a guest who collects a free meal.
- **Restaurant:** a participating restaurant that serves the meals.

The sponsor pays the restaurant at the counter. Staff confirm the payment and show a code, and the sponsor scans or types that code to record the meals. Later a guest gets a temporary code and the restaurant redeems it for one meal.

## At a glance

| Area | State |
| --- | --- |
| Flutter app (Arabic and English, all three roles) | Done. Runs on-device with demo data |
| Express API and Supabase database | Built and tested. Not yet run against a real Supabase project |
| Live mode (app with API and database) | Built. Checked only against a mocked server |
| Hackathon AI assistant (Gemini) | Built. Answers from the app's FAQ until a Gemini key is set |
| Real Ezwitti branches (Amman and Samail) | In the app's on-device data only. The database still has the old sample restaurants |
| Camera scanning, user location | Not started (see F2, F3) |
| Restaurant onboarding | Later. Admins will add restaurants |
| Push notifications | Not needed for now |
| Android | Not verified. Web (Chrome) is the tested platform |
| iOS | Not done now |
| Production hosting | Not started |

## Languages, tools and technology

| Layer | Languages | Main tools and libraries |
| --- | --- | --- |
| Mobile app (`flutter_project/`) | Dart 3.11 | Flutter 3.41 (stable); Riverpod 3 (app state); GetIt 9 (dependency setup); `flutter_map` + `latlong2` (OpenStreetMap map); `qr_flutter` (QR codes); `supabase_flutter` (sign-in, live mode only); `http` (API calls); `shared_preferences` (saved language and profile); `intl` and Flutter's `gen-l10n` (Arabic and English text from `.arb` files); Tajawal font (bundled) |
| Backend API (`backend_&_ai/`) | JavaScript (Node.js 22+, ES modules) | Express 5; `@supabase/supabase-js` 2; `cors`; Node's built-in test runner; PGlite (Postgres in WebAssembly, used to test the real SQL with no server) |
| Database | SQL (PostgreSQL) | Supabase: Postgres, Auth (email and password), row-level security, `SECURITY DEFINER` functions for every meal action |
| Hackathon assistant (`backend_&_ai/hackathon/`, `flutter_project/hackathon/`) | JavaScript, Dart | Google Gemini through `@google/genai` (free tier); Markdown knowledge base |
| Design reference (`figma_work_example/`) | TypeScript, CSS | React 19, Vite 8, Tailwind CSS 4, `lucide-react`; started from Figma Make. A visual reference only, not shipped |
| Repository and tooling | — | Git and GitHub; `flutter analyze` with `flutter_lints`; VS Code; pnpm for the prototype |

Everything used is free. OpenStreetMap's community tiles are fine for a demo but not for a public release (see below).

## What is done

### Flutter app
- **Onboarding:** four introduction screens, then a choice of the three roles.
- **Accounts:** email sign-up and log-in.
- **Languages:** Arabic-first with right-to-left layout, plus English. The chosen language is remembered.
- **Look:** a black-and-white design with olive, sage and clay accents, and motion that respects the "reduce motion" setting.
- **Map:** a full-screen restaurant map with photo pins, filters, a carousel and a pull-up list. It zooms out to country scale so branches in Jordan and Oman fit on one screen.
- **Restaurants:** the two real Ezwitti branches, each with its own currency:
  - Ezwitti Downtown, Amman: 1 JOD a meal.
  - Ezwitti Samail, Oman: 1.5 OMR a meal.
- **Sponsor (Azem):** choose the number of meals, pay at the restaurant, then scan or type the restaurant's confirmation code. The sponsor gets a receipt.
- **Guest (Mazoom):** pick a dish and get a meal code (QR plus a six-character code) that lasts five minutes and can be renewed. A monthly meal allowance is shown.
- **Restaurant:** confirm a sponsorship payment, and redeem a guest's code by scanning or typing it.
- **Profile:** personal details, notification and privacy choices, language, help and FAQ, terms, privacy policy, switching account type, log out, and account deletion.
- **History:** a list of sponsorships and collected meals, filtered by role.
- **Two modes, same screens:**
  - **On-device:** no keys needed, demo data.
  - **Live:** Supabase sign-in and the Express API. It turns on when the Supabase values are provided.

### Backend and database
- **Tables:** profiles, restaurants, meals, stock, meal codes and history.
- **Security:** users can read only their own data. Nobody writes tables directly.
- **Meal actions:** four database functions do every change in one locked transaction, so a code can never be used twice:
  - issue a guest code;
  - confirm a sponsorship;
  - complete a sponsorship;
  - redeem a guest code.
- **API:**
  - account (read, update, delete);
  - restaurants, with live stock;
  - meal codes;
  - redemptions;
  - sponsorships;
  - history.
- **Missing settings:** the server still starts without them. `/health` works and every other endpoint names the missing setting.

### Hackathon assistant
- A chat button appears only in the hackathon build. The real build has no assistant code or dependencies.
- With a Gemini key, the assistant answers Ezwitti questions in the user's language, using the FAQ and live restaurant stock. Emails and phone numbers are removed before anything is sent.
- Without a key, it answers from the app's own FAQ.

### Tests (all passing on 28 November 2026)
- **Flutter:** 34 tests (`flutter test`). They cover:
  - the meal rules;
  - typed codes;
  - the API client;
  - the assistant;
  - onboarding;
  - the map;
  - language;
  - full sponsor, guest and restaurant flows.
- **Backend:** 36 tests (`npm test`), including the real SQL run in PGlite. No keys or network are needed.
- `flutter analyze`: no issues.

## What is left, and how to do it

The work is split into backend (Express API, Supabase database, assistant server) and frontend (the Flutter app). Where a frontend task needs backend work first, it says so. Search the code for `TODO(setup)`, `TODO(camera)` and `TODO(restaurant onboarding)` to find the exact places.

### Backend (`backend_&_ai/`)

#### B1. Connect a real Supabase project (first priority)
The API and database have never run against a real Supabase project.
1. Follow setup steps 1–4 in the [root README](../README.md#setup-steps-each-programmer-once):
   - create the project;
   - run the four migrations in order;
   - turn off "Confirm email";
   - fill `backend_&_ai/.env`, then run `npm start` and open http://localhost:3000/health.
2. Repeat the database tests' checks (one-time codes, roles, row security) against the real project before any public release.

The frontend then connects to it (F1).

#### B2. Put the real branches in the database
The app's on-device data has the two real branches. The database seed (`supabase/migrations/0004_seed.sql`) still has four sample Amman restaurants and no currency, so live mode shows the wrong restaurants and every price in JOD.
1. Add a new migration, `supabase/migrations/0005_real_branches.sql`. It should:
   - add `currency text not null default 'jod' check (currency in ('jod','omr'))` to `restaurants`;
   - replace the sample restaurants, meals and stock with the two branches from `flutter_project/lib/features/restaurants/data/demo_restaurant_repository.dart`, using the same ids, dish slugs and image keys.
2. Add `currency: row.currency` to `toRestaurantResponse` in `src/modules/restaurants/service.js`, and add `currency` to the selected columns. The app already reads it (`Restaurant.fromJson`), so no frontend change is needed.
3. Update the backend tests that expect the old restaurants.
4. Update the assistant's knowledge base (`hackathon/src/modules/ai_assistant/knowledge_base/ezwitti.md`), which still says restaurants are only in Amman.
5. Change the demo restaurant id in `0003_functions.sql` (`demo_restaurant`) if branch 1 is no longer the one restaurant accounts should use.

#### B3. Hosting
The API runs only on a programmer's laptop.
1. Deploy `backend_&_ai/` to a Node.js host (Node 22 or newer).
2. Set the same values as `.env` in the host's settings. Never commit them.
3. Give the frontend the public address for `API_BASE_URL`.

### Frontend (`flutter_project/`)

#### F1. Run the app in live mode
Needs B1 first. Live mode has been checked only against a mocked server.
1. Copy `config/dart_defines.example.json` to `config/dart_defines.json` and fill in the Supabase URL and publishable key (root README step 5).
2. Run `flutter run -d chrome --dart-define-from-file=config/dart_defines.json`.
3. Walk through one full sponsorship and one guest meal using two browser windows, one per account.

#### F2. Camera scanning
Today, live mode accepts typed codes only, and on-device mode has demo "scan" buttons. No backend work is needed.
1. Add a camera package such as `mobile_scanner` (free, BSD licence). Add camera permission to the Android manifest. iOS needs a camera message in `Info.plist` later, when iOS work starts.
2. Replace the two `TODO(camera)` spots:
   - `lib/features/meal_sponsorships/presentation/sponsorship_page.dart` (sponsor scans the restaurant's code);
   - `lib/features/restaurants/presentation/restaurant_actions_page.dart` (staff scan the guest's code).
3. Pass the scanned text (`ezwitti:K3F9QZ`) to the same backend calls the typed code uses. The API already accepts both forms.
4. On web, keep typing as a fallback.

#### F3. User location
Distances are measured from central Amman, and branches more than 100 km away show only their area. No backend work is needed.
1. Add a location package such as `geolocator`, with permission text.
2. Replace `originLatitude`/`originLongitude` in `lib/features/restaurants/data/demo_restaurant_repository.dart` and the reference point in `placeLine()` (`lib/shared/widgets/app_widgets.dart`) with the device position. Fall back to the current behaviour when permission is refused.
3. Optionally centre the map on the user.

#### F4. Android
iOS is not part of the current work (see the end of this list).
1. Run `flutter doctor --android-licenses` and accept the licences. Then run `flutter run` on a phone or a working emulator. On an emulator, set `API_BASE_URL` to `http://10.0.2.2:3000`.
2. Check the map, the QR codes, the right-to-left layout and the small screen (320×640) on a real Android device.

#### F5. Map tiles (before a public release)
Move from OpenStreetMap's community servers to a provider with a usage agreement. `_tileUrl` in `lib/features/restaurants/presentation/discovery_page.dart` is the only line to change.

### Later, or not code
- **Restaurant onboarding:** later. Decision: restaurants will be added by admins, not by restaurants signing themselves up. Until then, every restaurant account works for restaurant 1 (`TODO(restaurant onboarding)` in `backend_&_ai/supabase/migrations/0003_functions.sql`). When the work starts it needs:
  - **Backend:** an admin role, and admin-only functions and endpoints to add a restaurant with its menu, prices, currency and location, and to link staff accounts to it. The `restaurant_id` column on `profiles` already exists. Then remove the `demo_restaurant` constant.
  - **Frontend:** an admin tool (in the app or a separate web page), plus menu and stock editing for staff on the restaurant home if admins want staff to manage those.
- **iOS:** not done now. The Flutter code is shared, so it should need little change, but building and testing need a Mac with Xcode, and installing on iPhones beyond your own needs the paid Apple Developer Program ($99 a year).
- **Legal:** have the terms of use and privacy policy reviewed. The current texts are plain-language summaries.
- **Stock and allowance:** the demo values are not an approved policy. The product owner sets the real ones.
- **Support:** a way to contact support does not exist yet.
- **Push notifications:** not needed for now. The profile already stores the notification choices, but nothing sends notifications and no push service is set up. Revisit after launch if the team decides it is needed.

## How to check everything still works

```powershell
# Flutter app
cd flutter_project
flutter pub get
flutter analyze
flutter test
flutter run -d chrome                                         # on-device demo
flutter run -d chrome -t hackathon/lib/main_hackathon.dart    # with the chat

# Backend
cd ..\backend_&_ai
npm ci
npm test
npm start            # then open http://localhost:3000/health
```

Out of scope for this app: a volunteer-management application.
