# Principles of a good look

Read by `/solid:design` before the first drawing, and by the reviewer for a screen that has no approved drawing. The only place for these rules.
**The owner comes first:** their brand, example or wish always wins; the reason then stands in `DESIGN.md` under "From" ("from the owner's sign"), and the rule is settled. No extra questions about style because of this list.
**Nothing is added in silence:** a principle that needs behaviour the spec does not have (undo, a progress bar, a search) is one short question to the owner with your suggestion, never an extra part in the drawing.
(m) = `sh tool/photo.sh` measures it in the drawing, on a phone also with Android's real large text (150 %: 14 becomes 22, but 24 only 28).

## 1. What one sees
- **Grid of 8** (m): every margin, padding and gap is 8, 16, 24, 32 …; 4 and 12 only inside small parts. Below 4 only lines. Heights and icons follow the same steps (24, 48, 56).
- **Solid colours by role:** primary, secondary, accent, and the grounds; names say the role, never the colour. One colour, one meaning.
- **Meaning colours:** success, warning, error and information each have one colour, used for nothing else, and always with a word or sign.
- **Type in steps** (m): heading, subtitle, body, caption; at most 6 sizes, each at least a tenth larger than the one before. More weight comes before one more size.
- **Levels and depth:** the ground, what lies on it (card, field), what lies above all (sheet, dialog). Each level has one colour role and one way to stand out (colour, line or shadow), the same on every screen; what lies above dims what is below.
- **Empty space:** the most important thing has the most room around it. Try more space before you add a line or a box.
- **Close means related** (m: gaps that are nearly the same): the space between two groups is clearly larger than inside one, about double.
- **Alignment and balance** (m: edges that are nearly the same): few edges, and everything stands on one of them; numbers in a column end at the same edge; the words of a button without a frame end, or start, where the text above it does; no side is heavy without a reason.
- **One family of parts:** the same button, field, card and switch everywhere; corners, lines and shapes follow one rule (small parts smaller corners).
- **One family of icons:** one style, one line width, one size per place, one meaning each; an icon that is not known to everybody has a word beside it.
- **Contrast** (m): text 4.5:1, large text, icons and edges of fields 3:1, and the edges of buttons drawn as a line like those of fields.

## 2. How one uses it
- **One main button** (m): one thing per screen is filled with `primary`, the one most people come for. Everything else is quieter: a line, words only, an icon. The same action twice on a long page is one.
- **It looks like what it does:** what can be tapped looks so, what can't doesn't. A control stands next to what it changes, and its word says what happens.
- **Every action answers:** pressed at once, loading when it takes longer, then done or failed. A list that loads, is empty, or has no internet has its own state.
- **Prevent, then explain:** the right keyboard, a sensible value already there, a question only before something is lost for good. An error stands where it happened, says what is wrong and what to do next, and keeps what was typed.
- **Always a way out:** back, cancel and close on every sheet, dialog and long task; undo where the spec has it, rather than a question.
- **Seeing beats remembering** (m: the chosen one): show what was chosen, used last or entered before; the chosen one of several is seen at a glance, also while it is locked: its ground differs 3:1 from the others, or it has a sign of its own (a tick, a line, heavier words); a soft colour alone is not enough; no step asks for something the product knows.
- **Few at a time:** about five choices at most side by side; rare ones behind "More"; the fewest taps for what is done daily.
- **Within reach:** what is used most is large and, on a phone, in the lower half; what deletes does not stand next to it, and never looks like the "Cancel" beside it.
- **At home on each phone** (apps): back is the system's gesture and an arrow at the start of the bar; a switch for on and off, a tick for choosing several; on Android the confirming button of a dialog stands at its end, on an iPhone the one that deletes is red. Colours, shapes and type stay the owner's on both.

## 3. How it is arranged
- **Content first:** draw with the real content; the most important stands first and largest, whole in view at normal text size; nothing ends halfway behind a bar. Decoration that pushes it away goes.
- **Readable at a glance:** short headings, one thought per line, the word that matters at the start; long lists in groups.
- **The same place everywhere:** bar, title, back, main button and navigation never move from screen to screen; 3 to 5 places in the navigation, named in the words of the owner's users, and it shows where one is.
- **Every size:** small phone, large phone, tablet, computer. Wider means another arrangement (list and detail side by side), not stretched rows; a line of text has at most about 75 letters.

## 4. For everybody
- **WCAG 2.2 AA** is the measure. Nothing depends on colour alone, things to tap are at least 48 high with 8 between them (m: the height).
- **Words grow** (m): other languages and large text (200 %) need more room, in the drawing about a third. No fixed width or height around words; a row of buttons may break into two lines; the icon beside a word and the gap between two words grow too.
- **Read aloud:** every icon button, picture and field has a name in words, noted in `DESIGN.md` section 4 or 5; headings are headings; the order read is the order seen.
- **By keyboard** (websites, computers): everything is reached with Tab, in the order seen, and one sees where one is.
- **Easy to follow:** everyday words, one thing at a time, nothing that blinks or disappears before it is read; movement is short and can be switched off in the system.
- **Languages, right to left** (Arabic, Persian, Hebrew, Kurdish Sorani …): write `start` and `end` in the CSS, not left and right. Draw the main screen once more with `dir="rtl"` in its frame and **without an id** (it is only to look at). Arrows that mean forward or back turn round; numbers, clocks, logos and play signs don't.

## 5. So that it stays one look
- **One source:** every colour, size, space and type step is a named value in `DESIGN.md` and one CSS variable; no number twice, no loose number in a screen.
- **Names by purpose:** `surfaceCard`, `spaceGroup`, not `grey2` or `space13`.
- **Parts from parts:** what appears twice is a part in `DESIGN.md` section 4; larger parts are put together from smaller ones. A difference is a named variant (main, quiet, deleting), not a new part.
- **All states of a part:** normal, mouse over it, pressed, chosen by keyboard, not available, loading; those that fit it, the same way for all parts.
- **Look, behaviour and words apart:** a part takes its words and its action from outside, so it fits the next screen too. A new screen needs a new part or value → that is a decision of the design, shown to the owner.
