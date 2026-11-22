<!-- AI-assisted change: Documents the workspace, design prototype, and ignored local-only files. -->
# Ezwitti

Ezwitti connects Azem (meal sponsors), Mazoom (meal recipients), and participating restaurants. Azem pays the restaurant directly, the restaurant confirms receipt, and Mazoom can later claim an available meal using a temporary code.

| Area | Where to start | What exists today |
| --- | --- | --- |
| Flutter mobile app | [Flutter guide](flutter_project/README.md) | Native role screens, restaurant/meal flows, local QR demonstrations, Arabic/English localization and a Flutter web preview |
| Express and Supabase | [Backend guide](backend_%26_ai/README.md) | Express health endpoint, Supabase client factory, and empty module and migration folders |
| Arabic design prototype | [Prototype guide](figma_work_example/README.md) | Minimal RTL React reference from Figma, with concise فصحى copy and simulated role workflows |
| Contributor guidance | [Agent instructions](AGENTS.md) | Workspace rules and links to the Flutter and backend skills |

Real account registration and server-backed transactions are planned features. The Flutter app now demonstrates sponsorship, redemption, inventory and history locally; these are not live operational records. The hackathon folders reserve space for an optional AI assistant that answers questions about Ezwitti. The real version uses the shared app and backend with Supabase and excludes the assistant.

## Repository

The Flutter app and Express/Supabase backend are versioned together at https://github.com/Shefaa-atef/ezwitti. Dependency folders, build output, local configuration, environment secrets, and signing keys are excluded. Commit `.env.example` with placeholders only; keep real credentials in ignored local environment files. Use `git status --short` before committing to review what will be published.
