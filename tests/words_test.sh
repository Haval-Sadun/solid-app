#!/bin/sh
# What differs, in words (tool/look.sh, tool/changes.sh), and the checks of tool/photo.sh for gaps, edges and large text: sh tests/words_test.sh   (needs Chrome or Edge)
project=$(cd "$(dirname "$0")/../plugins/solid/project" && pwd)
work=$(mktemp -d); mkdir "$work/50% of #1"; cd "$work/50% of #1" || exit 1 # signs that mean something else in an address
mkdir tool design app build; cp "$project"/tool/* tool/; cp -R "$project/design/." design/
failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
# One screen in several states; the "product" is the same page with one mistake per state.
screen() { # <state> <mistake as CSS>
  echo "<div class=\"phone\" id=\"s01_$1_light\" style=\"background:#f4f4ef\"><style>#s01_$1_light{$2}</style><p style=\"margin:16px;font-size:20px\">Glasses today</p><div class=\"card\" style=\"margin:16px;padding:16px;height:120px;background:#fff;border:2px solid #222;border-radius:12px\"><b>Six of eight</b><br><span>glasses</span></div><div class=\"photo\" style=\"margin:16px;height:80px;background:linear-gradient(90deg,#123,#def)\"></div><button style=\"position:absolute;left:16px;bottom:16px;width:328px;height:56px;background:#1565c0;color:#fff;font-size:18px\">Drink a glass</button></div>"
}
page() { # with "product": with the mistakes
  echo '<link rel="stylesheet" href="base.css">'
  while IFS='|' read -r state css; do if [ "$1" != product ]; then css=; fi; screen "$state" "$css"; done < app/mistakes
}
cat > app/mistakes <<'C'
same|
word|p{font-size:0!important}
moved|.card{transform:translate(4px,6px)}
colour|button{background:#1976d2!important}
text|p{color:#c00000!important}
border|.card{border-color:#fff!important}
high|button{height:40px!important}
both|.card{transform:translateY(8px)} button{background:#1976d2!important}
photo|.photo{background:linear-gradient(90deg,#def,#123)!important}
C
page > design/preview.html; page product > app/page.html
cat > app/kit.sh <<'K'
case $1 in
  pictures) cd ..; . tool/browser.sh
    running=0; for state in $(cut -d'|' -f1 app/mistakes); do
      { echo '<base href="../design/"><style>.phone{display:none}body{margin:0!important}#s01_'$state'_light{display:block!important}</style>'; cat app/page.html; } > build/one_$state.html
      photograph "file:///$(folder | sed 's|^/||')/build/one_$state.html" "$(folder)/build/look/app/s01_${state}_light.png" 360 640 &
      running=$((running + 1)); if [ $running = 4 ]; then wait; running=0; fi
    done; wait ;;
esac
K
sh tool/look.sh s01 > build/out.txt 2>&1
says() { awk -v s="s01_$1_light.png" '/^build/ { on = index($0, s) } on && /^    / { sub(/^ */, ""); print }' build/out.txt | tr '\n' '|'; }
ok 'quiet: the same' "$(says same)" ''
ok 'a text is gone' "$(says word | grep -c '"Glasses today": is missing')" 1
ok 'moved' "$(says moved)" 'card "Six of eight glasses": 6 lower, 4 further right|'
ok 'another ground' "$(says colour)" '"Drink a glass": ground #1565c0 → #1976d2|'
ok 'another colour of a text' "$(says text)" '"Glasses today": text #222222 → #c00000|'
ok 'a line is gone' "$(says border)" 'card "Six of eight glasses": its line is missing|'
ok 'another height, and the place to look at' "$(says high)" '"Drink a glass": 56 → 40 high|"Drink a glass": look at build/look/spots.png|'
ok 'two at once' "$(says both)" 'card "Six of eight glasses": 8 lower|"Drink a glass": ground #1565c0 → #1976d2|'
ok 'what words cannot say is shown' "$(says photo)" 'photo: look at build/look/spots.png|'
size() { od -An -tu1 -j16 -N8 "$1" 2>/dev/null | awk 'NF { print $3 * 256 + $4 "x" $7 * 256 + $8 }'; }
ok 'all places together on one small picture' "$(size build/look/spots.png | awk -F x '{ print ($1 <= 736 && $2 <= 300) }')" 1
if [ $failed = 1 ]; then cat build/out.txt; fi
# From one drawing to another
draw() { echo "<link rel=\"stylesheet\" href=\"base.css\"><style>.card{margin:$1 16px;padding:16px;background:#fff;border:1px solid #ddd}</style><div class=\"phone\" id=\"s01_light\"><p style=\"margin:16px;font-size:20px;color:$2\">Title &amp; more</p><div class=\"card\" data-from=\"lib/a.dart\"><b>One</b></div><button data-from=\"lib/b.dart\" style=\"height:$3;margin:16px\">Save</button>$4</div>"; }
draw 8px '#222' 40px '<p>old words</p>' > design/a.html; draw 16px '#111' 48px '<p>new words</p><div class="extra"><b>in it</b></div>' > design/b.html
sh tool/changes.sh a b > build/out.txt 2>&1
cat > build/right.txt <<'R'
s01_light "Title & more": color #222222 → #111111
s01_light card "One" [lib/a.dart]: margin (top, bottom) 8px → 16px
s01_light "Save" [lib/b.dart]: height 40px → 48px
s01_light "new words": is new
s01_light extra "in it": is new
s01_light "old words": is gone
R
ok 'the list of changes, without what only moved' "$(cat build/out.txt)" "$(cat build/right.txt)"
ok 'the same drawing twice' "$(sh tool/changes.sh a a)" 'No difference'
ok 'a drawing that is not there' "$(sh tool/changes.sh a none | grep -c 'No such drawing')" 1
# What photo.sh measures
look() { echo "<link rel=\"stylesheet\" href=\"base.css\"><style>.phone{background:#fff;font-size:16px} .row{margin:0 16px 8px;padding:8px;border:1px solid #888}</style><div class=\"phone\" id=\"s01_light\">$1</div>" > design/preview.html; sh tool/photo.sh preview 2>&1 | tail -n +2 > build/out.txt; }
good='<div class="row">Milk</div><div class="row">Bread</div><div class="row">Salt</div><p style="margin:24px 16px 8px;text-align:center">Sum</p>'
look "$good"; ok 'quiet: even gaps, one edge' "$(cat build/out.txt)" ''
look "$good<div class=\"row\" style=\"margin-top:24px\">Tea</div><div class=\"row\">Oil</div>"; ok 'quiet: a gap that is clearly another' "$(cat build/out.txt)" ''
look "$good<div class=\"row\" style=\"margin-bottom:12px\">Tea</div><div class=\"row\">Oil</div><div class=\"row\">Egg</div>"; ok 'found: gaps nearly the same' "$(grep -c 'gaps nearly the same: 8 between "Milk" and "Bread", 12 between "Tea" and "Oil"' build/out.txt)" 1
look "$good<p style=\"margin:8px 28px\">Tea</p>"; ok 'found: edges nearly the same' "$(grep -c 'nearly the same edge: "Salt" at 25, "Tea" at 28' build/out.txt)" 1
look "$good<p style=\"margin:8px 16px;width:170px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;font-size:14px\">Recently played songs here</p>"; ok 'found: shortened by large text' "$(grep -c 'large system text these end in "…": "Recently played songs here"' build/out.txt)" 1
look "$good<div style=\"height:40px;margin:8px 16px\">Eggs, flour and butter for the cake</div><p style=\"margin:0 16px\">Honey</p>"; ok 'found: one text over the other with large text' "$(grep -c '"Eggs.*" and "Honey" lie over each other with large' build/out.txt)" 1
if [ $failed = 1 ]; then cat build/out.txt; fi
cd / && rm -rf "$work"
exit $failed
