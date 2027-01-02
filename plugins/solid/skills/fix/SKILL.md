---
name: fix
description: Fix a bug, a typing mistake or a small look-and-feel issue in a product made with /solid:new or /solid:adopt, or check a repair the owner made by hand. Only in a project folder made with /solid:new or /solid:adopt, when its owner reports a fault.
argument-hint: <what is wrong and where> | FB-NN | I fixed it myself
---
Quick fix for: $ARGUMENTS
(`spec/*.md` and `plan/*.md`, if there are any, belong to SPEC.md and PLAN.md.)

`tool/kit.sum` is there but `tool/version` is not → the project has older checks: STOP, the owner types `/solid:update` first.

**Is another piece open?** `git status`, once, together with the search below. Uncommitted code → say in one sentence which piece it belongs to, and ask: finish and save that first, or put it aside (`docs/solid.md`)? Only then repair; two pieces never share a commit. It is this same fault, or their own repair → go on with it. Only documents → leave them out of your commit.

## First, fast: does it change the spec?
One search in `SPEC.md` (big projects: also `spec/*.md`) for the screen, the feature or the words they used, and read only the rows it finds. No check, no other document before that. Then at once:
- **The spec says it should be as they want it**, or it is plainly broken (a crash, text cut off, a typing mistake, a look that differs from `DESIGN.md`) → not a spec change. Say so in one line with the ID ("F03 row 2 says 3 days, the app counts 4: I'm repairing it") and start, without a question.
- **They describe exactly what the spec asks for**, and don't want it ("starting a second one stops the first") → a wish, not a fault. Show that row in one sentence and ask whether it should change; yes → go on with `/solid:change` and their words, which they don't have to repeat.
- **Their words leave open what the app really does** ("too late", "wrong", "doesn't come") → a report of a fault until the code says otherwise: one search for that value or place in the code. It differs from the spec → repair it, without a question. It is the same → a wish, as above.
  Never say that the app does what the spec says without having seen it in the code.
- **The spec is silent** and both could be meant → one question with your suggestion. Their answer adds a rule → `/solid:change`; otherwise start.
It shows only later, in the code, that the spec would have to change → stop there, say it, and take out what you had begun.

## Then the size
Take the smallest that fits. It turns out bigger on the way → go up one size, and say so in one sentence.
Begin with `sh tool/job.sh start <tiny|small> "<FB-NN or what>"`: it watches the time; `show` names the next step after a break. Only the look changes → first say in one sentence what they will **see** afterwards; hardly anything → say that, and ask whether it is worth it.

**Tiny:** a typing mistake, a text that says something else than the spec, a colour, size or space that differs from `DESIGN.md`. No logic, no new wording to decide, at most 2 product files (the same text in several languages counts as one). Never a price, a legal text, a login, or anything about personal or stored data.
1. Search for the old text or value in the whole project, in one search, and read only the lines around it.
2. Change it everywhere it is wrong, in one message: the product, and the same typing mistake in the tests, `SPEC.md`, `DESIGN.md` and the drawing. Send `sh tool/check.sh` in the same message, after the changes, **in the background** (`run_in_background`): nobody waits for it. Red → look why; not because of a text or value → go up one size.
   A colour, size or space was changed → also `sh tool/look.sh <screen>`: read what it says differs, and open that one picture once.
3. Don't wait for the check: show the line before and after at once, say that the check is still running, and ask "Shall I save this?" once, as in step 8 below, with the message `polish: <what>`. Their yes counts for when it is green: save then, without asking again. Red: nothing is saved, whatever they said. No row in the feedback log, no review, no other step of this file.

**"I fixed it myself"** (the owner changed files by hand) → `sh tool/review.sh` and read `build/review.md`, then `sh tool/check.sh`, both in one message. Say in everyday words what the change does, whether it does what they wanted, and what else it broke: a red check, a row of the spec or a place in `DESIGN.md` that now says something else, the same fault elsewhere.
Correct nothing of theirs unasked. Tiny → "Shall I save this?". Otherwise steps 2 and 3 first; then a bug gets its test (step 4; red without their change, which you put back exactly), and it goes on with step 7.

**Risky:** it touches money, a login or rights, personal data, or data that is stored → all steps below, and the full review.
**Normal:** everything else → all steps below; the review is `light` when the change has only texts, colours, sizes or spaces in it.

## The steps

1. **In your own words first:** what they do, what happens, and what they expect instead, in at most two sentences, not their words again. Then go on without waiting; only if two different faults could be meant, ask.
   **Find the cause** before you change anything: reproduce it, or read the code until you can say why it happens. Can't tell what is meant → ask one question.
   The feedback log has the same fault already, as fixed → the last repair hit only a sign of it: say what it took for granted, and test that first.
   A red test is the reason → compare the test with the spec first. The **test** contradicts the spec → you wrote it for this fix: correct it and say so; it was there before: say what and where, and ask before you correct it. Never bend the code to fit a wrong test, never loosen a right one.
2. **Still a quick fix?** The spec is settled already; now that you know the cause, all must hold, else STOP with "Not a quick fix: <reason>" and the next command
   (`/solid:change …` for new behaviour, `/solid:plan …` for structure, `/solid:design …` for another look):
   - no change to SPEC.md, DESIGN.md (except the same typing mistake there), to calls or data in PLAN.md, no new package or decision
   - **bug** (breaks an existing F/BR row; name it) or **polish** (it differs from DESIGN.md, a typing mistake, a setting)
   - roughly ≤3 production files
   - not in an area that SPEC.md calls "not recorded" (then `/solid:adopt <area>` first)
3. **Log:** no FB row yet → add one to the feedback log in PLAN.md. Money, logins, rights, personal or stored data → "(risky)" behind its type.
4. **Bug:** write a test for the broken row first and show it red: `sh tool/try.sh <folder> <test file>`. **Polish:** no new test.
5. **Fix** the cause with the minimum, and check whether the same mistake sits elsewhere. An attempt that didn't help is taken out before the next one, with `sh tool/job.sh attempt "<what you took for granted; what came out>"`; never just hide the fault (catch everything, try again, cut the value). Two didn't help → before the third, once, the `solid:doctor` agent with the failing test and its error, the changed files and the attempts, not what you believe; do what it proved. Still red → STOP with one question. A point of step 2 breaks on the way → undo your edits and STOP.
6. `sh tool/check.sh` green. A screen changed → `sh tool/look.sh <screen, e.g. s01>` and read what it says differs (`build/look/spots.png` shows what words don't explain); then one look at the screen itself in `build/look/`: it still matches the design.
7. `sh tool/review.sh`, then start the `solid:reviewer` agent with the FB ID, the changed files, and the word `light` if that is the size. Its word: `sh tool/job.sh verdict <PASS|FAIL> reviewer`. FAIL → fix once, `sh tool/review.sh --fixes`, second round with the first findings; still FAIL → STOP.
   The reviewer can't be started → tell the owner that nobody has checked this independently. Never write PASS yourself.
   The same **kind** of mistake for the second time in the feedback log → offer one test of the project's own that looks for it everywhere; show it red on the old mistake first.
8. `sh tool/review.sh` named existing tests that were changed, deleted or switched off, or a changed check → say which and why. A mistake they found while trying → fix it, `sh tool/check.sh`, `sh tool/review.sh --fixes`, and the reviewer once more. Then `sh tool/review.sh --same`: it names a file changed after the review → review once more.
   Show the files and the message `FB-NN: <what> (<F/BR ID> | polish)`. Ask "Shall I save this?", with the question dialog (AskUserQuestion) if you have it: "Save it", "Try it first" (you start it with the command of `docs/<kit>.md`, and stop it before you go on), "Not yet". **No clear yes → no commit.** Afterwards: "✅ Fixed and saved. Now type `/clear`: your project stays, and it saves tokens. Then type `/solid:go`, alone or with the next wish or fault."
   PLAN.md says that the product is online → add that the repair is not online yet; they want it online → "Every upload" in `${CLAUDE_PLUGIN_ROOT}/kits/<kit>/go-live.md` (a project taken over with `/solid:adopt`: the way `docs/own.md` names; it names none → ask the owner how they do it, and write it there).
