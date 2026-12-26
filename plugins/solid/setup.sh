#!/bin/sh
# sh setup.sh <kit> <folder> <ID> "<name>"   creates one part of the product, e.g. sh setup.sh flutter app com.linasalon.booking "Lina's Salon"
# sh setup.sh --update                       brings the newest checks into every part of the project in the current folder
plugin=$(cd "$(dirname "$0")" && pwd)
copy() { # <kit> <folder>: the kit's own files, always the newest
  cp -R "$plugin/kits/$1/files/." "$2/"
  cp "$plugin/kits/$1/kit.sh" "$2/kit.sh"; mkdir -p docs; cp "$plugin/kits/$1/$1.md" "docs/$1.md"
}
shared() { mkdir -p tool .githooks; cp "$plugin"/project/tool/* tool/; cp "$plugin/project/.githooks/pre-commit" .githooks/; cp "$plugin/project/.gitattributes" .; chmod +x .githooks/pre-commit; }
seal() { # the sums of all kit files, so that tool/check.sh sees when one was changed to get green
  { (cd "$plugin/project" && ls tool/* .githooks/*)
    for kit in */kit.sh; do
      if [ ! -f "$kit" ]; then continue; fi
      echo "$kit"; (cd "$plugin/kits/$(sed -n 's/^# kit=\([a-z]*\).*/\1/p' "$kit")/files" && find . -type f) | sed "s|^\.|${kit%/kit.sh}|; s/NAME/*/g"
    done; } | while read -r pattern; do for file in $pattern; do if [ -f "$file" ]; then echo "$(tr -d '\r' < "$file" | cksum | tr ' ' -) $file"; fi; done; done > tool/kit.sum
}

if [ "$1" = --update ]; then
  shared
  for kit in */kit.sh; do
    if [ ! -f "$kit" ]; then echo "No part is set up yet; only the shared checks are new."; break; fi
    copy "$(sed -n 's/^# kit=\([a-z]*\).*/\1/p' "$kit")" "$(dirname "$kit")"; (cd "$(dirname "$kit")" && sh kit.sh update)
  done
  seal
  exit 0
fi
if [ $# -ne 4 ] || [ ! -d "$plugin/kits/$1/files" ]; then echo "Usage: sh setup.sh <$(ls "$plugin/kits" | tr '\n' ' ')> <folder> <ID> \"<name>\" | --update"; exit 64; fi
if [ ! -f SPEC.md ]; then echo 'Run this in the project folder, where SPEC.md is.'; exit 1; fi
if [ -e "$2" ]; then echo "The folder $2 exists already. The newest checks for it: --update"; exit 1; fi

if [ ! -d .git ]; then git init; fi
shared
mkdir -p "$2"; copy "$1" "$2"
cp -R "$plugin/kits/$1/start/." "$2/" # belongs to the project from now on
(cd "$2" && sh kit.sh setup "$3" "$4") || { echo "Stopped: $1 could not be set up in $2."; exit 1; }
copy "$1" "$2" && (cd "$2" && sh kit.sh update) # what the technology's own generator has overwritten
seal
git config core.hooksPath .githooks
git add .githooks/pre-commit && git update-index --chmod=+x .githooks/pre-commit
if ! git config user.email >/dev/null; then echo 'Missing: git needs a name and an email for commits: git config --global user.name "…" and user.email "…"'; fi
echo "Ready: $2 ($1). Conventions: docs/$1.md"
