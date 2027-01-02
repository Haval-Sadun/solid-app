#!/bin/sh
# kit=maui: what this part can do for tool/check.sh, tool/look.sh and the plugin's setup.sh. Kit file, replaced by updates.
name=$(ls src 2>/dev/null | grep -vxE '.*\.Core|NAME' | head -1)
rename() { # the kit's files carry NAME where the project's name belongs; only files that lie under such a name are touched, never the product's own
  find . -type f -not -path './*/obj/*' -not -path './*/bin/*' | grep -E '/NAME(\.[A-Za-z]+)*(/|$)' | grep -E '\.(cs|xaml|csproj|slnx)$' | while read -r file; do sed "s/NAME/$1/g" "$file" > "$file.new" && mv "$file.new" "$file"; done
  find . -depth \( -name NAME -o -name 'NAME.*' \) -not -path './*/obj/*' | while read -r path; do
    target=$(dirname "$path")/$(basename "$path" | sed "s/NAME/$1/g")
    if [ -d "$target" ]; then cp -R "$path/." "$target/" && rm -r "$path"; else mv "$path" "$target"; fi
  done
}
toolkit() { # the toolkit's own guide lies outside the project folder, where the AI may not read; a copy goes to docs/
  version=$(sed -nE 's/.*Include="Haval.MyToolkit" Version="([^"]+)".*/\1/p' "src/$1/$1.csproj")
  guide="$(dotnet nuget locals global-packages -l | sed 's/^global-packages: //' | tr -d '\r' | tr '\\' '/')/haval.mytoolkit/$version/README.md"
  if [ -f "$guide" ]; then mkdir -p ../docs; cp "$guide" ../docs/mytoolkit.md; else echo "The guide of Haval.MyToolkit $version is not on this computer yet: dotnet restore, then update again"; fi
}
case $1 in
  setup) # <app ID, like com.linasalon.booking> "<app name>"
    if ! echo "$2" | grep -qE '^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*){2,}$' || [ -z "$3" ]; then echo 'The app ID has at least three parts in small letters, like com.linasalon.booking'; exit 64; fi
    name=$(echo "${2##*.}" | awk '{ print toupper(substr($0, 1, 1)) substr($0, 2) }')
    dotnet new maui --name "$name" --output "build-template" --no-restore > /dev/null || exit 1
    mkdir -p "src/$name"
    for part in Platforms Properties Resources; do cp -R "build-template/$part" "src/$name/"; done
    rm -rf build-template "src/$name/Platforms/MacCatalyst" "src/$name/Resources/Fonts" "src/$name/Resources/Styles" "src/$name/Resources/Images"
    rename "$name"
    sed -i.old "s/: MauiAppCompatActivity/: MyToolkit.Platforms.Android.ToolkitActivity/" "src/$name/Platforms/Android/MainActivity.cs"
    title=$(printf %s "$3" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/[&|\\]/\\&/g')
    code=$(printf %s "$3" | sed 's/\\/\\\\/g; s/"/\\"/g; s/[&|\\]/\\&/g')
    sed -i.old "s|APP_ID|$2|; s|APP_TITLE|$title|" "src/$name/$name.csproj" "src/$name/Localization/AppStrings.resx"
    sed -i.old "s|APP_TITLE|$code|" "src/$name/MauiProgram.cs"
    find . -name '*.old' -exec rm {} +
    dotnet restore "$name.slnx" && toolkit "$name" ;;
  update) rename "$name"; toolkit "$name"
    # GitHub takes exactly this version; on a computer a newer one is fine too, and the check says so.
    if [ ! -f global.json ]; then printf '{\n  "sdk": { "version": "%s", "rollForward": "latestMajor" }\n}\n' "$(dotnet --version | tr -d '\r')" > global.json; fi ;;
  version) echo "global.json $(dotnet --version | tr -d '\r')" ;; # the file that holds the version of the tool, and the one of this computer
  check)
    failed=0
    dotnet test "tests/$name.Tests" --nologo -v q -clp:ErrorsOnly || failed=1
    # The app itself: warnings are errors, XAML and bindings are checked while compiling.
    dotnet build "src/$name" -f net11.0-android -t:Compile --nologo -v q -clp:ErrorsOnly || failed=1
    echo 'Not checked here: how the screens look and whether texts are cut off. sh tool/look.sh does that, on Windows.'
    exit $failed ;;
  try) # names or files; no test found is a failure
    shift; filter=
    for test in "$@"; do test=${test##*/}; filter="${filter:+$filter|}FullyQualifiedName~${test%.cs}"; done
    dotnet test "tests/$name.Tests" --nologo -v q -clp:ErrorsOnly --filter "$filter" -- RunConfiguration.TreatNoTestsAsError=true || { echo 'Red. No failed test is named above? Then no test has this name.'; exit 1; } ;;
  reads_plan) exit 1 ;;
  tests) find tests -name '*.cs' -not -path '*/Kit/*' -not -path '*/obj/*' -not -path '*/bin/*' -exec cat {} +; cat "src/$name/Pictures.cs" ;;
  theme) sed -nE '/<!--/d; s/.*<x:Double x:Key="([A-Za-z0-9]+)">(-?[0-9.]+)<.*/\1 \2/p; s/.*<Color x:Key="[A-Za-z0-9]+">(#[0-9a-fA-F]{6})<.*/colour \1/p' "src/$name/Resources/Styles/Theme.xaml" ;;
  packages) sed -nE 's/.*PackageReference Include="([^"]+)".*/\1/p' src/*/*.csproj | sort -u | grep -vxE 'Microsoft.Maui.Controls|Haval.MyToolkit|CommunityToolkit.Mvvm' || true ;;
  pictures) # the real screens, drawn by the Windows version of the app: a small window opens for a moment
    shift
    if [ "$(uname -o 2>/dev/null)" != Msys ]; then echo 'Pictures of the MAUI screens need Windows. Compare each screen on the phone with design/preview.html by eye and say so in the report.'; exit 0; fi
    dotnet build "src/$name" -f net11.0-windows10.0.19041.0 --nologo -v q -clp:ErrorsOnly || exit 1
    out=$(cd .. && pwd -W)/build/look/app
    SOLID_PICTURES="$out" SOLID_SCREENS="$*" "$(find "src/$name/bin/Debug" -path '*windows*' -name "$name.exe" | head -1)"
    code=$?
    if [ -f "$out/faults.txt" ]; then cat "$out/faults.txt"; exit 1; fi
    exit $code ;;
  number) sed -nE 's/.*<ApplicationDisplayVersion>([0-9.]+)<.*/\1/p' "src/$name/$name.csproj" ;;
  raise) awk '/<ApplicationDisplayVersion>/ { match($0, /[0-9.]+/); n = split(substr($0, RSTART, RLENGTH), part, "."); part[n]++; text = part[1]; for (i = 2; i <= n; i++) text = text "." part[i]; sub(/[0-9.]+/, text) }
    /<ApplicationVersion>/ { match($0, /[0-9]+/); sub(/[0-9]+/, substr($0, RSTART, RLENGTH) + 1) } { print }' "src/$name/$name.csproj" > project.new && cat project.new > "src/$name/$name.csproj"; rm -f project.new ;;
  package) # for the places named in deploy/place: android (also without that file), windows
    places=$(grep -v '^#' deploy/place 2> /dev/null | tr -d '\r'); places=${places:-android}
    project=src/$name/$name.csproj; id=$(sed -nE 's/.*<ApplicationId>([^<]+)<.*/\1/p' "$project"); out=$(mktemp -d)
    build() { dotnet publish "src/$name" -c Release "$@" --nologo -v q -clp:ErrorsOnly || exit 1; }
    higher() { sed -nE 's/.*<ApplicationVersion>([0-9]+)<.*/\1/p'; }
    if [ -n "$SINCE" ] && [ "$(git show "$SINCE:./$project" | higher)" -ge "$(higher < "$project")" ]; then echo "$project: ApplicationVersion must be higher than last time"; exit 1; fi
    for place in $places; do case $place in
      android)
        (cd .. && . tool/phone.sh && signing "$id") || exit 1; . ../tool/phone.sh; signing "$id"
        build -f net11.0-android '-p:AndroidPackageFormats="aab;apk"' -p:AndroidKeyStore=true "-p:AndroidSigningKeyStore=$store" -p:AndroidSigningKeyAlias=$alias "-p:AndroidSigningStorePass=file:$password" "-p:AndroidSigningKeyPass=file:$password" -o "$(path "$out")"
        cp "$out/$id-Signed.aab" "$PACKAGE/$id-$VERSION.aab" && cp "$out/$id-Signed.apk" "$PACKAGE/$id-$VERSION-try.apk" && signed "$PACKAGE/$id-$VERSION.aab" || exit 1
        echo "Before the yes: $id-$VERSION-try.apk (build/package) on a phone over the version before. It starts, and the data is still there?" ;;
      windows)
        if [ "$(uname -o 2> /dev/null)" != Msys ]; then echo 'The Windows version can only be built on Windows'; exit 1; fi
        build -f net11.0-windows10.0.19041.0 -r win-x64 --self-contained -p:WindowsAppSDKSelfContained=true -o "$(cygpath -m "$out")/$name"
        # not Compress-Archive: it writes \ into the names, and other programs complain
        "$(cygpath "$SYSTEMROOT")/System32/tar.exe" -a -cf "$(cygpath -w "$PACKAGE")\\$name-$VERSION-windows.zip" -C "$(cygpath -w "$out")" "$name" || exit 1
        echo 'Windows warns everybody who starts it, as long as it is not signed with a bought certificate.' ;;
      *) echo "deploy/place: android or windows, not: $place"; exit 1 ;;
    esac; done; rm -rf "$out" ;;
  publish) . ../tool/phone.sh
    for file in "$PACKAGE"/*; do hand_over "$file" ''; done
    echo 'Android: the owner uploads the .aab in the Play Console: Test and release, internal test. Later from there to a small share of people, then to all. Windows: the .zip goes onto the website, with its checksum; the old one stays there. An app on a phone can not be taken back: repaired is forward.'; exit 8 ;;
  *) echo "Not known: $1"; exit 64 ;;
esac
