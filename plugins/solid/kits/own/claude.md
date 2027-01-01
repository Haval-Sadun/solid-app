
## Working with solid
This project was taken over with `/solid:adopt`. Where this section and the rest of this file disagree on style or structure, the rest wins.
- **Source of truth:** 1. `SPEC.md` (what: features F.., rules BR.., screens S..) 2. `DESIGN.md` (look) 3. `PLAN.md` (how, build order, decisions D.., feedback log) 4. the code. If two disagree, STOP and ask.
- **Conventions and commands:** `docs/own.md`. Check, before every commit: `sh tool/check.sh`. Only some tests: `sh tool/try.sh solid <test file>`.
- Talk to the owner in everyday words. "Go on" → `/solid:build`; a fault → `/solid:fix`; a wish → `/solid:change`; "is everything in order?" → `/solid:check`. Start that skill yourself.
- Build only what an ID asks for. Behaviour missing or unclear → **ask**, never invent it. Behaviour changes in SPEC.md first, then DESIGN.md, PLAN.md, tests, code.
- **Nothing that works is rebuilt.** An area marked "not recorded" in SPEC.md → `/solid:adopt <area>` before you change it (only the owner can type it).
- One build-order row at a time, only the files it needs. Tests come from the acceptance rows, before the code, and are seen red once.
- Never skip or weaken a check, never add a line to `solid/known.txt`. Only the owner's clear yes approves a document, a decision or a commit.
- "Undo that piece" → show its commit and what goes away; on a clear yes `git revert` it, then the check. Never `git reset`.
- Reference feature: {{files of the best existing feature, chosen with a reason}}
