#!/bin/sh
# sh tool/look.sh s01 s02   puts each picture of the real product next to the approved design: design | product | difference (black = the same).
# Writes build/look/index.html and one picture per state, build/look/<state>.png. Without names: every screen.
# Behind each picture stands how far its worst small square is off; "OPEN" = more than soft letter edges. Below it, in words, what differs;
# only what the words don't explain is shown, all such places together on one small picture: build/look/spots.png (design | product).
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
scores() { # one line per wanted picture: how far its worst small square is off the design
  for item in $wanted; do
    state=${item#*:}; if [ ! -f "build/look/$state.png" ]; then continue; fi
    case $fresh in *" $state "*) old= ;; *) old=' (unchanged)' ;; esac
    awk -v s="$state" -v old="$old" '$1 == "SCORE" && $2 == s { score = $3; place = $4 "," $5 } $1 == "SHORT" && $2 == s { short = ", the design goes on below the end of the product" }
      END { print "build/look/" s ".png" old (score == "" ? "  not measured: OPEN" : score >= 20 || short ? "  OPEN: " score " % off near " place short : "  " score " % off: letter edges") }' build/look/scores.txt 2>/dev/null || echo "build/look/$state.png$old  not measured: OPEN"
    sed -n "s/^WORDS $state /    /p; s/^SPOT $state [0-9]* [0-9]* [0-9]* [0-9]* \\(.*\\)/    \\1: look at build\\/look\\/spots.png/p" build/look/scores.txt 2>/dev/null | awk '!seen[$0]++'
  done
}
spots() { # the places that the words don't explain, side by side, in full size
  if ! grep -q '^SPOT' build/look/scores.txt; then return; fi
  size=$(while read -r kind state x y w h name; do if [ "$kind" != SPOT ]; then continue; fi
    read -r _ _ w1 w0 <<END
$(od -An -tu1 -j16 -N4 "build/look/$state.png")
END
    wide=$(((w1 * 256 + w0 - 32) / 3)); echo "$w $h"
    { echo "<p>$state: $(echo "$name" | sed 's/&/\&amp;/g; s/</\&lt;/g')</p><div>"; for left in $x $((x + wide + 16)); do echo "<i style=\"width:${w}px;height:${h}px;background:url($state.png) -${left}px -${y}px\"></i>"; done; echo '</div>'; } >> build/look/spots.new
  done < build/look/scores.txt | awk '{ if ($1 > w) w = $1; h += $2 + 32 } END { print (w * 2 + 16 < 360 ? 360 : w * 2 + 16), h }')
  { echo '<!doctype html><meta charset="utf-8"><style>body{margin:0;background:#999}p{margin:0;font:14px/24px sans-serif;background:#fff}div{display:flex;gap:16px;margin-bottom:8px}</style>'; cat build/look/spots.new; } > build/look/spots.html; rm build/look/spots.new
  photograph "file:///${root#/}/build/look/spots.html" "$root/build/look/spots.png" ${size% *} ${size#* } || echo 'No picture of the places that are open: open the pictures themselves'
}
finish() { # the lines of the design that the product lacks, of the wanted states
  for item in $wanted; do if grep "^${item#*:}:" build/look/lacks.txt 2>/dev/null; then failed=1; fi; done
  echo "All side by side: build/look/index.html"; if [ $drawn != 0 ]; then failed=1; fi; exit $failed
}

failed=0; drawn=0
if [ -n "$STATE" ] && [ "$STATE" = "$(cat build/look/state 2>/dev/null)" ]; then
  made=1; for item in $wanted; do if [ ! -f "build/look/${item#*:}.png" ]; then made=; fi; done
  if [ -n "$made" ]; then echo 'From before, nothing has changed since:'; fresh=; scores; finish; fi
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
states=; fresh=; group=; count=0; groups=0
for item in $wanted; do
  state=${item#*:}
  if [ ! -f "build/look/$state.png" ]; then
    if [ -f "build/look/app/$state.png" ]; then echo "Could not be photographed: $state"; drawn=1; fi
    continue
  fi
  if ! grep -qxF "$(cksum "build/look/$state.png")" build/look.old 2>/dev/null; then fresh="$fresh $state "; fi
  # Four states per page of the browser: it has a minute for each.
  if [ $((count % 4)) = 0 ]; then states="$states $state"; else states="$states,$state"; fi; count=$((count + 1))
done
if [ -n "$states" ]; then
  drawings=$(cd design && ls preview*.html | sed 's/\.html$//' | tr '\n' ',' | sed 's/,$//')
  for group in $states; do
    groups=$((groups + 1)); page_text "file:///${root#/}/tool/lines.html?$group&$drawings" "$root/build/look/lines-$groups.txt" &
    if [ $((groups % 4)) = 0 ]; then wait; fi
  done; wait
  groups=0; for group in $states; do groups=$((groups + 1)); if ! cat "build/look/lines-$groups.txt" 2>/dev/null; then echo "Could not be measured, open these pictures: $group" >&2; fi; echo; done > build/look/lines.txt 2> build/look/unmeasured.txt
  rm -f build/look/lines-*.txt; if grep '^Could' build/look/unmeasured.txt; then drawn=1; fi; rm -f build/look/unmeasured.txt
  { cat build/look/lacks.txt 2>/dev/null; grep '^LINE\|>LINE' build/look/lines.txt | sed 's/.*LINE //; s/<.*//'; } | sort -u > build/look/lacks.new; mv build/look/lacks.new build/look/lacks.txt
  sed 's/.*<pre>//' build/look/lines.txt | grep -E '^(SCORE|SHORT|WORDS|SPOT) s' | sed 's/&lt;/</g; s/&gt;/>/g; s/&amp;/\&/g' >> build/look/scores.txt; spots; scores
fi
if [ $drawn = 0 ] && [ -n "$STATE" ] && [ "$STATE" = "$(state)" ]; then echo "$STATE" > build/look/state; fi
finish
