# A small wish: one message, one yes, then it is built

`git status` shows uncommitted files, a `done` row was never committed, or `tool/kit.sum` is there but `tool/version` is not → settle that first (save it, go on with it, or `/solid:update`): two pieces of work never share one commit.

Read what it touches first: its rows in `SPEC.md`, its screen in `DESIGN.md`, the code. Change nothing yet, not even a document. Then send **one** message with everything in it, short:

1. **In your own words:** what they want and which problem is behind it, one or two sentences.
2. **What it will do:** the new or changed rows `Given | When | Then`, word for word as they will stand in `SPEC.md`, with real values, and at least one for when it goes wrong or there is nothing to show.
3. **How it looks:** where it stands on the screen, its exact text in every language the product has, and which part of `DESIGN.md` it uses ("like the line below the result").
4. **What I decided for you:** every choice the owner did not make, one line each. Nothing was decided → leave it out.
5. **What it touches:** features that are built and change with it, or "nothing else".

End with: "Shall I build it like this? Your yes covers the spec, the look and this step of the plan." Use the question dialog (AskUserQuestion) if you have it: "Build it", "Change something".

- **A real question** that only the owner can answer, without a sensible suggestion → it is no small wish: `skills/change/SKILL.md`, step 3.
- **They change something** → correct the message and ask once more. A second round of changes → the normal way.
- **A clear yes** → write exactly what you showed, in one message: the rows in `SPEC.md` (version, "Changes"), the line in `DESIGN.md` if it has one, the drawing in `design/preview*.html` if there is one, an `FB-NN` row in the log, a `todo` row at the end of the build order in `PLAN.md` (version, "Based on SPEC v").
  All three stay APPROVED: the owner has seen every word. Anything they have not seen → show it first.
  Then go on at once with `skills/build/SKILL.md` of this plugin (next to the folder `guides/` this file lies in) for this row, from step 2, with `sh tool/row.sh <row> small`: tests first, check, review, "Shall I save this piece?".
- **It turns out bigger while you build** (a package, a stored field, another screen, a choice nobody made) → stop, say what was found, and go the normal way: `/solid:change`.
