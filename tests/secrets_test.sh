#!/bin/sh
# tool/secrets.sh: a key that is about to be committed is found, its value is never printed, harmless files stay quiet: sh tests/secrets_test.sh
tool=$(cd "$(dirname "$0")/../plugins/solid/project/tool" && pwd)
work=$(mktemp -d); cd "$work" || exit 1
mkdir tool app; cp "$tool/secrets.sh" tool/; failed=0
git init -q . && git config user.email a@example.com && git config user.name a && git config core.autocrlf false; echo '/build/' > .gitignore
a=abcdefghijklmnopqrstuvwxyz0123456789ABCD # the samples are put together here, so that no scanner takes this file for a leak
expect() { # <red or green> <what>
  out=$(sh tool/secrets.sh); if [ $? = 0 ]; then got=green; else got=red; fi
  if [ $got = "$1" ] && ! echo "$out" | grep -q abcdefghij; then echo "ok   $2"; else echo "BAD  $2: $got: $out"; failed=1; fi
}
file() { mkdir -p "$(dirname "$2")"; echo "$3" > "$2"; expect "$1" "$2 $4"; rm "$2"; }
expect green 'nothing there, no commit yet'
file red app/x.dart "const key = 'sk_live_$a';" 'before the first commit'
git add -A; git commit -qm start
file red app/x.dart "const key = 'sk-ant-$a';" Anthropic
file red app/x.dart "const key = 'sk-proj-$a';" OpenAI
file red app/x.dart "const key = 'AIza$(echo "$a" | cut -c1-35)';" Gemini
file green app/google-services.json "AIza$(echo "$a" | cut -c1-35)" 'public on purpose'
file red app/x.txt "token: ghp_$(echo "$a" | cut -c1-36)" GitHub
file red app/x.txt "AKIA""ABCDEFGHIJKLMNOP" Amazon
file red app/server.pem "-----BEGIN ""RSA PRIVATE KEY-----" 'private key'
file red app/.env A=1; file red app/.env.production A=1; file green app/.env.example A=
file red app/android/key.properties a; file red app/upload.jks a
file green app/x.dart "const key = 'sk_test_short'; // sk-something, password" harmless
file red 'app/my notes.txt' "sk_live_$a" 'name with a space'; file red 'app/schlüssel.txt' "sk_live_$a" 'name with an umlaut'
mkdir -p build; echo "sk_live_$a" > build/x; expect green 'what git ignores'
echo "sk_live_$a" > app/known.dart; expect red 'without a decision'
echo '| D02 | Secrets | why | only in `.env`, never in known.dart | Accepted |' > PLAN.md; expect red 'a decision that only mentions the file'
echo '| D02 | secret ok: app/known.dart.old | why | rule | Accepted |' > PLAN.md; expect red 'a decision about another file'
echo '| D07 | secret ok: app/known.dart | why | rule | Proposed |' > PLAN.md; expect red 'a proposed decision'
echo '| D07 | secret ok: app/known.dart | why | rule | Accepted |' > PLAN.md; expect green 'an accepted decision'
git add -A; git commit -qm known; rm PLAN.md; expect green 'what was committed before is not new'
rm app/known.dart; expect green 'a deleted file'
old() { out=$(sh tool/secrets.sh --history); if [ $? = 0 ]; then got=green; else got=red; fi; if [ $got = "$1" ] && [ "$(echo "$out" | grep -c "$3")" = "$4" ] && ! echo "$out" | grep -q abcdefghij; then echo "ok   history: $2"; else echo "BAD  history: $2: $got: $out"; failed=1; fi; }
git add -A; git commit -qm 'deleted again'; old red 'a key that was deleted later' 'known.dart, since' 1
echo '| D07 | secret ok: app/known.dart | why | rule | Accepted |' > PLAN.md; old green 'an accepted decision' 'No key' 1; rm PLAN.md
mkdir 'my app'; echo A=1 > 'my app/.env'; git add -Af; git commit -qm env; git rm -q 'my app/.env'; git commit -qm gone; old red 'a file with passwords' 'my app/.env, since' 1
rm -rf .git; expect green 'without git'
cd / && rm -rf "$work"
exit $failed
