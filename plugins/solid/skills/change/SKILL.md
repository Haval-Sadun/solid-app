---
name: change
description: Add or change a wish, answer an open point, or log feedback for a product made with /solid:new or /solid:adopt. Only in a project folder made with /solid:new or /solid:adopt, when its owner wants something new or different.
argument-hint: <new wish, answer or feedback> | FB-NN <answer>
---
Input: $ARGUMENTS

You write only `SPEC.md` and the feedback log in `PLAN.md`. Never code, never the rest of the plan. No `SPEC.md` → stop: `/solid:new`.
The wish touches an area that `SPEC.md` calls "not recorded" → stop: `/solid:adopt <area>` first.
A `spec/` folder exists, or the project has outgrown one file (about 12 features, several areas, or releases) → read `${CLAUDE_PLUGIN_ROOT}/guides/big.md`: it says where things go and how to split.

1. **Sort** each point, using the words of the spec:
   - **bug** (a built row is broken) or **polish** (text, spacing, colour) → log it, no spec change
   - **look** (another style, colour or layout than the approved design) → log it, no spec change
   - **covered** (already in the spec) → name the ID that describes it
   - **unclear** (the spec is silent) or **new wish** (new behaviour) → go on with step 3
   Several points, or feedback from other people: log each in their own words, show your sorting, and let the owner decide.
2. **Log** it as an `FB-NN` row in `PLAN.md`, if there is a `PLAN.md` with a feedback log.
3. **Interview about this point only:** one question (one decision) per message, with your suggested answer and a short reason, in
   everyday words, until nothing is open. What an earlier decision settles, don't ask. Suggest "later" for anything the wish does not need.
   Never ask about technology. Never decide money, legal duties or personal data yourself.
4. **Write** it into the spec: features with Given/When/Then rows (at least one failure row, real values), rules, data, screens.
   Take nothing away silently: a removed row stays, marked `(removed in v…)`. Bump the version and add a row to "Changes".
   The sentence or the domain words in `CLAUDE.md` no longer fit → change them too.
5. **Show the effect:** what changes for users, and which rows already built are affected. Set Status to DRAFT and ask:
   "Is this right? With your yes, the spec is approved." Only a clear yes sets it to APPROVED.

End with the next step: `/solid:fix FB-NN` for a bug or polish, `/solid:design …` for a changed look, or a new or changed screen; otherwise `/solid:plan`.
