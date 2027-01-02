#!/bin/sh
# sh tool/review.sh 5         → build/review.md: everything that is not committed yet, new files too, for the reviewer; and build/row.md for row 5, fresh.
# sh tool/review.sh           the same without a row (a fix, tidying)
# sh tool/review.sh --fixes   only what has changed since the last review.md
# sh tool/review.sh --same    for /solid:build all, before a commit: nothing but PLAN.md was changed after the review, and nobody gave themself permission
cd "$(dirname "$0")/.." || exit 1
. tool/state.sh
loosened() { # <tree>: existing tests with fewer lines than at the last commit, tests switched off, warnings silenced
  base=$(git rev-parse -q --verify HEAD) || return 0
  git -c core.quotePath=false diff --no-renames --numstat "$base" "$1" -- . | awk -F'\t' '$2 > 0 && $3 ~ /(^|\/)(tests?|[^\/]*\.Tests)\/|(_test|\.test|\.spec|Tests?)\.[a-z]+$/ { print $3 }' | while read -r file; do
    if git cat-file -e "$1:./$file" 2>/dev/null; then echo "existing test changed: $file"; else echo "test deleted: $file"; fi
  done
  git -c core.quotePath=false diff --no-renames -U0 "$base" "$1" -- . ':(exclude)*.md' ':(exclude)tool' ':(exclude).githooks' | awk '
    /^\+\+\+ / { file = substr($0, 7); next }
    !/^\+/ { next }
    file ~ /(^|\/)(tests?|[^\/]*\.Tests)\/|(_test|\.test|\.spec|Tests?)\.[a-z]+$/ && /(^|[^A-Za-z0-9_])skip: *[^ f]|(^|[^A-Za-z0-9_.])(test|it|describe|suite)(\.[a-z]+)?\.(skip|only|fixme|todo)\(|(^|[^a-z])xit\(|mark\.(skip|xfail)|pytest\.skip|unittest\.skip|^\+ *@skip|[(,] *Skip *=|\[Ignore/ { print "test switched off: " file ": " substr($0, 2, 100); next }
    /ignore(_for_file)?: |eslint-disable|@ts-(ignore|nocheck|expect-error)|# *noqa|type: *ignore|pragma warning disable|<NoWarn>/ { print "warning silenced: " file ": " substr($0, 2, 100) }'
}
docs=$(echo docs/solid.md; for kit in */kit.sh; do sed -n 's/^# kit=\([a-z]*\).*/docs\/\1.md/p' "$kit" 2>/dev/null; done)
bent() { # <tree>: files of the check that differ from the last commit although no newer plugin brought them
  if ! git rev-parse -q --verify HEAD > /dev/null || ! git cat-file -e HEAD:./tool/version 2>/dev/null || ! git diff --quiet HEAD "$1" -- tool/version; then return; fi
  git -c core.quotePath=false diff --no-renames --name-only --diff-filter=MD HEAD "$1" -- $(git show HEAD:./tool/kit.sum 2>/dev/null | tr -d '\r' | sed 's/^[^ ]* //') $(echo "$docs" | grep -v '/own.md') tool/version
  if git diff -U0 HEAD "$1" -- tool/kit.sum | grep -q '^-[0-9]'; then echo tool/kit.sum; fi; }
if [ "$1" = --same ]; then
  now=$(tree); seen=$(cat build/review.tree 2>/dev/null); failed=0
  if [ -z "$now" ] || [ -z "$seen" ]; then echo 'There was no review of these files'; exit 1; fi
  later=$(git diff --name-only "$seen" "$now" -- . ':(exclude)PLAN.md' ':(exclude)plan')
  status() { git diff -U0 "$seen" "$now" -- PLAN.md plan | grep "^[$1]" | grep -v '^[-+][-+][-+] ' | tr -d '\r' | sed -E 's/^.//; s/^(\| *[0-9]+ *\|.*)\| *(todo|done) *\| *$/\1/' | sort; }
  if [ "$(status -)" != "$(status +)" ]; then later="$later PLAN.md (more than the status of a row)"; fi
  if git diff -U0 HEAD "$now" -- solid/known.txt | grep -q '^+[^+]'; then echo 'Only the owner accepts a new known gap: solid/known.txt'; failed=1; fi
  if [ -n "$later" ]; then echo "Changed after the review: $later"; failed=1; fi
  own=$(git diff --name-only HEAD "$now" -- SPEC.md spec solid ':(exclude)solid/known.txt' ':(exclude)solid/covered.txt' CLAUDE.md .githooks tool $docs $(bent "$now") 'design/preview*.html' '*/project_rules.*' '*/ProjectRules.cs')
  if [ -n "$own" ]; then echo "Only the owner may change this: $own"; failed=1; fi
  if git diff HEAD "$now" -- PLAN.md plan | grep -E '^[+]\| *D[0-9]+ *\|.*Accepted'; then echo 'Only the owner accepts a decision'; failed=1; fi
  list=$(loosened "$now"); if [ -n "$list" ]; then echo "$list"; fi
  if echo "$list" | grep -qE '^test (deleted|switched off)'; then echo 'Only the owner gives up a test'; failed=1; fi
  if [ $failed = 0 ]; then echo 'The same files as in the review'; sh tool/job.sh note same "$now" 2>/dev/null; fi
  exit $failed
fi
mkdir -p build; rm -f build/review.md # never an old one for the reviewer
if [ "$1" != --fixes ]; then rm -f build/review.tree; fi
now=$(tree)
if [ -z "$now" ]; then echo 'No git here, or a file git cannot read: review the changed files themselves'; exit 1; fi
if [ "$1" = --fixes ]; then
  from=$(cat build/review.tree 2>/dev/null); title='Only what was changed after the first review'
  if [ -z "$from" ]; then echo 'There was no first review yet: sh tool/review.sh <row>'; exit 1; fi
else
  from=$(git rev-parse -q --verify HEAD || git hash-object -t tree /dev/null); title='Everything that is not committed yet'
  if [ -n "$1" ]; then JOB_QUIET=1 sh tool/row.sh "$1" || exit 1; fi
fi
bent=$(bent "$now")
list=$({ loosened "$now"; for file in $bent; do echo "check changed: $file"; done; })
hidden=$({ tr -d '\r' 2>/dev/null < tool/kit.sum | sed 's/^[^ ]* //'; echo "$docs" | grep -v '/own.md'; echo tool/kit.sum; echo tool/version; } | grep . | grep -vxF -- "$bent" | sed 's/^/:(exclude)/')
{
  echo "# $title"
  if [ -n "$list" ]; then echo; echo '## Does a check see less now? Each line needs a reason in the spec, "check changed" an accepted decision (D..)'; echo "$list"; echo; fi
  git diff --stat "$from" "$now" -- .
  echo; git diff -U10 "$from" "$now" -- . ':(exclude)*.lock' ':(exclude)*package-lock.json' $hidden
} > build/review.md
if [ -n "$list" ]; then echo 'Does a check see less now? Tell the owner:'; echo "$list"; fi
echo "$now" > build/review.tree; sh tool/job.sh note review "$now" 2>/dev/null
if git diff --name-only "$from" "$now" -- . | grep -qE '(^|/)(pubspec\.yaml|package\.json|requirements\.txt|[^/]*\.csproj|android/.*|ios/.*|Platforms/.*)$'; then
  echo 'Packages or platform files have changed, and the check does not see whether the product can still be built: run the test build now ("Commands" in docs/<kit>.md) and put its result into your report.'
fi
echo "build/review.md ($(wc -l < build/review.md | tr -d ' ') lines)"
