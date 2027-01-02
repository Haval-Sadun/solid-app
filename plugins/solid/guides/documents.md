# Taking over a project that has documents already

`SPEC.md`, `DESIGN.md` or `PLAN.md`, one by one:
- It has the form of this plugin (`Status:` in its first lines, F.. and BR.. numbers) → keep it: IDs, wording and approval stay. Read it against the code, and add only what the form needs and it lacks.
  Its build order uses other words than `todo`, `done` and `dropped` → don't rewrite its rows: change only its heading to "## Rows before the adoption", and write a new "## 7. Build order" under it, with one `done` row per finished feature and one `todo` row per open one; row numbers go on.
- It is something else → propose a new name for it (`git mv DESIGN.md docs/design-notes.md`, and links to it), and use it as a source. On the owner's yes.
- `CLAUDE.md` → stays word for word; add `kits/own/claude.md` of this plugin (its rules stand in `docs/solid.md`) (next to the folder `guides/` this file lies in) at its end and fill its last line. None → the same text under a heading with the name of the product.
  Git ignores it (`git check-ignore CLAUDE.md`) → add the text all the same, and tell the owner that other computers and people don't get it.
