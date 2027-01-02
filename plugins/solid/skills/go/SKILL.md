---
name: go
description: The one command to remember - starts something new, goes on where the product stands, or takes a wish or a fault
argument-hint: (empty = go on) | <your idea, a wish, or what is wrong>
disable-model-invocation: true
allowed-tools: Read(${CLAUDE_PLUGIN_ROOT}/**) Read(/${CLAUDE_PLUGIN_ROOT}/**) Bash(sh "${CLAUDE_PLUGIN_ROOT}/hooks/where.sh") Bash(sh tool/ci.sh last) Bash(sh "${CLAUDE_PLUGIN_ROOT}/templates.sh") Bash(sh "${CLAUDE_PLUGIN_ROOT}/setup.sh" --adopt) Skill(solid:design *)
---
Find out which step comes now and hand over to it. The owner typed: "$ARGUMENTS" ("go on" or nothing = nothing). It is always about the product: "remind me daily" is a wish for the app, not an alarm you set.

1. Run `sh "${CLAUDE_PLUGIN_ROOT}/hooks/where.sh"`, look at the names of the files here. `.github/workflows/check.yml` is there → also `sh tool/ci.sh last`; it says RED → `${CLAUDE_PLUGIN_ROOT}/guides/ci.md` first.
2. **Write one sentence to the owner, in the language they typed in (nothing typed: that of the documents, else English): what you understood and what you do now** ("I take this as a fault and repair it."). Always, before any file is read or changed for the step.
3. Hand over:

| where.sh | Nothing typed | Something typed |
|---|---|---|
| says nothing, no source code here | `new`: its first question is the idea | `new` with it as the idea |
| says nothing, source code here | say what taking over means: you write down what the product does today, it stays as it is. Ask once; only on a yes `adopt` | the same; the text is a wish for afterwards, say so |
| a document is not finished, or waits for a yes | the step it names | an answer or a wish for that step |
| another step | that step | see below |
| everything is built, nothing open to go live | "Tell me a wish or a fault." | see below |

**Typed, all documents approved:** something is wrong → `fix`. Only the look → `design`; a single colour or typing mistake → `fix`. Something new → `change`. All in order? → `check`. Unclear → one question.

**How:** `design`, `plan`, `build`, `fix`, `change`, `check` → start the skill `solid:<name>` with the owner's words. `new` and `adopt` can't be started: read `${CLAUDE_PLUGIN_ROOT}/skills/<name>/SKILL.md` and do all of it from its first step. Where that file says CLAUDE_PLUGIN_ROOT it means `${CLAUDE_PLUGIN_ROOT}`, where it says ARGUMENTS what the owner typed.
Run each script exactly as written, alone, without `cd`, else it is refused.
