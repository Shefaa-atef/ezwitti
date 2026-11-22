<!-- AI-assisted change: Documents the minimal Arabic design refinement, prototype boundaries, and local verification. -->
# عزوتي — نموذج التصميم التفاعلي

A React prototype based on the supplied Figma Make example and Ezwitti design brief. It is a visual reference for later Flutter implementation. Flutter and Express code are unchanged by this design pass.

## Design direction

- Preserve the supplied logo, food photography, warm off-white background, sage accents, and dark-green primary actions.
- Use concise Modern Standard Arabic, right-to-left layout, Tajawal typography, and consistent 16–20px card corners. Keep عازم، معزوم، عزومة as the product's cultural vocabulary.
- Give each home screen one main purpose. Sponsor statistics live in history; guests see one allowance summary; restaurant staff see two distinct operational actions.
- Show the restaurant's fixed price once in its details. Sponsors choose a quantity; guests select a specific available dish before issuing a mock QR.
- Keep demo status visible on mobile and desktop. Authentication, payment, QR scans, expiry, allowances, maps, and inventory are simulations, not live services.

## Run locally

```powershell
cd figma_work_example
pnpm.cmd install --frozen-lockfile
pnpm.cmd run dev --host 127.0.0.1
```

Open http://127.0.0.1:8443. On desktop, the controls beside the phone switch between عازم، معزوم، مطعم. On mobile, use onboarding and role selection, or sign out from the profile to choose another role.

## Important files

| File | Responsibility |
| --- | --- |
| `src/App.tsx` | Screens, reusable cards/scanner, role navigation, and in-memory mock flows |
| `src/index.css` | Palette, spacing, typography, mobile layout, focus states and reduced motion |
| `index.html` | Document-level right-to-left layout |
| `.figma/make/site.json` | Arabic document language, title and description; JSON cannot carry an AI-assisted comment, so this change is recorded here |
| `public/assets/` | Original imported Figma imagery, reused without changes |

The countdown uses illustrative `DEMO_POLICY` values. Guest meal names carry through to the QR, receipt, and history. Expired, unavailable or exhausted redemption attempts do not consume mock inventory. Restaurant-proposed meals remain pending and cannot be made available until a real approval flow exists. Cards and scanner components are defined outside the stateful app so countdown updates preserve control identity and keyboard focus.

## Checks

```powershell
pnpm.cmd exec tsc --noEmit
pnpm.cmd run build
```

Browser review covers the sponsor quantity/total flow, guest dish selection and QR flow, restaurant payment-confirmation gating, Arabic RTL, and mobile overflow. Local screenshots are under ignored `output/playwright/` at the workspace root.

## Boundaries

This refines the imported prototype; it is not a completed implementation of all 56 proposed screens. Real authentication, registration, camera scanning, geographical maps, support, internal administration, and secure backend validation are not implemented here. Some imported account/settings actions remain placeholders. Reloading resets mock data. The eventual Flutter/Supabase application must enforce payment confirmation, token expiry, one-time use, inventory, allowances, and permissions on the server.

## Verified on 22 November 2026

TypeScript checking and production build passed. Browser checks passed for sponsor quantity calculation (6 × 2 JOD = 12 JOD), guest dish selection before QR issuance, expiry after the illustrative five-minute window, renewal, one successful redemption reducing inventory from 18 to 17 and allowance from 2 to 1, countdown keyboard-focus preservation, restaurant payment-confirmation gating, and disabled availability for a pending menu suggestion. HTML declares `lang="ar"` and `dir="rtl"`. Guest layouts fit at 390×844 and 320×844 without horizontal overflow. Onboarding, home screens, and meal selection were visually reviewed using local screenshots.
