#!/bin/sh
# tool/review.sh: the whole change, only the fixes, and "nothing was changed after the review": sh tests/review_test.sh
tool=$(cd "$(dirname "$0")/../plugins/solid/project/tool" && pwd)
work=$(mktemp -d); cd "$work" || exit 1
failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
same() { sh tool/review.sh --same > build/same 2>&1 && echo green || echo red; }
mkdir -p tool app/tests design build; cp "$tool/review.sh" "$tool/state.sh" tool/; : > tool/kit.sum
echo /build/ > .gitignore; echo one > app/code; echo '# Spec' > SPEC.md; echo x > design/preview.html; echo rules > app/tests/project_rules.ts
printf '| D01 | a | b | c | Proposed |\n| 1 | A | F01 | x | 0 | todo |\n' > PLAN.md
mkdir app/test solid; printf 'F01 row 1\nF01 row 2\n' > solid/known.txt; printf 'one\ntwo\n' > app/test/old_test.dart; echo keep > app/test/kept.test.ts
git init -q . && git config user.email a@example.com && git config user.name a && git config core.autocrlf false && git add -A && git commit -qm start
ok 'no review yet' "$(same)" red
echo two > app/code; echo new > app/new; sh tool/review.sh > /dev/null
ok 'new files are in it' "$(grep -c '^+new' build/review.md)" 1
ok 'nothing changed' "$(same)" green
sed -i.x 's/todo/done/' PLAN.md; rm PLAN.md.x; ok 'only the status' "$(same)" green
echo three > app/code; ok 'code changed after the review' "$(same)" red
sh tool/review.sh --fixes > /dev/null; ok 'only the fix' "$(grep -c '^+three' build/review.md) $(grep -c '^+new' build/review.md)" '1 0'
ok 'after the second round' "$(same)" green
cp PLAN.md build/plan; echo '- F01 row 2: look at it by hand' >> PLAN.md; ok 'a line added to the plan after the review' "$(same)" red; cp build/plan PLAN.md
echo 'F01 row 1' > solid/known.txt; sh tool/review.sh > /dev/null; ok 'a known gap closed' "$(same)" green
printf 'F01 row 1\nF01 row 2\nF02 row 1\n' > solid/known.txt; sh tool/review.sh > /dev/null; ok 'a new known gap' "$(same)" red; git checkout -q solid/known.txt; sh tool/review.sh > /dev/null
sed -i.x 's/Proposed/Accepted/' PLAN.md; rm PLAN.md.x; ok 'a decision accepted by oneself' "$(same)" red; git checkout -q PLAN.md
for file in SPEC.md design/preview.html app/tests/project_rules.ts; do cp $file build/old; echo more >> $file; sh tool/review.sh > /dev/null; ok "$file changed, even before the review" "$(same)" red; cp build/old $file; done
sh tool/review.sh > /dev/null; git add -A; ok 'staged files' "$(same)" green
git reset -q; named() { sh tool/review.sh | grep -c "^$1" ; }
ok 'nothing loosened' "$(grep -c 'see less' build/review.md)" 0
echo three >> app/test/old_test.dart; ok 'a test more is no warning' "$(named 'existing test')" 0
echo one > app/test/old_test.dart; ok 'an existing test changed' "$(named 'existing test changed: app/test/old_test.dart')" 1; ok 'at the top of the review' "$(sed -n 4p build/review.md)" 'existing test changed: app/test/old_test.dart'; ok 'a corrected test may be saved' "$(same)" green
mv app/test/old_test.dart build/; ok 'a test deleted' "$(named 'test deleted: app/test/old_test.dart')" 1; ok 'not without the owner' "$(same)" red; mv build/old_test.dart app/test/
for line in "test('x', () {}, skip: true);" "test.skip('x', () => {})" '@pytest.mark.skip' '[Fact(Skip = "later")]' '[Fact(DisplayName = "x", Skip = "later")]' "test('x', () {}, skip: kIsWeb);" "@skip('x')" "test.todo('x')"; do echo "$line" > app/test/new_x; ok "switched off: $line" "$(named 'test switched off: app/test/new_x') $(same)" '1 red'; done; rm app/test/new_x
echo '// ignore: unused_field' > app/new; ok 'a silenced warning is named' "$(named 'warning silenced: app/new') $(same)" '1 green'
printf 'latest.skip(3);\nlimit.skip(1);\nlist.skip(2); // skip: the first two\n' > app/new; printf 'latest.skip(3);\nskip: false\n' > app/test/new_x; ok 'harmless words' "$(named '[tw][ea][sr].*new')" 0; rm app/test/new_x
cd / && rm -rf "$work"
exit $failed
