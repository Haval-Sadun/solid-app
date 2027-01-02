# Several pieces in one go: `/solid:build all`

The owner says yes once; then one piece after the other is built, each by a fresh `solid:builder` agent, checked, reviewed by another one and committed, until the plan is done or something needs the owner.
You only lead: never build, fix or review yourself, never open the code. Nobody judges their own work. So this conversation stays small, and nobody has to empty it between the pieces.

## Before the start
1. SPEC.md, DESIGN.md and PLAN.md are APPROVED. Only approved documents are uncommitted → ask to save them first, as a commit of their own (`Plan: <what>`): no piece may carry them along. `git status` shows uncommitted files → a run was probably cut off (a used-up limit, a closed window): do they belong to the next `todo` row, or to a `done` row that was never committed?
   Yes → name these files in the question of point 4; the builder goes on with that row, and reviews it again if it was `done`. Other files, or you can't tell → ask about them first.
2. "Reference feature" in `CLAUDE.md` is filled in. Empty → STOP: the first real feature is built with `/solid:build`, so that the owner sees and tries it; all others copy it.
3. Take the `todo` rows in their order. Stop **before** the first row that needs the owner: `Owner: you`, a skeleton row (it brings new checks), a risk test on a real phone, a decision that isn't Accepted, something that costs money, goes online or sends to real people. Nothing left → say what the owner must do.
4. Name these pieces, each in a few everyday words, and why it ends where it ends. Say that it uses as much of their limit as building them one by one, only without pauses, and that they can stop it at any time: finished pieces stay saved, and after a break `/solid:build all` goes on where it stopped. Saving may ask for a permission, so they should stay for the first piece.
   Ask one question: "Shall I build these <n> pieces and save (commit) each one as soon as its check is green and the second agent has passed it?"
   Only a clear yes counts. It covers the commits of exactly these rows, nothing else.

## Each piece
1. Tell the owner the time if `sh tool/job.sh usual` knows one. Start the `solid:builder` agent with nothing but the row number (and the owner's answer, if it stopped before). One at a time, never two; wait for its report.
2. **STOP, `stuck`** → start the `solid:doctor` agent, once per piece, with the failing test and its error, the changed files, and the attempts of `sh tool/job.sh show` as "tried, didn't help"; nothing of what the builder believes. Its answer goes word for word to the same builder; `IN THE DOCUMENT` → to the owner.
   Another **STOP** → ask the owner its question in everyday words, with a suggestion. The answer belongs in a document (new behaviour, look, decision) → name the command that the report names, and end. Otherwise → give the answer to the same agent, or to a new one: the finished files are still there.
3. **READY** → prove it, don't believe it: `sh tool/check.sh` is green, `git status --short` shows exactly the files of the report, and `sh tool/job.sh show` doesn't say "Never seen red" (it does → the same builder takes the riskiest rule out for a moment and shows the test red with `try.sh`). Then the review, step 7 of the build skill: `sh tool/review.sh <row>`, and the `solid:reviewer` agent with the row number, its feature IDs and the changed files.
   FAIL → the findings word for word to the same builder (it can't be reached → to a new one, which reads the files and `sh tool/job.sh show`), then the second round. Still FAIL → end and ask the owner.
   PASS → set the row to `done`, `sh tool/check.sh`, `sh tool/review.sh --same` (nothing was changed after the review, no permission given to oneself, no test deleted or switched off). One of these is red → end and tell the owner.
4. Commit only these files with the message of the report; below it NOW, STILL DIFFERENT, MANUAL CHECKS and the existing tests that `review.sh --same` named as changed, so that they outlive this conversation (give it 10 minutes: the commit runs the check). Then one line to the owner: "✅ Piece <row>: <what it can do now>. Saved, <n> of <all> done. Next: <what it is>." (all rows of the build order but the `dropped` ones), with the picture of its new screen as in "Saved" of `after.md`, and the next piece.

Two pieces in a row end with STOP, or a check is red that was green before the piece → end: something basic is wrong.

## The end
In everyday words: what the product can do now, piece by piece; how to try it (`docs/<kit>.md` "Commands"; offer to start it); design and product side by side in `build/look/index.html`; **every** manual check and every remaining difference from the reports; what comes next.
What the builders noticed elsewhere (NOTICED) → `FB-NN` rows in the feedback log; offer to commit them.
A piece they don't like can be changed (`/solid:fix`, `/solid:change`) or undone ("undo the last piece"). Then suggest `/clear`.
