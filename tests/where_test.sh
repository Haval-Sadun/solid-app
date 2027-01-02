#!/bin/sh
# The message at the start of every conversation, hooks/where.sh, in every state of a product: sh tests/where_test.sh
plugin=$(cd "$(dirname "$0")/../plugins/solid" && pwd)
failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
# The owner hears one command, Claude the exact step, in every state.
stage=$(mktemp -d); mkdir "$stage/design"; touch "$stage/design/base.css"
stand() { # <SPEC> <DESIGN> <PLAN> <version in the plan> <status of the two rows> <step>
  printf '# X\nVersion: 0.2 · Status: %s\n' "$1" > "$stage/SPEC.md"; printf '# X\nVersion: 0.1 · Status: %s\n' "$2" > "$stage/DESIGN.md"
  printf '# X\nVersion: 0.1 · Status: %s · Based on SPEC v%s\n## 7. Build order\n| 1 | One | F01 | x | 0 | %s |\n| 2 | Two | F02 | x | %s | %s |\n' "$3" "$4" "${5% *}" "${7:-1}" "${5#* }" > "$stage/PLAN.md"
  said=$(sh "$plugin/hooks/where.sh" "$stage" | sed 's/\\"//g'); owner=$(echo "$said" | sed 's/.*"systemMessage":"\([^"]*\)".*/\1/')
  ok "$1 $2 $3 v$4, $5: $6" "$(echo "$owner" | grep -c ' Type /solid:go\.$') $(echo "$owner" | grep -o '/solid:[a-z]*' | sort -u | tr '\n' ' ')$(echo "$said" | grep -cF "comes next is $6. The owner only types /solid:go")" '1 /solid:go 1'; }
stand DRAFT DRAFT DRAFT 0.2 'todo todo' /solid:new
stand DRAFT APPROVED APPROVED 0.2 'todo todo' /solid:change
stand APPROVED DRAFT DRAFT 0.2 'todo todo' /solid:design
stand APPROVED DRAFT APPROVED 0.1 'done todo' /solid:design
stand APPROVED APPROVED DRAFT 0.2 'todo todo' /solid:plan
stand APPROVED APPROVED APPROVED 0.1 'done todo' /solid:plan
stand APPROVED APPROVED APPROVED 0.2 'done todo' /solid:build
stand APPROVED APPROVED APPROVED 0.2 'done todo' /solid:plan 2
stand APPROVED APPROVED APPROVED 0.2 'done done' /solid:build
mkdir "$stage/solid"; touch "$stage/solid/kit.sh" # the same for a project that was taken over
stand DRAFT DRAFT DRAFT 0.2 'todo todo' /solid:adopt
stand APPROVED DRAFT DRAFT 0.2 'todo todo' /solid:adopt
stand DRAFT APPROVED APPROVED 0.2 'done done' /solid:change
stand APPROVED DRAFT APPROVED 0.2 'done done' /solid:design
stand APPROVED APPROVED DRAFT 0.2 'done done' /solid:plan
stand APPROVED APPROVED APPROVED 0.2 'done todo' /solid:build
stand APPROVED APPROVED APPROVED 0.2 'done done' '/solid:change <your wish> or /solid:fix <what is wrong>'
rm -r "$stage/solid"
# Progress and welcome back
valid() { if command -v node > /dev/null; then node -e 'JSON.parse(require("fs").readFileSync(0))' && echo json; elif command -v python3 > /dev/null; then python3 -c 'import json,sys; json.loads(sys.stdin.buffer.read().decode("utf-8"))' && echo json; else echo 'no tool to read JSON'; fi; }
hear() { said=$(sh "$plugin/hooks/where.sh" "$stage"); printf '%s\n' "$said" | sed 's/.*"systemMessage":"solid: \(.*\) Type \/solid:go\.",.*/\1/'; }
plan() { printf '# X\nVersion: 0.1 · Status: APPROVED · Based on SPEC v0.2\n## 7. Build order\n'; cat; }
printf '# X\nVersion: 0.2 · Status: APPROVED\n' | tee "$stage/SPEC.md" > "$stage/DESIGN.md"
plan > "$stage/PLAN.md" <<'P'
| 1 | Setup | n/a | x | n/a | done |
| 2 | **The list** | F01 | x | 1 | done |
| 3 | Old idea | F02 | x | 1 | dropped |
| 4 | The "reminder" | F03 | x | 2, 3 | todo |
| 5 | Büro | F04 | x | 4 | todo |
P
ok 'no git, no commit: nothing about saving; dropped rows do not count' "$(hear)" '2 of 4 done. Next: The reminder.'
mkdir "$stage/plan"; printf '## Build order\n| 6 | Rooms | F05 | x | n/a | done |\n| 7 | Keys | F06 | x | 6 | dropped |\n| 8 | Bill | F07 | x | 6 | todo |\n' > "$stage/plan/rooms.md"
ok 'a plan in several files' "$(hear)" '3 of 6 done. Next: The reminder.'; rm -r "$stage/plan"
repo() { git -C "$stage" -c user.name=a -c user.email=a@example.com -c core.autocrlf=false "$@"; }
repo init -q .; ok 'git, but no commit yet' "$(hear)" '2 of 4 done. Next: The reminder. Files not committed yet: 4.'
slip() { hear > /dev/null; printf '%s' "$said" | sed 's/.*additionalContext//' | grep -c 'job.sh show'; }
mkdir "$stage/build"; echo x > "$stage/build/job.txt"; one=$(slip); rm -r "$stage/build"; ok 'open files with a job slip: Claude hears of it, the owner does not' "$one $(slip) $(hear | grep -c 'job.sh')" '1 0 0'
commit() { echo "$2" >> "$stage/notes"; ago=$(($(date +%s) - $1 * 86400)); repo add -A; GIT_AUTHOR_DATE="$ago +0000" GIT_COMMITTER_DATE="$ago +0000" repo commit -q -m "$2"; }
commit 12 'F01: the list of bookings (BR02, BR03)'; ok 'twelve days later' "$(hear)" 'Last saved 12 days ago: the list of bookings. 2 of 4 done. Next: The reminder.'
commit 1 'FB-03: a wrong price (polish)'; ok 'yesterday' "$(hear)" 'Last saved yesterday: a wrong price. 2 of 4 done. Next: The reminder.'
commit 0 'F03: "Büro" \ C:\neu für Ärzte & 100 % {x}'; ok 'quotes, backslashes, umlauts' "$(hear)" 'Last saved today: Büro  C:neu für Ärzte & 100 % {x}. 2 of 4 done. Next: The reminder.'
ok 'and it is valid JSON' "$(printf '%s' "$said" | valid)" json
commit 0 "Plan: $(printf 'größer %.0s' 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20)"; line=$(hear); ok 'a long text is cut between two words' "$(echo "$line" | grep -cE 'today: (größer )+…\. 2 of') $(printf '%s' "$said" | valid)" '1 json'
commit 0 "Plan: $(printf 'ä%.0s' 1 2 3 4 5 6 7 8 9 10)$(printf 'ö%.0s' $(seq 1 100))"; hear > /dev/null; ok 'a long word is never cut in the middle of a letter' "$(printf '%s' "$said" | valid)" json
sed -i.old 's/| todo |/| done |/' "$stage/PLAN.md"; rm "$stage/PLAN.md.old"; printf '\n## 9. Go-live checklist\n- [x] one\n- [ ] two\n' >> "$stage/PLAN.md"; ok 'all built' "$(hear | grep -c ' 4 of 4 done\. Every row of the plan is built')" 1
sed -i.old 's/\[ \]/[x]/' "$stage/PLAN.md"; rm "$stage/PLAN.md.old"; hear > /dev/null; ok 'and everything ticked: after the launch' "$(echo "$said" | grep -c 'go-live list is done.*launched.md')" 1
mkdir "$stage/backend"; echo '# kit=django: x' > "$stage/backend/kit.sh"
age() { printf '\n- `backend` online: v1.0.0 (abc), %s\n' "$1" >> "$stage/PLAN.md"; hear > /dev/null; echo "$said" | grep -c 'got no update for over a month'; }
ok 'a server without an update for long: said, not after a fresh one' "$(age 2026-01-31) $(sed -i.old '/online: v1/d' "$stage/PLAN.md"; rm "$stage/PLAN.md.old"; age "$(date +%Y-%m-%d)")" '1 0'
once=$(date +%s); hear > /dev/null; ok 'quick: far below the 10 seconds of the hook' "$([ $(($(date +%s) - once)) -le 4 ] && echo yes)" yes
rm -rf "$stage"
exit $failed
