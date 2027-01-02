#!/bin/sh
# pictures/phone.sh with a pretended emulator: taps the right places, never another app, measures, puts everything back: sh tests/phone_test.sh
phone=$(cd "$(dirname "$0")/../plugins/solid/pictures" && pwd)/phone.sh
work=$(mktemp -d); cd "$work" || exit 1
mkdir bin; failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
# The pretended adb: keeps the page it is on, the text size and light or dark in files.
cat > bin/adb <<'A'
#!/bin/sh
echo "$*" >> adb.log
if [ "$1" != -s ] || [ "$2" != emulator-5554 ]; then echo 'wrong device' >> bad.log; fi
shift 2; kind=$1; shift
node() { echo "<node text=\"$1\" resource-id=\"\" class=\"v\" package=\"$(if [ "$(cat page)" = away ]; then echo com.other; else echo com.example.app; fi)\" content-desc=\"$2\" clickable=\"$3\" scrollable=\"$4\" bounds=\"$5\"$6>"; }
case "$kind $*" in
  *'font_scale 1.5'*) echo 1.5 > font ;;
  *'put system font_scale'*) echo "$*" | sed 's|.* ||' > font ;;
  *'get system font_scale'*) cat font ;;
  *'uimode night yes'*) echo yes > night ;;
  *'uimode night no'*) echo no > night ;;
  *'uimode night') echo "Night mode: $(cat night)" ;;
  *'wm density'*) echo 'Physical density: 320' ;;
  *force-stop*) echo away > page ;;
  *monkey*) if [ -e first ]; then rm first; else echo home > page; fi ;; # "first": the first start gets lost
  *'dumpsys window'*) if [ -e hung ]; then echo 'Service dumps disabled due to hung system process.'; exit; fi
    if [ -e logo ]; then echo 'Window{2 u0 Splash Screen com.example.app}'; if grep -q splash adb.log; then rm logo; fi; echo splash >> adb.log; fi
    if [ "$(cat page)" = away ]; then echo 'mCurrentFocus=Window{1 u0 com.other/.Main}'; else echo 'mCurrentFocus=Window{1 u0 com.example.app/.Main}'; fi ;;
  *'input tap 100 1950'*) echo settings > page ;;
  *'input tap 500 1950'*) echo away > page ;;
  *'input keyevent 4'*) echo home > page ;;
  *'cat /sdcard'*) if [ -e moving ]; then exit; fi
    height=40; if [ "$(cat font)" = 1.5 ]; then height=60; fi
    echo '<?xml version="1.0"?><hierarchy>'; node '' '' false false '[0,0][1080,2000]'
    if [ "$(cat page)" = home ]; then
      node 'Settings &amp; more' '' true false '[0,1900][200,2000]' /; node Shop '' true false '[400,1900][600,2000]' /
      node '' '' false true '[0,100][1080,1800]'
      node Grows '' false false "[0,200][300,$((200 + height))]" /; node 'Stays small' '' false false '[0,300][300,340]' /
      node "$(printf '\356\227\215')" '' true false '[800,300][840,340]' /; node Twice '' false false "[0,700][300,$((740 + height))]" /; node Twice '' false false "[0,900][300,$((900 + height))]" /
      node '' 'Close it' true false '[900,300][940,340]' /; node 'Half in view' '' true false '[0,1780][300,1800]' /
      node One '' false false '[0,500][300,560]' /; node Two '' false false '[0,520][300,580]' /; echo '</node>'
      node 'Under the bar' '' false false "[0,1910][200,$((1930 + height))]" /
    else node "Page two" '' false false "[0,200][300,$((200 + height))]" /; fi
    echo '</node></hierarchy>' ;;
  *screencap*) if [ -e logo ]; then printf logo; exit; fi; printf 'picture of %s %s %s' "$(cat page)" "$(cat night)" "$(cat font)" ;;
esac
A
chmod +x bin/adb; PATH="$work/bin:$PATH"; export PATH SOLID_NO_SHEET=1 SOLID_WAIT=0 SOLID_TRIES=2
echo 1.15 > font; echo no > night; echo home > page
: > first
printf '# pages\nhome |\nsettings | Settings & more\nback | + > <\n' > pages.txt
sh "$phone" emulator-5554 com.example.app pages.txt > out.txt 2>&1
ok 'every page in light, dark and large' "$(ls build/design/now/*.png | wc -l | tr -d ' ')" 9
ok 'the picture shows the page that was asked for' "$(cat build/design/now/settings_dark.png)" 'picture of settings yes 1.0'
ok 'large text' "$(cat build/design/now/home_large.png)" 'picture of home no 1.5'
ok 'back from there' "$(cat build/design/now/back_light.png)" 'picture of home no 1.0'
ok 'found: too small to tap' "$(grep -c 'home: "Close it" is only 20×20 to tap' out.txt)" 1
ok 'found: one text over another' "$(grep -c 'home: "One" and "Two" overlap' out.txt)" 1
ok 'found: text that does not grow' "$(grep -c 'home: "Stays small" does not grow' out.txt)" 1
ok 'an icon is named by its place' "$(grep -c 'home: "icon at 820,320" is only 20×20 to tap' out.txt)" 1
ok 'quiet: half in view, behind a bar, growing text, icons, a word that is there twice' "$(grep -cE 'Half in view|icon.*grow|Twice|Under the bar|"Grows"|Page two' out.txt)" 0
ok 'each hit once' "$(grep -c 'home: "Close it' out.txt)" 1
ok 'the phone is as before' "$(cat font) $(cat night)" '1.15 no'
ok 'only the named emulator' "$(cat bad.log 2>/dev/null)" ''
printf 'home |\n' > pages.txt; : > logo; sh "$phone" emulator-5554 com.example.app pages.txt > out.txt 2>&1
ok 'the start logo is never the picture' "$(cat build/design/now/home_light.png)" 'picture of home no 1.0'
: > hung; sh "$phone" emulator-5554 com.example.app pages.txt > out.txt 2>&1; code=$?
ok 'the emulator does not say what is in front: the page does' "$code $(ls build/design/now/*.png | wc -l | tr -d ' ')" '0 3'
printf 'shop | Shop > Buy\n' > pages.txt
sh "$phone" emulator-5554 com.example.app pages.txt > out.txt 2>&1; code=$?
ok 'and another app in front still stops it' "$code $(grep -c 'not in front' out.txt)" '1 1'; rm hung
: > adb.log
sh "$phone" emulator-5554 com.example.app pages.txt > out.txt 2>&1; code=$?
ok 'another app in front: stops, and says so' "$code $(grep -c 'not in front' out.txt) $(grep -c 'input tap' adb.log)" '1 1 1'
ok 'the phone is as before, after a stop too' "$(cat font) $(cat night)" '1.15 no'
: > moving; printf 'home |\n' > pages.txt; sh "$phone" emulator-5554 com.example.app pages.txt > out.txt 2>&1; code=$?
ok 'a page that never holds still is named' "$code $(grep -c 'home (light): could not be measured' out.txt)" '1 1'; rm moving
printf 'x | Nowhere\n' > pages.txt; echo home > page
ok 'a name that is not on the page is said' "$(sh "$phone" emulator-5554 com.example.app pages.txt 2>&1 | grep -c '"Nowhere" is not on the page')" 3
: > adb.log
ok 'a real phone is refused' "$(sh "$phone" 9a8b7c com.example.app pages.txt 2>&1 | grep -c 'only on an emulator') $(wc -c < adb.log | tr -d ' ')" '1 0'
if [ $failed = 1 ]; then cat out.txt; fi
cd / && rm -rf "$work"
exit $failed
