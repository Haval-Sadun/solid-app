# {{AppName}}: Plan
Version: 0.1 · Status: DRAFT · Based on SPEC v{{x}} (APPROVED) · Date: {{YYYY-MM-DD}}

> **How** it is built and **in which order**, in one file. Written by `/solid:plan`, approved by you.
> The simplest structure that satisfies the spec: the ones in `docs/<kit>.md`, no extra layers.

## 1. Parts
> One folder per part, with its technology (`kit`) from the plugin.

| Part | Folder | Kit | What it does | Runs where | Cost |
|---|---|---|---|---|---|
| {{App}} | {{`app/`}} | {{flutter}} | {{screens and logic}} | {{phone}} | {{none}} |

## 2. Structure
Exact file paths; `/solid:build` creates only these.
```
{{app/lib/views/booking_page.dart              S02
app/lib/viewModels/booking_view_model.dart     F01, BR01}}
```

## 3. Data
| Model | Fields (name: type, limits) | Stored where | Notes |
|---|---|---|---|
| {{Booking}} | {{id: String · start: DateTime (UTC) · …}} | {{phone / server}} | {{BR02}} |

## 4. Calls to a server (only if there is one)
The one contract between app or website and server. Names here are exact; tests use them.

| Call | Request | Response | Errors (`error_code`) | Who may | Spec |
|---|---|---|---|---|---|
| {{create booking}} | {{serviceId, start}} | {{Booking}} | {{`slot_taken`}} | {{logged-in customer}} | {{F01, BR03}} |

## 5. Decisions
> Every structural choice (package, pattern, service, storage) that `docs/<kit>.md` doesn't already fix.
> **Rule for the AI** is what the code must always do because of it.

| ID | Decision | Why (alternatives rejected, cost) | Rule for the AI | Status |
|---|---|---|---|---|
| D01 | App ID {{com.example.salon}} | {{can never change once published}} | {{never change it}} | Proposed |

## 6. Risks
| Risk | How we check it early | Who |
|---|---|---|
| {{reminder arrives late}} | {{try it on a real phone in row 2}} | {{you / AI}} |

## 7. Build order
> One row per feature (screen + logic + data for one user goal); small neighbouring features share a row. `/solid:build` takes the next `todo` row whose
> dependencies are `done`, and sets it to `done`. "Covers" names every ID by itself (never "F01–F03"). Status is exactly `todo`, `done` or `dropped`; notes go below the table.
> "(risky)" at the end of a name: money, logins, rights, personal data, synchronising, a new shape of stored data. `Owner: you` rows are things the AI can't do (accounts, a phone, purchases).

| # | Build | Covers | Files (main) | Depends on | Status |
|---|---|---|---|---|---|
| 0 | {{the tools are installed, a phone is connected}} | n/a | n/a (Owner: you) | n/a | todo |
| 1 | Skeleton: kit, theme, icon, first empty screen | {{NFR01}} | {{paths}} | 0 | todo |
| 2 | {{F01 …}} | {{F01, BR01}} | {{paths}} | 1 | todo |

## Manual checks
> Rows only a person can judge (real phone, real message, real AI answer), as `F02 r2: how to look`.
> Every other row of a `done` feature has a test.

## 8. Run & publish
- Try it: {{command}}
- Settings and keys: {{names only, never values}}
- Online since: {{date and address, or "not yet"}}; the version before comes back by: {{how, at this host}}
- Backups: {{what, how often, how to restore, or "nothing is stored outside the phone"}}

## 9. Go-live checklist (you tick it)
- [ ] All `v1` features `done`, manual checks done on a real phone
- [ ] Everything under "To be answered before going live" in SPEC.md is answered
- [ ] Privacy policy and other legal texts are the owner's final texts, not placeholders
- [ ] Test users tried it for some days; their feedback is in the log below
- [ ] App: signing key created and saved in two places outside git; store account, listing, screenshots, data-safety answers
- [ ] Website: address and HTTPS work, old addresses lead to the new pages, found by search engines, own error page
- [ ] Server only: access rules tested, a backup restored once, test data removed, spending limit set

## Feedback log
> Logged before anyone acts on it. **bug** / **polish** → `/solid:fix` · **unclear** / **new wish** → `/solid:change` ·
> **later** → "later" in SPEC · **covered** → already in SPEC.
> A repair that touches money, logins, rights, personal data or stored data gets "(risky)" behind its type; repaired → Outcome `done`.

| ID | Date | From | Their words | Type | Outcome | Link |
|---|---|---|---|---|---|---|
