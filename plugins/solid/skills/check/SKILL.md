---
name: check
description: Health check of a product made with /solid:new or /solid:adopt - finds what was never built, never tested or never asked for, then offers to tidy the code without changing what it does. Only in a project folder made with /solid:new or /solid:adopt, when its owner asks whether everything is in order or wants the code cleaned up.
argument-hint: (empty = everything) | <area, feature ID or folder>
---
Check: $ARGUMENTS (empty = everything built so far)
(`spec/*.md` and `plan/*.md`, if there are any, belong to SPEC.md and PLAN.md.)

## 1. Look (change nothing)
More than about 5 features in scope → this conversation takes 5: first those whose failure would hurt most (money, logins, rights, stored data), then those never checked. Write at the top of `build/health.md` which are done and which wait; it is there from before → go on with the next ones. At the end name what was not looked at, and that `/clear` and `/solid:check` go on with it.
Scope: the features of `done` rows in the build order. What stands in `todo` rows or under `later` is not a gap.
Run `sh tool/check.sh`. It is only the start: it sees that a test **exists**, not what is in it, and it knows nothing about invented behaviour. Prove the rest in two tables in `build/health.md`,
by reading the files themselves, whole, one by one; a test's name, a green check, a comment or your memory is no proof.

**Table A, from the spec to the code:** one line per acceptance row and rule in scope: `ID | code that does it (file:line) | per test of this row: its deciding expectation, quoted (file:line) | verdict`.
Would the expectation fail if the "Then" were wrong? An empty test, one that only compares fixed values, or one that checks something else, or one whose expected value comes from the code it tests → "not tested", whatever its name says. Open **every** test of the row.

**Table B, from the code to the spec:** go through every product file that holds logic (view-models, services, repositories, server) and list every decision in it: each condition, limit, number, default, cut or changed input,
sorting and error: `file:line | what it does, for the user | ID that asks for it, or NONE`. An ID counts only if its text, or a decision in PLAN.md, really says this. Values passed on in one line count too.

From the tables come the findings, with file:line or ID:
1. **Never built:** a spec row, rule or state of a `done` row that the code doesn't do.
2. **Never really tested:** "not tested" in table A, or a manual check nobody has confirmed.
3. **Never asked for:** NONE in table B, and every field, call or screen without an ID.
4. **Different from the plan:** calls, fields, error codes or a "Rule for the AI" that the code doesn't follow.
5. **Worth tidying:** the same logic in two places, code nobody uses, very long functions, unexplained numbers, names or structure unlike the reference feature.

6. **Nobody looks there:** tests that are switched off, silenced warnings, folders left out of the check, and in `solid/project.sh` the commands of the project that are missing because they were red. Search for them; each with its reason, or "no reason given".

A suspicion is not a finding: open the code. Nothing found in a list → say so, with the number of lines you proved in its table.

## 2. Report
In everyday words and the language of SPEC.md, the most serious first; what changes something for the users (cut text, lost data) before anything about code. Each point has one next step:
- never built, or a wrong call or field → `/solid:fix …`; too big for that → `/solid:plan <ID>`
- never tested → you write the test in step 3
- never asked for → the owner decides: keep it (`/solid:change …`) or remove it
- nobody looks there → `/solid:fix …` for what is red or switched off; a good reason → one line, no step
- the document is what's wrong → `/solid:change …` or `/solid:plan …`

Log what is not settled today as `FB-NN` in the feedback log of PLAN.md. Then ask one question, in the same language: "Shall I add the missing tests and tidy the code? What the app does stays the same."
Nothing to test or tidy → end here. No clear yes → end here.

## 3. Add tests and tidy (only on a yes)
1. `tool/kit.sum` is there but `tool/version` is not → STOP, the owner types `/solid:update` first. `git status` must be clean apart from PLAN.md, and `sh tool/check.sh` green, except for "has no test" lines → otherwise STOP: tidying needs a safe start.
2. **Missing tests first**, one per row, from the spec and not from the code. One is red → it found a bug: take that test out again, log an `FB-NN`, go on.
3. **Tidy in small steps**, one kind of change at a time, only points from list 5 of the report. After each step `sh tool/check.sh`. Red → undo that step only, by editing your own change back, and go on.
   Never change behaviour, texts, the look, calls, stored data, public names, packages or an existing test. Code without a test: leave it alone, or write its test first.
4. A file with a screen changed → `sh tool/look.sh <screen, e.g. s01>`: the pictures must be the same as before.
5. `sh tool/review.sh`, then start the `solid:reviewer` agent with the target `TIDY` and the changed files. FAIL → fix once, `sh tool/review.sh --fixes`, second round with the first findings; still FAIL → STOP. The reviewer can't be started → say that nobody has checked this independently.
6. Show what is simpler now, the steps you undid, the files, and the message `Tidy: <what>`. Ask "Shall I save this?" Commit only on a clear yes, only those files.
