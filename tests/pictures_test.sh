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
look "$good<button class=\"main\">Share it</button>"; ok 'look, found: two main buttons' "$(grep -c '2 main buttons ("Drink a glass", "Share it")' build/out.txt)" 1
look "$good<div style=\"position:absolute;inset:0;background:#0008\"></div><div style=\"position:absolute;top:200px;left:16px;background:#fff\"><button class=\"main\">Delete it</button></div>"; ok 'look, quiet: a dialog above the main button' "$(grep -c 'main buttons' build/out.txt)" 0
look "$good<button style=\"width:100px;padding:0;white-space:nowrap\">Reservieren</button>"; ok 'look, found: no room for longer words' "$(grep -c '"Reservieren" has no room' build/out.txt)" 1
cd / && rm -rf "$work"
exit $failed
