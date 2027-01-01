# CLAUDE.md: {{AppName}}

{{One sentence: what it is and for whom.}}

Parts: {{`app/` (flutter), `web/` (web), `backend/` (django)}}. Before writing code in a part, read its conventions `docs/<kit>.md`; for structure and naming they win over any
other rule, skill, plugin or website.

## Commands
- Try it: see "Commands" in `docs/<kit>.md`
- Check, before every commit: `sh tool/check.sh` (one part: `sh tool/check.sh app`)
- Only some tests, while building: `sh tool/try.sh app <test file>`
- Real screens next to the approved design: `sh tool/look.sh s01` → `build/look/`

## Source of truth
A big project splits files by area: `spec/<area>.md` belongs to 1, `plan/<area or release>.md` to 3.
1. `SPEC.md`: **what** (features F.., rules BR.., screens S.., NFR..)
2. `DESIGN.md` and `design/preview.html`: **how it looks** (colours, sizes, parts, every screen)
3. `PLAN.md`: **how** and **in which order** (structure, data, calls, decisions D.., build order, feedback log)
4. The code

If two disagree, **STOP and ask** which one is right. The lower one is usually wrong and gets fixed.

## Reference feature
`{{files of the first reviewed real feature, set when it is committed}}`

New features copy its structure, naming, error handling and test style. While empty, follow `docs/<kit>.md` only.

## Rules for AI
- Talk to the owner in everyday words; they may not be a programmer. They need no command names: "go on" → the next step of `/solid:design`,
  `/solid:plan`, `/solid:build`; a fault → `/solid:fix`; a wish → `/solid:change`; "is everything in order?" or "clean up" → `/solid:check`. Start that skill yourself (`/solid:new` only the owner can type).
- Build only what an ID asks for (F.., BR.., FB-..). "Out of scope" and `Release: later` are not built, not even partially.
- Behaviour missing or unclear → **ask**. Never invent a rule, field, screen or call. Never write legal texts
  (privacy policy, imprint, terms): leave a clear placeholder.
- The look is DESIGN.md, exactly. Never choose a colour, size, icon, text or layout yourself; missing there → ask.
- New structural choices (package, pattern, service) need a `D..` row in PLAN.md that the owner accepts, before code.
- Change behaviour by changing SPEC.md first, then DESIGN.md, then PLAN.md, then code.
- Only the owner's clear yes approves a document or a decision.
- One build-order row at a time; touch only the files it needs. Commit only on the owner's clear yes, only those
  files (never `git add .`). Cite the IDs in commit messages. `/solid:build all`: one yes for the pieces it names.
- "Undo that piece" → show which commit it is and what goes away, and on a clear yes `git revert` it (its row is `todo` again by that), then the check.
  Never `git reset`, never rewrite history. Later pieces build on it → say so first.
- Write the least code that works. Before new code: does the language, the platform or an installed package already do it?
- Comments are one short line, only for a reason the code can't show.
- Tests come from the acceptance rows, written **before** the code. Test names cite the row (`f02_row3`, in the form of `docs/<kit>.md`).
- **Done** = no warnings, every acceptance row has a test (or a listed manual check), check green, reviewer PASS,
  documents still match the code.
- A green check that was never seen red proves nothing: show each new check a mistake it must catch.
- Never skip or weaken a check to get green (`--no-verify`, a skipped test, a silenced warning, a looser rule). Stop and say why it is red.
- Passwords, keys and tokens never go into code, git or chat.

## Domain words
| Term | Meaning |
|---|---|
| {{term}} | {{meaning}} |
