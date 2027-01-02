# The first sketch: did I understand you?

One page in the browser with the owner's own words and buttons that lead from screen to screen. It shows a misunderstanding while it still costs nothing. It is no design: nothing is checked against it, no code comes from it, it isn't saved in git.

**When:** what it is for, where people meet it and what version 1 must do are clear, and saved in `SPEC.md`. Once per product; `build/first.html` is there → don't make another.

1. Say in one line that you are drawing a first sketch. Read `${CLAUDE_PLUGIN_ROOT}/guides/first.html` and write `build/first.html` after it, in one go, with the Write tool, not by a command: keep its `<style>` as it is, replace every text and screen of the example.
   - `<body class="app">` or `class="website">`; both → what most people will use. `lang` is the owner's language, with `dir="rtl"` where it is written from the right; the word "Sketch" and the marks are in that language too.
   - **2 to 4 screens**, at most about 200 lines: the way through the most important thing version 1 does, from opening it to the result. Everything else of version 1 stays out or is one line.
   - **Their words** on the buttons and headings, their examples with real names, times and numbers. What they did not say, but you need → `class="mine" data-mark="my suggestion"` on exactly that text, also on an example you made up (a name, a time). A whole screen they didn't name → on its heading. A price, a legal text or personal data is never a suggestion: leave it out.
   - Each `href="#…"` names a `<section id="…">` that is there, and each screen can be reached and left again. Only the grey of the frame; no colours, pictures, scripts or addresses from the internet.
2. Open it: `start build/first.html` (Windows), `open build/first.html` (Mac), `xdg-open build/first.html` (Linux). It can't be opened (a computer far away) → send the file if you have a tool for it, otherwise say where it lies.
3. Ask, and nothing else in that message: "This is a first sketch, to see whether I understood you. Click through it. Colours come later. What is wrong or missing?"
4. The answer goes into `SPEC.md` first, by the rules you already follow: a new wish → version 1 or later? What they leave standing of your suggestions counts as assumed, not as said. Then correct the sketch **once**, name in one line what is different, and go on with the next question. Further wishes go only into `SPEC.md`.

**No screens** (only a server) → no page: show one question to it and its answer as text, with their own example, and ask the same.
