# Big projects: the same files, split by area

A project is big when one file no longer holds it: several areas, users with different rights, releases months apart, offline work that is synchronised, several
developers, or clearly more than 12 features. The way of working and the commands stay the same; only the files are split. Nobody has to choose this at the start.

| File | Holds |
|---|---|
| `SPEC.md` | Goal, users, **areas** (table: area, file, one line, releases), words, quality, connected systems, out of scope, open points, checklist, changes |
| `spec/<area>.md` | One area: purpose, features, rules, data, states (from → to, allowed?), rights (action × role), what it needs from other areas. Section titles as in `SPEC.md` |
| `DESIGN.md` | One look for everything; `design/preview_<area>.html` per area |
| `PLAN.md` | Parts, modules (which area owns which data; others only through its calls), **releases** (goal, features, demo, status), decisions, risks, run & publish, go-live, feedback log |
| `plan/<area>.md` | Structure, data and calls of this area, with exact names |
| `plan/release-<n>.md` | `## 7. Build order` and `## Manual checks` of this release; row numbers go on across releases |

**Rules**
- **IDs never change.** F, BR, S, D and row numbers count through the whole project, never per area. Moving a text to another file changes neither its ID nor its approval.
- **Splitting a project that grew:** move the sections word by word into the new files, leave the table of areas behind, run `sh tool/check.sh rules`, commit as "Split by area (no change in content)".
  Nothing is approved again, because nothing changed; show the owner the list of moved IDs.
- **Wide and shallow, deep just in time.** All areas and features stand in the spec from the first day, those of later releases only as title and `Release: v2`. Only the features of the next
  release get rows, screens and a detailed plan. Before a release is planned, `/solid:change v2` interviews for its missing rows, then `/solid:design` draws its new screens.
- The status line of `SPEC.md` counts for all its area files, the one of `PLAN.md` for all its plan files.
- **Data and modules are planned for all areas** at once, in broad strokes, so that a later release doesn't tear down the first.
- **First release row 1–3:** the skeleton, then the risk that could sink the project as a small throwaway test (its result becomes a decision), then one thin path through every part.
- **Rights and synchronising** are rules with IDs, enforced on the server, each with a test for the "not allowed" and the "two at once" case.
- **Read only what the row needs:** `SPEC.md`, `PLAN.md`, and the files of the areas the row touches.
- **Tests by a second pair of eyes:** what step 3 of the build skill says for money, logins, rights, personal data and synchronising holds here for every rule with limits too: the `solid:tester` agent writes the tests from spec and plan, before the code.
- **End of a release:** `solid:reviewer` with "release v1" compares spec, plan and code as a whole; then the owner tries the demo list and accepts the release, with the date, in `PLAN.md`.
- **Several developers:** one branch per row, the row's status changes in the same commit; two rows at once only if they share no files.
  Two branches can have taken the same new number (D.., FB.., BR.., a row): the branch that is **merged second** renumbers its own, in documents, tests and commit texts to come; the check names every number that is there twice.
  After every merge `sh tool/check.sh`: git checks only merges that make a commit of their own.
  A new computer or copy (`git clone`) needs `git config core.hooksPath .githooks` once, else nothing is checked before a commit there; the message at the start says so.
