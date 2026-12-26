#!/bin/sh
# kit=flutter: what this part can do for tool/check.sh, tool/look.sh and the plugin's setup.sh. Kit file, replaced by updates.
case $1 in
  setup) # <app ID, like com.linasalon.booking> "<app name>"
    if ! echo "$2" | grep -qE '^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*){2,}$' || [ -z "$3" ]; then echo 'The app ID has at least three parts in small letters, like com.linasalon.booking'; exit 64; fi
    flutter create . --project-name "${2##*.}" --org "${2%.*}" --platforms android,ios || exit 1
    rm test/widget_test.dart
    dart tool/name_app.dart "$3" || exit 1
    flutter pub remove cupertino_icons && flutter pub add flutter_bloc material_ui dev:leak_tracker_flutter_testing ;;
  update) ;; # nothing beyond the copied files
  check) dart tool/check.dart ;;
  tests) find test -name '*.dart' ! -name rules_test.dart ! -name page_checks.dart -exec cat {} + ;;
  theme) # name value, one per line
    if [ -f lib/core/theme.dart ]; then sed -nE 's/.*const (double )?([A-Za-z0-9]+) = (-?[0-9.]+);.*/\2 \3/p; s/.*Color\(0x[0-9a-fA-F]{2}([0-9a-fA-F]{6})\).*/colour #\1/p' lib/core/theme.dart; fi ;;
  packages) awk '/^[^ #]/ { inside = /^dependencies:/ } inside && /^  [a-z_0-9]+:/ { sub(/:.*/, ""); print $1 }' pubspec.yaml | grep -vxE 'flutter|flutter_localizations|flutter_bloc|material_ui|intl' || true ;;
  pictures) # app pictures of every screen, in double size
    rm -rf build/pictures
    if [ -d test/views ]; then flutter test --no-pub --dart-define=PICTURES=true --reporter failures-only test/views; failed=$?; fi
    if [ -d build/pictures ]; then cp build/pictures/*.png ../build/look/app/ && echo 2 > ../build/look/app/scale; fi
    exit ${failed:-0} ;;
  *) echo "Not known: $1"; exit 64 ;;
esac
