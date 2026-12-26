#!/bin/sh
# sh tool/review.sh 5         → build/review.md: everything that is not committed yet, new files too, for the reviewer; and build/row.md for row 5, fresh.
# sh tool/review.sh           the same without a row (a fix, tidying)
# sh tool/review.sh --fixes   only what has changed since the last review.md
cd "$(dirname "$0")/.." || exit 1
. tool/state.sh
mkdir -p build; rm -f build/review.md # never an old one for the reviewer
if [ "$1" != --fixes ]; then rm -f build/review.tree; fi
now=$(tree)
if [ -z "$now" ]; then echo 'No git here, or a file git cannot read: review the changed files themselves'; exit 1; fi
if [ "$1" = --fixes ]; then
  from=$(cat build/review.tree 2>/dev/null); title='Only what was changed after the first review'
  if [ -z "$from" ]; then echo 'There was no first review yet: sh tool/review.sh <row>'; exit 1; fi
else
  from=$(git rev-parse -q --verify HEAD || git hash-object -t tree /dev/null); title='Everything that is not committed yet'
  if [ -n "$1" ]; then sh tool/row.sh "$1" || exit 1; fi
fi
{
  echo "# $title"; git diff --stat "$from" "$now" -- .
  echo; git diff -U10 "$from" "$now" -- . ':(exclude)*.lock' ':(exclude)*package-lock.json' $(tr -d '\r' 2>/dev/null < tool/kit.sum | sed 's/^[^ ]* /:(exclude)/') ':(exclude)tool/kit.sum' $(for kit in */kit.sh; do sed -n 's/^# kit=\([a-z]*\).*/:(exclude)docs\/\1.md/p' "$kit" 2>/dev/null; done | grep -v 'own.md')
} > build/review.md
echo "$now" > build/review.tree
if git diff --name-only "$from" "$now" -- . | grep -qE '(^|/)(pubspec\.yaml|package\.json|requirements\.txt|[^/]*\.csproj|android/.*|ios/.*|Platforms/.*)$'; then
  echo 'Packages or platform files have changed, and the check does not see whether the product can still be built: run the test build now ("Commands" in docs/<kit>.md) and put its result into your report.'
fi
echo "build/review.md ($(wc -l < build/review.md | tr -d ' ') lines)"
