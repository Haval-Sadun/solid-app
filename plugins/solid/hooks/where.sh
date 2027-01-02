#!/bin/sh
# Runs at every start of Claude Code, in every folder: silent unless the folder is a product made with /solid:new or /solid:adopt. Only reads; starts nothing from the project.
cd "${1:-.}" 2>/dev/null || exit 0
status() { sed -n '1,6s/.*Status: \([A-Z]*\).*/\1/p' "$1" 2>/dev/null | head -1; }
if [ -z "$(status SPEC.md)" ] || { [ ! -f design/base.css ] && [ ! -f solid/kit.sh ]; }; then exit 0; fi
row=
if [ "$(status SPEC.md)" != APPROVED ] && [ "$(status PLAN.md)" = APPROVED ]; then fact='A change of the spec waits for a yes.'; next=/solid:change
elif [ "$(status SPEC.md)" != APPROVED ]; then fact='The spec is not finished.'; next=/solid:new
elif [ "$(status DESIGN.md)" != APPROVED ]; then fact='The spec is approved, the design is not finished.'; next=/solid:design
elif [ "$(status PLAN.md)" != APPROVED ]; then fact='Spec and design are approved, the plan is not finished.'; next=/solid:plan
elif planned=$(sed -n '1,6s/.*Based on SPEC v\([0-9.]*[0-9]\).*/\1/p' PLAN.md | head -1); spec=$(sed -n '1,6s/.*Version: \([0-9.]*[0-9]\).*/\1/p' SPEC.md | head -1); [ -n "$planned" ] && [ -n "$spec" ] && [ "$planned" != "$spec" ]; then
  fact="The spec was changed (v$spec), the plan still belongs to v$planned."; next=/solid:plan
else
  files=PLAN.md; for file in plan/*.md; do if [ -f "$file" ]; then files="$files $file"; fi; done
  # The first todo row whose rows under "Depends on" are done or dropped.
  row=$(awk -F'|' '/^## / { on = /Build order/ } on && /^\| *[0-9]+ *\|/ { n = $2 + 0; order[++count] = n; name[n] = $3; needs[n] = $(NF - 2); state[n] = $(NF - 1) }
    END { for (i = 1; i <= count; i++) { n = order[i]; if (state[n] !~ /todo/) continue; left++; free = 1; text = needs[n]
        while (match(text, /[0-9]+/)) { d = substr(text, RSTART, RLENGTH) + 0; text = substr(text, RSTART + RLENGTH); if (d in state && state[d] !~ /done|dropped/) free = 0 }
        if (free && first == "") { first = n; what = name[n] } }
      if (first != "") { gsub(/[*`"\\]|^ +| +$/, "", what); if (length(what) > 90) { what = substr(what, 1, 90); sub(/ [^ ]*$/, " …", what) } print first ", " what " (" left " left)" } else if (left) print "blocked" }' $files | tr -d '\r\000-\011\013-\037')
  if [ -z "$row" ]; then fact='Every row of the plan is built. What is left: the go-live checklist in PLAN.md.'; next=/solid:build
  elif [ "$row" = blocked ]; then fact='The rows that are left wait for each other or for something dropped: look at "Depends on" in PLAN.md.'; next=/solid:plan
  else fact="Spec, design and plan are approved. Next row of the plan: $row."; next=/solid:build; fi
fi
if [ -f solid/kit.sh ]; then # taken over with /solid:adopt, which writes all three documents and has them approved together
  if [ $next = /solid:new ] || { [ "$(status DESIGN.md)" != APPROVED ] && [ "$(status PLAN.md)" != APPROVED ]; }; then next=/solid:adopt; elif [ -z "$row" ] && [ $next = /solid:build ]; then fact='Everything in the plan is built. Write your wish, or what is wrong, behind the command.'; next='/solid:change <your wish> or /solid:fix <what is wrong>'; fi
fi
# Older checks, or an older plugin than the one the project was last brought up to date with.
if [ -f tool/kit.sum ]; then # before the first part is set up there is nothing to update
  here=$(tr -d '\r' 2>/dev/null < tool/version); now=$(sed -n 's/.*"version": "\(.*\)".*/\1/p' "$(dirname "$0")/../.claude-plugin/plugin.json")
  case $(echo "${here:-0} $now" | awk '{ split($1, a, "."); split($2, b, "."); for (i = 1; i <= 3; i++) if (a[i] + 0 != b[i] + 0) { print (a[i] + 0 < b[i] + 0 ? "project" : "plugin"); exit } }') in
    project) fact="$fact The checks are older than the plugin ($now): /solid:update brings the new ones." ;;
    plugin) fact="$fact The plugin on this computer is older ($now) than the project's checks ($here): update the plugin." ;;
  esac
fi
# A fresh copy of the project (git clone) doesn't use its checks before a commit until git is told to.
if grep -qE '^(exec )?sh tool/check\.sh \$' .githooks/pre-commit 2>/dev/null && [ ! -f .git/hooks/pre-commit ] && [ -d .git ] && [ -z "$(git config core.hooksPath)" ]; then fact="$fact The check before each commit is switched off on this computer: git config core.hooksPath .githooks switches it on."; fi
changed=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
if [ "$changed" != 0 ]; then fact="$fact Files not committed yet: $changed."; fi
fact=$(printf %s "$fact" | tr '\n' ' ' | sed 's/\\/\\\\/g; s/"/\\"/g')
# The owner needs one command, Claude the exact step.
printf '{"systemMessage":"solid: %s → /solid:go","hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"Product made with the solid plugin. %s The step that comes next is %s. The owner only types /solid:go for it."}}\n' "$fact" "$fact" "$next"
