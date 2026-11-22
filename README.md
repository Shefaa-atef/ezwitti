<!-- AI-assisted change: Documents the public repository and ignored local-only files. -->
# Ezwitti

Ezwitti connects Azem (meal sponsors), Mazoom (meal recipients), and participating restaurants. Azem pays the restaurant directly, the restaurant confirms receipt, and Mazoom can later claim an available meal using a temporary code.

| Area | Where to start | What exists today |
| --- | --- | --- |
| Flutter mobile app | [Flutter guide](flutter_project/README.md) | Android and iOS shells, GetIt startup, a Riverpod language provider, and English and Arabic localization |
| Express and Supabase | [Backend guide](backend_%26_ai/README.md) | Express health endpoint, Supabase client factory, and empty module and migration folders |
| Contributor guidance | [Agent instructions](AGENTS.md) | Workspace rules and links to the Flutter and backend skills |

Account registration, sponsorship, redemption, and history are planned features. The hackathon folders reserve space for an optional AI assistant that answers questions about Ezwitti. The real version uses the shared app and backend with Supabase and excludes the assistant.

## Repository

The Flutter app and Express/Supabase backend are versioned together at https://github.com/Shefaa-atef/ezwitti. Dependency folders, build output, local configuration, environment secrets, and signing keys are excluded. Commit `.env.example` with placeholders only; keep real credentials in ignored local environment files. Use `git status --short` before committing to review what will be published.
