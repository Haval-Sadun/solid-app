#!/bin/sh
# Keys and passwords in files that are not committed yet: prints the place, never the value. Started by check.sh, before every commit.
# sh tool/secrets.sh --history   the same in all old commits: when a project is adopted, and before it goes online.
# A false alarm? A decision row (D..) in PLAN.md that the owner has accepted says "secret ok: <path of the file>".
cd "$(dirname "$0")/.." || exit 1
if ! git rev-parse --git-dir > /dev/null 2>&1; then exit 0; fi
mkdir -p build; failed=0
accepted() { # <path>
  cat PLAN.md plan/*.md 2>/dev/null | tr -d '`\r' | grep '^| *D[0-9]' | grep '| *Accepted *|' | awk -v ok="secret ok: $1" '{ at = index($0, ok) } at && substr($0, at + length(ok), 1) ~ /^[ |,;]?$/ { yes = 1 } END { exit !yes }'; }
names='(^|/)(\.env(\..*)?|key\.properties|id_(rsa|ed25519)|[^/]*\.(jks|keystore|p12|pfx|p8))$'
firebase='(google-services\.json|GoogleService-Info\.plist|firebase_options\.dart)$'
# The Google key in the files that Firebase makes is public on purpose.
keys='-----BEGIN ([A-Z]+ )*PRIVATE KEY|[sr]k_live_[0-9A-Za-z]{16}|whsec_[0-9A-Za-z+/]{24}|sk-(ant|proj|or)-[0-9A-Za-z_-]{20}|gh[pousr]_[0-9A-Za-z]{36}|github_pat_[0-9A-Za-z_]{40}|glpat-[0-9A-Za-z_-]{20}|(AKIA|ASIA)[0-9A-Z]{16}|xox[abpr]-[0-9A-Za-z-]{10}'
if [ "$1" = --history ]; then
  old() { git -c core.quotePath=false log --all --no-renames --format= --name-only "$@"; }
  found=$({ old --diff-filter=A | grep -E "$names" | grep -vE '\.(example|sample|template)$'; old -G"$keys"; old -G'AIza[0-9A-Za-z_-]{35}' | grep -vE "$firebase"; } | sort -u)
  while read -r file; do
    if [ -z "$file" ] || accepted "$file"; then continue; fi
    echo "secret in an old commit: $file, since $(git log --all --reverse --format='%h %as' -- "$file" | head -1)"; failed=1
  done <<END
$found
END
  if [ $failed = 0 ]; then echo 'No key or password in the old commits'; fi
  exit $failed
fi
if git rev-parse -q --verify HEAD > /dev/null; then { git -c core.quotePath=false diff --relative --name-only --diff-filter=d HEAD; git -c core.quotePath=false ls-files -o --exclude-standard; }; else git -c core.quotePath=false ls-files -co --exclude-standard; fi |
  while read -r file; do if [ -f "$file" ]; then echo "$file"; fi; done > build/secrets.txt
found=$({
  grep -E "$names" build/secrets.txt | grep -vE '\.(example|sample|template)$'
  tr '\n' '\0' < build/secrets.txt | xargs -0 grep -InE -e "$keys" /dev/null 2>/dev/null | cut -d: -f1,2
  grep -vE "$firebase" build/secrets.txt | tr '\n' '\0' | xargs -0 grep -InE 'AIza[0-9A-Za-z_-]{35}' /dev/null 2>/dev/null | cut -d: -f1,2
} | sort -u)
rm -f build/secrets.txt
while read -r place; do
  if [ -z "$place" ]; then continue; fi
  name=${place%%:*}
  if accepted "$name"; then continue; fi
  echo "secret: $place is or holds a key or password; it must never get into git"; failed=1
done <<END
$found
END
exit $failed
