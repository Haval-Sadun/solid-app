# Kits: one folder per technology

For `/solid:plan`: choose by what the product needs, and tell the owner the reason in everyday words. Fewest parts win.

| Kit | Folder | For | ID for `setup.sh` |
|---|---|---|---|
| `web` | `web/` | Every website and web app in the browser: Nuxt, prerendered pages, found by search engines | its address, like `www.linasalon.example` |
| `flutter` | `app/` | Android and iPhone app; the choice when nothing speaks for MAUI | app ID, like `com.linasalon.booking` |
| `maui` | `app/` | Android, iPhone and Windows app in C#; the choice when the owner or their team knows C#/.NET, or .NET code must be reused | app ID, like `com.linasalon.booking` |
| `django` | `backend/` | A server of one's own, with PostgreSQL: shared data, logins, bookings, emails, an office page for the owner (Django admin) | a short name in small letters, like `salon` |

- `own` is not a choice for something new: `/solid:adopt` uses it for a project that was there before, with its own folders and tools. A new part of such a project is chosen as above.
- **A server only if data is shared** between people or devices, something must be sent (email), or a secret key is used. Until then: no backend.
- Data shared by an app only, and the owner has nobody to look after a server → offer a hosted service (Firebase, Supabase) as an alternative decision, with cost.
- App and website for the same thing → one backend for both.

## What each kit's check covers

| | web | flutter | maui | django |
|---|---|---|---|---|
| Types, style rules, layers, tests | yes | yes | yes | yes |
| Every screen: small, dark, contrast, tap size, texts cut off | yes | yes, also 200 % text and right to left | only with `sh tool/look.sh` on Windows: texts cut off, tap size, light and dark | no screens |
| Things that are never cleaned up | yes | yes, also in running tests | yes, also in running tests | – |
| Colours and sizes as in `DESIGN.md` | yes | yes | yes | – |
| Pictures beside the drawing | yes | yes | Windows only | – |
| Limits, rights, every call in the plan | – | – | – | yes |

What a check doesn't cover it says itself, and it goes into "Manual checks" of `PLAN.md`.

## What a kit consists of (to add another technology, add a folder and a line above)

| File | What |
|---|---|
| `<kit>.md` | Conventions, copied to `docs/<kit>.md`: structure, who may use whom, data, memory and security rules, tests, commands |
| `files/` | Files of the kit (checks), copied into the part and replaced by `/solid:update` |
| `start/` | First files of the project, copied once; `project_rules.*` holds its accepted exceptions |
| `kit.sh` | Second line `# kit=<name>: …`, the name only in small letters a–z; the verbs below, started inside the part's folder |
| `ci.yml` | What GitHub needs to run `check` for this part, and the version to try; `PART` stands for its folder, `tool/ci.sh` puts the parts together |
| `first-setup.md`, `go-live.md` | What the owner must do themself, step by step |

| `sh kit.sh …` | Does |
|---|---|
| `setup <ID> "<name>"` | Creates the part in its new, almost empty folder |
| `update` | What must happen after newer kit files were copied in, often nothing |
| `check` | Everything a machine can check here: build or types, style rules, layers, tests, every screen; prints only failures; exit code 0 = green |
| `version` | Prints the file that holds the version of the tool, and the version of this computer; `update` writes that file if it isn't there |
| `try <test files>` | Runs only these tests; none found → exit code not 0 |
| `reads_plan` | Exit code 1 = `check` never reads `PLAN.md`; 2 = its tests read any of the documents; anything else → a changed plan makes the check run again |
| `tests` | Prints the text of all tests; comments and tests that are switched off don't count. A kit without `pictures` prints the line `solid: no pictures` first. A spec row is tested by a name with `f02_row3` or `f02 row3`; a drawn state by `checkPage('s01_empty', …)` |
| `theme` | Prints the theme file as lines `radiusCard 16` and `colour #1565C0`, compared with `DESIGN.md` |
| `packages` | Prints the packages that the conventions don't already name; each needs a line in `PLAN.md` |
| `pictures [s01 …]` | Saves the real screens as `../build/look/app/<id as in the preview>.png`; double size → write `2` into `../build/look/app/scale` |

| `package` · `publish` · `look` · `back` · `status` | Only if the kit can bring its part online; started by `tool/upload.sh` with `PACKAGE` (a folder for the finished thing), `VERSION`, `COMMIT`, `SINCE` (the tag that is online). `publish`: 0 = online, 7 = online but the owner must decide, 8 = now in the hands of the owner (stores), 9 = not known, else the old one stays. `number` and `raise`: only a kit whose product holds its own number |

- `STATE` is set for `check`, `try` and `pictures`: one number for all files as they are now, or empty. A kit may keep a result under it (as `web` does with its pages), never when it is empty.
- A name that only the owner knows stands as `NAME` in the paths of `files/`; `kit.sh update` puts the real one in, only under such paths, never in the product's own files.
- **Also to extend for a new kit:** the list of package files at the end of `project/tool/review.sh` (a change there asks for a test build), the commands in `settings-for-apps.json`, `tests/kit_test.sh`, and the list of kits in `.github/workflows/test.yml`.

Each rule in `check` must have been seen red once: show it a mistake it catches.

## Instructions stay short
Claude reads the build skill, `docs/solid.md` and `<kit>.md` before every piece. **A new rule replaces an old one or becomes an automatic check; otherwise it stays out.** What a check enforces, and says clearly when it is red, needs no sentence.
`tests/text_test.sh` holds the limits (a skill 10,000 characters, a guide 7,500, the start of a piece as long as on 2027-01-02); they are never raised. A new kit gets its line there.
