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
cd / && rm -rf "$work"
exit $failed
