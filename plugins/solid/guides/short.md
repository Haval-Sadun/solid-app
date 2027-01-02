# The short way to a spec: about five questions, then a draft

For a small product. The owner sends at most about ten messages until the spec is approved.

**Ask these, one per message**, each with your suggestion and a short reason; skip what the idea already answers:
1. What is it for, who uses it, and what annoys them today? Say it back in your own words, in one sentence.
2. Where do they meet it: a website, an app on the phone, or both?
3. What must version 1 be able to do? Offer the 3 to 6 things you would put in, and 2 or 3 you would leave for later.
   Then, before question 4, the first sketch: `${CLAUDE_PLUGIN_ROOT}/guides/first.md`.
4. The rules with their real numbers, as one example: "Show me one normal day, with real names, times or prices."
5. What must never happen, or what goes wrong today?

Money, legal duties, personal data, logins or data shared between people come up → each gets a question of its own, on top of the five. Never assume one of these; what they don't know yet goes under "To be answered before going live".

**Then write the whole `SPEC.md`**, every section and the checklist, and decide the rest yourself, the simplest thing that fits what they said. **Everything they did not say is marked**: `(assumed)` at the end of the row, rule or line, and once in the list "Assumptions" in section 9.
The `solid:reader` agent checks it once, as in "The end" of `skills/new/SKILL.md`; what it finds and the owner has not answered becomes an assumption, or one more question if it is about one of the five topics above.

**Show** the page of "The end" with the assumptions as a numbered list, those with the biggest effect first. Say: "Tell me the numbers that are wrong, in one message." Correct them and show only what changed. Then the question for approval.
A yes accepts the assumptions: take the marks `(assumed)` out of the rows and delete the line `Way: short`, in the same edit that sets APPROVED; the list in section 9 stays.
More than about 12 assumptions change, or the owner starts to tell much more → offer the thorough way from here on.
