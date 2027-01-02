#!/bin/sh
# pictures/sheet.sh, and long drawings in pieces: sh tests/sheets_test.sh   (needs Chrome or Edge)
project=$(cd "$(dirname "$0")/../plugins/solid/project" && pwd)
work=$(mktemp -d); cd "$work" || exit 1
mkdir tool design build; cp "$project"/tool/* tool/; cp -R "$project/design/." design/
failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
# The measured rules of guides/look.md: each with a planted mistake, and a drawing that keeps them all
look() { echo "<link rel=\"stylesheet\" href=\"base.css\"><style>.phone{--primary:#1565c0;background:#fff;font-size:16px} .phone button{height:48px;padding:0 16px;border:0;font-size:16px} .main{background:var(--primary);color:#fff}</style><div class=\"phone\" id=\"s01_light\">$1</div>" > design/preview.html; sh tool/photo.sh preview 2>&1 | tail -n +2 > build/out.txt; }
good='<p style="margin:16px auto;padding:2px 8px;width:81%">Glasses today</p><h2 style="font-size:24px;margin:8px">Six</h2><button class="main">Drink a glass</button><button class="main">Drink a glass</button><button class="main" role="tab" aria-selected="true">Today</button><button>Undo it</button>'
# Sheets of small pictures, cut-outs in full size, pieces of a long page
. tool/browser.sh; here=$(folder); sheet="$project/../pictures/sheet.sh"
size() { od -An -tu1 -j16 -N8 "$1" 2>/dev/null | awk 'NF { print $3 * 256 + $4 "x" $7 * 256 + $8 }'; }
pixel() { # <picture> <x> <y>: the colour there
  echo "<body><script>const i=new Image();i.src='$1';i.onload=()=>{const c=document.createElement('canvas');c.width=i.width;c.height=i.height;const g=c.getContext('2d');g.drawImage(i,0,0);document.body.textContent='PIXEL '+[...g.getImageData($2,$3,1,1).data].slice(0,3).join()+' .'}</script></body>" > pixel.html
  page_text "file:///${here#/}/pixel.html" "$here/build/pixel.txt"; sed -n 's/.*PIXEL \([0-9,]*\) .*/\1/p' build/pixel.txt; }
draw() { echo "<body style=\"margin:0;background:#fff\"><div style=\"position:absolute;left:$4px;top:$5px;width:100px;height:100px;background:#f00\"></div></body>" > "draw_$1.html"; photograph "file:///${here#/}/draw_$1.html" "$here/real/$1.png" "$2" "$3"; }
mkdir -p real; draw one 1080 2400 900 2200 & draw long 390 2400 0 2000 & draw wide 1600 900 1500 0 & wait
for n in 2 3 4 5 6 7; do cp real/one.png "real/p$n.png"; done; echo >> real/p7.png
sh "$sheet" real/one.png real/p2.png real/p3.png real/p4.png real/p5.png real/p6.png real/p7.png > build/out.txt 2>&1
ok 'sheet: seven phone pages are two sheets' "$(size build/design/sheet-1.png) $(size build/design/sheet-2.png)" '1096x1656 360x824'
ok 'sheet: says which pages are on it' "$(grep -c 'sheet-1.png: one p2 p3 p4 p5 p6$' build/out.txt)" 1
ok 'sheet: a page is whole on it' "$(pixel build/design/sheet-2.png 317 774)" '255,0,0'
sh "$sheet" real/one.png real/p7.png > build/out.txt 2>&1; ok 'sheet: what was seen already is left out, and named' "$(grep -c '^Left out.*one p7' build/out.txt) $(ls build/design/sheet-*.png 2>/dev/null | wc -l | tr -d ' ')" '1 0'
sh "$sheet" all real/long.png real/wide.png > build/out.txt 2>&1
ok 'sheet: a long page goes on beside itself, a wide one has its own row' "$(size build/design/sheet-1.png) $(pixel build/design/sheet-1.png 740 300)" '1096x1656 255,0,0'
ok 'cut: a place in full size' "$(sh "$sheet" cut real/one.png 850 2150 200 200 > build/out.txt 2>&1; size build/design/cut.png) $(pixel build/design/cut.png 100 100) $(pixel build/design/cut.png 10 10)" '200x200 255,0,0 255,255,255'
ok 'cut: no picture there is said' "$(sh "$sheet" cut real/none.png 0 0 9 9 2>&1 | grep -c 'No such picture')" 1
look "$good"; sh tool/photo.sh preview 1600 4000 > build/out.txt 2>&1
ok 'a long drawing comes in pieces that can be read' "$(grep -c 'preview-[12].png$' build/out.txt) $(size build/design/preview-1.png) $(size build/design/preview-2.png)" '2 1600x2296 1600x1804'
cd / && rm -rf "$work"
exit $failed
