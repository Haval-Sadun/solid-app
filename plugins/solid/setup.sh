#!/bin/sh
# sh setup.sh <kit> <folder> <ID> "<name>"   creates one part of the product, e.g. sh setup.sh flutter app com.linasalon.booking "Lina's Salon"
# sh setup.sh --update                       brings the newest checks into every part of the project in the current folder
# sh setup.sh --adopt                        adds the checks to a project that is there already; overwrites nothing
# sh setup.sh --known                        only for /solid:adopt: rows without a test become known gaps, solid/known.txt
plugin=$(cd "$(dirname "$0")" && pwd)
copy() { # <kit> <folder>: the kit's own files, always the newest
  if [ -d "$plugin/kits/$1/files" ]; then cp -R "$plugin/kits/$1/files/." "$2/"; fi
  cp "$plugin/kits/$1/kit.sh" "$2/kit.sh"; mkdir -p docs; if [ -f "$plugin/kits/$1/ci.yml" ]; then cp "$plugin/kits/$1/ci.yml" "$2/ci.yml"; fi
  if [ "$1" != own ] || [ ! -f docs/own.md ]; then cp "$plugin/kits/$1/$1.md" "docs/$1.md"; fi # own.md belongs to the project
}
ignored() { # what the tools write into build/ and the kit's other lines; a project that was there before may keep files of its own in build/
  if [ ! -f solid/kit.sh ]; then add_lines "$plugin/project/.gitignore" .gitignore; return; fi
  if git check-ignore -q build/left-out.txt && git check-ignore -q build/job.txt; then return; fi
  for file in job.txt times.txt row.md review.md review.tree tests.txt secrets.txt theme.txt packages.txt rules.txt rules.new known.txt left-out.txt health.md look look.old design solid; do echo "/build/$file"; done > solid/ignore; add_lines solid/ignore .gitignore; rm solid/ignore
}
add_lines() { # <file of the plugin> <file>: only the lines that are missing
  if [ -n "$(tail -c1 "$2" 2>/dev/null)" ]; then echo >> "$2"; fi
  while read -r line; do if ! tr -d '\r' 2>/dev/null < "$2" | grep -qxF -- "$line"; then echo "$line" >> "$2"; fi; done < "$1"
}
our_hook() { [ ! -f .githooks/pre-commit ] || grep -qE '^(exec )?sh tool/check\.sh \$' .githooks/pre-commit; }
our_merge() { [ ! -f .githooks/pre-merge-commit ] || grep -q '^exec sh .githooks/pre-commit' .githooks/pre-merge-commit; }
use_hooks() { git config core.hooksPath .githooks; for hook in pre-commit pre-merge-commit; do if [ -f ".githooks/$hook" ]; then git add ".githooks/$hook" && git update-index --chmod=+x ".githooks/$hook"; fi; done; }
other_hook() { # the project already checks something of its own at a commit: that stays
  hooks=$(git config core.hooksPath); if [ "$hooks" = .githooks ]; then hooks=; fi
  [ -n "$hooks" ] || [ -f .git/hooks/pre-commit ] || ! our_hook
}
drawings() { # the tools for pictures: not in a project that was there before, as long as nothing is drawn
  ls design/*.html > /dev/null 2>&1 || ! grep -q '^# kit=own' solid/kit.sh 2>/dev/null || [ "$(ls */kit.sh | wc -l)" -gt 1 ]; }
shared() { mkdir -p tool .githooks; for file in "$plugin"/project/tool/*; do
    name=tool/$(basename "$file")
    case $name in tool/browser.sh | tool/photo.sh | tool/look.html | tool/lines.html | tool/drawing.html | tool/words.js | tool/changes.*) if ! drawings; then if grep -q " $name\$" tool/kit.sum 2>/dev/null; then rm -f "$name"; fi; continue; fi ;; esac
    cp "$file" tool/; done; add_lines "$plugin/project/.gitattributes" .gitattributes
  if ! other_hook; then cp "$plugin/project/.githooks/pre-commit" .githooks/; if our_merge; then cp "$plugin/project/.githooks/pre-merge-commit" .githooks/; chmod +x .githooks/pre-merge-commit; fi; chmod +x .githooks/pre-commit; fi; rmdir .githooks 2>/dev/null
  mkdir -p docs; if [ -f solid/kit.sh ]; then cp "$plugin/kits/own/rules.md" docs/solid.md; else cp "$plugin/project/docs/solid.md" docs/solid.md; fi
  ignored; }
github() { if head -1 .github/workflows/check.yml 2>/dev/null | grep -q '^# Made by tool/ci.sh'; then sh tool/ci.sh > /dev/null; fi; } # only where the owner wanted it
seal() { # the sums of all kit files, so that tool/check.sh sees when one was changed to get green
  { (cd "$plugin/project" && ls tool/*); if [ -f .githooks/pre-commit ] && our_hook; then echo .githooks/pre-commit; if [ -f .githooks/pre-merge-commit ] && our_merge; then echo .githooks/pre-merge-commit; fi; fi; echo docs/solid.md
    for kit in */kit.sh; do
      if [ ! -f "$kit" ]; then continue; fi
      echo "$kit"; if grep -q '^# kit=own' "$kit"; then continue; fi; echo "${kit%/kit.sh}/ci.yml"
      (cd "$plugin/kits/$(sed -n 's/^# kit=\([a-z]*\).*/\1/p' "$kit")/files" && find . -type f) | sed "s|^\.|${kit%/kit.sh}|; s/NAME/*/g"
    done; } | while read -r pattern; do for file in $pattern; do if [ -f "$file" ]; then echo "$(tr -d '\r' < "$file" | cksum | tr ' ' -) $file"; fi; done; done > tool/kit.sum
  sed -n 's/.*"version": "\(.*\)".*/\1/p' "$plugin/.claude-plugin/plugin.json" > tool/version
}

if [ "$1" = --update ]; then
  shared
  for kit in */kit.sh; do
    if [ ! -f "$kit" ]; then echo "No part is set up yet; only the shared checks are new."; break; fi
    copy "$(sed -n 's/^# kit=\([a-z]*\).*/\1/p' "$kit")" "$(dirname "$kit")"; (cd "$(dirname "$kit")" && sh kit.sh update)
  done
  github; seal
  exit 0
fi
if [ "$1" = --adopt ]; then
  if ! git rev-parse -q --verify HEAD > /dev/null; then echo 'The project needs git with at least one commit, so that everything can be undone.'; exit 1; fi
  if [ ! -d .git ]; then echo 'Run this in the main folder of the project, where .git is.'; exit 1; fi
  for file in solid/kit.sh docs/solid.md $(cd "$plugin/project" && ls tool/*); do if [ -e "$file" ]; then echo "$file is there already. Nothing was changed."; exit 1; fi; done
  mkdir -p solid; copy own solid; shared; cp "$plugin"/kits/own/start/* solid/
  seal
  if other_hook; then echo 'The project has a commit hook of its own; it stays. Add "sh tool/check.sh" to it only if the owner wants that.'
  else use_hooks; fi
  echo 'Ready. To fill in: solid/project.sh, docs/own.md, and SPEC.md, DESIGN.md, PLAN.md.'; exit 0
fi
if [ "$1" = --known ]; then
  if [ ! -f solid/kit.sh ]; then echo 'Only in a project made with /solid:adopt'; exit 1; fi
  sh tool/check.sh rules | grep '^rules: F[0-9]* row [0-9]* has no test and no manual check$' > solid/known.new
  cat solid/known.new >> solid/known.txt; echo "$(wc -l < solid/known.new | tr -d ' ') more rows without a test in solid/known.txt"; rm solid/known.new; exit 0
fi
if [ $# -ne 4 ] || [ ! -d "$plugin/kits/$1/files" ]; then echo "Usage: sh setup.sh <$(ls "$plugin/kits" | tr '\n' ' ')> <folder> <ID> \"<name>\" | --update"; exit 64; fi
if [ ! -f SPEC.md ]; then echo 'Run this in the project folder, where SPEC.md is.'; exit 1; fi
case $2 in '' | -* | *[!A-Za-z0-9_-]*) echo "The folder has only letters, digits, - and _: $2"; exit 64 ;; esac
if [ -e "$2" ]; then echo "The folder $2 exists already. The newest checks for it: --update"; exit 1; fi

if [ ! -d .git ]; then git init; fi
shared
mkdir -p "$2"; copy "$1" "$2"
cp -R "$plugin/kits/$1/start/." "$2/" # belongs to the project from now on
(cd "$2" && sh kit.sh setup "$3" "$4") || { # this run has made the folder; a half part would stop the next try
  rm -rf "./$2"; echo "Stopped: $1 could not be set up in $2. Put the reason above right, then start the same command again."; if [ -e "$2" ]; then echo "Delete the unfinished folder $2 first: a program still uses it."; fi; exit 1; }
copy "$1" "$2" && (cd "$2" && sh kit.sh update) # what the technology's own generator has overwritten
github; seal
if ! other_hook; then use_hooks; fi
if ! git config user.email >/dev/null; then echo 'Missing: git needs a name and an email for commits: git config --global user.name "…" and user.email "…"'; fi
echo "Ready: $2 ($1). Conventions: docs/$1.md"
