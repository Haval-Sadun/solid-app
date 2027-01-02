# Used by photo.sh, look.sh and the plugin's sheet.sh, with the installed Chrome or Edge: photograph <address> <picture> <width> <height>; page_text <address> <file> = the page after its scripts ran.
web() { printf %s "$1" | sed 's/%/%25/g; s/#/%23/g'; } # the two signs of a folder name that mean something else in an address
folder() { pwd -W 2>/dev/null || pwd; }
photograph() { browse "$1" "$2" --window-size="$3,$4" --screenshot="$2"; }
page_text() { browse "$1" "$2" --dump-dom; }
cutout() { # <address of a picture> <new picture> <left> <top> <width> <height>, in full size
  echo "<!doctype html><body style=\"margin:0;overflow:hidden\"><img src=\"$(web "$1")\" style=\"display:block;margin:-$4px 0 0 -$3px\">" > "$2.html"
  photograph "file:///${2#/}.html" "$2" "$5" "$6"; }
browse() { # <address> <file that proves it worked> <options>
  address=$(web "$1"); proof=$2; shift 2
  # A browser that hangs is stopped after a minute and started once more. macOS has no "timeout", but perl.
  if command -v timeout > /dev/null; then limit='timeout 60'; else limit='perl -e alarm(shift);exec(@ARGV) 60'; fi
  for try in 1 2; do for browser in "$PROGRAMFILES/Google/Chrome/Application/chrome.exe" "$PROGRAMFILES (x86)/Microsoft/Edge/Application/msedge.exe" "$PROGRAMFILES/Microsoft/Edge/Application/msedge.exe" \
    "$LOCALAPPDATA/Google/Chrome/Application/chrome.exe" "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" \
    /usr/bin/google-chrome /usr/bin/chromium /usr/bin/chromium-browser /usr/bin/microsoft-edge; do
    if [ ! -x "$browser" ]; then continue; fi
    profile=$(mktemp -d)
    rm -f "$proof"
    $limit "$browser" --headless=new --user-data-dir="$profile" --allow-file-access-from-files --virtual-time-budget=5000 --hide-scrollbars "$@" "$address" > "$proof.txt" 2>/dev/null
    if grep -q '</html>' "$proof.txt" && [ ! -f "$proof" ]; then mv "$proof.txt" "$proof"; else rm -f "$proof.txt"; fi
    rm -rf "$profile" 2>/dev/null
    if [ -f "$proof" ]; then return 0; fi
  done; done
  return 1
}
