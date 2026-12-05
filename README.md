<!-- AI-assisted change: Documents the workspace and the setup steps that switch the app from on-device demo data to Supabase, the Express API and the Gemini assistant, saying what each step turns on, and noting that the on-device branches differ from the database seed; links the project status guide and documents browser development with Codespaces. -->
# Ezwitti

Ezwitti connects Azem (meal sponsors), Mazoom (meal recipients), and participating restaurants. Azem pays the restaurant directly, the restaurant confirms receipt and shows a code that Azem scans or types, and Mazoom later collects an available meal with a temporary code.

| Area | Where to start | What exists today |
| --- | --- | --- |
| Project status | [Project status](docs/project-status.md) | What is done, the languages, tools and services used, what is left and how to do each part |
| Flutter mobile app | [Flutter guide](flutter_project/README.md) | Arabic/English screens for the three roles: email sign-up, map, codes, profile. Runs on-device with demo data, or live against the backend |
| Express and Supabase | [Backend guide](backend_%26_ai/README.md) | Database tables, security rules and transaction functions; API for accounts, restaurants, codes, sponsorships and history |
| Hackathon AI assistant | [Backend guide → Hackathon assistant](backend_%26_ai/README.md#hackathon-assistant) and `flutter_project/hackathon/` | Gemini chat endpoint plus the in-app chat screen; answers from the app's FAQ until Gemini is set up |
| Arabic design prototype | [Prototype guide](figma_work_example/README.md) | Minimal RTL React reference from Figma |
| Contributor guidance | [Agent instructions](AGENTS.md) | Workspace rules and links to the Flutter and backend skills |

<!-- AI-assisted change: Explains the repaired live seed data, staff meal permissions, and Android local API networking configuration. -->
The Supabase migrations seed both Ezwitti branches, their meals, and starting inventory. Apply every migration in order, including `0006_meal_write_grants.sql`, to a fresh or existing project. This forward migration repairs databases that already recorded the previous empty seed migration. Restaurant menu and meal writes are granted to authenticated users and remain limited by the restaurant ownership policies. Restaurant screens use the restaurant ID returned in each staff profile. Android includes Internet access and permits cleartext traffic for local emulator API URLs such as `http://10.0.2.2:3000`; use HTTPS for hosted APIs.

The real version is `flutter_project/lib/main.dart` + `npm start`; it has no assistant. The hackathon version is `flutter_project/hackathon/lib/main_hackathon.dart` + `npm run start:hackathon`.

## Before setup: what already works
Everything runs **without any keys**, on the device, with demo data: onboarding, email sign-up (saved on the phone), the three roles, the map, meal codes and typed codes, sponsorships, the profile, and the hackathon chat (answering from the app's FAQ and restaurant list).

```powershell
cd flutter_project
flutter run -d chrome                                   # real app
flutter run -d chrome -t hackathon/lib/main_hackathon.dart   # with the chat button
```

## Develop in GitHub Codespaces

Open the repository on GitHub and choose **Code → Codespaces → Create codespace on main**. You need repository access and available Codespaces usage. The [dev container](.devcontainer/devcontainer.json) installs Flutter 3.41.3 and Node.js 22 in the cloud and fetches the Flutter dependencies on first creation.

Run this in the Codespaces terminal.

```bash
cd flutter_project
flutter run -d web-server --release --no-web-resources-cdn --web-hostname 0.0.0.0 --web-port 8555
```

Open **Ezwitti web preview** from the **Ports** panel after the server starts. This builds the on-device demo with sample data. After editing Dart code, stop and rerun the preview command to see the changes. For live testing, follow the Supabase and app settings below, set `API_BASE_URL` to an HTTPS test API reachable by your browser, and append `--dart-define-from-file=config/dart_defines.json` to the preview command. Use a hosted API for browser-based live testing and keep the Supabase service key on the backend.

## Setup steps (each programmer, once)
Search the code for `TODO(setup)`; every one belongs to a step below.

| Step | What you do | What it switches on |
| --- | --- | --- |
| 1. Supabase project | Create a free project at supabase.com. Open Project Settings → API and copy the **URL**, the **publishable (anon) key** and the **secret (service_role) key**. | A real database and real accounts for everyone on the team. |
| 2. Database | In Supabase → SQL Editor, run the four files in `backend_&_ai/supabase/migrations/` **in order**: `0001_schema`, `0002_policies`, `0003_functions`, `0004_seed`. | The tables, security rules, the four safe meal actions, and the four Amman restaurants. |
| 3. Email sign-ups | Supabase → Authentication → Providers → Email: turn **off** "Confirm email". | Sign-up logs straight in during the demo (no confirmation email to click). |
| 4. Backend settings | Copy `backend_&_ai/.env.example` to `backend_&_ai/.env` and paste the three Supabase values. Then `cd backend_&_ai`, `npm ci`, `npm start`. Check http://localhost:3000/health. | The API on your laptop. Without it every endpoint answers `notConfigured` and names what is missing. |
| 5. App settings | Copy `flutter_project/config/dart_defines.example.json` to `flutter_project/config/dart_defines.json` and paste the Supabase URL and publishable key. Run `flutter run -d chrome --dart-define-from-file=config/dart_defines.json` (add `-t hackathon/lib/main_hackathon.dart` for the chat). On an Android emulator set `API_BASE_URL` to `http://10.0.2.2:3000`. | **Live mode**: real email sign-up and log-in (with password reset), restaurants and stock from the database, server-issued codes, history shared between phones, profile and account deletion on the server. A returning user stays signed in. |
| 6. Gemini (hackathon only) | Get a free key at aistudio.google.com → Get API key. Put it in `backend_&_ai/.env` as `GEMINI_API_KEY` (change `GEMINI_MODEL` if your key cannot use the default). Run `npm install` once in `backend_&_ai/hackathon`, then start the backend with `npm run start:hackathon` instead of `npm start`. | The chat answers with Gemini, using the FAQ plus live restaurant data. Until then it keeps answering from the app's FAQ. |

Never commit `.env` or `config/dart_defines.json`; both are git-ignored. Only the `.example` files are committed.

### How live mode differs from the on-device demo
- Each person uses their own phone: the guest shows a code, and restaurant staff **type it** on the Scan tab. The sponsor **types** the code the restaurant shows. Camera scanning is not built yet (`TODO(camera)`), so the demo "scan" buttons only exist on-device.
- A guest's ticket and a restaurant's confirmation code wait for the other side ("Waiting for the code to be scanned…") and open the receipt by themselves.
- Activity history lives on the server, so "Clear activity history" appears only on-device.
- For the demo every restaurant account works for Dar Ezwitti (`TODO(restaurant onboarding)`).
- The on-device demo shows the two real Ezwitti branches (Downtown Amman in JOD, Samail in Oman in OMR), but the database seed still holds the four earlier sample Amman restaurants with no currency, so live mode shows those until the seed is updated. See the [Flutter guide](flutter_project/README.md#what-works-locally).

## Repository

The Flutter app and Express/Supabase backend are versioned together at https://github.com/Shefaa-atef/ezwitti. Dependency folders, build output, local configuration, environment secrets, and signing keys are excluded. Commit `.env.example` and `dart_defines.example.json` with placeholders only. Use `git status --short` before committing to review what will be published.
