#!/bin/sh
# tool/upload.sh: what it refuses, that only the shown package arrives, the order of the parts, a website that comes back: sh tests/upload_test.sh
# The places are folders on this computer, reached through a made-up ssh; the parts are made-up small ones with the kits' real scripts for uploading.
plugin=$(cd "$(dirname "$0")/../plugins/solid" && pwd)
python=python3; if ! python3 -c '' 2> /dev/null; then python=python; fi
work=$(mktemp -d); far=$(mktemp -d); tools=$(mktemp -d); log=$(mktemp); failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; tail -15 "$log"; failed=1; fi; }
has() { if grep -qE "$1" "$log"; then echo yes; else echo no; fi; }
run() { sh tool/upload.sh "$@" > "$log" 2>&1; }
save() { git add -A && git -c core.hooksPath=/dev/null commit -qm "$1" > /dev/null; }
cd "$work" && git init -q . && git config user.email a@example.com && git config user.name a && git config core.autocrlf false && git remote add origin https://github.com/example/shop.git || exit 1
sh "$plugin/templates.sh" > /dev/null
mkdir -p backend web/deploy web/app/utils web/public app .github/workflows; echo '# made up' > .github/workflows/check.yml
cat > backend/kit.sh <<'END'
#!/bin/sh
# kit=django: made up
case $1 in
  check) echo checked >> "${CHECKED:-/dev/null}" ;;
  package) cp code.txt "$PACKAGE/" ;;
  publish) if [ -n "$SERVER_FAILS" ]; then exit 1; fi; echo server >> "$FAR/order" ;;
esac
END
echo one > backend/code.txt
cat > app/kit.sh <<'END'
#!/bin/sh
# kit=flutter: made up
case $1 in
  number) cat number.txt ;;
  raise) echo 1.0.1 > number.txt ;;
  package) . ../tool/phone.sh; signing com.example.shop || exit 1; echo app > "$PACKAGE/app.aab" ;;
  publish) echo app >> "$FAR/order"; exit 8 ;;
esac
END
echo 1.0.0 > app/number.txt
cat > web/kit.sh <<'END'
#!/bin/sh
# kit=web: made up, with the real script for uploading and pages that need no Nuxt
case $1 in
  pages)
    rm -rf .output; mkdir -p .output/public/about
    for page in index.html about/index.html 404.html; do echo "<title>$page $(cat app/text.txt)</title>" > ".output/public/$page"; done
    echo style > ".output/public/a style.css" ;;
  package | publish | look | back | status) sh deploy/send.sh "$@"; result=$?; if [ "$1" = publish ] && [ $result = 0 ]; then echo web >> "$FAR/order"; fi; exit $result ;;
esac
END
cp "$plugin/kits/web/files/deploy/"* web/deploy/; echo first > web/app/text.txt; echo .output > web/.gitignore
port=$($python -c 'import socket; s = socket.socket(); s.bind(("localhost", 0)); print(s.getsockname()[1])' | tr -d '\r')
echo "export const site = { url: 'http://localhost:$port', }" > web/app/utils/site.ts
cat > "$tools/ssh" <<'END'
#!/bin/sh
while [ "${1#-}" != "$1" ]; do shift 2; done; shift
if [ -n "$CUT" ]; then case "$*" in tar*) head -c 2000 | sh -c "$*"; exit 255 ;; esac; fi
cd "$FAR" && exec sh -c "$*"
END
cat > "$tools/gh" <<'END'
#!/bin/sh
if [ "$GITHUB_SAYS" = gone ]; then exit 1; fi
echo "${GITHUB_SAYS:-completed|success}"
END
chmod +x "$tools"/*; mkdir "$tools/home"; PATH=$tools:$PATH; FAR=$far; HOME=$tools/home; LOOK_WAIT=50; export PATH FAR HOME LOOK_WAIT
save start; echo "- [x] Security look: PASS $(git rev-parse --short HEAD)" >> PLAN.md; save look

echo '| FB-01 | today | owner | anybody gets in | bug (risky) | done | x |' >> PLAN.md; save 'FB-01: x'; run backend; ok "a risky repair since the security look" "$? $(has 'look again first')" '1 yes'; git reset -q --hard HEAD~1
# A piece that is saved closes its slip by itself; one with a commit and no check is still open
mkdir -p build; here=$(git rev-parse HEAD~1); printf '1|start piece|F01 x|%s\n2|check|green|\n' "$here" > build/job.txt; run backend; ok "right after saving a piece" "$? $([ -f build/job.txt ] && echo open)" '0 '
printf '1|start piece|F01 x|%s\n' "$here" > build/job.txt; run backend; ok "a piece that was never checked" "$? $(has 'still open')" '1 yes'; rm build/job.txt
run nothing; ok "an unknown part" "$? $(has 'no part')" '1 yes'
echo x > loose.txt; run backend; ok "something is not saved" "$? $(has 'Not everything is saved')" '1 yes'; rm loose.txt
says() { GITHUB_SAYS=$1; export GITHUB_SAYS; }
says 'completed|failure'; run backend; ok "red at GitHub" "$? $(has 'RED for')" '1 yes'
says 'none|'; run backend; ok "never tested at GitHub" "$? $(has 'push it first')" '1 yes'
says 'in_progress|'; run backend; ok "still testing" "$? $(has 'wait for it')" '1 yes'
CHECKED=$tools/checked; export CHECKED; says gone; run backend; ok "GitHub can't be reached: the check runs here" "$? $(has "can't be reached") $(sort -u "$CHECKED")" '0 yes checked'
says 'completed|success'
run backend --yes ''; ok "no yes" "$? $(ls "$far")" '1 '
run backend; code=$(sed -n 's/.*--yes //p' "$log"); echo other > build/package/backend/code.txt; run backend --yes "$code"; ok "another package than the shown one" "$? $(has 'not what was shown') $(ls "$far")" '1 yes '

run app; ok "no signing key" "$? $(has 'No signing key for com.example.shop')" '1 yes'
if command -v keytool > /dev/null || [ -x "$JAVA_HOME/bin/keytool" ]; then
  printf 'a secret word 1\na secret word 1\n' | sh tool/phone.sh key com.example.shop > "$log" 2>&1; ok "the owner makes a key" "$? $(ls "$HOME/.signing/com.example.shop" | tr '\n' ' ')" '0 password upload.jks '
  printf 'a secret word 2\na secret word 2\n' | sh tool/phone.sh key com.example.shop > "$log" 2>&1; ok "never a second key over the first" "$? $(cat "$HOME/.signing/com.example.shop/password")" '1 a secret word 1'
else mkdir -p "$HOME/.signing/com.example.shop"; echo x > "$HOME/.signing/com.example.shop/upload.jks"; printf 'a secret word 1' > "$HOME/.signing/com.example.shop/password"; fi
mkdir inside; cp -R "$HOME/.signing" inside/; (HOME=$(git rev-parse --show-toplevel)/inside; . tool/phone.sh; signing com.example.shop) > "$log"; ok "a key inside the project" "$? $(has 'inside the project')" '1 yes'; rm -rf inside

SERVER_FAILS=1; export SERVER_FAILS
echo 'ssh shop@example.com /nowhere' > web/deploy/place; save place
run app web backend; cat "$log" > "$tools/shown"; run app web backend --yes "$(sed -n 's/.*--yes //p' "$log")"; ok "the server fails: website and app aren't started" "$? $(has 'Not started: web app') $(ls "$far")" '1 yes '
unset SERVER_FAILS
ok "no password in what is shown" "$(cat "$tools/shown" "$log" | grep -cE 'secret word|upload\.jks')" 0

ln -s "$tools/home" "$tools/link" 2> /dev/null
if [ ! -L "$tools/link" ]; then echo "not checked here: the website (this system makes no links)"; exit $failed; fi
echo "ssh shop@example.com $far/www" > web/deploy/place; save place
serve() { # serve <folder>
  (exec $python -m http.server "$port" --bind localhost --directory "$1" > /dev/null 2>&1) & server=$!
  for n in 1 2 3 4 5 6 7 8 9 10; do if curl -s -o /dev/null "http://localhost:$port/"; then return; fi; sleep 1; done; }
serve "$far/www"; trap 'kill $server' EXIT
put() { run "$@" || return 1; run "$@" --yes "$(sed -n 's/.*--yes //p' "$log")"; }
online() { cat "$far/www/index.html"; }
whole() { (cd "$far/www/" && find . -type f -exec cksum {} + | sort); }
mkdir "$far/www"; put web; ok "a real folder at the place is never replaced" "$? $(has 'a real folder')" '1 yes'; rmdir "$far/www"
rm -f "$far/order"; put app backend web; ok "three parts, the server first" "$? $(tr '\n' ' ' < "$far/order") $(online) $(git tag | tr '\n' ' ')" '0 server web app  <title>index.html first</title> app-v1.0.0 backend-v1.0.0 web-v1.0.0 '
ok "a note for each" "$(grep -c ' online: v1.0.0' PLAN.md)" 3; save note
echo other > app/other.txt; save 'F02 x'; run app; ok "a used number is raised" "$? $(has 'was used already') $(cat app/number.txt)" '1 yes 1.0.1'; git checkout -q app
echo second > web/app/text.txt; save 'F02 x'
CUT=1; export CUT; put web; ok "cut off in the middle: nothing changes" "$? $(has 'Nothing was changed') $(online)" '1 yes <title>index.html first</title>'; unset CUT
before=$(whole)
put web; ok "the next version" "$? $(online) $(has 'pages, all new')" '0 <title>index.html second</title> yes'; save note
run web --back; ok "back, file by file the same" "$? $([ "$(whole)" = "$before" ] && echo same) $(grep -c 'online: web-v1.0.0, brought back' PLAN.md)" '0 same 1'; save note
echo third > web/app/text.txt; save 'F03 x'
# It arrives, but the real place shows something else: here another server answers
kill $server; sleep 1; mkdir "$tools/old" && cp -R "$far/www/." "$tools/old/"; serve "$tools/old"
put web; ok "it doesn't show the new one: the old one comes back" "$? $(has 'did not arrive') $(online)" '1 yes <title>index.html first</title>'
run web --back; ok "and the broken one never comes back" "$(grep -c third "$far/www/index.html") $(cat "$far"/www.releases/*/index.html | grep -c third)" '0 0'; git checkout -q PLAN.md
echo 'ftp example.com /www' > web/deploy/place; save place; run web; ok "FTP is refused" "$? $(has 'FTP sends')" '1 yes'
exit $failed
