# An older look, part 3: building it

For every row of the build order that starts with "Look:". `look.md` holds the principles; `<plugin>` is the folder above the one of this file.

## Every such row
The existing tests stay as they are and stay green, only a test of the look itself (a size, a colour, a picture) may change, and the report says which; each row is its own commit, so it can be taken back alone.
Before the first change of a row: one sentence what the owner will **see** afterwards. Hardly anything → say that, and ask whether it is worth it.
All points of a row are written first, then tested: only the tests and pages it touches, one heavy run at a time; every page and the whole check once at the end. A value in the theme reaches places you didn't mean: look at every kind of part that uses it (top bar, fields, rows, buttons, loading), and whether "Cancel" and the main button are still in view. A check that breaks off with an error of its own has found nothing yet: repair it, then read it.

## The last one, "Look: final check"
**One real look at the product**, never only at numbers and drawings: every changed page in light, dark and with large text, on sheets (`phone.sh` or `build/look/app/`). A drawing is no proof: the real font, the real large text and a full list show what it can't.
Then go through `look.md` once more, **every principle**, for the product as it is now, and show the owner this table; nothing is "met" by feeling, the last column says what shows it, and no principle is left out of the table. Pictures don't show everything: read the code for what happens after each tap (waiting, done, failed with what to do next), for the keyboard, the way out, and a wide window.

| Principle | Now | Seen by |
|---|---|---|
| Contrast | met | measured in every page test, light and dark |
| Within reach | not met: "Delete" is beside "Save" on S04 | picture |
| At home on each phone | not checked: no iPhone here | – |

Everything that is met may share one line. "Not met" and "not checked" are work, not a report: put them right and check them **before** you show the table, without asking "shall I do the rest?"; the owner's yes was for all of it. What stays needs a reason only they can settle (a device that is not here, a change of the spec), and a line in the feedback log; "not checked" → a line under "Manual checks" in `PLAN.md`. Before that nobody says the look meets the principles.
