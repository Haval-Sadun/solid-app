#!/bin/sh
# tool/job.sh: the job slip is written by the scripts themselves, names the right next step after a break, and knows the time: sh tests/job_test.sh
plugin=$(cd "$(dirname "$0")/../plugins/solid" && pwd)
. "$plugin/../../tests/job_project.sh"
next() { sh tool/job.sh show | sed -n 's/^Next step: \([0-9]\).*/\1/p'; }
lines() { grep -c "^[0-9]*|$1" build/job.txt; }

ok 'nothing open: show says so' "$(sh tool/job.sh show | grep -c 'No piece is open')" 1
sh tool/check.sh > /dev/null 2>&1; ok 'a check without a piece writes nothing' "$(ls build/job.txt 2>/dev/null)" ''
ok 'a row begins with row.sh' "$(sh tool/row.sh 2 > /dev/null; cut -d'|' -f2,3 build/job.txt)" 'start piece|row 2: The prices'
ok 'stopped before the tests' "$(next)" 2
later 1; echo 'f01_row1 f01_row2 3' > app/test_price
ok 'red tests are written as red, with their names' "$(result sh tool/try.sh app test_price) $(grep -c '|tests|red app: test_price' build/job.txt)" 'red 1'; ok 'stopped after the red tests' "$(next)" 3
ok 'a red check is never written as green' "$(result sh tool/check.sh) $(lines 'check|red') $(lines 'check|green')" 'red 1 0'
sh tool/job.sh attempt 'the price was 7 | not a number'; ok 'the attempt is there' "$(sh tool/job.sh show | grep -c 'did not help: 1\|the price was 7')" 2
echo 3 > app/price; ok 'green tests' "$(result sh tool/try.sh app test_price) $(lines 'tests|green')" 'green 1'
ok 'stopped before the check' "$(sh tool/job.sh show | grep -cE 'Next step: [34]')" 1
ok 'only one part is not the whole check' "$(result sh tool/check.sh app) $(lines 'check|green')" 'green 0'
ok 'a green check' "$(result sh tool/check.sh) $(lines 'check|green')" 'green 1'; ok 'stopped after the check' "$(next)" 5
echo '# x' >> app/kit.sh; ok 'changed after the check: that proof counts no more' "$(next)" 4; sh tool/check.sh > /dev/null
ok 'the review is written, and does not begin the row again' "$(result sh tool/review.sh 2) $(lines review) $(lines start)" 'green 1 1'
ok 'a review without a verdict is none' "$(sh tool/job.sh show | grep -c 'no verdict')" 1
ok 'a red test was seen: nothing to say' "$(sh tool/job.sh show | grep -c 'Never seen red')" 0
cp build/job.txt slip; grep -v 'tests|red' slip > build/job.txt; ok 'no test was ever red: it is said' "$(sh tool/job.sh show | grep -c 'Never seen red')" 1; mv slip build/job.txt
sh tool/job.sh verdict FAIL reviewer; ok 'FAIL: repair' "$(sh tool/job.sh show | grep -c 'said FAIL')" 1
echo '# y' >> app/kit.sh; sh tool/check.sh > /dev/null; sh tool/review.sh --fixes > /dev/null; sh tool/job.sh verdict PASS reviewer; ok 'stopped after the PASS' "$(next)" 6
echo '# z' >> app/kit.sh; sh tool/check.sh > /dev/null; ok 'changed after the review: that proof counts no more' "$(next)" 5
sh tool/review.sh --fixes > /dev/null; sh tool/job.sh verdict PASS reviewer
sed -i.old 's/^\(| 2 .*\)todo |/\1done |/' PLAN.md; rm PLAN.md.old; ok 'the row is done: the documents are checked again' "$(next)" 4
sh tool/check.sh > /dev/null; later 12; ok 'the same files as in the review' "$(result sh tool/review.sh --same) $(next)" 'green 7'
ok 'at most 10 lines' "$([ "$(sh tool/job.sh show | wc -l)" -le 10 ] && echo yes)" yes

ok 'another piece while this one is open: both are named, none begins' "$(sh tool/row.sh 3 | grep -c 'row 2: The prices.*row 3: The bill') $(lines start)" '1 1'
first=$(head -1 build/job.txt); later 5; sh tool/job.sh start piece 'row 2: The prices'; ok 'begun again: the first time stays' "$(head -1 build/job.txt)" "$first"
git add -A; git commit -qm 'F01: the prices'; later 30
ok 'saved: the next one begins, the time up to "unchanged" is kept' "$(sh tool/row.sh 3 > /dev/null; cut -d'|' -f3 build/job.txt) $(cat build/times.txt)" 'row 3: The bill piece|13|row 2: The prices'
ok 'the slip is not in git' "$(git status --porcelain | grep -c 'job\|times')" 0

usual() { printf '%s\n' "$@" | sed 's/.*/piece|&|x/' > build/times.txt; sh tool/job.sh usual; }
rm build/times.txt; ok 'no piece yet: no number' "$(sh tool/job.sh usual)" ''
ok 'one piece: no number' "$(usual 14)" ''
ok 'two pieces' "$(usual 10 18)" 'The last ones took about 14 minutes each.'
ok 'six pieces: the middle one of the last five' "$(usual 1 30 12 50 20 16)" 'The last ones took about 20 minutes each.'
ok 'four hours were an interruption' "$(usual 10 240 18)" 'The last ones took about 14 minutes each.'
ok 'row.sh says it' "$(sh tool/row.sh 3 | grep -c 'about 14 minutes')" 1

for job in 'tiny 5' 'small 20' 'piece 60'; do
  rm -f build/job.txt; sh tool/job.sh start "${job% *}" x; later $((${job#* } - 1)); before=$(sh tool/job.sh over); later 1
  ok "the time of ${job% *} is over at ${job#* } minutes, not before" "$before$(sh tool/job.sh over | grep -c "about ${job#* } minutes, meant were ${job#* }")" 1
done
ok 'check and try say it, and their result stays' "$(result sh tool/check.sh) $(grep -c 'Time is over' build/out.txt) $(result sh tool/try.sh app test_price) $(grep -c 'Time is over' build/out.txt)" 'green 1 green 1'
sh tool/job.sh more; ok 'the owner wants to go on: quiet again' "$(sh tool/job.sh over)" ''

cd / && rm -rf "$work"
exit $failed
