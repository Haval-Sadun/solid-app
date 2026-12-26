---
name: fix
description: Fix a bug or a small look-and-feel issue in a product made with /solid:new or /solid:adopt, starting with a test. Only in a project folder made with /solid:new or /solid:adopt, when its owner reports a fault.
argument-hint: <what is wrong and where> | FB-NN
---
Quick fix for: $ARGUMENTS
(`spec/*.md` and `plan/*.md`, if there are any, belong to SPEC.md and PLAN.md.)

`tool/review.sh` is not there → the project has older checks: STOP, the owner types `/solid:update` first.

1. **Find the cause** first: reproduce it, or read the code until you can say why it happens. Can't tell what is meant → ask one question.
   A red test is the reason → compare the test with the spec first. The **test** contradicts the spec → say what and where, and ask before you correct it; never bend the code to fit a wrong test, never loosen a right one.
2. **Eligible?** All must hold, else STOP with "Not a quick fix: <reason>" and the next command
   (`/solid:change …` for new behaviour, `/solid:plan …` for structure, `/solid:design …` for another look):
   - no change to SPEC.md, DESIGN.md, to calls or data in PLAN.md, no new package or decision
   - **bug** (breaks an existing F/BR row; name it) or **polish** (it differs from DESIGN.md, a typing mistake, a setting)
   - roughly ≤3 production files
   - not in an area that SPEC.md calls "not recorded" (then `/solid:adopt <area>` first)
3. **Log:** no FB row yet → add one to the feedback log in PLAN.md.
4. **Bug:** write a test for the broken row first and show it red: `sh tool/try.sh <folder> <test file>`. **Polish:** no new test.
5. **Fix** the cause with the minimum, and check whether the same mistake sits elsewhere. A point of step 2 breaks on the way → undo your edits and STOP.
6. `sh tool/check.sh` green. A screen changed → `sh tool/look.sh <screen, e.g. s01>` and look at its pictures in `build/look/`: it still matches the design.
7. `sh tool/review.sh`, then start the `solid:reviewer` agent with the FB ID and the changed files. FAIL → fix once, `sh tool/review.sh --fixes`, second round with the first findings; still FAIL → STOP.
8. Show the files and the message `FB-NN: <what> (<F/BR ID> | polish)`. Ask "Commit?", with the question dialog (AskUserQuestion) if you have it: "Save it", "Try it first" (you start it with the command of `docs/<kit>.md`, and stop it before you go on), "Not yet". Commit only on a clear yes. Afterwards: "✅ Fixed and saved. Type `/clear` before you start something new: your project stays, and it saves tokens."
