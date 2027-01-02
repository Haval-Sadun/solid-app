#!/bin/sh
# tool/job.sh: a damaged, missing or read-only job slip never changes the result of a check, a review or a commit: sh tests/job_broken_test.sh
plugin=$(cd "$(dirname "$0")/../plugins/solid" && pwd)
. "$plugin/../../tests/job_project.sh"
echo 3 > app/price; echo 'f01_row1 f01_row2 3' > app/test_price; git commit -qam prices
for harm in 'printf "\001nonsense||\n" > build/job.txt' 'rm -f build/job.txt' ': > build/job.txt' 'rm -rf build/job.txt; mkdir build/job.txt' 'rm -rf build/job.txt; sh tool/job.sh start piece x; chmod 444 build/job.txt' 'chmod 644 build/job.txt; echo exit 7 > tool/job.sh; git commit -qam x' 'echo "if (" > tool/job.sh; git commit -qam x' 'git rm -q tool/job.sh; git commit -qm x'; do
  eval "$harm"; good="$(result sh tool/check.sh) $(result sh tool/try.sh app test_price) $(result sh tool/row.sh 3) $(result sh tool/review.sh 3) $(result sh tool/review.sh --same)"
  echo 4 > app/price; bad="$(result sh tool/check.sh) $(result sh tool/try.sh app test_price) $(result sh tool/review.sh --same)"; echo 3 > app/price
  ok "no result changes: $harm" "$good, $bad" 'green green green green green, red red red'
done
cd / && chmod -R u+w "$work" && rm -rf "$work"
exit $failed
