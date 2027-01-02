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
Read files with Read and write them with Write or Edit; in the shell one plain command, no loops, no inline scripts, and never `cd` together with git or a redirect. Read a file once. No formatter over files the row doesn't touch.

**One round per row:** read all of it, think it through once, write all tests, see them red once, write all the code, then one check, one look at the pictures, one review, one try by the owner. No check, picture or review of half-finished work;
only what a later step found is repeated.

1. **Check:** SPEC.md, DESIGN.md and PLAN.md are APPROVED, every decision the row uses is Accepted, its dependencies are `done`. Otherwise → STOP.
   A `done` row is not committed yet (`git status`) → first ask for that commit, as in step 8; after it comes the ending of step 9, not the next row.
   Files that are not committed yet and belong to this `todo` row → an earlier conversation was cut off: name them in one line, read them, and go on from there; write nothing again that is already right. Files that don't belong to it, or you can't tell → ask first.
   An `Owner: you` row, the skeleton, or a row "Protect: tests for F.." → read `${CLAUDE_PLUGIN_ROOT}/guides/rows.md` first: it says what is different there. The command for the skeleton: `sh "${CLAUDE_PLUGIN_ROOT}/setup.sh" <kit> <folder> <ID> "<name>"`; for setting up a computer or a phone: `${CLAUDE_PLUGIN_ROOT}/kits/<kit>/first-setup.md`.
2. **Read:** `sh tool/row.sh <row>` writes `build/row.md`: the row with its SPEC rows, rules, screens, the whole look, the drawing of its screens, structure, data, calls and decisions. Read it, `docs/<kit>.md`, the reference feature and the files the row changes.
   `CLAUDE.md` is known already. Something is missing or unclear in `build/row.md` → open that place in the document itself; the documents are the truth. `tool/kit.sum` is there but `tool/version` is not → the project has older checks: STOP, the owner types `/solid:update` first.
   - New package → install it and read its documentation or skill first, see `docs/<kit>.md`.
   Before the first line: go through the whole row in your head, every acceptance row, state, error and file, and what is unclear. Ask now, not halfway.
3. **Tests first** (not for setup without behaviour; `guides/big.md` says when the `solid:tester` agent writes them): one test per acceptance row, named after it (`test_f02_row3_…`), with the
   names from PLAN.md. Also one per edge of a rule (exactly at the limit, one beyond it) and one per error a call can return (PLAN.md section 4). Run only them, before any code: `sh tool/try.sh <folder> <test files>`. New behaviour must be red. The server comes before the screen that calls it.
4. **Code:** the minimum that makes them green, only in the files the row needs. Screens follow DESIGN.md: same order, parts,
   texts and states as the preview, values only from the theme. A size that the approved preview shows but `DESIGN.md` forgot → add its row (From: preview).
   A small gap in the plan (a file, call or field that the approved behaviour clearly needs, with no choice in it) → add its line to PLAN.md in the same style and name it in your report.
   The design is silent or doesn't fit → STOP: `/solid:design …`. New behaviour, a rule or a screen that is in no document → STOP: `/solid:change …`.
   A new package, part or decision → STOP: `/solid:plan <ID>`. Never invent these.
5. **Verify:** write all changes first, try them with `sh tool/try.sh` on the tests they touch, then once `sh tool/check.sh`. Never two heavy runs side by side (app tests, pictures, builds): they slow each other down, break off, and cost the time twice. Up to 3 attempts; one that didn't help is taken out again before the next. Before the third: write down in one sentence what you have taken for granted about the cause, and test exactly that first. Still red → STOP with the failures.
   New package or platform files → also the test build named under "Commands" in `docs/<kit>.md`; the check does not see that. It fails because of this computer and not the code → don't hunt for it: say so in the report with the error.
   A test contradicts the spec → correct the test and name it in your report; never bend the code to fit it.
   Fix what the check found (the code, the drawing, the document), never the check: files of the kit stay as they are. The check itself is wrong → STOP and show the owner why.
   Then prove the tests: break the riskiest rule in the code once, see its test go red with `sh tool/try.sh <folder> <test file>`, put the code back.
6. **Compare the look** (rows with a screen): `sh tool/look.sh s01 …`, all screens of the row in one call, writes one picture per state to `build/look/`: approved design, product, difference
   (black = the same), and says how far the worst small square of each is off. Under each one marked **"OPEN"** stands in words what differs ("Save": 6 lower): correct it by these words, without opening the picture. What they don't explain is on **one** small picture, `build/look/spots.png` (design | product): open that.
   Nothing is said although it is "OPEN", or "most of the page differs" → open the picture itself. At the end **one real look**, however good the words are: the normal state of each screen, several in one message, and go through it from top to bottom: order, colours, sizes, spacing, borders and lines, texts.
   The others differ only in soft letter edges. A picture whose example data differ on purpose stays "OPEN": that is fine, say so in your report.
   Everything bright in the difference needs its reason: letters a pixel apart are normal, a missing line or edge is not (the tool names lost lines itself; often a child is painted over the border). Fix all you found in one go and run it again: this time only what is "OPEN" and not "(unchanged)" counts;
   only parts that a later row brings may be missing. Say in your report which pictures you opened and what still differs.
7. **Review:** `sh tool/review.sh <row>`, then start the `solid:reviewer` agent with the row number, its feature IDs, the changed files, and the word `light` if the row changes only texts, colours, sizes or spaces.
   FAIL → fix the BLOCKERS and MAJORS, `sh tool/check.sh`, `sh tool/review.sh --fixes`, then a second round with the findings of the first, word for word. Still FAIL → STOP with the report.
8. **Finish:** set the row to `done` in PLAN.md and run the check once more: it now also looks for untested rows. The tests themselves only run again if something else has changed.
   Tell the owner in everyday words what it can do now, how to try it (`docs/<kit>.md`), that design and product stand side by side in `build/look/index.html`, and which manual checks wait for them.
   A row with a screen → the owner may try it before the commit. Try it → start it in the background with the command of `docs/<kit>.md` "Commands": a website in the browser, an app on the
   connected phone or an emulator that is already installed (none → say so, install nothing); then say in one or two sentences what to tap. Stop the program you started before you change a file, check or commit: it uses the same files. A wish that comes out of it: a mistake → fix it and check again; something new → `/solid:change` after the commit.
   `sh tool/review.sh` named existing tests that were changed, deleted or switched off → tell the owner which promise is checked differently now, and why.
   Show the file list and the message `<F IDs>: <what was built> (<BR IDs>)` (skeleton: `Setup: …`, no F IDs) and ask "Commit?", with the question dialog (AskUserQuestion) if you have it: "Save it", "Try it first" (rows with a screen; you start it for them), "Not yet". "Save it" is the yes. Commit only on a clear yes, only those files. The commit runs the check again, in full if a file has changed: give it 10 minutes.
9. First real feature committed → write its files into "Reference feature" in `CLAUDE.md`, as part of that commit's file list.
   Rows left → **every time a row was committed**, also one that was built in an earlier conversation, end with this, in the owner's language, as the last thing of the message: "✅ Piece <row number>, <what it is>, is finished and saved. Now type `/clear`: it empties only this conversation, not your project, and saves a lot of tokens. Then type `/solid:build` for the next piece: <what it is>."
   Two or more rows are left and "Reference feature" is filled in → add one sentence: with `/solid:build all` the next pieces are built and saved one after the other, and you only ask when you need them.
   `git remote` is empty and PLAN.md has no line "Copy outside this computer" → before that ending, once: `${CLAUDE_PLUGIN_ROOT}/guides/copy.md`.
   PLAN.md says that the product is online → add that this piece is only saved, not online yet; they want it online → "Every upload" in `${CLAUDE_PLUGIN_ROOT}/kits/<kit>/go-live.md` (a project taken over with `/solid:adopt`: the way `docs/own.md` names; it names none → ask the owner how they do it, and write it there).
   You cannot run `/clear` yourself, and never start the next row unasked. The owner says "go on" without it → do what they want, without asking again.
   The owner didn't want the commit → don't suggest `/clear`, say what is still open. None left → the go-live checklist in PLAN.md, with the owner, one step per message: read `${CLAUDE_PLUGIN_ROOT}/kits/<kit>/go-live.md` for how.
