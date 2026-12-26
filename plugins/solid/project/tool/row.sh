#!/bin/sh
# sh tool/row.sh 5   → build/row.md: all that the documents and the drawing say for row 5 of the build order; without a number: the next todo row.
# Left out: other features, other screens, reasons of decisions, checklists, histories. The documents stay the truth.
cd "$(dirname "$0")/.." || exit 1
files() { for file in "$@"; do if [ -f "$file" ]; then echo "$file"; fi; done; }
rows='/^## / { on = /Build order/ } on && /^\| *[0-9]+ *\|/ { n = split($0, cell, "|"); if (row != "" ? cell[2] + 0 == row + 0 : cell[n - 1] ~ /todo/) { print; exit } }'
line=$(awk -v row="$1" "$rows" $(files PLAN.md plan/*.md))
if [ -z "$line" ]; then echo "No such row in the build order: ${1:-todo}"; exit 1; fi
ids=$(echo "$line" | grep -oE '(NFR|BR|F|S|D)[0-9]+' | sort -u)
# A feature names its rules and screens; "F01 change" counts like F01.
for feature in $(echo "$ids" | grep '^F'); do
  ids="$ids $(awk -v f="$feature" '/^#+ / { on = $2 == f } on && /^Release:/' $(files SPEC.md spec/*.md) | grep -oE '(NFR|BR|S)[0-9]+')"
done
ids=$(echo $ids)
hit='function hit(text,   i, n, id) { n = split(ids, id, " "); for (i = 1; i <= n; i++) if ((" " text " ") ~ ("[^A-Za-z0-9]" id[i] "[^0-9]")) return 1; return 0 }'
mkdir -p build
{
  echo "# Row of the build order, with: $ids"; echo "$line"
  for file in $(files SPEC.md spec/*.md DESIGN.md PLAN.md plan/*.md); do
    # Of a project split by area: only the files that this row touches.
    case $file in */*) if ! awk -v ids="$ids" "$hit"' /^(#|\|)/ && hit($0) { found = 1 } END { exit !found }' "$file"; then continue; fi ;; esac
    printf '\n=== %s\n' "$file"
    awk -v ids="$ids" "$hit"'
      { sub(/\r$/, "") }
      /^## / { section = $0; other = 0 }
      section ~ /Checklist|Changes|Go-live|Feedback log|Risks/ || /^>/ || /^$/ { next }
      /^### F[0-9]/ { other = !hit($0); if (other) print $0 " (other row)" }
      other { next }
      section ~ /Build order/ && /^\| *[0-9]/ { next }
      section ~ /Screens|Manual checks/ && /^(\||-) *\**S?F?[0-9]/ && !hit($0) { next }
      /^\| *D[0-9]+ *\|/ { n = split($0, cell, "|"); if (n > 6) { print "|" cell[2] "|" cell[3] "|" cell[5] "|" cell[6] "|"; next } }
      { print }' "$file"
  done
  for file in $(files design/preview*.html); do
    awk -v ids="$ids" '
      BEGIN { n = split(tolower(ids), id, " "); on = 1 }
      { sub(/\r$/, "") }
      /id="s[0-9]+/ { on = 0; for (i = 1; i <= n; i++) if (id[i] ~ /^s/ && $0 ~ ("id=\"" id[i] "[_\"]")) { on = 1; found = 1 } frames = 1 }
      on { text = text $0 "\n" }
      END { if (found) printf "\n=== %s (styles and the screens of this row)\n%s", file, text }' file="$file" "$file"
  done
} > build/row.md
echo "build/row.md ($(wc -l < build/row.md | tr -d ' ') lines)"
