#!/bin/sh
# sh tool/look.sh s01 s02   puts each picture of the real product next to the approved design: design | product | difference (black = the same).
# Writes build/look/index.html and one picture per state, build/look/<state>.png. Without names: every screen.
# Pictures made from exactly these files are not made again.
cd "$(dirname "$0")/.." || exit 1
. tool/state.sh
if ! ls design/preview*.html > /dev/null 2>&1; then for kit in */kit.sh; do (cd "$(dirname "$kit")" && sh kit.sh pictures "$@"); done; echo 'No drawn design (design/preview.html) to compare with.'; exit 0; fi
. tool/browser.sh
STATE=$(state); export STATE
wanted= # <page in build/look>:<state>
for preview in design/preview*.html; do
  name=$(basename "$preview" .html)
  for state in $(grep -o 'id="s[0-9]*[a-z0-9_]*"' "$preview" | cut -d'"' -f2); do
    if [ $# -gt 0 ]; then
      hit=; for screen in "$@"; do case "${state}_" in "${screen}_"*) hit=1 ;; esac; done
      if [ -z "$hit" ]; then continue; fi
    fi
    wanted="$wanted index${name#preview}:$state"
  done
done
finish() { # the lines of the design that the product lacks, of the wanted states
  for item in $wanted; do if grep "^${item#*:}:" build/look/lacks.txt 2>/dev/null; then failed=1; fi; done
  echo "All side by side: build/look/index.html"; if [ $drawn != 0 ]; then failed=1; fi; exit $failed
}

failed=0; drawn=0
if [ -n "$STATE" ] && [ "$STATE" = "$(cat build/look/state 2>/dev/null)" ]; then
  made=1; for item in $wanted; do if [ ! -f "build/look/${item#*:}.png" ]; then made=; fi; done
  if [ -n "$made" ]; then for item in $wanted; do echo "build/look/${item#*:}.png (from before, nothing has changed since)"; done; finish; fi
else
  mkdir -p build; cksum build/look/*.png > build/look.old 2>/dev/null
  rm -rf build/look
fi
mkdir -p build/look/app; rm -f build/look/state
for kit in */kit.sh; do (cd "$(dirname "$kit")" && sh kit.sh pictures "$@") || failed=1; done
drawn=$failed
root=$(folder)
for preview in design/preview*.html; do
  name=$(basename "$preview" .html)
  { printf '<!doctype html><meta charset="utf-8"><base href="../../design/">'; cat "$preview" tool/look.html; } > "build/look/index${name#preview}.html"
done
running=0
for item in $wanted; do
  state=${item#*:}; picture=build/look/app/$state.png
  rm -f "build/look/$state.png"
  if [ ! -f "$picture" ]; then echo "No picture of the product yet: $state"; continue; fi
  # Width and height stand in the head of a PNG file.
  read -r _ _ w1 w0 _ _ h1 h0 <<END
$(od -An -tu1 -j16 -N8 "$picture")
END
  scale=$(cat build/look/app/scale 2>/dev/null || echo 1)
  size=$(awk "BEGIN { printf \"%d %d\", ($w1 * 256 + $w0) / $scale + 0.5, ($h1 * 256 + $h0) / $scale + 0.5 }"); width=${size% *}; height=${size#* }
  photograph "file:///${root#/}/build/look/${item%%:*}.html?$state" "$root/build/look/$state.png" $((width * 3 + 32)) $height &
  running=$((running + 1)); if [ $running = 4 ]; then wait; running=0; fi
done
wait
states=
for item in $wanted; do
  state=${item#*:}
  if [ ! -f "build/look/$state.png" ]; then
    if [ -f "build/look/app/$state.png" ]; then echo "Could not be photographed: $state"; drawn=1; fi
    continue
  fi
  if grep -qxF "$(cksum "build/look/$state.png")" build/look.old 2>/dev/null; then echo "build/look/$state.png (unchanged)"; else echo "build/look/$state.png"; fi
  states=${states:+$states,}$state
done
if [ -n "$states" ]; then
  page_text "file:///${root#/}/tool/lines.html?$states" "$root/build/look/lines.txt" || { echo "The check for missing lines could not run: look at the lines in the pictures yourself"; drawn=1; }
  { cat build/look/lacks.txt 2>/dev/null; grep '^LINE\|>LINE' build/look/lines.txt | sed 's/.*LINE //; s/<.*//'; } | sort -u > build/look/lacks.new; mv build/look/lacks.new build/look/lacks.txt
fi
if [ $drawn = 0 ] && [ -n "$STATE" ] && [ "$STATE" = "$(state)" ]; then echo "$STATE" > build/look/state; fi
finish
