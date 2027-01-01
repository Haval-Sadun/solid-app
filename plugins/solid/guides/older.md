# An older look: review it, then bring it up to the principles

For a product that is built already, made with `/solid:new` or taken over with `/solid:adopt`. Two parts; the owner can stop after the first. `look.md` (next to this file) holds the principles.
**What the product does stays as it is:** no screen, text, step or rule changes here. A principle that needs new behaviour (undo, an empty state that isn't there, a search) → a point for `/solid:change`, listed apart.
**The owner's brand stays:** logo, main colour, font and everything that `DESIGN.md` gives a reason for under "From" are not faults.

## 1. Review (changes nothing)
`git status` shows uncommitted files → settle these first. An area that `SPEC.md` calls "not recorded" → only its look is judged here; it is recorded before it is reworked.

**See the real screens**, each in its normal state, and those with a list, a form or an error also in that state; on a narrow and, for a website, on a wide page; in the second language if one is written right to left:
- There are pictures (`sh tool/look.sh s01 …`) → take these: design and product side by side in `build/look/`. And `sh tool/photo.sh preview` measures the approved drawing.
- No pictures (a project that was taken over) → start the product as `docs/own.md` says, with example data, and take the pictures yourself where you can: a website in the browser, an app on an emulator that is already installed. You can't → ask the owner for screenshots, screen by screen. They go into `build/design/now/`, which is never committed.
  Never real names, chats or numbers of people in a picture; the owner's own phone only when they say so.

**Count in the code**, in one search each: different colours, text sizes, corners and spaces; numbers that stand loose in a screen instead of the theme; parts that exist twice. This tells how far one change reaches.

**Go through `look.md` group by group** for every screen, and write down only what a user would notice or what makes every later change harder. Then show one list, at most 10 points, the worst for the people who use it first:

| # | Where | What one notices | Principle | How much work |
|---|---|---|---|---|
| 1 | S02, S05 | the price is hard to read: light grey on white, 2.9:1 | Contrast | small: one value in the theme |

"How much work" is one of: **small** (a value in one place), **medium** (one part, used on several screens), **large** (a screen is arranged anew). Say also what is good already and stays. Nothing worth changing → say so and end; never invent points to fill the list.
Ask which points they want: all small ones first is your usual suggestion. They only wanted the review → write the list as `FB-NN` rows (type: look) into the feedback log in `PLAN.md`, and end.

## 2. Rework, step by step
1. **Before and after:** write `design/older.html`: for the chosen points each screen concerned twice, left as it is now, right as it would be, with the real texts, and one line what changed. More than 3 screens → first the 2 that show most; the rest follows once the direction is right. Drawn as `skills/design/SKILL.md` step 3 says; look at it yourself first (`sh tool/photo.sh older`).
   Ask: "Left is now, right is new. Which of these do you want?" They may take some and leave others.
2. **The yes** → take it over into `design/preview.html` and `DESIGN.md` (new values, parts, version, "Changes": what and why), by steps 4 and 5 of the design skill. A project without a drawing: draw only the screens that change. Delete `design/older.html`. Approval as always: a clear yes to the drawing.
3. **Build order**, added to `PLAN.md` by the rules of `/solid:plan`, with the yes of the owner:
   - first a row "Look: values" (colours, sizes, font in the theme, nothing else): it does most and is safe;
   - then a row per part that changes, or per group of up to 3 screens that belong together; under "Covers" the screens (`S02, S05`), no features: they are built already;
   - a screen that no test protects gets its test **before** its look is touched: a row "Protect: tests for F..".
4. `/solid:build` builds them like any other row. What holds for each: the existing tests stay as they are and stay green, only a test of the look itself (a size, a colour, a picture) may change, and the report says which; each row is its own commit, so it can be taken back alone.

End as the design skill does, with `/clear` and then `/solid:plan <screen IDs>`.
