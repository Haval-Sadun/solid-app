#!/bin/sh
# setup.sh --adopt in a project that was there before: nothing of it may change, old gaps are known, new ones are not: sh tests/adopt_test.sh
plugin=$(cd "$(dirname "$0")/../plugins/solid" && pwd)
work=$(mktemp -d); cd "$work" || exit 1
failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
result() { "$@" > /dev/null 2>&1 && echo green || echo red; }
mkdir -p src test build .githooks
echo 'price=3' > src/price; echo '# old test: three for bread' > test/bread_test.sh; echo '. ./src/price; [ $price = 3 ]' >> test/bread_test.sh
echo keep > build/mine; echo '*.txt text' > .gitattributes; echo '/dist/' > .gitignore; echo '# My rules' > CLAUDE.md; printf '#!/bin/sh\n# Blocks a commit while the check is red.\necho mine\n' > .githooks/pre-commit
git init -q . && git config user.email a@example.com && git config user.name a && git config core.autocrlf false
ok 'without a commit it refuses' "$(result sh "$plugin/setup.sh" --adopt)" red
git add -A && git commit -qm start
ok 'it sets up' "$(result sh "$plugin/setup.sh" --adopt)" green
ok 'a second time it refuses' "$(result sh "$plugin/setup.sh" --adopt)" red
ok 'only .gitignore and .gitattributes differ' "$(git diff --name-only | tr '\n' ' ')" '.gitattributes .gitignore '
ok 'their old lines stay' "$(head -1 .gitattributes) $(head -1 .gitignore)" '*.txt text /dist/'
ok 'its own hook stays' "$(tail -1 .githooks/pre-commit)" 'echo mine'
ok 'and git keeps using what it used' "$(git config core.hooksPath)" ''
ok 'files of the project in build/ are still seen by git' "$(echo x > build/new; git status --short build)" '?? build/new'; rm build/new
ok 'an empty check is red' "$(result sh tool/check.sh solid)" red
cat > solid/project.sh <<'S'
check() { echo run >> build/look.old; for file in $(tests); do sh "$file" || return 1; done; }
try() { for file in "$@"; do sh "$file" || return 1; done; }
tests() { git ls-files -co --exclude-standard | grep '_test\.sh$'; }
S
cp "$plugin/project/SPEC.md" "$plugin/project/PLAN.md" .
printf '# X: Spec\nVersion: 0.1 · Status: APPROVED\n## 4. Features\n### F01 Prices\n| # | Given | When | Then |\n|---|---|---|---|\n| 1 | bread | buy | 3 |\n| 2 | nothing | buy | error |\n\nRelease: v1\n' > SPEC.md
printf '# X: Plan\nVersion: 0.1 · Status: APPROVED · Based on SPEC v0.1\n## 7. Build order\n| # | Build | Covers | Files | Depends on | Status |\n|---|---|---|---|---|---|\n| 1 | Prices | F01 | src | n/a | done |\n' > PLAN.md
printf '# X: Design\nVersion: 0.1 · Status: APPROVED\n' > DESIGN.md
ok 'rows without a test are red' "$(sh tool/check.sh rules | grep -c 'has no test')" 2
echo 'f01_row1 | test/bread_test.sh | three for bread' >> solid/covered.txt
ok 'an older test counts by covered.txt' "$(sh tool/check.sh rules | grep -c 'has no test')" 1
sed -i.old 's/three for bread$/three for bred/' solid/covered.txt; rm solid/covered.txt.old
ok 'but only if it is really there' "$(sh tool/check.sh rules | grep -c 'has no test')" 2
sed -i.old 's/three for bred$/three for bread/' solid/covered.txt; rm solid/covered.txt.old
sh "$plugin/setup.sh" --known > /dev/null
ok 'the old gap is known' "$(cat solid/known.txt)" 'rules: F01 row 2 has no test and no manual check'
ok 'the whole check is green' "$(result sh tool/check.sh)" green
runs=$(wc -l < build/look.old); sh tool/check.sh > /dev/null; ok 'and remembered' "$(wc -l < build/look.old)" "$runs"
sed -i.old 's/^| 2 | nothing.*/&\n| 3 | cake | buy | 5 |/' SPEC.md; rm SPEC.md.old
ok 'a new row without a test is red' "$(sh tool/check.sh rules | grep '^rules: F[0-9]')" 'rules: F01 row 3 has no test and no manual check'
printf '# f01_row3\n' > test/cake_test.sh; ok 'a comment is no test' "$(result sh tool/check.sh)" red; printf 'f01_row3() { :; }\n' > test/cake_test.sh; ok 'its test makes it green' "$(result sh tool/check.sh)" green
mv test/bread_test.sh bread.old; ok 'a deleted test: no error text' "$(sh tool/check.sh rules 2>&1 | grep -ci 'no such file')" 0; mv bread.old test/bread_test.sh
echo 'price=4' > src/price; ok 'a mistake in the code is red' "$(result sh tool/check.sh)" red; echo 'price=3' > src/price
mkdir spec; echo 'exit 1' > spec/x_test.sh; ok 'a changed test in spec/ is seen' "$(result sh tool/check.sh solid)" red; rm -r spec
ok 'one test file' "$(result sh tool/try.sh solid test/bread_test.sh)" green
sh tool/review.sh > /dev/null; ok 'the review shows the product, not the kit' "$(grep -c '^diff.*test/cake' build/review.md) $(grep -c '^diff.*tool/' build/review.md)" '1 0'
ok 'pictures: a word instead of an error' "$(result sh tool/look.sh s01)" green
pictures='tool/browser.sh tool/photo.sh tool/look.html tool/lines.html tool/drawing.html tool/words.js tool/changes.sh tool/changes.html'
ok 'no tools for pictures' "$(ls $pictures 2>/dev/null | wc -l | tr -d ' ')" 0
mkdir design; echo x > design/preview.html; sh "$plugin/setup.sh" --update > /dev/null; ok 'they come with the first drawing' "$(ls $pictures | wc -l | tr -d ' ')" 8
rm -r design; sh "$plugin/setup.sh" --update > /dev/null; ok 'and go again without one' "$(ls $pictures 2>/dev/null | wc -l | tr -d ' ')" 0
ok 'the start message' "$(sh "$plugin/hooks/where.sh" . | grep -c 'Everything in the plan is built')" 1
before=$(sh "$plugin/hooks/where.sh" . | grep -o 'comes next is [^.]*'); mkdir -p build; cp "$plugin/guides/first.html" build/first.html
ok 'a first sketch changes neither the check nor the step' "$(result sh tool/check.sh) $(sh "$plugin/hooks/where.sh" . | grep -o 'comes next is [^.]*')" "green $before"; rm build/first.html
sed -i.bak '1,6s/Status: APPROVED/Status: DRAFT/' SPEC.md; ok 'an open wish leads back to change' "$(sh "$plugin/hooks/where.sh" . | grep -c 'comes next is /solid:change\.')" 1; mv SPEC.md.bak SPEC.md
fresh=$(mktemp -d); (cd "$fresh" && sh "$plugin/templates.sh" > /dev/null; sed -i.bak '1,6s/DRAFT/APPROVED/' SPEC.md; rm SPEC.md.bak)
ok 'a brand-new product has no older checks' "$(sh "$plugin/hooks/where.sh" "$fresh" | grep -c 'comes next is /solid:design\.') $(sh "$plugin/hooks/where.sh" "$fresh" | grep -c 'older')" '1 0'
git init -q "$fresh"; before=$(sh "$plugin/hooks/where.sh" "$fresh"); mkdir -p "$fresh/build"; cp "$plugin/guides/first.html" "$fresh/build/first.html"
ok 'a first sketch in a new product: the same message, nothing for git' "$(sh "$plugin/hooks/where.sh" "$fresh")" "$before"; rm -rf "$fresh"
hint() { sh "$plugin/hooks/where.sh" . | grep -c "$1"; }
ok 'the project knows its version' "$(cat tool/version) $(hint 'older')" "$(sed -n 's/.*"version": "\(.*\)".*/\1/p' "$plugin/.claude-plugin/plugin.json") 0"
mv tool/version version.keep; ok 'checks without a version are older' "$(hint 'checks are older.*/solid:update')" 1
echo 0.6.10 > tool/version; ok 'so are those of 0.6.10' "$(hint 'checks are older.*/solid:update')" 1
echo 99.0.0 > tool/version; ok 'an older plugin is named, not the project' "$(hint 'plugin on this computer is older') $(hint 'checks are older')" '1 0'; mv version.keep tool/version
echo '# mine' >> docs/own.md; sh "$plugin/setup.sh" --update > /dev/null
ok 'an update keeps the own files' "$(tail -1 docs/own.md) $(result sh tool/check.sh) $(tail -1 .githooks/pre-commit)" '# mine green echo mine'
echo '# x' >> solid/kit.sh; ok 'a changed kit file is red' "$(result sh tool/check.sh rules)" red
cp PLAN.md plan.keep; echo '| D90 | Speed | kit.sh is slow | rule | Accepted |' >> PLAN.md; ok 'a decision that only mentions the file is not enough' "$(result sh tool/check.sh rules)" red
echo '| D91 | kit ok: solid/kit.sh | why | rule | Proposed |' >> PLAN.md; ok 'a proposed one neither' "$(result sh tool/check.sh rules)" red
echo '| D92 | kit ok: solid/kit.sh, it is slow | why | rule | Accepted |' >> PLAN.md; ok 'an accepted one for exactly this file is' "$(result sh tool/check.sh rules)" green; mv plan.keep PLAN.md; sh "$plugin/setup.sh" --update > /dev/null
# Without a hook of its own the project gets the one of the plugin.
git rm -qf --cached .githooks/pre-commit; rm .githooks/pre-commit; sh "$plugin/setup.sh" --update > /dev/null; git config core.hooksPath .githooks; git add -A
ok 'the hook lets green through' "$(result git commit -qm adopt)" green
ok 'the rules came along, sealed' "$(grep -c 'docs/solid.md' tool/kit.sum) $(grep -c 'taken\|Working with solid' docs/solid.md)" '1 1'
git config --unset core.hooksPath; ok 'a fresh copy is told to switch the check on' "$(hint 'switched off on this computer: git config core.hooksPath .githooks')" 1; git config core.hooksPath .githooks; ok 'and only then' "$(hint 'switched off')" 0
echo 'price=4' > src/price; git add src; ok 'and stops red' "$(result git commit -qm bad)" red
cd / && rm -rf "$work"
exit $failed
