#!/bin/sh
# The one check before every commit: sh tool/check.sh          every part (app, web, backend) and the rules
#                                    sh tool/check.sh app      only this part; "rules": only the documents
#                                    sh tool/check.sh --all    forgets what was green before
# A part that was green for exactly these files is not run again.
cd "$(dirname "$0")/.." || exit 1
failed=0
. tool/state.sh
memory=$(git rev-parse --git-dir 2>/dev/null || echo build)/solid # without git it stays empty
if [ "$1" = --all ]; then shift; rm -rf "$memory"; rm -f */.output/state build/look/state; fi
before=; if [ $# = 0 ] && [ -f build/job.txt ]; then before=$(tree); fi
finish() { if [ -n "$before" ]; then sh tool/job.sh note check "$(if [ $failed = 0 ]; then echo green; else echo red; fi) $before" 2>/dev/null; fi; sh tool/job.sh over 2>/dev/null; exit $failed; }
for part in "$@"; do if [ "$part" != rules ] && [ ! -f "$part/kit.sh" ]; then echo "There is no part \"$part\" here to check"; failed=1; fi; done
wanted=${*:-"$(ls) rules"}
for part in $wanted; do
  if [ -f "$part/kit.sh" ]; then
    STATE=$(state "$part"); export STATE
    if [ -n "$STATE" ] && grep -qxF "$STATE" "$memory/$part" 2>/dev/null; then echo "$part: OK (green before with exactly these files)"; continue; fi
    version=$(cd "$part" && sh kit.sh version 2>/dev/null) && file=$part/${version%% *} && if [ -f "$file" ] && ! grep -qF "$(echo "${version#* }" | cut -d. -f1,2)." "$file"; then echo "$part: $file names another version than this computer has: ${version#* }"; fi
    if (cd "$part" && sh kit.sh check); then
      echo "$part: OK"
      if [ -n "$STATE" ] && [ "$STATE" = "$(state "$part")" ]; then mkdir -p "$memory" && echo "$STATE" >> "$memory/$part"; fi
    else echo "$part: FAILED"; failed=1; fi
  fi
done
case " $wanted " in *" rules "* | *"
rules "*) ;; *) finish ;; esac

mkdir -p build
: > build/tests.txt; : > build/theme.txt; : > build/packages.txt
for kit in */kit.sh; do
  if [ ! -f "$kit" ]; then continue; fi
  for list in tests theme packages; do (cd "$(dirname "$kit")" && sh kit.sh $list) >> build/$list.txt || { echo "$kit $list: FAILED"; failed=1; }; done
done
# A check is not changed to get green. Really wrong? Then a decision row (D..) in PLAN.md says "kit ok: <the file>", and the owner accepts it.
if [ -f tool/kit.sum ]; then
  while read -r sum file; do
    file=$(printf %s "$file" | tr -d '\r') # Git on Windows changes line endings
    if [ "$sum" = "$(tr -d '\r' 2>/dev/null < "$file" | cksum | tr ' ' -)" ]; then continue; fi
    if cat PLAN.md plan/*.md 2>/dev/null | grep '^| *D[0-9]' | grep '| *Accepted *|' | tr -d '`' | tr ',;|' '   ' | grep -qF "kit ok: $file "; then continue; fi
    echo "kit: $file was changed or is missing; /solid:update brings it back (changed on purpose: an accepted decision with 'kit ok: $file')"; failed=1
  done < tool/kit.sum
fi
if [ -f .github/workflows/check.yml ]; then sh tool/ci.sh --same || failed=1; fi
sh tool/secrets.sh || failed=1
files() { for file in "$@"; do if [ -f "$file" ]; then echo "$file"; fi; done; }
awk -f tool/rules.awk role=spec $(files SPEC.md spec/*.md) role=design $(files DESIGN.md) role=plan $(files PLAN.md plan/*.md) role=preview $(files design/preview*.html) \
  role=guide $(files CLAUDE.md) role=theme build/theme.txt role=packages build/packages.txt role=tests build/tests.txt > build/rules.txt
result=$?
# A project that was there before the plugin: its old gaps are known, new ones are not.
if [ $result = 1 ] && [ -f solid/known.txt ]; then
  tr -d '\r' < solid/known.txt > build/known.txt
  echo "Rows without a test from before the adoption: $(grep -cxF -f build/known.txt build/rules.txt)"
  grep -vxF -f build/known.txt build/rules.txt > build/rules.new || result=0
  mv build/rules.new build/rules.txt; rm -f build/known.txt
fi
cat build/rules.txt
if [ $result = 0 ]; then echo "rules: OK"; else echo "rules: FAILED"; failed=1; fi
finish
