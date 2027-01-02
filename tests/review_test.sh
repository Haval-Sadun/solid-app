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
# The check itself
echo 0.1 > tool/version; printf '1-1 tool/state.sh\n2-2 app/kit.sh\n' > tool/kit.sum; mkdir docs; echo rules > docs/solid.md; echo conventions > docs/web.md; printf '#\n# kit=web: x\n' > app/kit.sh; git add -A; git commit -qm kit
ok 'nothing changed in the check' "$(named 'check changed')" 0
echo '# weaker' >> tool/state.sh; ok 'a changed check is named' "$(named 'check changed: tool/state.sh') $(same)" '1 red'; ok 'and stands in the review' "$(grep -c '^+# weaker' build/review.md)" 1
sed -i.x 's/^1-1/1-2/' tool/kit.sum; rm tool/kit.sum.x; ok 'also when its sum was changed along' "$(named 'check changed')" 2; git checkout -q tool
echo more >> docs/web.md; ok 'changed conventions' "$(named 'check changed: docs/web.md') $(same)" '1 red'
echo 0.2 > tool/version; echo '# newer' >> tool/state.sh; ok 'an update is no warning' "$(named 'check changed') $(grep -c '^+# newer' build/review.md)" '0 0'; git checkout -q tool docs
echo '3-3 web/kit.sh' >> tool/kit.sum; ok 'a part more neither' "$(named 'check changed')" 0; git checkout -q tool
# One row of the plan by its feature
cp "$tool/row.sh" tool/; printf '## 7. Build order\n| 1 | A | F01 | x | 0 | done |\n| 2 | B \\| C | F02 | x | 1 | done |\n| 3 | F02 change | F02 | x | 1 | todo |\n| 0 | N | n/a | x | 0 | done |\n' > PLAN.md
row() { sh tool/row.sh "$@" > /dev/null 2>&1 && sed -n 2p build/row.md | cut -d'|' -f2 | tr -d ' ' || echo none; }
ok 'by number, by feature, the next one' "$(row 2) $(row F02) $(row F01) $(row)" '2 3 1 3'
sed -i.x 's/| F02 change |/| F02 change (risky) |/' PLAN.md; rm PLAN.md.x; ok 'a risky row is read like any other' "$(row 3) $(row F02) $(row) $(sed -n 2p build/row.md | grep -c '(risky)')" '3 3 3 1'
ok 'what is not there' "$(row 9) $(row F09) $(row x)" 'none none none'
cd / && rm -rf "$work"
exit $failed
