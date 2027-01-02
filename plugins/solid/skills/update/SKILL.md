---
name: update
description: Bring the newest starter kit (checks and conventions) into a project made with /solid:new or /solid:adopt
disable-model-invocation: true
---
1. `git status` must be clean → otherwise STOP: commit first, so that the update can be seen and undone.
2. Run `sh "${CLAUDE_PLUGIN_ROOT}/setup.sh" --update` in the project folder. It replaces the kit files of every part and keeps the project's own settings (`project_rules.*`).
3. Read `git diff`. Something the project had changed on purpose in a kit file is lost → show it and ask whether to put it back.
   `CLAUDE.md` lacks the line `@docs/solid.md` (a project from before 0.8) → its rules are old and never get newer. Show what you would do and ask: the sections that now stand in `docs/solid.md` ("Commands", "Source of truth", "Rules for AI", or the list under "Working with solid") go, that line comes in their place; the project's own lines, the reference feature and the domain words stay word for word.
   `.claude/settings.json` is there and lacks `deny` lines of `${CLAUDE_PLUGIN_ROOT}/settings-for-apps.json` (git commands that destroy work) → offer to add them.
4. Run `sh tool/check.sh`. New rules may find old mistakes: list them, and fix them only on the owner's yes. "The package … is in no accepted decision" → an old decision only lacks the exact name in backticks, or there never was one: show which, and add it with their yes. Never loosen a rule.
5. Show what changed in a few sentences and ask "Shall I save this?" Commit only on a clear yes.
