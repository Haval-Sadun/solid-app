#!/bin/sh
# tool/look.sh and tool/photo.sh: harmless differences stay quiet, planted mistakes are found: sh tests/pictures_test.sh   (needs Chrome or Edge)
project=$(cd "$(dirname "$0")/../plugins/solid/project" && pwd)
work=$(mktemp -d); cd "$work" || exit 1
mkdir tool design app build; cp "$project"/tool/* tool/; cp -R "$project/design/." design/
git init -q .; echo /build/ > .gitignore
failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
# A little app of one screen in ten states. The "product" is the same page with one change per state.
screen() { # <state> <change as CSS>
  echo "<div class=\"phone\" id=\"s01_$1_light\" style=\"background:#f4f4ef\"><style>#s01_$1_light{$2}</style><p style=\"margin:16px;font-size:20px\">Glasses today</p><div class=\"card\" style=\"margin:16px;padding:16px;height:120px;background:#fff;border:2px solid #222;border-radius:12px\">Six of eight glasses</div><div style=\"position:absolute;top:400px;width:360px;border-top:1px solid #222\"></div><button style=\"position:absolute;left:16px;bottom:16px;width:328px;height:56px;background:#1565c0;color:#fff;font-size:18px\">Drink a glass</button></div>"
}
page() { # with "product": with the changes
  echo '<link rel="stylesheet" href="base.css">'
  while IFS='|' read -r state css; do if [ "$1" != product ]; then css=; fi; screen "$state" "$css"; done < app/changes
}
cat > app/changes <<'C'
same|
soft|p{transform:translate(.4px,.3px)}
word|p{font-size:0!important}
shade|.card{background:#fafafa!important}
moved|.card{transform:translateY(6px)}
colour|button{background:#1976d2!important}
border|.card{border-color:#fff!important}
line|div:last-of-type{border-color:transparent!important}
short|
C
sed -i.x 's/last-of-type/nth-of-type(2)/' app/changes
page > design/preview.html; page product > app/page.html
cat > app/kit.sh <<'K'
case $1 in
  pictures) cd ..; . tool/browser.sh
    running=0; for state in $(cut -d'|' -f1 app/changes); do
      height=640; if [ $state = short ]; then height=600; fi
      { echo '<base href="../design/"><style>.phone{display:none}body{margin:0!important}#s01_'$state'_light{display:block!important}</style>'; cat app/page.html; } > build/one_$state.html
      photograph "file:///$(folder | sed 's|^/||')/build/one_$state.html" "$(folder)/build/look/app/s01_${state}_light.png" 360 $height &
      running=$((running + 1)); if [ $running = 4 ]; then wait; running=0; fi
    done; wait ;;
  reads_plan) exit 1 ;;
esac
K
sh tool/look.sh s01 > build/out.txt 2>&1
says() { grep "s01_$1_light.png" build/out.txt | grep -q OPEN && echo open || echo quiet; }
for state in same soft; do ok "quiet: $state" "$(says $state)" quiet; done
for state in word shade moved colour border short; do ok "found: $state" "$(says $state)" open; done
ok 'found: a lost line' "$(grep -c '^s01_line_light: the line across' build/out.txt)" 1
git config core.autocrlf false; git add -A; git -c user.name=a -c user.email=a@example.com commit -qm x; sh tool/look.sh s01 > build/out1.txt 2>&1
ok 'the second time the scores are still there' "$(grep -c OPEN build/out.txt)" "$(grep -c OPEN build/out1.txt)"
if [ $failed = 1 ]; then cat build/out.txt; fi
# The drawing itself
cat > design/preview.html <<'D'
<link rel="stylesheet" href="base.css"><div class="phone" id="s01_light" style="background:#fff">
<p style="color:#aaa">grey</p><p style="color:#767676">enough</p><p style="color:#777">toolittle</p><button style="height:30px;background:#1565c0;color:#fff">small</button><button style="height:48px;background:#1565c0;color:#fff">right</button>
<div style="width:80px;overflow:hidden;white-space:nowrap">cutoff cutoff cutoff</div><div style="width:80px;overflow:hidden;white-space:nowrap;text-overflow:ellipsis">dotted dotted dotted</div>
<div style="position:relative;height:60px"><div style="position:absolute;inset:0;background:#000"></div><span style="position:absolute;color:#fff">whiteonblack</span></div><div style="background:linear-gradient(#000,#fff);color:#fff">gradient</div><button disabled style="height:48px;color:#ccc;background:#ddd">off</button></div>
D
sh tool/photo.sh preview > build/out.txt 2>&1
for word in grey toolittle small cutoff; do ok "drawing, found: $word" "$(grep -c "\"$word.*\" is " build/out.txt)" 1; done
for word in enough right dotted whiteonblack gradient off; do ok "drawing, quiet: $word" "$(grep -c "\"$word" build/out.txt)" 0; done
# The measured rules of guides/look.md: each with a planted mistake, and a drawing that keeps them all
look() { echo "<link rel=\"stylesheet\" href=\"base.css\"><style>.phone{--primary:#1565c0;background:#fff;font-size:16px} .phone button{height:48px;padding:0 16px;border:0;font-size:16px} .main{background:var(--primary);color:#fff}</style><div class=\"phone\" id=\"s01_light\">$1</div>" > design/preview.html; sh tool/photo.sh preview 2>&1 | tail -n +2 > build/out.txt; }
good='<p style="margin:16px auto;padding:2px 8px;width:81%">Glasses today</p><h2 style="font-size:24px;margin:8px">Six</h2><button class="main">Drink a glass</button><button class="main">Drink a glass</button><button class="main" role="tab" aria-selected="true">Today</button><button>Undo it</button>'
look "$good"; ok 'look, all rules kept: quiet' "$(cat build/out.txt)" ''
look "$good<p style=\"margin:13px 16px;font-size:16px\">x</p>"; ok 'look, found: a space off the grid' "$(grep -c 'grid of 8: 13 ' build/out.txt)" 1
look "$good<p style=\"margin:20px 16px;font-size:16px\">x</p>"; ok 'look, found: 20 is off the grid too' "$(grep -c 'grid of 8: 20 ' build/out.txt)" 1
look "$good<p style=\"margin:16px;padding:4px 12px;font-size:16px\">x</p>"; ok 'look, quiet: 4 and 12 in small parts' "$(cat build/out.txt)" ''
look "$good<p style=\"font-size:15px;margin:8px\">x</p>"; ok 'look, found: two sizes alike' "$(grep -c 'tell apart: 15 and 16' build/out.txt)" 1
look "$good$(for size in 12 14 18 20 28 32; do echo "<p style=\"font-size:${size}px;margin:8px\">x</p>"; done)"; ok 'look, found: too many sizes' "$(grep -c '^8 text sizes on the phone' build/out.txt)" 1
look "$good</div><div class=\"phone large\"><p style=\"font-size:17px;margin:8px\">x</p>"; ok 'look, quiet: the sizes of a page with large text' "$(cat build/out.txt)" ''
look "$good<i class=\"icon\">home</i>"; ok 'look, found: an icon name the font does not know' "$(grep -c '"home" is no icon' build/out.txt) $(wc -l < build/out.txt | tr -d ' ')" '1 1'
look "$good<i class=\"icon\">home_baseline</i>"; ok 'look, quiet: a real icon' "$(cat build/out.txt)" ''
field() { look "$good<input placeholder=\"Name\" style=\"display:block;height:48px;margin:8px;font-size:16px;$1\">"; }
field 'background:#fff;border:1px solid #d9d3c8'; ok 'look, found: the edge of a field is faint' "$(grep -c 'the field "Name" has an edge.*contrast 1.4' build/out.txt) $(wc -l < build/out.txt | tr -d ' ')" '1 1'
field 'background:#fff;border:1px solid #767676'; ok 'look, quiet: a clear edge' "$(cat build/out.txt)" ''
field 'background:#fff;border:0;border-bottom:1px solid #767676'; ok 'look, quiet: a field with a line below' "$(cat build/out.txt)" ''
look "$good<div style=\"margin:8px;border:1px solid #767676\"><input placeholder=\"Name\" style=\"height:48px;border:0;background:none;font-size:16px\"></div>"; ok 'look, quiet: the edge is around the field' "$(cat build/out.txt)" ''
pair() { look "$good<div style=\"margin:8px\"><button aria-pressed=\"true\" style=\"$1\">$2One of it</button><button aria-pressed=\"false\" style=\"background:#fff\">Two of it</button></div>"; }
pair 'background:#dce9fb' ''; ok 'look, found: the chosen one differs only by a soft colour' "$(grep -c '"One of it" is chosen, but looks almost like "Two of it": contrast 1.2' build/out.txt)" 1
pair 'background:#1565c0;color:#fff' ''; ok 'look, quiet: chosen with a strong colour' "$(cat build/out.txt)" ''
pair 'background:#dce9fb' '<i class="icon">check_baseline</i>'; ok 'look, quiet: chosen with a tick' "$(cat build/out.txt)" ''
look "$good<button class=\"main\">Share it</button>"; ok 'look, found: two main buttons' "$(grep -c '2 main buttons ("Drink a glass", "Share it")' build/out.txt)" 1
look "$good<div style=\"position:absolute;inset:0;background:#0008\"></div><div style=\"position:absolute;top:200px;left:16px;background:#fff\"><button class=\"main\">Delete it</button></div>"; ok 'look, quiet: a dialog above the main button' "$(grep -c 'main buttons' build/out.txt)" 0
look "$good<button style=\"width:100px;padding:0;white-space:nowrap\">Reservieren</button>"; ok 'look, found: no room for longer words' "$(grep -c '"Reservieren" has no room' build/out.txt)" 1
# Sheets of small pictures, cut-outs in full size, pieces of a long page
. tool/browser.sh; here=$(folder); sheet="$project/../pictures/sheet.sh"
size() { od -An -tu1 -j16 -N8 "$1" 2>/dev/null | awk '{ print $3 * 256 + $4 "x" $7 * 256 + $8 }'; }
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
