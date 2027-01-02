# An older look: review it, then bring it up to the principles

For a product that is built already, made with `/solid:new` or taken over with `/solid:adopt`. The order never changes: **1. list** what doesn't follow the principles, **2. sketches** with exactly these points put right, **3. the owner approves**, and only then it is built. `look.md` (next to this file) holds the principles.
**What the product does stays as it is:** no screen, text, step or rule changes here. A principle that needs new behaviour (undo, an empty state that isn't there, a search) → a point for `/solid:change`, listed apart.
**The owner's brand stays:** logo, main colour, font and everything that `DESIGN.md` gives a reason for under "From" are not faults.

## 1. Review (changes nothing)
`git status` shows uncommitted files → settle these first. An area that `SPEC.md` calls "not recorded" → only its look is judged here; it is recorded before it is reworked.

**Which screens exist** is what the code says, not the plan: a row that says `todo` can be built already. The two disagree → say so. List them all first (pages, dialogs, sheets, settings) and look at every one; what couldn't be reached is named in the review.
**See the real screens**, each in its normal state, and those with a list, a form or an error also in that state; the two most used ones also in **dark** (switched while the product runs, and after a fresh start) and with **large system text** (150 %): there most faults show; on a narrow and, for a website, on a wide page; in the second language if one is written right to left; and, in a product with several languages, once with the device in a language the product doesn't have: days, numbers and texts from a server then show whether two languages mix:
- There are pictures (`sh tool/look.sh s01 …`) → take these: design and product side by side in `build/look/`. In `build/look/app/` an app made with Flutter also has those with large text (`…_largeText.png`). And `sh tool/photo.sh preview` measures the approved drawing.
  Look at the normal state of every screen and its large-text picture, where there is one; measured numbers don't replace looking. "OPEN" only says that product and drawing differ: say what differs, and whether something is lost by it.
- The project has its own picture run (`docs/own.md`) → take that one, and keep its pictures from before aside. A page or dialog it leaves out gets its scene there first, or nobody looks at it.
- No pictures (a project that was taken over) → `older-phone.md` (next to this file): take them yourself, in the browser or on an emulator.
  You can't → ask the owner for screenshots, screen by screen. They go into `build/design/now/`, which is never committed.
  Dark or large text couldn't be looked at → say so in the review, never pass over it.
  Never real names, chats or numbers of people in a picture; the owner's own phone only when they say so.

**Look for little.** A picture costs by its width and height, not by its file: a phone page in full size as much as nine small ones. `<plugin>` is the folder above the one of this file.
1. `sh <plugin>/pictures/sheet.sh build/design/now/*.png` (or `build/look/app/*.png`) puts six pages on one picture. Go through every page on it: order, distances, what is cut, what touches, which colours and languages mix. That is enough for most faults.
2. Something is doubtful, small or faint → only that place in full size: `sh <plugin>/pictures/sheet.sh cut <picture> <left> <top> <width> <height>`. A whole page in full size only when the cut-out isn't enough. A sheet never proves that small text is readable or a thin line is there: cut it out, or measure.
3. What the sheet says was left out as unchanged was seen the last time; you don't know it any more (after `/clear`) → `sheet.sh all …`.
4. More than about 12 pages → a helper of its own looks at the sheets, if you can start one: give it `look.md`, the sheets and the questions below, and let it bring back only the list (page, place, what one notices). You check each point yourself on a cut-out. Otherwise every picture is paid for again with each later answer.

**Count in the code**, in one search each: different colours, text sizes, corners and spaces; numbers that stand loose in a screen instead of the theme; parts that exist twice; fixed heights around text (the usual cause of text that is cut when it is large); texts that stand in the code instead of the translations. This tells how far one change reaches. Lay every counted list beside its rule in `look.md` at once (text sizes: at most 6, each a tenth larger; spaces and heights: the grid; icons: one style, one meaning each): what breaks it is a point, even if no picture shows it.

**Go through `look.md` group by group** for every screen, and write down only what a user would notice or what makes every later change harder. **Ask of every picture:** is what people come for (the sum, the price, the next step, the last line of a short list) whole in view without scrolling, or cut off by the edge or a bar? Does anything touch, overlap or break inside a number or name? Only then may a screen count as good.
**Prove each point before it goes on the list:** look up its place in the code. It sits in a shared package or another project → the list says so: that needs a release of its own and reaches other products too. The picture and the code disagree ("never dark", but the dark colours are there) → find out when it happens, and write that. A colour or shape seems to mean nothing → read its name and the notes around it (a flag, a brand); still unsure → ask, never call it a fault.
Then show one list, the worst for the people who use it first. More than 10 points → the first 10 are put right now, and **every other one you saw stands below as "still open"**, one line each: a point you saw and don't name is a mistake of the review.

| # | Where | What one notices | Principle | How much work |
|---|---|---|---|---|
| 1 | S02, S05 | the price is hard to read: light grey on white, 2.9:1 | Contrast | small: one value in the theme |

"How much work" is one of: **small** (a value in one place), **medium** (one part, used on several screens), **large** (a screen is arranged anew). Say also what is good already and stays. Nothing worth changing → say so and end; never invent points to fill the list.
A new colour, size or state you choose is measured before it goes on the list as the answer: it has to keep the rule it is there for, not only look better.
Then go on by yourself with `older-sketches.md` (next to this file), without a question: the sketches show all points put right. A point that needs new behaviour is not drawn; it stands apart as a question. They said they only want the review → write the list as `FB-NN` rows (type: look) into the feedback log in `PLAN.md`, and end.
