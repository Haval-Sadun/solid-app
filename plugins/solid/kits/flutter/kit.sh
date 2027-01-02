#!/bin/sh
# kit=flutter: what this part can do for tool/check.sh, tool/look.sh and the plugin's setup.sh. Kit file, replaced by updates.
version() { sed -n 's/.*"flutterVersion": *"\([^"]*\)".*/\1/p' "$(dirname "$(command -v flutter)")/cache/flutter.version.json"; }
case $1 in
  setup) # <app ID, like com.linasalon.booking> "<app name>"
    if ! echo "$2" | grep -qE '^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*){2,}$' || [ -z "$3" ]; then echo 'The app ID has at least three parts in small letters, like com.linasalon.booking'; exit 64; fi
    flutter create . --project-name "${2##*.}" --org "${2%.*}" --platforms android,ios || exit 1
    rm test/widget_test.dart
    dart tool/name_app.dart "$3" || exit 1
    flutter pub remove cupertino_icons && flutter pub add flutter_bloc material_ui dev:leak_tracker_flutter_testing ;;
  update) if [ ! -f .flutter-version ]; then version > .flutter-version; fi ;;
  version) echo ".flutter-version $(version)" ;; # the file that holds the version of the tool, and the one of this computer
  check) dart tool/check.dart ;;
  try) shift; flutter test --no-pub --reporter failures-only "$@" ;;
  reads_plan) exit 1 ;;
  tests) find test -name '*.dart' ! -name rules_test.dart ! -name page_checks.dart -exec cat {} + ;;
  theme) # name value, one per line
    if [ -f lib/core/theme.dart ]; then sed -nE 's/.*const (double )?([A-Za-z0-9]+) = (-?[0-9.]+);.*/\2 \3/p; s/.*Color\(0x[0-9a-fA-F]{2}([0-9a-fA-F]{6})\).*/colour #\1/p' lib/core/theme.dart; fi ;;
  packages) awk '/^[^ #]/ { inside = /^dependencies:/ } inside && /^  [a-z_0-9]+:/ { sub(/:.*/, ""); print $1 }' pubspec.yaml | grep -vxE 'flutter|flutter_localizations|flutter_bloc|material_ui|intl' || true ;;
  pictures) # app pictures in double size: of the named screens, without names of all
    shift
    rm -rf build/pictures
    files=; screens=
    for screen in "$@"; do
      screen=$(echo "$screen" | sed -e 's/_light$//' -e 's/_dark$//'); screens=${screens:+$screens.}$screen
      found=$(grep -rlE "checkPage\(['\"]${screen}(_|['\"])" test/views 2>/dev/null)
      if [ -z "$found" ]; then files=; screens=; break; fi # not found by name: draw all
      files="$files $found"
    done
    if [ -n "$files" ]; then flutter test --no-pub --dart-define=PICTURES=true "--dart-define=SCREENS=$screens" --reporter failures-only --name page_ $(printf '%s\n' $files | sort -u); failed=$?
    elif [ -d test/views ]; then flutter test --no-pub --dart-define=PICTURES=true --reporter failures-only test/views; failed=$?; fi
    if [ -d build/pictures ]; then cp build/pictures/*.png ../build/look/app/ && echo 2 > ../build/look/app/scale; fi
    exit ${failed:-0} ;;
  number) sed -nE 's/^version: *([0-9.]+)\+.*/\1/p' pubspec.yaml | tr -d '\r' ;;
  raise) awk -F'[ .+]+' '/^version:/ { $0 = "version: " $2 "." $3 "." $4 + 1 "+" $5 + 1 } { print }' pubspec.yaml > pubspec.new && mv pubspec.new pubspec.yaml ;;
  package) # the signed file for Google Play, and one to try on a phone over the version before
    cd .. && . tool/phone.sh && cd - > /dev/null || exit 1
    id=$(sed -nE 's/.*applicationId *=? *"([^"]+)".*/\1/p' android/app/build.gradle* | head -1); signing "$id" || exit 1
    if [ -n "$SINCE" ] && [ "$(git show "$SINCE:./pubspec.yaml" | sed -n 's/^version:.*+//p' | tr -d '\r')" -ge "$(sed -n 's/^version:.*+//p' pubspec.yaml | tr -d '\r')" ]; then echo 'pubspec.yaml: the number behind the + must be higher than last time'; exit 1; fi
    for kind in appbundle apk; do
      env "ORG_GRADLE_PROJECT_android.injected.signing.store.file=$store" "ORG_GRADLE_PROJECT_android.injected.signing.store.password=$(cat "$password")" "ORG_GRADLE_PROJECT_android.injected.signing.key.alias=$alias" "ORG_GRADLE_PROJECT_android.injected.signing.key.password=$(cat "$password")" flutter build $kind --release > build-release.log 2>&1 || { tail -30 build-release.log; rm -f build-release.log; exit 1; }
    done; rm -f build-release.log
    cp build/app/outputs/bundle/release/app-release.aab "$PACKAGE/$id-$VERSION.aab" && cp build/app/outputs/flutter-apk/app-release.apk "$PACKAGE/$id-$VERSION-try.apk" && signed "$PACKAGE/$id-$VERSION.aab" || exit 1
    echo "Before the yes: $id-$VERSION-try.apk (build/package) on a phone over the version before. It starts, and the data is still there?" ;;
  publish) cd .. && . tool/phone.sh && cd - > /dev/null || exit 1
    for file in "$PACKAGE"/*.aab "$PACKAGE"/*-try.apk; do hand_over "$file" ''; done
    echo 'The owner uploads the .aab in the Play Console: Test and release, internal test. Later from there to a small share of people, then to all. A phone app can not be taken back: repaired is forward.'; exit 8 ;;
  *) echo "Not known: $1"; exit 64 ;;
esac
