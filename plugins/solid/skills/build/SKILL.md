---
name: build
description: Build the next row of the plan - tests first, code, review, commit on your yes. Only in a project folder made with /solid:new or /solid:adopt, when its owner wants to go on building.
argument-hint: (empty = next row) | <row number or feature ID, e.g. 3 or F02> | all (several pieces in one go)
---
Build the PLAN.md build-order row "$ARGUMENTS" (empty = the next `todo` row whose dependencies are `done`).
**`all`**, or the owner wants everything built without being asked each time → read `${CLAUDE_PLUGIN_ROOT}/guides/all.md` and do what it says instead of the steps below.
A folder `spec/` or `plan/` exists → its files belong to SPEC.md and PLAN.md: read `${CLAUDE_PLUGIN_ROOT}/guides/big.md` first. Each part has its technology: `<kit>` below is
the one PLAN.md names for it, `docs/<kit>.md` its conventions.
Stop at the first STOP and tell the owner exactly which command to run next.

**Every step re-reads the whole conversation, so take few and keep them short:** send calls that don't depend on each other together in one message (read all files at once, write all tests at once).
Read files with Read and write them with Write or Edit; in the shell one plain command that never waits for input, no loops, no inline scripts, and never `cd` together with git or a redirect. Read a file once. No formatter over files the row doesn't touch.

**One round per row:** read all of it, think it through once, write all tests, see them red once, write all the code, then one check, one look at the pictures, one review, one try by the owner. No check, picture or review of half-finished work;
only what a later step found is repeated.

1. **Check:** SPEC.md, DESIGN.md and PLAN.md are APPROVED, every decision the row uses is Accepted, its dependencies are `done`. Otherwise → STOP.
   `git status` shows uncommitted files? Look which they are:
   - a `done` row that was never committed → first ask for that commit, as in step 8; after it comes the ending of step 9, not the next row
   - only approved documents (`SPEC.md`, `DESIGN.md`, `PLAN.md`, `CLAUDE.md`, `design/`, `spec/`, `plan/`) → nobody has begun the row: ask "Shall I save these documents first?", message `Plan: <what>`, then go on. Before the first skeleton: they belong to its commit
   - files that belong to this `todo` row → an earlier conversation was cut off: `sh tool/job.sh show` names the next step and what is proven. Name the files in one line, read them, go on from there; write nothing again that is already right
   - files of something else, or you can't tell → say what they are and ask: finish that first, or put it aside (`docs/solid.md`). Two pieces never share a commit.
   The project's checks are older than the plugin (the message at the start says so, or `tool/version` is missing) and the row is not begun yet → STOP, the owner types `/solid:update` first.
   An `Owner: you` row, the skeleton, or a row "Protect: tests for F.." → read `${CLAUDE_PLUGIN_ROOT}/guides/rows.md` first: it says what is different there. A row "Look: …" → `${CLAUDE_PLUGIN_ROOT}/guides/older-build.md`. The command for the skeleton: `sh "${CLAUDE_PLUGIN_ROOT}/setup.sh" <kit> <folder> <ID> "<name>"`; for setting up a computer or a phone: `${CLAUDE_PLUGIN_ROOT}/kits/<kit>/first-setup.md`.
2. **Read:** `sh tool/row.sh <row>` writes `build/row.md`, all that the documents say for the row, and begins the job slip (`tool/job.sh`; the scripts fill it themselves). It names a time → tell the owner, with "about". Read `build/row.md`, `docs/<kit>.md`, the reference feature and the files the row changes.
   Something is missing or unclear there → open the document itself; it is the truth.
   - New package → install it and read its documentation or skill first, see `docs/<kit>.md`.
   Before the first line: go through the whole row in your head, every acceptance row, state, error and file, and what is unclear. Ask now.
3. **Tests first** (not for setup without behaviour): one test per acceptance row, named after it (`test_f02_row3_…`), with the
   names from PLAN.md. Also one per edge of a rule (exactly at the limit, one beyond it) and one per error a call can return (PLAN.md section 4). The server comes before the screen that calls it.
   **The row touches money, logins, rights, personal data or synchronising** → the `solid:tester` agent writes its tests, in every project, also a small one: give it the row number, nothing of your plan for the code. It can't be started → write them yourself from the spec, and say so in your report.
   Run only them, before any code: `sh tool/try.sh <folder> <test files>`. New behaviour must be red.
4. **Code:** the minimum that makes them green, only in the files the row needs. Screens follow DESIGN.md: same order, parts,
   texts and states as the preview, values only from the theme. A size that the approved preview shows but `DESIGN.md` forgot → add its row (From: preview).
   A small gap in the plan (a file, call or field that the approved behaviour clearly needs, with no choice in it) → add its line to PLAN.md in the same style and name it in your report.
   The design is silent or doesn't fit → STOP: `/solid:design …`. New behaviour, a rule or a screen that is in no document → STOP: `/solid:change …`.
   A new package, part or decision → STOP: `/solid:plan <ID>`. Never invent these.
5. **Verify:** write all changes first, try them with `sh tool/try.sh` on the tests they touch, then once `sh tool/check.sh`. Never two heavy runs side by side (app tests, pictures, builds): they slow each other down, break off, and cost the time twice. Up to 3 attempts; one that didn't help is taken out again, and `sh tool/job.sh attempt "<what you took for granted; what came out>"` before the next. The third tests first what the two before took for granted. Still red → STOP with the failures.
   New package or platform files → also the test build named under "Commands" in `docs/<kit>.md`; the check does not see that. It fails because of this computer and not the code → don't hunt for it: say so in the report with the error.
   A test contradicts the spec → you wrote it for this row: correct it and name it in your report; it was there before: STOP and ask. Never bend the code to fit a wrong test.
   Fix what the check found (the code, the drawing, the document), never the check: files of the kit stay as they are. The check itself is wrong → STOP and show the owner why.
   Then prove the tests: break the riskiest rule in the code once, see its test go red with `sh tool/try.sh <folder> <test file>`, put the code back.
6. **Compare the look** (rows with a screen): `sh tool/look.sh s01 …`, all screens of the row in one call, then `${CLAUDE_PLUGIN_ROOT}/guides/compare.md`.
7. **Review:** `sh tool/review.sh <row>`, then start the `solid:reviewer` agent with the row number, its feature IDs, the changed files, and the word `light` if the row changes only texts, colours, sizes or spaces.
   Its word at once: `sh tool/job.sh verdict <PASS|FAIL> reviewer`. FAIL → fix the BLOCKERS and MAJORS, `sh tool/check.sh`, `sh tool/review.sh --fixes`, then a second round with the findings of the first, word for word. Still FAIL → STOP with the report.
   The reviewer can't be started → tell the owner that nobody has checked this piece independently, before you ask to save it. Never write PASS yourself.
8. **Finish:** set the row to `done` in PLAN.md. The first real feature → write its files into "Reference feature" in `CLAUDE.md` now, so that they go along. Then `sh tool/check.sh` once more: it now also looks for untested rows; the tests themselves only run again if something else has changed.
   Tell the owner in everyday words what it can do now, how to try it (`docs/<kit>.md`), that design and product stand side by side in `build/look/index.html`, and which manual checks wait for them.
   A row with a screen → they may try it first: `${CLAUDE_PLUGIN_ROOT}/guides/after.md`, "Trying it". A mistake they find → fix it, `sh tool/check.sh`, `sh tool/review.sh --fixes`, and the reviewer once more; something new → `/solid:change` after the commit.
   `sh tool/review.sh` named something (an existing test changed, deleted or switched off, a changed check) → tell the owner which promise is checked differently now, and why.
   Right before the question: `sh tool/review.sh --same`. It names a file that was changed after the review → review once more. It says "only the owner": only what they have accepted in this conversation, "Reference feature" and the "Parts" line may stand there; anything else → take it out or ask.
   Show the file list and the message `<F IDs>: <what was built> (<BR IDs>)` (skeleton: `Setup: …`, no F IDs) and ask "Shall I save this piece?", with the question dialog (AskUserQuestion) if you have it: "Save it", "Try it first" (rows with a screen; you start it for them), "Not yet".
   **No clear yes → no commit.** Only those files. The commit runs the check again, in full if a file has changed: give it 10 minutes.
9. **After the commit** → `${CLAUDE_PLUGIN_ROOT}/guides/after.md`, "Saved". It ends with `/clear` and the next piece. Never start the next row unasked.
   They didn't want the commit → don't suggest `/clear`, say what is still open.
