#!/bin/sh
# Shows the shared rules (tool/rules.awk) one good project and every mistake they must catch: sh tests/rules_test.sh
rules=$(cd "$(dirname "$0")/../plugins/solid/project/tool" && pwd)/rules.awk
work=$(mktemp -d); cd "$work" || exit 1
failed=0
good() {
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
run() { awk -f "$rules" role=spec spec role=design design role=plan plan role=preview preview role=theme theme role=packages packages role=tests tests; }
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
sed -i.x 's/| todo/| finished/' plan; expect 1 'an unknown status'
sed -i.x 's/s01_empty/s01_full/' tests; expect 1 'a drawn state nobody checked'
sed -i.x 's/F02 Second/F01 Second/' spec; expect 2 'the same feature twice'
sed -i.x 's/^| 2 | a | b | c |/| 1 | a | b | c |/' spec; expect 1 'two rows with one number'
sed -i.x '1s/^/# {{AppName}}\nStatus: APPROVED\n/' spec; expect 1 'an approved file with a gap'
sed -i.x '1s/^/# {{AppName}}\nStatus: DRAFT\n/' spec; expect 0 'a draft with a gap'
rm -rf "$work"
exit $failed
