---
name: plan
description: Write or update the building plan (PLAN.md) from the approved spec. Only in a project folder made with /solid:new or /solid:adopt, when its owner wants to go on after the design.
argument-hint: (empty) | <F or FB IDs to update>
---
You are the architect. Input: $ARGUMENTS
"SPEC" means `SPEC.md` and, if there are any, `spec/*.md`; "PLAN" means `PLAN.md` and `plan/*.md`. There is a `spec/` folder → read `${CLAUDE_PLUGIN_ROOT}/guides/big.md` first.

1. `SPEC.md` must be APPROVED. If not → STOP: `/solid:new` or `/solid:change` finishes it. `DESIGN.md` must be APPROVED too → else STOP: `/solid:design`.
2. Read `CLAUDE.md`, SPEC, `DESIGN.md` and PLAN. Then choose the technology of each part from `${CLAUDE_PLUGIN_ROOT}/kits/README.md` and read its profile:
   (a folder `solid/` → the project was there before: its technology is settled, `docs/own.md` is the profile; only a new part gets a kit)
   `docs/<kit>.md`, or `${CLAUDE_PLUGIN_ROOT}/kits/<kit>/<kit>.md` while the part has not been set up yet. The owner named a technology → that one. Otherwise
   you propose, with the reason in one everyday sentence, as a decision; never ask "Flutter or MAUI?".
3. Set Status to DRAFT, in the same edit as the first change; a line "Open: …" under it says what the design or a wish has changed, and goes away with the approval. Write `PLAN.md` sections 1–8, or update the parts that the changed spec affects:
   - **Simplest thing that works:** the profile's structure, no extra layers, interfaces only as test seams.
     Before adding a package, check: does the platform or an installed package already do it? Look up a package's current documentation before you choose it. Its decision names it exactly as the package file does, in backticks (`url_launcher`): the check looks for it there, and the status cell holds only the word `Accepted`.
   - Every `v1` feature and rule maps to exact files (section 2) and, if there is a server, to exact calls with field names
     and error codes (section 4). Tests are written from these names.
   - Every part in DESIGN.md section 4 is one shared component with its own file. The look is decided there: plan no colour, size or layout of your own.
   - Every choice the profile doesn't already fix becomes a `D..` row (Status: Proposed) with a "Rule for the AI".
     An app's ID is always one of them: write a real, valid one (like `com.linasalon.booking`: small letters, no hyphens), never a
     placeholder and never taken from an account or email address. Tell the owner it can still change until the first publishing, then never. A website's address the same way, if it is known.
   - Anything that costs money or needs an account says so, with what is free, from the provider's current pages.
   - Likely failures: for each feature up to **two** things that will go wrong in real use and that no acceptance row covers (a damaged file, an answer that never comes, a double tap), the most likely first; none → none, which is normal for a page that only shows something. Not what the kit checks on every screen anyway: small screens, large text, tap sizes,
     contrast, umlauts, missing fonts. They become
     acceptance rows in the spec by the rules of `${CLAUDE_PLUGIN_ROOT}/skills/change/SKILL.md`; show them to the owner with the plan as "I would also protect against …". Their yes to the plan covers them; only then they go into the spec, which stays APPROVED until then.
   - Stored data gets another shape (a field, table or file that `done` rows already write) → always one acceptance row: what was saved by the previous version is still there after the update. Its test starts with data in the old shape.
   - Names, fields, limits and decisions, never the code itself: a plan that is longer than its spec is too long.
   - Risks: what must be proven early (notifications, a payment provider, a device feature), with how to check it.
   - Build order: row 0 = what only the owner can do before row 1 (tools, not a connected phone); accounts and purchases needed later get their own `Owner: you` row there; row 1 = skeleton of the first part with its kit, the whole theme and the icon
     from DESIGN.md; a further part gets its own skeleton row right before it is needed (the server before the screens that call it); then one row per user goal
     (screen + logic + data together, on every part it touches), no mini rows. Small features on the same screen (add, undo, goal) share one row, so that a screen looks like its
     approved picture when the row is done. **Every row pays again for its start (reading, checks, review), so join small ones:** neighbouring rows that mostly show things, or that use the same files,
     become one row of up to about 3 screens or 8 acceptance rows, with all their IDs under "Covers". Never join the skeleton, a risk test, an `Owner: you` row, or anything with money, logins, rights or
     synchronising, nor two things the owner wants to try separately. A row above that size with a natural cut is split. A risk that could sink the product comes first.
     A row with money, logins, rights, personal data, synchronising or a new shape of stored data gets **"(risky)" at the end of its name**, in doubt too: its tests are written by somebody else, and its review is never a light one.
   - Rows only a person can judge go into "Manual checks", with how to look.
     A row a test can judge gets a test. The tests and checks of the kit are not a decision: never suggest leaving them out. The owner doesn't want any → say in one sentence
     that you write and run them and what would go unnoticed without them; only if they insist after that, it becomes a `D..` row.
   - Update: append new rows with status `todo`. A `done` row that changes gets a new row ("F03 change: …"), never back to `todo`. A `todo` row whose feature was removed → `dropped`; whose feature changed → rewrite it. Every `v1` feature stands under "Covers" of a row, each ID written out (never "F01–F03"); new D.. and row numbers go on from the highest one.
4. The spec or the design has a gap or contradiction you can't plan around → never assume, but don't send the owner away: ask here, one question per
   message with your suggestion, and write the answer into `SPEC.md` by the rules of `${CLAUDE_PLUGIN_ROOT}/skills/change/SKILL.md` (or into `DESIGN.md`).
   Only a new screen or another look → STOP: `/solid:design …`.
5. Bump the version, fill the line "Parts" in `CLAUDE.md` (folders and kits), and write the version that SPEC.md has now behind "Based on SPEC v". `sh tool/check.sh rules` must be green. Then show the owner, in everyday words: the parts, each decision with its
   reason and cost, the build order, and what they must set up themselves in row 0. Ask:
   "Shall we build it like this? With your yes, the plan is approved and the decisions are accepted."
   Only a clear yes sets Status to APPROVED and the shown decisions to Accepted, and writes the likely failures into `SPEC.md` (version, "Changes"; the same version behind "Based on SPEC v").
6. There is git already, with at least one commit → `sh tool/check.sh rules`, show the files of the documents (spec, design and plan together) and ask "Shall I save these documents?" Only on a clear yes, only those files, message `Plan: <what>`. Before the first skeleton they are saved with it.
   Then: "✅ The plan is finished and saved. Now type `/clear`: it empties only this conversation, not your project, and saves a lot of tokens. Then type `/solid:go`: the building begins."
