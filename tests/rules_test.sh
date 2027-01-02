#!/bin/sh
# Shows the shared rules (tool/rules.awk) one good project and every mistake they must catch: sh tests/rules_test.sh
here=$(cd "$(dirname "$0")" && pwd); rules=$(cd "$here/../plugins/solid/project/tool" && pwd)/rules.awk
work=$(mktemp -d); cd "$work" || exit 1
failed=0
good() {
  echo 'Parts: app (flutter)' > guide
  cat > spec <<'S'
| S01 | Home | see it | F01, F03 |
| S02 | List | see it | F01, F02 |
### F01 First
| 1 | a | b | c |
| 2 | a | b | c |
| 3 | (removed in v2) | - | - |
### F02 Second
| 1 | a | b | c |
S
  cat > design <<'S'
## 2. Colours
| `primary` | #1565C0 | #90CAF9 | button | logo |
## 3. Sizes and type
| `radiusCard` | 16 | cards | A |
## 4. Parts
#FFFFFF
S
  cat > plan <<'S'
| D02 | Package `dio` 5 for the server, see https://pub.dev/path | why | rule | Accepted |
## 7. Build order
| 1 | A | F01 | x | 0 | done |
| 2 | B | F02 | x | 1 | todo |
## Manual checks
- F01 r2: on a phone
S
  printf ':root { --primary: #1565c0; --radiusCard: 16px }\n.dark { --primary: #90caf9 }\n<div id="s01_light"></div><div id="s01_empty_light"></div><div id="s01_empty_phone_dark"></div><div id="s02_light"></div>\n' > preview
  printf 'radiusCard 16\ncolour #1565C0\ncolour #90CAF9\n' > theme
  echo dio > packages
  printf "test('test_f01_row1_works')\ncheckPage('s01', open)\nawait CheckPage(\n \"s01_empty\", open)\n" > tests
}
run() { awk -f "$rules" role=guide guide role=spec spec role=design design role=plan plan role=preview preview role=theme theme role=packages packages role=tests tests; }
expect() { # <number of mistakes> <what>
  count=$(run | grep -c '^rules: ')
  if [ "$count" -eq "$1" ]; then echo "ok   $2"; else echo "FAIL $2: $1 expected, $count found"; run; failed=1; fi
  good
}
good
expect 0 'a good project'
sed -i.x 's/16px/12px/' preview; expect 1 'another size in the preview'
sed -i.x 's/#1565c0/#1565c1/' preview; expect 1 'another colour in the preview'
echo 'gap 8' >> theme; expect 1 'a size only in the theme'
sed -i.x 's/16/12/' theme; expect 1 'another size in the theme'
sed -i.x '/radius/d' theme; expect 1 'a size missing in the theme'
sed -i.x 's/90CAF9/90CAF8/' theme; expect 2 'another colour in the theme'
echo http >> packages; expect 1 'a package nobody decided on'
echo path >> packages; expect 1 'a package whose name only stands in a web address'
sed -i.x 's/| Accepted |/| Proposed |/' plan; expect 1 'a package in a decision that is only proposed'
sed -i.x 's/`dio` 5/`dio 5`/' plan; expect 0 'a package with its version in the same marks'
sed -i.x 's/`dio` 5/`dio_extra`/' plan; expect 1 'a decision about a package with a longer name'
sed -i.x 's/row1/row10/' tests; expect 1 'row 10 is not row 1'
sed -i.x 's/F01 r2/F01 r20/' plan; expect 1 'a row without test and manual check'
sed -i.x 's/F02 | x | 1 | todo/F02 | x | 1 | done/' plan; expect 2 'a second feature built without test and picture'
sed -i.x 's/^| 2 | B |/| 2 | B (risky) |/' plan; expect 0 'a risky row counts like any other'
sed -i.x 's/^| 2 | B |/| 2 | B (risky) |/; s/F02 | x | 1 | todo/F02 | x | 1 | done/' plan; expect 2 'and needs its test and picture like any other'
sed -i.x 's/| todo/| finished/' plan; expect 1 'an unknown status'
sed -i.x 's/s01_empty/s01_full/' tests; expect 1 'a drawn state nobody checked'
sed -i.x 's/F02 Second/F01 Second/' spec; expect 3 'the same feature twice, and the other one gone'
sed -i.x 's/^| 2 | a | b | c |/| 1 | a | b | c |/' spec; expect 1 'two rows with one number'
sed -i.x '1s/^/# {{AppName}}\nStatus: APPROVED\n/' spec; expect 1 'an approved file with a gap'
sed -i.x '1s/^/# {{AppName}}\nStatus: DRAFT\n/' spec; expect 0 'a draft with a gap'
# What was missed before: other ways to write a heading, a feature nobody planned, numbers that are there twice
sed -i.x 's/F01 r2/F09 r2/; ' plan; sed -i.x 's/^### F01 First/### F01: First/' spec; expect 1 'F01 with a colon still has its rows'
sed -i.x 's/F01 r2/F09 r2/; ' plan; sed -i.x 's/^### F01 First/### **F01** First/' spec; expect 1 'F01 in bold too'
sed -i.x 's/^| 2 | a | b | c |/| 2 | a \\| x | b | c |/; s/^| 1 | a/| 1 | a \\| x/' spec; expect 0 'a sign \| inside a cell'
sed -i.x 's/| B | F02 |/| B \\| C | F02 |/' plan; expect 0 'the same in the build order'
sed -i.x 's/| F02 | x/| F2 | x/' plan; expect 2 'an ID that is not in the spec, and so a screen without its open row'
sed -i.x 's/| F02 | x/| F01–F03 | x/' plan; expect 2 'a range instead of IDs, and one that is not there'
sed -i.x 's/| F02 | x/| F01-F02 | x/' plan; expect 1 'a range with a simple line'
plan_for() { printf '# x\nVersion: 0.2 · Status: APPROVED\n### F03 Third\n\nRelease: %s · Screens: S01\n' "$1" | cat - spec > spec.new; mv spec.new spec; printf '# x\nVersion: 0.1 · Status: %s · Based on SPEC v%s · Date: x\n' "$2" "$3" | cat - plan > plan.new; mv plan.new plan; }
plan_for v1 APPROVED 0.2; expect 1 'a feature of v1 that no row builds'
plan_for v1 APPROVED 0.1; expect 0 'the plan is not made for this spec yet'
plan_for v1 DRAFT 0.2; expect 0 'a plan that is not finished'
plan_for later APPROVED 0.2; expect 0 'a feature for later'
plan_for v1 APPROVED 0.2; sed -i.x 's/F03 Third/F03 Third (removed in v0.2)/' spec; expect 0 'a feature that was removed'
plan_for v1 APPROVED 0.2; echo '| 3 | C | F03 | x | 1 | dropped |' > row; sed -i.x '/| 2 | B/r row' plan; expect 1 'its row was dropped'
echo 'Parts: {{app}}' > guide; expect 0 'the parts are open while the plan is'
echo 'Parts: {{app}}' > guide; plan_for later APPROVED 0.2; expect 1 'and filled in once it is approved'
sed -i.x '1s/^/## 5. Decisions\n/' plan; echo '| D02 | Other | why | rule | Accepted |' > row; sed -i.x '/| D02/r row' plan; expect 1 'two decisions with one number'
printf '## Feedback log\n| FB-01 | a |\n| FB-01 | b |\n' >> plan; expect 1 'two reports with one number'
printf '## 5. Rules\n- **BR01** a\n- **BR01** b\n' >> spec; expect 1 'two rules with one number'
sed -i.x '1s/^/## 3. Screens\n/; s/| S02 | List/| S01 | List/' spec; expect 1 'two screens with one number'
sed -i.x 's/^| 2 | B/| 1 | B/' plan; expect 1 'two rows of the plan with one number'
for line in '// f01_row1' '  # f01_row1' '/* f01_row1 */' "test.skip('f01_row1', x)" "test('f01_row1', x, skip: true)" "xit('f01 row1', x)" '[Fact(Skip = "later")] public void F01_Row1()'; do
  echo "$line" > more; sed -i.x "s/test('test_f01_row1_works')//" tests; cat more >> tests; expect 1 "no test: $line"; done
printf '/* old\n f01_row1\n*/\n' > more; sed -i.x "s/test('test_f01_row1_works')//" tests; cat more >> tests; expect 1 'no test: a long comment'
printf '@pytest.mark.skip\n@other\ndef test_f01_row1(): pass\n' > more; sed -i.x "s/test('test_f01_row1_works')//" tests; cat more >> tests; expect 1 'no test: switched off in the line above'
printf '@pytest.mark.skip\ndef test_other(): pass\ndef test_f01_row1(): pass\n' > more; sed -i.x "s/test('test_f01_row1_works')//" tests; cat more >> tests; expect 0 'a test after one that is switched off'
sed -i.x "s/checkPage('s01', open)/\/\/ checkPage('s01', open)/" tests; expect 1 'a page check in a comment'
# A big project: 300 rows, 20000 lines of tests; before, this took minutes.
awk 'BEGIN { for (f = 10; f < 60; f++) { print "### F" f " x"; for (r = 1; r <= 6; r++) print "| " r " | a | b | c |" } }' >> spec
awk 'BEGIN { print "## 7. Build order"; for (f = 10; f < 60; f++) print "| " f " | x | F" f " | x | 0 | done |" }' >> plan
awk 'BEGIN { for (f = 10; f < 60; f++) for (r = 1; r <= 6; r++) { print "test(\047f" f "_row" r "_x\047)"; for (i = 0; i < 66; i++) print "  expect(something(" i "), equals(\"one\"));" } }' >> tests
began=$(date +%s); expect 0 'a big project'; took=$(($(date +%s) - began)); if [ $took -le 15 ]; then echo "ok   in $took s"; else echo "FAIL took $took s"; failed=1; fi
# The awk of macOS stops at a comparison in "print" that has no brackets around it, and the script goes on with nothing.
bare() { awk '{ while (match($0, /(^|[^A-Za-z_])print /)) { $0 = substr($0, RSTART + RLENGTH); text = $0; gsub(/"[^"]*"/, "", text); while (gsub(/\([^()]*\)/, "", text)) ; sub(/[;}|].*/, "", text)
  if (text ~ /<|[=!>]=/) { print FILENAME ": " text; next } } }' "$@"; }
echo '{ print wide ? "a" : "b", n < 1 ? 1 : n }' > more; echo '{ print a; if (a < b) print (a < b ? "<" : "x"), c > "file" }' >> more
if [ "$(bare more | wc -l | tr -d ' ')" = 1 ]; then echo 'ok   finds a comparison without brackets, and only that'; else echo "FAIL comparison without brackets: $(bare more)"; failed=1; fi
found=$(find "$(dirname "$rules")/../.." "$here" -name '*.sh' ! -name rules_test.sh -exec cat {} + | bare | cut -c1-200; bare "$rules")
if [ -z "$found" ]; then echo 'ok   no script prints a comparison without brackets'; else echo "FAIL macOS cannot read: $found"; failed=1; fi
rm -rf "$work"
exit $failed
