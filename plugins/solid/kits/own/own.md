# Conventions of this project
> Read from the existing code by `/solid:adopt`, with the file that shows it. New code looks like the code around it. This file belongs to the project.

## Structure
{{folder → what is in it, and who may use whom, only as far as the code really keeps to it (file)}}

## Style
{{names, error handling, state, texts and languages, memory and clean-up, one line each with an example file}}

## Testing
{{tool, folder, names of tests, how fakes are made (example file)}}
- New tests carry their row in the name: `f02_row3`, or `F02_Row3`, in the way this project names its tests. A comment above a test doesn't count.

## Commands
```bash
{{start it}}                   # try it
{{build it}}                   # test build, after a new package or platform files
{{take pictures}}              # of the real screens, for /solid:design review, or "not yet"
{{upload it}}                  # online or to the store, after `sh tool/upload.sh solid`; or "unknown"
sh tool/check.sh               # the check: solid/project.sh and the documents
sh tool/try.sh solid {{test file}}
```

## Working in a project that was there before
- **Nothing is rebuilt.** Folders, style, packages and names stay. Tidying is a wish of its own (`/solid:check`).
- **Old gaps are known gaps:** `solid/known.txt` lists rows without a test from the day of the adoption. Never add a line; a row you touch gets its test, then its line goes.
- **An older test covers a row:** a line in `solid/covered.txt`, only after you have read that test.
- A new package is a decision (D..) in PLAN.md.
- **Areas that are not recorded yet** (table "Areas" in SPEC.md) → before you change one: `/solid:adopt <area>`.
- There are no automatic pictures: the look is compared with DESIGN.md by reading, and by the owner's eye.
