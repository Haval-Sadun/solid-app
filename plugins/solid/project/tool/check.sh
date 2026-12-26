#!/bin/sh
# The one check before every commit: sh tool/check.sh          every part (app, web, backend) and the rules
#                                    sh tool/check.sh app      only this part; "rules": only the documents
cd "$(dirname "$0")/.." || exit 1
failed=0
wanted=${*:-"$(ls) rules"}
for part in $wanted; do
  if [ -f "$part/kit.sh" ]; then
    (cd "$part" && sh kit.sh check) && echo "$part: OK" || { echo "$part: FAILED"; failed=1; }
  fi
done
case " $wanted " in *" rules "* | *"
rules "*) ;; *) exit $failed ;; esac

mkdir -p build
: > build/tests.txt; : > build/theme.txt; : > build/packages.txt
for kit in */kit.sh; do
  if [ ! -f "$kit" ]; then continue; fi
  for list in tests theme packages; do (cd "$(dirname "$kit")" && sh kit.sh $list) >> build/$list.txt || { echo "$kit $list: FAILED"; failed=1; }; done
done
# A check is not changed to get green. Really wrong? Then a decision row (D..) in PLAN.md names the file, and the owner accepts it.
if [ -f tool/kit.sum ]; then
  while read -r sum file; do
    file=$(printf %s "$file" | tr -d '\r') # Git on Windows changes line endings
    if [ "$sum" = "$(tr -d '\r' 2>/dev/null < "$file" | cksum | tr ' ' -)" ]; then continue; fi
    if cat PLAN.md plan/*.md 2>/dev/null | grep '^| *D[0-9]' | grep '| *Accepted *|' | grep -qF "${file##*/}"; then continue; fi
    echo "kit: $file was changed or is missing; /solid:update brings it back"; failed=1
  done < tool/kit.sum
fi
files() { for file in "$@"; do if [ -f "$file" ]; then echo "$file"; fi; done; }
awk -f tool/rules.awk role=spec $(files SPEC.md spec/*.md) role=design $(files DESIGN.md) role=plan $(files PLAN.md plan/*.md) role=preview $(files design/preview*.html) \
  role=theme build/theme.txt role=packages build/packages.txt role=tests build/tests.txt && echo "rules: OK" || { echo "rules: FAILED"; failed=1; }
exit $failed
