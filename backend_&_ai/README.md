<!-- AI-assisted change: Documents the API setup, authenticated grants, and separate seed and workflow checks. -->
# Ezwitti backend (Express + Supabase)

The API behind the Flutter app: accounts, restaurants, meal codes, sponsorships and history, on a Supabase (Postgres) database. A separate hackathon server adds a Gemini assistant. Use Node.js 22 or newer and run commands from this folder.

## Before you run (every programmer)
The full numbered guide, including the Flutter side and what each step switches on, is in the [root README](../README.md#setup-steps-each-programmer-once). Search the code for `TODO(setup)`; the backend ones are:

1. **Supabase project (free).** Create one at supabase.com. In Project Settings → API copy the URL, the publishable (anon) key and the secret (service_role) key.
2. **`.env`.** Copy [.env.example](.env.example) to `.env` (git-ignored) and fill in `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SECRET_KEY`. Never commit real keys.
3. **Database.** In Supabase → SQL Editor, run every file in [supabase/migrations](supabase/migrations) in order, through `0007_authenticated_app_grants` (or `npx supabase db push`). Migration `0006` also repairs projects that already applied the formerly empty `0004_seed`. Apply `0007` on its own to restore authenticated permissions on an existing schema while preserving its catalog. Verify by signing in as staff, creating a meal and menu for the assigned branch, and confirming a write to another branch is refused.
4. **Demo sign-ups.** Authentication → Providers → Email → turn off "Confirm email".
5. **Hackathon assistant only.** Create a free key at aistudio.google.com → Get API key, set `GEMINI_API_KEY` (and `GEMINI_MODEL` if your key cannot use the default `gemini-3.8-flash`), then run `npm install` once in `hackathon/`.

Without these values the server still starts: `/health` works and every other endpoint answers `503 { "error": "notConfigured", "missing": [...] }`.

## Run

```powershell
npm ci
npm start                 # real API, no assistant
npm run start:hackathon   # same API + POST /api/assistant/chat
npm test                  # 36 tests, no keys or network needed
Invoke-RestMethod http://localhost:3000/health
```

## Database
| Table | Holds |
| --- | --- |
| `profiles` | role (sponsor / guest / restaurant), name, phone, staff restaurant, monthly meal allowance, notification and privacy choices |
| `restaurants` | Arabic/English name and area, fixed meal price, image key, location, Ezwitti-original, open |
| `meals` | dishes per restaurant; `slug` is the dish id the app uses |
| `inventory` | sponsored meals ready at each restaurant |
| `meal_codes` | six-character codes (no 0/O, 1/I), purpose, restaurant, dish, quantity, issuer, 5-minute expiry, use |
| `meal_events` | history of sponsorships and collected meals |

Row-level security lets users read only their own profile, codes and history (restaurant staff also see their restaurant's history). Meal and menu writes are granted to authenticated users and row policies restrict them to the staff member's assigned restaurant. Other data mutations go through a `SECURITY DEFINER` function in `0003_functions.sql` that checks the caller's role, locks rows, and applies one transaction, so a code can never be used twice:

- `issue_guest_code` — guest; checks restaurant open, dish available, stock, monthly allowance; a new code retires the previous one.
- `confirm_sponsorship` — restaurant staff, after the money is received at the counter.
- `complete_sponsorship` — sponsor scans or types the restaurant's code; stock rises.
- `redeem_guest_code` — restaurant staff scan or type the guest's code; stock and allowance drop.

Refusals use the app's `FlowError` names: `invalid`, `used`, `expired`, `wrongRestaurant`, `noInventory`, `noAllowance`, `mealUnavailable`, `paymentUnconfirmed`, `invalidQuantity`, `closed`, plus `forbidden` and `profileMissing`. Restaurant home, menu, and staff figures follow `restaurantId` from the signed-in profile. The demo profile function still assigns new restaurant accounts to Downtown (id 1); branch selection during restaurant onboarding remains a follow-up.

## API
All `/api` routes need `Authorization: Bearer <Supabase access token>` from the app's signed-in user. Errors are `{ "error": "<code>", ... }`.

| Method and path | Who | Body | Does |
| --- | --- | --- | --- |
| `GET /api/me` | anyone | | profile, including `allowanceLeft` |
| `PUT /api/me` | anyone | `{ role, fullName, phone, notifications?, privacy? }` | create or update the profile |
| `DELETE /api/me` | anyone | | delete the account (needs `SUPABASE_SECRET_KEY`) |
| `GET /api/restaurants` · `/:id` | anyone | | restaurants with live stock and menus |
| `POST /api/meal-codes` | guest | `{ restaurantId, mealId }` | new meal code `{ shortCode, qrPayload, expiresAt, ... }` |
| `GET /api/meal-codes/active` | guest | | the guest's current code, or `null` |
| `GET /api/meal-codes/:id` | issuer | | one of the caller's codes with `usedAt`, polled until the other side scans it |
| `POST /api/redemptions` | restaurant | `{ code }` | serve a meal |
| `POST /api/sponsorships/confirmations` | restaurant | `{ quantity, paymentReceived: true }` | code to show the sponsor |
| `POST /api/sponsorships/complete` | sponsor | `{ code }` | record the sponsored meals |
| `GET /api/history` | anyone | | latest 100 events visible to the user |

`code` accepts a scanned QR payload (`ezwitti:K3F9QZ`) or typed text in any case with spaces or dashes (`k3f 9qz`).

## Hackathon assistant
Lives only in [hackathon/](hackathon) with its own `package.json` (`@google/genai`), so the real version neither installs nor loads it.

- `POST /api/assistant/chat` with `{ messages: [{ role: "user" | "assistant", text }] }` (last message from the user) returns `{ reply }`.
- Gemini receives house rules, [the knowledge base](hackathon/src/modules/ai_assistant/knowledge_base/ezwitti.md) (FAQ, terms and privacy in Arabic and English, kept in step with the app's text) and a live list of restaurants, dishes and meals ready.
- It answers only Ezwitti questions, in the user's language, and never handles personal data. Emails and phone numbers are removed before anything is sent; no names or user ids are sent. On Gemini's free tier Google may use prompts to improve its products.
- Signed-in users only, 10 messages a minute each. A used-up free quota answers `503 assistantBusy`; other Gemini failures answer `502 assistantUnavailable`.
- The chat screen is in `flutter_project/hackathon/lib/features/ai_assistant/` (run the app with `-t hackathon/lib/main_hackathon.dart`). If this server has no `GEMINI_API_KEY`, or the real server without the assistant is running, the app answers from its own FAQ instead.

## Code map
| Path | Responsibility |
| --- | --- |
| `src/server.js`, `src/app.js` | start the real API; assemble middleware, modules and errors |
| `src/config/env.js` | read settings; report missing ones as `notConfigured` |
| `src/errors.js`, `src/validation.js` | error type and mapping of database refusals; body validators |
| `src/middleware/` | Supabase token check, error handler, per-user rate limit |
| `src/integrations/supabase/client.js` | public, per-user (row-level security) and admin clients |
| `src/modules/accounts`, `restaurants`, `meal_redemptions`, `meal_sponsorships`, `meal_history`, `qr_codes` | one router + service per area |
| `supabase/migrations/` | schema, security, functions, seed data |
| `hackathon/` | assistant server, Gemini client, prompt and knowledge base |
| `test/`, `hackathon/test/` | API, service, database (real SQL in PGlite) and assistant tests |

## Tests
`npm test` runs without keys or network. `test/database.test.js` applies the real migrations to PGlite (Postgres compiled to WebAssembly) and checks the Downtown and Samail seed data in a database containing only those migrations. The meal workflow tests also load `test/support/restaurants.sql` to exercise unavailable dishes and closed restaurants. They call the SQL functions as the `authenticated` role and check one-time use, allowances, role checks, blocked direct writes, and row-level security.

The Flutter app uses this API in live mode (when built with the Supabase values; see the root README). Without them it runs on-device with demo data.
