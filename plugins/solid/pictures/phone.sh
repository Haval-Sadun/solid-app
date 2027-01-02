#!/bin/sh
# sh phone.sh <emulator> <app id> <file with pages>   photographs every page of an Android app in light, dark and with large text, in one go: build/design/now/<page>_<light|dark|large>.png
# Then it names what can be measured and puts the pictures on sheets (sheet.sh). Run in the project folder, with the app installed on the emulator.
# The file, one page per line, the words as they stand on the screen:   settings | Library > Settings
# "+" first = go on from the page before; "<" = back; "v" = scroll down; nothing after | = the page the app starts with.
phone=$1; app=$2; pages=$3; wait=${SOLID_WAIT:-1}; tries=${SOLID_TRIES:-6}
case $phone in emulator-*) ;; *) echo "Works only on an emulator, not on a real phone: $phone"; exit 64 ;; esac
if [ -z "$app" ] || [ ! -f "$pages" ]; then sed -n '2,5s/^# //p' "$0"; exit 64; fi
MSYS_NO_PATHCONV=1; export MSYS_NO_PATHCONV
adb=adb
if ! command -v adb > /dev/null; then
  for sdk in "$ANDROID_HOME" "$LOCALAPPDATA/Android/Sdk" "$HOME/Library/Android/sdk" "$HOME/Android/Sdk"; do for end in '' .exe; do
    if [ -x "$sdk/platform-tools/adb$end" ]; then adb="$sdk/platform-tools/adb$end"; fi
  done; done
fi
a() { "$adb" -s "$phone" "$@" < /dev/null; }
now=build/design/now; mkdir -p $now; failed=0
font=$(a shell settings get system font_scale | tr -d '\r'); case $font in [0-9]*) ;; *) font=1.0 ;; esac
night=no; case $(a shell cmd uimode night) in *yes*) night=yes ;; esac
restore() { a shell settings put system font_scale "$font"; a shell cmd uimode night $night > /dev/null; }
trap restore EXIT; trap 'exit 1' INT TERM
front() { # nothing is tapped or photographed while another app is in front
  look=0
  while [ $look -lt "$tries" ]; do
    now_on=$(a shell dumpsys window | grep mCurrentFocus); case $now_on in *" $app/"*) return ;; esac
    if [ -z "$now_on" ]; then case $(tree) in *" package=\"$app\""*) return ;; esac; fi # a freshly started emulator may not answer; the list of the page names its app too
    look=$((look + 1)); sleep $((wait * 2))
  done
  echo "$app is not in front (closed, a question of the system, or another app): stopped at \"$page\""; exit 1; }
tree() { a exec-out 'rm -f /sdcard/solid.xml; uiautomator dump /sdcard/solid.xml > /dev/null 2>&1; cat /sdcard/solid.xml 2> /dev/null'; } # empty while something moves
# One line per part of the page, with tabs: left top right bottom, tap or -, 1 = touches the edge of its list, number of the list, text or name, label
nodes() { awk 'BEGIN { RS = "<" }
  function value(key, s) {
    if (!match($0, " " key "=\"[^\"]*\"")) return ""
    s = substr($0, RSTART + length(key) + 3, RLENGTH - length(key) - 4)
    gsub(/&#10;|\t|\n/, " ", s); gsub(/&lt;/, "<", s); gsub(/&gt;/, ">", s); gsub(/&quot;/, "\"", s); gsub(/&apos;/, "\047", s); gsub(/&amp;/, "\\&", s)
    return s }
  /^\/node/ { depth-- }
  /^node/ {
    depth++; n++; split(value("bounds"), b, /[^0-9-]+/); words = value("text"); label = words != "" ? words : value("content-desc"); list = inside[depth - 1] + 0
    for (i = 1; i <= 4; i++) at[n, i] = b[i + 1] + 0
    edge[n] = list && (at[n, 2] <= box[list, 2] || at[n, 4] >= box[list, 4] || at[n, 1] < box[list, 1] || at[n, 3] > box[list, 3])
    tap[n] = value("clickable") == "true"; of[n] = list; kind[n] = words != "" ? "text" : "name"; name[n] = label
    owner[depth] = tap[n] ? n : owner[depth - 1]; if (label != "" && owner[depth] && name[owner[depth]] == "") name[owner[depth]] = label
    inside[depth] = list; if (value("scrollable") == "true") { inside[depth] = n; for (i = 1; i <= 4; i++) box[n, i] = at[n, i] }
    if ($0 ~ /\/>[ \r\n]*$/) depth-- }
  END { for (i = 1; i <= n; i++) if (tap[i] || name[i] != "") printf "%d\t%d\t%d\t%d\t%s\t%d\t%d\t%s\t%s\n", at[i, 1], at[i, 2], at[i, 3], at[i, 4], tap[i] ? "tap" : "-", edge[i], of[i], kind[i], name[i] }'; }
tap() { # <words>: waits until they are there
  try=0
  while [ $try -lt "$tries" ]; do
    place=$(tree | nodes | W="$1" awk -F '\t' '$9 == ENVIRON["W"] { p = int(($1 + $3) / 2) " " int(($2 + $4) / 2) } END { print p }')
    if [ -n "$place" ]; then front; a shell input tap ${place% *} ${place#* }; sleep "$wait"; return 0; fi
    front; try=$((try + 1)); sleep "$wait"
  done
  echo "$page: \"$1\" is not on the page"; failed=1; return 1; }
open_app() { a shell monkey -p "$app" -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1; sleep $((wait * 3)); }
go() { # <steps>
  case $1 in '+'*) ;; *) a shell am force-stop "$app"; open_app; if ! (front) > /dev/null; then open_app; fi ;; esac # a busy emulator can lose the first start
  front; rest="$1 >"
  while [ -n "$rest" ]; do
    step=$(echo "${rest%%>*}" | sed 's/^ *//; s/ *$//'); rest=${rest#*>}
    case $step in
      '' | '+') ;;
      '+ '*) tap "${step#+ }" || return 1 ;;
      '<') front; a shell input keyevent 4; sleep "$wait" ;;
      v) front; a shell input swipe 500 1500 500 600 400; sleep "$wait" ;;
      *) tap "$step" || return 1 ;;
    esac
  done; }
density=$(a shell wm density | tr -d '\r' | awk '{ d = $NF } END { print d / 160 }')
rm -f build/design/now/*_light.* build/design/now/*_dark.* build/design/now/*_large.*
for mode in light dark large; do
  case $mode in dark) a shell cmd uimode night yes ;; *) a shell cmd uimode night no ;; esac > /dev/null
  case $mode in large) a shell settings put system font_scale 1.5 ;; *) a shell settings put system font_scale 1.0 ;; esac
  while IFS='|' read -r page steps <&3 || [ -n "$page" ]; do
    page=$(echo "$page" | tr -d ' \r'); steps=$(echo "$steps" | tr -d '\r' | sed 's/^ *//')
    case $page in '' | '#'*) page=; continue ;; esac
    if ! go "$steps"; then page=; continue; fi
    before=; try=0
    while [ $try -lt 5 ]; do after=$(tree); if [ -n "$after" ] && [ "$after" = "$before" ]; then break; fi; before=$after; try=$((try + 1)); sleep "$wait"; done
    if [ -z "$after" ]; then echo "  $page ($mode): could not be measured, something moves there all the time: look at its picture"; failed=1; fi
    front; try=0
    while [ $try -lt "$tries" ] && a shell dumpsys window | grep -q "Splash Screen $app"; do try=$((try + 1)); sleep "$wait"; done # the list can be there while the start logo still covers the page
    a exec-out screencap -p > "$now/${page}_$mode.png"; echo "$after" | nodes > "$now/${page}_$mode.txt"; page=
  done 3< "$pages"
done
# What can be measured. Parts at the edge of a list are only half in view and don't count; what lies under a bar belongs to another list.
for light in "$now"/*_light.txt; do
  if [ ! -f "$light" ]; then continue; fi
  large=${light%_light.txt}_large.txt; if [ ! -f "$large" ]; then large=/dev/null; fi
  LC_ALL=C awk -F '\t' -v page="$(basename "$light" _light.txt)" -v d="$density" '
    function least(a, b) { return a < b ? a : b }
    function most(a, b) { return a > b ? a : b }
    function say(words) { if (!(words in said)) { said[words] = 1; print "  " page ": " words } }
    FNR == 1 { file++; n = 0; split("", nth) }
    { w = $3 - $1; h = $4 - $2; if (w <= 0 || h <= 0) next
      gsub(/\356[\200-\277][\200-\277]|\357[\200-\243][\200-\277]/, "", $9); label = $9 == "" ? "icon at " int(($1 + $3) / 2) "," int(($2 + $4) / 2) : substr($9, 1, 40) # the signs of an icon font are no text
      nth[$9]++; same = $9 SUBSEP nth[$9]; if ($6) next }
    file == 1 && $5 == "tap" && least(w, h) < 48 * d - 2 { say("\"" label "\" is only " int(w / d + 0.5) "×" int(h / d + 0.5) " to tap") }
    $8 == "text" && $9 != "" {
      if ($9 ~ /[^ -@[-`{-~][^ -@[-`{-~]/) { # words, no numbers or single signs
        if (file == 1) high[same] = h; else if ((same in high) && h < high[same] * 1.04) say("\"" label "\" does not grow with large text: cut off?") }
      for (i = 1; i <= n; i++) if ($7 && in_list[i] == $7) {
        x = least(r[i], $3) - most(l[i], $1); y = least(u[i], $4) - most(o[i], $2)
        if (x > 0 && y > 0 && x * y > 0.25 * least(w * h, (r[i] - l[i]) * (u[i] - o[i]))) say("\"" text[i] "\" and \"" label "\" overlap") }
      n++; l[n] = $1; o[n] = $2; r[n] = $3; u[n] = $4; in_list[n] = $7; text[n] = label }' "$light" "$large"
done
if [ -z "$SOLID_NO_SHEET" ]; then sh "$(dirname "$0")/sheet.sh" $now/*.png || failed=1; fi
exit $failed
