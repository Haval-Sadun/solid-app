# Kits: one folder per technology

For `/solid:plan`: choose by what the product needs, and tell the owner the reason in everyday words. Fewest parts win.

| Kit | Folder | For | ID for `setup.sh` |
|---|---|---|---|
| `web` | `web/` | Every website and web app in the browser: Nuxt, prerendered pages, found by search engines | its address, like `www.linasalon.example` |
| `flutter` | `app/` | Android and iPhone app; the choice when nothing speaks for MAUI | app ID, like `com.linasalon.booking` |
| `maui` | `app/` | Android, iPhone and Windows app in C#; the choice when the owner or their team knows C#/.NET, or .NET code must be reused | app ID, like `com.linasalon.booking` |
| `django` | `backend/` | A server of one's own: shared data, logins, bookings, emails, an office page for the owner (Django admin) | a short name in small letters, like `salon` |

- `own` is not a choice for something new: `/solid:adopt` uses it for a project that was there before, with its own folders and tools. A new part of such a project is chosen as above.
- **A server only if data is shared** between people or devices, something must be sent (email), or a secret key is used. Until then: no backend.
- Data shared by an app only, and the owner has nobody to look after a server → offer a hosted service (Firebase, Supabase) as an alternative decision, with cost.
- App and website for the same thing → one backend for both.

## What a kit consists of (to add another technology, add a folder and a line above)

| File | What |
|---|---|
| `<kit>.md` | Conventions, copied to `docs/<kit>.md`: structure, who may use whom, data, memory and security rules, tests, commands |
| `files/` | Files of the kit (checks), copied into the part and replaced by `/solid:update` |
| `start/` | First files of the project, copied once; `project_rules.*` holds its accepted exceptions |
| `kit.sh` | Second line `# kit=<name>: …`; the verbs below, started inside the part's folder |
| `first-setup.md`, `go-live.md` | What the owner must do themself, step by step |

| `sh kit.sh …` | Does |
|---|---|
| `setup <ID> "<name>"` | Creates the part in its new, almost empty folder |
| `update` | What must happen after newer kit files were copied in, often nothing |
| `check` | Everything a machine can check here: build or types, style rules, layers, tests, every screen; prints only failures; exit code 0 = green |
| `try <test files>` | Runs only these tests; none found → exit code not 0 |
| `reads_plan` | Exit code 1 = `check` never reads `PLAN.md`; anything else → a changed plan makes the check run again |
| `tests` | Prints the text of all tests. A spec row is tested by a name with `f02_row3` or `f02 row3`; a drawn state by `checkPage('s01_empty', …)` |
| `theme` | Prints the theme file as lines `radiusCard 16` and `colour #1565C0`, compared with `DESIGN.md` |
| `packages` | Prints the packages that the conventions don't already name; each needs a line in `PLAN.md` |
| `pictures [s01 …]` | Saves the real screens as `../build/look/app/<id as in the preview>.png`; double size → write `2` into `../build/look/app/scale` |

Each rule in `check` must have been seen red once: show it a mistake it catches.
