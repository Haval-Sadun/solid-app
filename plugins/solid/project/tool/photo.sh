#!/bin/sh
# sh tool/photo.sh preview 1600 1500   → build/design/preview.png, a picture of design/preview.html (width, height); then what can be measured in it: contrast, things to tap, text cut off
# sh tool/photo.sh icon                → build/design/icon.png, the drawn app icon (1024×1024)
cd "$(dirname "$0")/.." || exit 1
. tool/browser.sh
mkdir -p build/design
if [ "$1" = icon ]; then set -- icon 1024 1024; fi
root=$(folder)
if photograph "file:///${root#/}/design/$1.html" "$root/build/design/$1.png" "${2:-1600}" "${3:-1500}"; then
  # Claude gets a picture of at most 2576 pixels and 4784 squares of 28; a longer one would be made smaller until nobody can read it.
  piece=$((4784 / ((${2:-1600} + 27) / 28) * 28)); if [ $piece -gt 2576 ]; then piece=2576; fi; top=0; count=0
  if [ "${3:-1500}" -le "$piece" ]; then echo "$root/build/design/$1.png"
  else while :; do # each piece shows a little of the one before, so that no row is cut in both
    count=$((count + 1)); high=$(($3 - top)); if [ $high -gt "$piece" ]; then high=$piece; fi
    cutout "file:///${root#/}/build/design/$1.png" "$root/build/design/$1-$count.png" 0 $top "${2:-1600}" $high && echo "$root/build/design/$1-$count.png"
    if [ $((top + high)) -ge "$3" ]; then break; fi; top=$((top + piece - 100))
  done; fi
  if [ "$1" = icon ]; then exit 0; fi
  { printf '<!doctype html><meta charset="utf-8"><base href="../../design/">'; cat "design/$1.html" tool/drawing.html; } > build/design/measure.html
  page_text "file:///${root#/}/build/design/measure.html" "$root/build/design/measured.txt" && grep -q '^MEASURED' build/design/measured.txt || { echo 'Contrast and sizes could not be measured: compute them yourself'; exit 0; }
  sed -n 's/^FOUND //p' build/design/measured.txt | sed 's/&lt;/</g; s/&gt;/>/g; s/&amp;/\&/g'
  exit 0
fi
echo "No picture: Chrome or Edge is not here. Ask the owner to open $root/design/$1.html"
exit 1
