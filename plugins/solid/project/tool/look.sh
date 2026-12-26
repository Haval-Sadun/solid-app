#!/bin/sh
# sh tool/look.sh s01 s02   puts each picture of the real product next to the approved design: design | product | difference (black = the same).
# Writes build/look/index.html and one picture per state, build/look/<state>.png. Without names: every screen.
cd "$(dirname "$0")/.." || exit 1
. tool/browser.sh
mkdir -p build; cksum build/look/*.png > build/look.old 2>/dev/null
rm -rf build/look; mkdir -p build/look/app
failed=0; states=
for kit in */kit.sh; do (cd "$(dirname "$kit")" && sh kit.sh pictures "$@") || failed=1; done
root=$(folder)
for preview in design/preview*.html; do
  name=$(basename "$preview" .html); name=index${name#preview}
  { printf '<!doctype html><meta charset="utf-8"><base href="../../design/">'; cat "$preview" tool/look.html; } > "build/look/$name.html"
  for state in $(grep -o 'id="s[0-9]*[a-z0-9_]*"' "$preview" | cut -d'"' -f2); do
    if [ $# -gt 0 ]; then
      hit=; for screen in "$@"; do case "${state}_" in "${screen}_"*) hit=1 ;; esac; done
      if [ -z "$hit" ]; then continue; fi
    fi
    picture=build/look/app/$state.png
    if [ ! -f "$picture" ]; then echo "No picture of the product yet: $state"; continue; fi
    # Width and height stand in the head of a PNG file.
    read -r _ _ w1 w0 _ _ h1 h0 <<END
$(od -An -tu1 -j16 -N8 "$picture")
END
    scale=$(cat build/look/app/scale 2>/dev/null || echo 1)
    size=$(awk "BEGIN { printf \"%d %d\", ($w1 * 256 + $w0) / $scale + 0.5, ($h1 * 256 + $h0) / $scale + 0.5 }"); width=${size% *}; height=${size#* }
    photograph "file:///${root#/}/build/look/$name.html?$state" "$root/build/look/$state.png" $((width * 3 + 32)) $height && if grep -qxF "$(cksum "build/look/$state.png")" build/look.old; then echo "build/look/$state.png (unchanged)"; else echo "build/look/$state.png"; fi && states=${states:+$states,}$state
  done
done
if [ -n "$states" ]; then
  page_text "file:///${root#/}/tool/lines.html?$states" "$root/build/look/lines.txt" && if grep '^LINE\|>LINE' build/look/lines.txt | sed 's/.*LINE //; s/<.*//'; then failed=1; fi
fi
echo "All side by side: build/look/index.html"
exit $failed
