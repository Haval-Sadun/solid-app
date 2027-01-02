#!/bin/sh
# Copies the documents and the design base of the plugin into the current folder; files that are already there stay.
target=$PWD
cd "$(dirname "$0")/project" || exit 1
find . -type f ! -name .DS_Store | while read -r file; do
  if [ -e "$target/$file" ]; then continue; fi
  mkdir -p "$target/$(dirname "$file")" && cp "$file" "$target/$file"
done
# A .gitignore that was there stays, and gets the lines it lacks.
if [ -n "$(tail -c1 "$target/.gitignore")" ]; then echo >> "$target/.gitignore"; fi
while read -r line; do if ! tr -d '\r' < "$target/.gitignore" | grep -qxF -- "$line"; then echo "$line" >> "$target/.gitignore"; fi; done < .gitignore
ls -A "$target"
