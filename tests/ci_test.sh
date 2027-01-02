#!/bin/sh
# tool/ci.sh: the file for GitHub holds the parts that are there, runs only what was changed since the last green run, and never touches a file of the project: sh tests/ci_test.sh
plugin=$(cd "$(dirname "$0")/../plugins/solid" && pwd)
work=$(mktemp -d); cd "$work" || exit 1
failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
result() { "$@" > /dev/null 2>&1 && echo green || echo red; }
file=.github/workflows/check.yml
git init -q .; git config user.email a@example.com; git config user.name a; git config core.autocrlf false
mkdir tool; cp "$plugin"/project/tool/ci.sh tool/
part() { mkdir "$2"; cp "$plugin/kits/$1/kit.sh" "$plugin/kits/$1/ci.yml" "$2/"; }
jobs() { sed -n '/^jobs:/,$s/^  \([A-Za-z_]*\):.*/\1/p' $file | tr '\n' ' '; }

for kit in web django flutter maui; do
  part $kit one; sh tool/ci.sh > /dev/null
  case $kit in flutter) more='one_iphone ' ;; maui) more='one_windows ' ;; *) more= ;; esac
  ok "$kit alone" "$(jobs)" "rules one $more"
  ok "$kit: every foreign action stands at one commit, nothing may be written, every job has an end" "$(grep 'uses:' $file | grep -vcE '@[0-9a-f]{40} # v[0-9]') $(grep -cE ': write|pull_request_target|secrets\.[A-Z]' $file) $(($(grep -c 'runs-on:' $file) - $(grep -c 'timeout-minutes:' $file))) $(grep -c PART_ $file)" '0 0 0 0'
  ok "$kit: no title, branch or text of others in a command" "$(grep -A9 'run:' $file | grep -c '{{ *\(github.event\.\|github.head\|github.ref\|inputs\)')" 0
  rm -r one
done
part web web; part django backend; part flutter app; sh tool/ci.sh > /dev/null
ok 'three parts' "$(jobs)" 'rules app app_iphone backend web '
ok 'each can be chosen by hand' "$(grep -c 'options: \[everything, app, backend, web\]' $file)" 1
if command -v actionlint > /dev/null; then ok 'GitHub understands it' "$(actionlint -shellcheck= $file 2>&1)" ''; fi
before=$(cksum < $file); sh tool/ci.sh > /dev/null; ok 'a second time changes nothing' "$(cksum < $file)" "$before"
ok 'the check is content' "$(result sh tool/ci.sh --same)" green
sed 's/$/\r/' $file > x; mv x $file; ok 'also with the line endings of Windows' "$(result sh tool/ci.sh --same)" green; sh tool/ci.sh > /dev/null
sed 's/rules$/rules || true/' $file > x; mv x $file; ok 'loosened by hand: red' "$(result sh tool/ci.sh --same)" red; sh tool/ci.sh > /dev/null

# What was changed since the last green run
mkdir bin; cat > bin/gh <<'G'
#!/bin/sh
case "$*" in *'run list'*'--event push --status success'*) cat ../green 2>/dev/null || cat green ;; *'run list'*) cat last ;; *'run view'*) echo 'web: sh tool/check.sh web' ;; esac
G
chmod +x bin/gh; PATH="$work/bin:$PATH"; printf 'green\nlast\nbin/\n' > .gitignore; : > green
save() { mkdir -p "$(dirname "$1")"; echo "$1" >> "$1"; git add -A; git commit -qm "$1"; }
parts() { GITHUB_EVENT_NAME=${1:-push} GITHUB_REF_NAME=main PART=$2 sh tool/ci.sh changed; }
save README.md; start=$(git rev-parse HEAD)
ok 'never green yet: everything' "$(parts)" 'parts=,app,backend,web,'
echo "$start" > green
ok 'nothing changed' "$(parts)" 'parts=,'
save web/pages/a.vue; ok 'only the website' "$(parts)" 'parts=,web,'
save SPEC.md; ok 'then a document: the website was never green, so it stays' "$(parts)" 'parts=,web,'
git rev-parse HEAD > green; save DESIGN.md; ok 'only a document' "$(parts)" 'parts=,'
save PLAN.md; ok 'the plan: the server compares its calls with it' "$(parts)" 'parts=,backend,'
git rev-parse HEAD > green; save tool/x.sh; ok 'the checks themselves: everything' "$(parts)" 'parts=,app,backend,web,'
git rev-parse HEAD > green; git mv web/pages/a.vue app/a; git commit -qm x; ok 'moved from one part to another: both' "$(parts)" 'parts=,app,web,'
echo 0123456789012345678901234567890123456789 > green; ok 'the last green one is gone: everything' "$(parts)" 'parts=,app,backend,web,'
ok 'every week everything, by hand one part' "$(parts schedule) $(parts workflow_dispatch web) $(parts workflow_dispatch everything)" 'parts=,app,backend,web, parts=,web, parts=,app,backend,web,'

# How the last run ended
echo '7|completed|failure|abc1234|https://x' > last; ok 'red: what and where' "$(sh tool/ci.sh last)" 'GitHub: RED for abc1234: web: sh tool/check.sh web https://x'
echo '7|completed|success|abc1234|https://x' > last; ok 'green' "$(sh tool/ci.sh last)" 'GitHub: green for abc1234'
echo '7|in_progress||abc1234|https://x' > last; ok 'still at it' "$(sh tool/ci.sh last)" 'GitHub: still testing abc1234'
: > last; ok 'nothing known: quiet' "$(sh tool/ci.sh last) $(result sh tool/ci.sh last)" ' green'
printf '#!/bin/sh\nexec sleep 30\n' > bin/gh; begun=$(date +%s); sh tool/ci.sh last; ok 'no answer: at most 10 seconds' "$([ $(($(date +%s) - begun)) -le 15 ] && echo yes)" yes

# A file of the project
echo 'name: mine' > $file; before=$(cksum < $file); ok 'a file of the project stays as it is' "$(result sh tool/ci.sh) $(result sh tool/ci.sh --same) $(sh tool/ci.sh last; cksum < $file)" "red green $before"
rm $file; ok 'nobody wanted it: nothing is checked, nothing is written' "$(result sh tool/ci.sh --same) $(ls $file 2>/dev/null)" 'green '
cd / && rm -rf "$work"
exit $failed
