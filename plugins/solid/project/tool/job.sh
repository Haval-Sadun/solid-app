#!/bin/sh
# The job slip, build/job.txt: what was really done for the piece that is open, one line per event. The scripts write it themselves, so no step can be claimed.
# It explains, it never decides: git and the documents win, and every fault in here is silent.
# sh tool/job.sh start <tiny|small|piece> "<name>"   a fault or wish begins (a row of the plan: row.sh does it)
# sh tool/job.sh attempt "<what was taken for granted, what came out>"   after each attempt that did not help
# sh tool/job.sh verdict <PASS|FAIL> <who>   what the reviewer said
# sh tool/job.sh show    the next step, the attempts, what proof is missing
# sh tool/job.sh more    the time is over, and the owner wants to go on
# For the other scripts: note <tests|check|review|same> <text>, over, usual
exec 2>/dev/null
cd "$(dirname "$0")/.." || exit 0
. tool/state.sh || exit 0
slip=build/job.txt; times=build/times.txt; now=${JOB_NOW:-$(date +%s)}
clean() { printf %s "$1" | tr '|\r\n\t' '    ' | cut -c1-200; }
line() { printf '%s|%s|%s|%s\n' "$now" "$1" "$(clean "$2")" "$3" >> "$slip"; }
whole() { head -1 "$slip" | grep -qE '^[0-9]+\|start (tiny|small|piece)\|[^|]*\|[0-9a-f]*$'; }
began() { head -1 "$slip" | cut -d'|' -f1; }
kind() { head -1 "$slip" | sed 's/^[0-9]*|start \([a-z]*\)|.*/\1/'; }
name() { head -1 "$slip" | cut -d'|' -f3; }
code() { git status --porcelain | grep -vE '^...?"?((SPEC|DESIGN|PLAN|CLAUDE)\.md|(design|spec|plan)/)'; } # what is open besides the documents
usual() { # <kind>: the middle one of the last five; fewer than two say nothing, over three hours was an interruption
  awk -F'|' -v kind="$1" '$1 == kind && $2 ~ /^[0-9]+$/ && $2 <= 180 { all[++n] = $2 }
    END { if (n < 2) exit; from = n > 5 ? n - 4 : 1; for (i = from; i <= n; i++) { at = ++m; while (at > 1 && one[at - 1] > all[i]) { one[at] = one[at - 1]; at-- } one[at] = all[i] }
      print int((one[int((m + 1) / 2)] + one[int((m + 2) / 2)]) / 2 + 0.5) }' "$times"; }
settle() { # saved meanwhile: only its time is kept
  if ! whole || ! grep -q '^[0-9]*|check|' "$slip" || [ "$(head -1 "$slip" | cut -d'|' -f4)" = "$(git rev-parse -q --verify HEAD)" ] || [ -n "$(code)" ]; then return; fi
  end=$(grep '^[0-9]*|same|' "$slip" | tail -1 | cut -d'|' -f1); if [ -z "$end" ]; then end=$(git log -1 --format=%ct); fi
  took=$((end - $(began))); if [ "$took" -ge 0 ]; then echo "$(kind)|$(((took + 30) / 60))|$(name)" >> "$times"; fi
  rm -f "$slip"
}
last() { grep "^[0-9]*|$1|" "$slip" | tail -1 | cut -d'|' -f"${2:-3}"; } # <event> <field>
at() { grep -n "^[0-9]*|$1|" "$slip" | tail -1 | cut -d: -f1 | grep . || echo 0; }
unchanged() { # <tree> <what may differ>: the files are still those of the proof
  [ -n "$1" ] && [ -n "$tree" ] && git cat-file -e "$1" && [ -z "$(git diff --name-only "$1" "$tree" -- . $2)" ]; }

case $1 in
  start)
    case $2 in tiny | small | piece) ;; *) exit 0 ;; esac
    if ! git check-ignore -q "$slip"; then exit 0; fi # it must never count as a file of the project
    mkdir -p build; settle; title=$(clean "$3")
    if whole; then
      if [ "$(name)" = "$title" ]; then exit 0; fi
      if [ -n "$(code)" ]; then echo "Two pieces: \"$(name)\" is still open, \"$title\" has not begun. Ask the owner first: finish and save the open one, or put it aside."; exit 0; fi
    fi
    rm -f "$slip"; printf '%s|start %s|%s|%s\n' "$now" "$2" "$title" "$(git rev-parse -q --verify HEAD)" > "$slip" ;;
  note) if whole; then line "$2" "$3" "$4"; fi ;;
  attempt) if whole; then line attempt "$2"; fi ;;
  verdict) case $2 in PASS | FAIL) if whole; then line verdict "$2" "$(clean "$3")"; fi ;; esac ;;
  more) if whole; then line more; fi ;;
  usual) minutes=$(usual "${2:-piece}"); if [ -n "$minutes" ]; then echo "The last ones took about $minutes minutes each."; fi ;;
  over)
    settle; if ! whole || [ "$(tail -1 "$slip" | cut -d'|' -f2)" = same ]; then exit 0; fi
    case $(kind) in tiny) limit=5 ;; small) limit=20 ;; *) limit=60 ;; esac
    from=$(last more 1); took=$(((now - ${from:-$(began)}) / 60))
    if [ $took -ge $limit ]; then echo "Time is over: \"$(name)\" has taken about $(((now - $(began)) / 60)) minutes, meant were $limit. Finish only the step you are in. Then one message to the owner: what works, what is missing, and the choice: go on (sh tool/job.sh more), put it aside, or save it, the last only with a green check and a passed review. Building \"all\": go on, and name it in the report."; fi ;;
  show)
    settle; if ! whole; then echo 'No piece is open on the job slip: go by git status and the documents.'; exit 0; fi
    tree=$(tree); tries=$(grep -c '^[0-9]*|attempt|' "$slip")
    echo "Open: \"$(name)\" ($(kind)), begun about $(((now - $(began)) / 60)) minutes ago"
    if [ "$tries" -gt 0 ]; then echo "Attempts that did not help: $tries"; grep '^[0-9]*|attempt|' "$slip" | tail -3 | cut -d'|' -f3 | sed 's/^/  - /'; fi
    tests=$(last tests); check=$(last check); seen=$(last review); verdict=$(last verdict); if [ "$(at verdict)" -lt "$(at review)" ]; then verdict=; fi
    if [ "$(kind)" != tiny ] && ! grep -q '^[0-9]*|tests|red' "$slip" && [ "${check%% *}" != green ]; then next='2, tests: none was seen red yet (setup, or only the look: step 3)'
    elif [ "$(at check)" -lt "$(at tests)" ] && [ "${tests%% *}" = red ]; then next="3, code: these tests are red: ${tests#red }"
    elif [ "${check%% *}" = red ]; then next='3, code: the whole check was red: sh tool/check.sh'
    elif [ "${check%% *}" != green ]; then next='4, check: the whole check has not run yet: sh tool/check.sh'
    elif ! unchanged "${check#green }"; then next='4, check: a file was changed after the green check: sh tool/check.sh'
    elif [ "$(kind)" = tiny ]; then next='7, yes: ask the owner whether to save it'
    elif [ -z "$seen" ]; then next='5, review: nobody has reviewed it yet'
    elif [ "$verdict" = FAIL ]; then next='5, review: it said FAIL: repair the findings, then sh tool/review.sh --fixes and the second round'
    elif ! unchanged "$seen" ':(exclude)PLAN.md :(exclude)plan'; then next='5, review: a file was changed after the review: sh tool/review.sh --fixes'
    elif [ -z "$verdict" ]; then next='5, review: it was begun, but there is no verdict'
    elif ! unchanged "$(last same)"; then next='6, unchanged: the row to done, sh tool/check.sh, sh tool/review.sh --same'
    else next='7, yes: everything is proven: ask the owner whether to save it'; fi
    if [ "$(kind)" != tiny ] && ! grep -q '^[0-9]*|tests|red' "$slip" && [ "$(at check)" -gt 0 ]; then echo 'Never seen red: a new test (right only for setup, or when only the look changes)'; fi
    echo "Next step: $next" ;;
esac
exit 0
