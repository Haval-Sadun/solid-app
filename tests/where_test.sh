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
  ok "$1 $2 $3 v$4, $5: $6" "$(echo "$owner" | grep -c '→ /solid:go$') $(echo "$owner" | grep -o '/solid:[a-z]*' | sort -u | tr '\n' ' ')$(echo "$said" | grep -cF "comes next is $6. The owner only types /solid:go")" '1 /solid:go 1'; }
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
rm -r "$stage"
exit $failed
