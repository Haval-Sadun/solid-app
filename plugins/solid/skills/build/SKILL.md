---
name: build
description: Build the next row of the plan - tests first, code, review, commit on your yes. Only in a project folder made with /solid:new, when its owner wants to go on building.
argument-hint: (empty = next row) | <row number or feature ID, e.g. 3 or F02>
---
Build the PLAN.md build-order row "$ARGUMENTS" (empty = the next `todo` row whose dependencies are `done`).
A folder `spec/` or `plan/` exists → its files belong to SPEC.md and PLAN.md: read `${CLAUDE_PLUGIN_ROOT}/guides/big.md` first. Each part has its technology: `<kit>` below is
the one PLAN.md names for it, `docs/<kit>.md` its conventions.
Stop at the first STOP and tell the owner exactly which command to run next.

**Every step re-reads the whole conversation, so take few and keep them short:** send calls that don't depend on each other together in one message (read all files at once, write all tests at once).
Read files with Read and write them with Write or Edit; in the shell one plain command, no loops, no inline scripts, and never `cd` together with git or a redirect. Read a file once. No formatter over files the row doesn't touch.

1. **Check:** SPEC.md, DESIGN.md and PLAN.md are APPROVED, every decision the row uses is Accepted, its dependencies are `done`. Otherwise → STOP.
   A `done` row is not committed yet (`git status`) → first ask for that commit, as in step 8; after it comes the ending of step 9, not the next row.
   An `Owner: you` row → check first what is already there. Only what really stops the next row counts; a warning of a tool does not,
   and neither does a phone that isn't connected: checks and pictures run without one, trying it out stays a manual check. Then
   explain what is missing, one step per message, and how to see that it worked. How to set up a computer or a phone: `${CLAUDE_PLUGIN_ROOT}/kits/<kit>/first-setup.md`. The owner says it is done → set it to
   `done` and go straight on with the next row.
2. **Read:** `sh tool/row.sh <row>` writes `build/row.md`: the row with its SPEC rows, rules, screens, the whole look, the drawing of its screens, structure, data, calls and decisions. Read it, `docs/<kit>.md`, the reference feature and the files the row changes.
   `CLAUDE.md` is known already. Something is missing or unclear in `build/row.md` → open that place in the document itself; the documents are the truth. `tool/row.sh` is not there → `/solid:update`, or read the documents.
   - Skeleton row → first run `sh "${CLAUDE_PLUGIN_ROOT}/setup.sh" <kit> <folder> <ID> "<name>"` in the project folder (folder: `app`, `web` or `backend`; the ID and
     the name as `docs/<kit>.md` or the kit's profile in the plugin says). It creates the part, git, the kit's checks, `docs/<kit>.md` and the commit block.
   - New package → install it and read its documentation or skill first, see `docs/<kit>.md`.
3. **Tests first** (not for setup without behaviour; `guides/big.md` says when the `solid:tester` agent writes them): one test per acceptance row, named after it (`test_f02_row3_…`), with the
   names from PLAN.md. Also one per edge of a rule (exactly at the limit, one beyond it) and one per error a call can return (PLAN.md section 4). Run them: new behaviour must be red. The server comes before the screen that calls it.
4. **Code:** the minimum that makes them green, only in the files the row needs. Screens follow DESIGN.md: same order, parts,
   texts and states as the preview, values only from the theme. A size that the approved preview shows but `DESIGN.md` forgot → add its row (From: preview).
   A small gap in the plan (a file, call or field that the approved behaviour clearly needs, with no choice in it) → add its line to PLAN.md in the same style and name it in your report.
   The design is silent or doesn't fit → STOP: `/solid:design …`. New behaviour, a rule or a screen that is in no document → STOP: `/solid:change …`.
   A new package, part or decision → STOP: `/solid:plan <ID>`. Never invent these.
5. **Verify:** `sh tool/check.sh`. Up to 3 attempts; still red → STOP with the failures.
   New package or platform files → also the test build named under "Commands" in `docs/<kit>.md`. It fails because of this computer and not the code → don't hunt for it: say so in the report with the error.
   A test contradicts the spec → correct the test and name it in your report; never bend the code to fit it.
   Fix what the check found (the code, the drawing, the document), never the check: files of the kit stay as they are. The check itself is wrong → STOP and show the owner why.
   Skeleton, new package or platform files → the build command in `docs/<kit>.md` must work too; the check does not see that.
   Then prove the tests: break the riskiest rule in the code once, see its test go red, put the code back.
6. **Compare the look** (rows with a screen): `sh tool/look.sh s01 …` writes one picture per state to `build/look/`: approved design, product, difference
   (black = the same). **Open every picture of this row** once, several in one message, and go through it from top to bottom: order, colours, sizes, spacing, borders and lines, texts.
   Everything bright in the difference needs its reason: letters a pixel apart are normal, a missing line or edge is not (the tool names lost lines itself; often a child is painted over the border). Fix all you found in one go and look again: this time only at pictures that are not marked "unchanged";
   only parts that a later row brings may be missing. Say in your report which pictures you opened and what still differs.
7. **Review:** start the `solid:reviewer` agent with the row's ID and the changed files.
   FAIL → fix the BLOCKERS and MAJORS, review once more. Still FAIL → STOP with the report.
8. **Finish:** set the row to `done` in PLAN.md and run the check once more: it now also looks for untested rows.
   Tell the owner in everyday words what it can do now, how to try it (`docs/<kit>.md`), that design and product stand side by side in `build/look/index.html`, and which manual checks wait for them.
   Show the file list and the message `<F IDs>: <what was built> (<BR IDs>)` (skeleton: `Setup: …`, no F IDs) and ask "Commit?" Commit only on a clear yes, only those files. The commit runs the whole check again: give it 10 minutes.
9. First real feature committed → write its files into "Reference feature" in `CLAUDE.md`, as part of that commit's file list.
   Rows left → **every time a row was committed**, also one that was built in an earlier conversation, end with this, in the owner's language, as the last thing of the message: "✅ Piece <row number>, <what it is>, is finished and saved. Now type `/clear`: it empties only this conversation, not your project, and saves a lot of tokens. Then type `/solid:build` for the next piece: <what it is>."
   You cannot run `/clear` yourself, and never start the next row unasked. The owner says "go on" without it → do what they want, without asking again.
   The owner didn't want the commit → don't suggest `/clear`, say what is still open. None left → the go-live checklist in PLAN.md, with the owner, one step per message: read `${CLAUDE_PLUGIN_ROOT}/kits/<kit>/go-live.md` for how.
