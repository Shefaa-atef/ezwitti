<!-- AI-assisted change: Defines how contributors explain AI-assisted work. -->
# Ezwitti contributor instructions

- Use [the workspace guide](README.md) to locate the Flutter, Express, and Supabase code.
- Treat Azem (sponsor), Mazoom (meal recipient), and restaurant as the three account roles. Keep the volunteer-management proposal outside this app.
- Build only the requested feature or scaffold. Keep the app shell usable when a product feature is still a placeholder.
- Keep the demo AI assistant under the hackathon directories. The real version excludes the assistant and its dependencies. Both versions use Supabase.
- For Flutter feature, provider, DI, or localization work, follow the [Flutter MVVM skill](.cursor/skills/ezwitti-flutter-mvvm/SKILL.md).
- For Express API, Supabase, or migration work, follow the [Express and Supabase skill](.cursor/skills/ezwitti-express-supabase/SKILL.md).

## AI-assisted changes

- At the top of each substantively AI-authored or modified file, add a brief **AI-assisted change** note describing what changed and why. Use the file's native comment syntax. Preserve any required shebang, frontmatter, or license header.
- If the format cannot carry comments or the file is generated, record its path and purpose in the relevant guide and put the header in the editable source when supported.
- Update the relevant README or guide to explain where the change lives, how it works, and how to check it. Keep the explanation current when the implementation changes.
