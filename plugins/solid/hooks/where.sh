#!/bin/sh
# Runs at every start of Claude Code, in every folder: silent unless the folder is a product made with /solid:new or /solid:adopt. Only reads; starts nothing from the project.
cd "${1:-.}" 2>/dev/null || exit 0
status() { sed -n '1,6s/.*Status: \([A-Z]*\).*/\1/p' "$1" 2>/dev/null | head -1; }
# Text that was typed by hand, fit for one short line of JSON: no quotes, backslashes or control signs, at most 90 letters, cut between two words.
short() { tr -d '\r\000-\010\013-\037' | awk 'NR == 1 { gsub(/["\\*`]/, ""); gsub(/^[ \t]+|[ \t]+$/, ""); if (length($0) > 90) { $0 = substr($0, 1, 90); if (!sub(/ [^ ]*$/, " …")) $0 = "" } print }'; }
if [ -z "$(status SPEC.md)" ] || { [ ! -f design/base.css ] && [ ! -f solid/kit.sh ]; }; then exit 0; fi
row=; owner=; extra=; count=
if [ "$(status SPEC.md)" != APPROVED ] && [ "$(status PLAN.md)" = APPROVED ]; then fact='A change of the spec waits for a yes.'; next=/solid:change
elif [ "$(status SPEC.md)" != APPROVED ]; then fact='The spec is not finished.'; next=/solid:new
elif [ "$(status DESIGN.md)" != APPROVED ]; then fact='The spec is approved, the design is not finished.'; next=/solid:design
elif [ "$(status PLAN.md)" != APPROVED ]; then fact='Spec and design are approved, the plan is not finished.'; next=/solid:plan
elif planned=$(sed -n '1,6s/.*Based on SPEC v\([0-9.]*[0-9]\).*/\1/p' PLAN.md | head -1); spec=$(sed -n '1,6s/.*Version: \([0-9.]*[0-9]\).*/\1/p' SPEC.md | head -1); [ -n "$planned" ] && [ -n "$spec" ] && [ "$planned" != "$spec" ]; then
  fact="The spec was changed (v$spec), the plan still belongs to v$planned."; next=/solid:plan
else
  files=PLAN.md; for file in plan/*.md; do if [ -f "$file" ]; then files="$files $file"; fi; done
  # <done>|<all but the dropped>|<left>|<the first todo row whose rows under "Depends on" are done or dropped>|<its name>
  row=$(awk -F'|' '/^## / { on = /Build order/ } on && /^\| *[0-9]+ *\|/ { n = $2 + 0; if (!(n in state)) order[++count] = n; name[n] = $3; needs[n] = $(NF - 2); state[n] = $(NF - 1) }
    END { for (i = 1; i <= count; i++) { n = order[i]; if (state[n] !~ /dropped/) all++; if (state[n] ~ /done/) done++; if (state[n] !~ /todo/) continue; left++; free = 1; text = needs[n]
        while (match(text, /[0-9]+/)) { d = substr(text, RSTART, RLENGTH) + 0; text = substr(text, RSTART + RLENGTH); if (d in state && state[d] !~ /done|dropped/) free = 0 }
        if (free && first == "") { first = n; what = name[n] } }
      print done + 0 "|" all + 0 "|" left + 0 "|" first "|" what }' $files)
  count="$(echo "$row" | awk -F'|' '{ print $1 " of " $2 }') done."; left=$(echo "$row" | cut -d'|' -f3); first=$(echo "$row" | cut -d'|' -f4); what=$(echo "$row" | cut -d'|' -f5 | short)
  if [ "$left" = 0 ]; then row=; elif [ -z "$first" ]; then row=blocked; else row="$first, $what ($left left)"; owner="Next: $what."; fi
  if [ -z "$row" ] && awk '/^## / { on = /Go-live/ } on && /^- \[ \]/ { open = 1 } on && /^- \[[xX]\]/ { done = 1 } END { exit open || !done }' PLAN.md; then fact='Everything is built and the go-live list is done.'; next='guides/launched.md of the plugin'
  elif [ -z "$row" ]; then fact='Every row of the plan is built. What is left: the go-live checklist in PLAN.md.'; next=/solid:build
  elif [ "$row" = blocked ]; then fact='The rows that are left wait for each other or for something dropped: look at "Depends on" in PLAN.md.'; next=/solid:plan
  else fact="Spec, design and plan are approved. Next row of the plan: $row."; next=/solid:build; fi
fi
if [ -f solid/kit.sh ]; then # taken over with /solid:adopt, which writes all three documents and has them approved together
  if [ "$next" = /solid:new ] || { [ "$(status DESIGN.md)" != APPROVED ] && [ "$(status PLAN.md)" != APPROVED ]; }; then next=/solid:adopt; elif [ -z "$row" ] && [ "$next" = /solid:build ]; then fact='Everything in the plan is built. Write your wish, or what is wrong, behind the command.'; next='/solid:change <your wish> or /solid:fix <what is wrong>'; fi
fi
# A server gets security updates only by an upload.
online=$(sed -n 's/^- `\(.*\)` online: .*, \([0-9]*\)-\([0-9]*\)-\([0-9]*\)$/\1 \2 \3 \4/p' PLAN.md 2>/dev/null | while read -r part year month day; do if grep -q '^# kit=django' "$part/kit.sh" 2>/dev/null && [ "$(date "+%Y %m %d" | awk -v y="$year" -v m="$month" -v d="$day" '{ print int(($1 - y) * 365.25 + ($2 - m) * 30.44 + $3 - d) }')" -gt 35 ]; then echo "$part"; fi; done)
if [ -n "$online" ]; then extra="$extra The server ($online) got no update for over a month: go-live.md of its kit, Updates."; fi
# Older checks, or an older plugin than the one the project was last brought up to date with.
if [ -f tool/kit.sum ]; then # before the first part is set up there is nothing to update
  here=$(tr -d '\r' 2>/dev/null < tool/version); now=$(sed -n 's/.*"version": "\(.*\)".*/\1/p' "$(dirname "$0")/../.claude-plugin/plugin.json")
  case $(echo "${here:-0} $now" | awk '{ split($1, a, "."); split($2, b, "."); for (i = 1; i <= 3; i++) if (a[i] + 0 != b[i] + 0) { print (a[i] + 0 < b[i] + 0 ? "project" : "plugin"); exit } }') in
    project) extra="$extra The checks are older than the plugin ($now): /solid:update brings the new ones." ;;
    plugin) extra="$extra The plugin on this computer is older ($now) than the project's checks ($here): update the plugin." ;;
  esac
fi
# A fresh copy of the project (git clone) doesn't use its checks before a commit until git is told to.
if grep -qE '^(exec )?sh tool/check\.sh \$' .githooks/pre-commit 2>/dev/null && [ ! -f .git/hooks/pre-commit ] && [ -d .git ] && [ -z "$(git config core.hooksPath)" ]; then extra="$extra The check before each commit is switched off on this computer: git config core.hooksPath .githooks switches it on."; fi
changed=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
slip=; if [ "$changed" != 0 ]; then extra="$extra Files not committed yet: $changed."; if [ -f build/job.txt ]; then slip=' sh tool/job.sh show names what was proven for them.'; fi; fi
# The last commit: how many days ago, and what it was, without the IDs around it.
saved=$(git -c i18n.logOutputEncoding=UTF-8 log -1 --format='%ct %s' -- . 2>/dev/null)
if [ -n "$saved" ]; then
  day=$(echo "${saved%% *} $(date '+%s %z')" | awk '{ zone = substr($3, 1, 1) (substr($3, 2, 2) * 3600 + substr($3, 4, 2) * 60); days = int(($2 + zone) / 86400) - int(($1 + zone) / 86400); print (days < 1 ? "today" : days == 1 ? "yesterday" : days " days ago") }')
  saved="Last saved $day: $(printf '%s\n' "${saved#* }" | sed -E 's/^(F[0-9]+[^:]*|FB-[0-9]+|[A-Z][a-z]+): +//; s/ +\(([A-Z]+-?[0-9]+[^)]*|polish)\)$//' | short). "
fi
json() { printf %s "$1" | tr '\n' ' ' | sed 's/\\/\\\\/g; s/"/\\"/g'; }
owner=$(json "$saved${count:+$count }${owner:-$fact}$extra"); fact=$(json "$fact${count:+ $count}$extra$slip")
# The owner needs one command, Claude the exact step.
printf '{"systemMessage":"solid: %s Type /solid:go.","hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"Product made with the solid plugin. %s The step that comes next is %s. The owner only types /solid:go for it."}}\n' "$owner" "$fact" "$next"
