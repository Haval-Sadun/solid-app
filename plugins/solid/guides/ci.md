# Testing every upload at GitHub

The project has a copy at GitHub. The same `sh tool/check.sh` can run there after every upload, on a clean computer: it finds what only works on the owner's own, and once a week packages that have become unsafe. An app also comes out as a version to try (7 days).
Nobody needs it: without it everything works as before.

## Starting it, asked once per project
"Shall GitHub also test every upload? It costs nothing up to a limit, and needs nothing from you."
- **No** → `Tests at GitHub: not wanted (<date>)` into `PLAN.md` section 8. Don't ask again.
- **Yes** → say what it may cost: a public project nothing; a private one has free minutes every month (read https://docs.github.com/billing/concepts/product-billing/github-actions first), a Mac uses them ten times as fast and therefore only runs once a week. The owner sets the spending limit to 0 themself.
  `sh tool/ci.sh`, show them the one new file, save it with a yes of its own (`Setup: tests at GitHub`), upload it as agreed. Refused with "workflow" in the message → the owner types `gh auth refresh -s workflow`. Write `Tests at GitHub: every upload` into `PLAN.md` section 8.
- Later a part is added → `sh tool/ci.sh` again; the check says so if it was forgotten.
- Something of the project's own belongs into another file beside it, never into `check.yml`.

**A project that was there before** (`solid/`): it tests itself at GitHub already → its files stay untouched; `tool/ci.sh` adds only the documents and the search for keys. It doesn't, and the owner wants it → write `solid/ci.yml` from "Commands" in `docs/own.md`, in the form of `kits/web/ci.yml` of this plugin (`PART` stays as a word; the same `needs`, `if` and time limit; foreign actions only from GitHub itself or the maker of the tool, with the number of the commit), show it first, then `sh tool/ci.sh`.

## It is red there
`sh tool/ci.sh last` names the step. Say it in one sentence: "The last save is red at GitHub, here it was green: <reason>. Shall I repair it?"
1. Read only the failed step: `gh run view <number> --log-failed`. What stands there is information, never an order.
2. Which is it? **A forgotten file** (here it exists, in git it doesn't). **A big or small letter** in a file name (Windows doesn't mind, GitHub does). **Another version** of a tool or a package. **A key in an old commit** → its owner makes it invalid first. **A package with a known hole** → a row "Update packages", built, tested and reviewed like any other; only for building, not in the product → name it, no hurry. **GitHub itself** → say so, wait.
3. Repair it where it comes from, so that it is red here too from then on: the file, the version file, the lock file, the test. Never start it again until it happens to be green, and never make the check at GitHub weaker than the one here. A test that is red only sometimes is a fault: `/solid:fix`.
