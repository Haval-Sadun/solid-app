#!/bin/sh
# Copies the documents and the design base of the plugin into the current folder; files that are already there stay.
target=$PWD
cd "$(dirname "$0")/project" || exit 1
find . -type f ! -name .DS_Store | while read -r file; do
  if [ -e "$target/$file" ]; then continue; fi
  mkdir -p "$target/$(dirname "$file")" && cp "$file" "$target/$file"
done
ls -A "$target"
