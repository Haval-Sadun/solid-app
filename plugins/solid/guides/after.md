# Trying a piece, and what follows a commit

## Trying it
Start it in the background with the command of `docs/<kit>.md` "Commands": a website in the browser, an app on the connected phone or an emulator that is already installed (none → say so, install nothing). Then say in one or two sentences what to tap.
Stop the program you started before you change a file, check or commit: it uses the same files.

## Saved
1. The commit was uploaded and `.github/workflows/check.yml` is there → GitHub tests it now (`ci.md` next to this file); nobody waits for that, `/solid:go` says how it ended.
   `git remote` is empty and PLAN.md has no line "Copy outside this computer" → once: `copy.md` (next to this file).
2. PLAN.md says that the product is online → this piece is only saved, not online yet. They want it online → first, if a piece that goes along has "(risky)" in its name, the security look (`security.md` next to this file); then "Every upload" in `kits/<kit>/go-live.md` of this plugin (a project taken over with `/solid:adopt`: the way `docs/own.md` names; it names none → ask the owner how they do it, and write it there).
3. Rows left → **every time a row was committed**, also one that was built in an earlier conversation, first show what there is now: the row has a screen and `build/look/app/` a picture of it → the picture of its normal state, light: send it if you have a tool for files, otherwise name it as a link; don't open it yourself. No picture → one sentence: what can be seen or done now.
   Then end with this, in the owner's language, as the last thing of the message: "✅ Piece <row number>, <what it is>, is finished and saved: <n> of <all> done. Now type `/clear`: it empties only this conversation, not your project, and saves a lot of tokens. Then type `/solid:go` for the next piece: <what it is>." (Count the rows of the build order in PLAN: `done`, and all that are not `dropped`.)
   Two or more rows are left and "Reference feature" is filled in → add one sentence: with `/solid:build all` the next pieces are built and saved one after the other, and you only ask when you need them.
   You cannot run `/clear` yourself. The owner says "go on" without it → do what they want, without asking again.
4. No row left → the go-live checklist in PLAN.md, with the owner, one step per message; `kits/<kit>/go-live.md` of this plugin says how. Several parts: all in one call, `sh tool/upload.sh <part> <part>`; it starts with the server.
