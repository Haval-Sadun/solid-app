#!/bin/sh
# Look at many pictures for little: a picture costs by its width and height. Run in the project folder, with Chrome or Edge.
# sh sheet.sh build/design/now/*.png                     six phone pages, each 360 wide, on one picture: build/design/sheet-1.png, sheet-2.png …
# sh sheet.sh all <pictures>                             those too that are the same as the last time
# sh sheet.sh cut <picture> <left> <top> <width> <height>   one place in full size: build/design/cut.png
. "$(cd "$(dirname "$0")" && pwd)/../project/tool/browser.sh"
mkdir -p build/design; root=$(folder)
address() { case $1 in /* | ?:*) echo "file:///${1#/}" ;; *) echo "file:///${root#/}/$1" ;; esac; }
if [ "$1" = cut ]; then
  if [ ! -f "$2" ]; then echo "No such picture: $2"; exit 1; fi
  cutout "$(address "$2")" "$root/build/design/cut.png" "$3" "$4" "$5" "$6" && echo "$root/build/design/cut.png"; exit
fi
all=; if [ "$1" = all ]; then all=1; shift; fi
rm -f build/design/sheet-*; seen=build/design/seen.txt; touch $seen
same=; number=0; used=0; names=; failed=0
start() { number=$((number + 1)); used=0; names=
  echo '<!doctype html><meta charset="utf-8"><style>body{margin:0;background:#999;display:grid;grid-template-columns:repeat(3,360px);gap:8px}p{margin:0;height:24px;font:14px/24px sans-serif;background:#fff;overflow:hidden}div{height:800px;overflow:hidden}img{display:block;width:100%}.wide{grid-column:span 3}</style>' > build/design/sheet-$number.html; }
finish() { if [ -z "$names" ]; then return; fi
  width=1096; if [ $used -lt 3 ]; then width=$((used * 368 - 8)); fi
  height=824; if [ $used -gt 3 ]; then height=1656; fi
  if photograph "$(address build/design/sheet-$number.html)" "$root/build/design/sheet-$number.png" $width $height; then echo "$root/build/design/sheet-$number.png:$names"
  else echo 'No sheet: Chrome or Edge is not here. Open the pictures one by one'; failed=1; fi; }
for picture in "$@"; do
  if [ ! -f "$picture" ]; then echo "No such picture: $picture"; failed=1; continue; fi
  name=$(basename "$picture" .png); sum="$(cksum < "$picture") $picture"
  if [ -z "$all" ] && grep -qxF "$sum" $seen; then same="$same $name"; continue; fi
  echo "$sum" >> $seen
  # Width and height stand in the head of a PNG file; anything else counts as one phone page.
  case $picture in *.png) size=$(od -An -tu1 -j16 -N8 "$picture" | awk 'NF { print $3 * 256 + $4, $7 * 256 + $8 }') ;; *) size='360 800' ;; esac
  cells=$(echo "$size" | awk '{ wide = $2 < $1 * 1.2; n = int($2 * (wide ? 1096 : 360) / $1 / 800 + 0.95); print (wide ? "wide" : "phone"), (n < 1 ? 1 : n) }')
  piece=0
  while [ $piece -lt "${cells#* }" ]; do
    takes=1; if [ "${cells% *}" = wide ]; then takes=3; used=$(((used + 2) / 3 * 3)); fi
    if [ $number = 0 ] || [ $((used + takes)) -gt 6 ]; then finish; start; fi
    title=$name; if [ $piece -gt 0 ]; then title="$name, goes on ($((piece + 1)))"; fi
    echo "<section class=\"${cells% *}\"><p>$title</p><div><img src=\"$(web "$(address "$picture")")\" style=\"margin-top:-$((piece * 800))px\"></div></section>" >> build/design/sheet-$number.html
    used=$((used + takes)); case "$names " in *" $name "*) ;; *) names="$names $name" ;; esac; piece=$((piece + 1))
  done
done
finish
if [ -n "$same" ]; then echo "Left out, the same as the last time (sheet.sh all … shows them):$same"; fi
exit $failed
