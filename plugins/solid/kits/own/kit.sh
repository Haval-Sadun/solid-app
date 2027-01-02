#!/bin/sh
# kit=own: a project that was there before the plugin, with its own folders and tools; made by /solid:adopt in the folder solid/. Kit file, replaced by updates.
# What differs from project to project stands in solid/project.sh.
cd .. || exit 1
. solid/project.sh
there() { tests | while read -r file; do if [ -f "$file" ]; then echo "$file"; fi; done | tr '\n' '\0' | xargs -0 cat; } # without tests deleted since the last commit
case $1 in
  setup) echo 'For a project that is there already: /solid:adopt'; exit 64 ;;
  update) ;; # nothing beyond the copied files
  check) check ;;
  try) shift; try "$@" ;;
  reads_plan) # 1 = no test names a document; 2 = one does, so every document counts
    if there | grep -qE '(SPEC|DESIGN|PLAN|CLAUDE|README|docs/[^ ]*|spec/[^ ]*|plan/[^ ]*)\.md' 2>/dev/null; then exit 2; else exit 1; fi ;;
  tests) # the text of all tests, and the rows that an older test with another name covers, as long as that test is there
    echo 'solid: no pictures'
    there
    tr -d '\r' < solid/covered.txt | grep '^f[0-9]' | while IFS='|' read -r row file name; do
      file=$(echo $file); name=$(printf %s "$name" | sed 's/^ *//; s/ *$//')
      if [ -n "$name" ] && grep -qF -- "$name" "$file" 2>/dev/null; then echo "$row "; fi
    done ;;
  theme) ;; # its look is described, not compared
  packages) ;; # those that were there are no decision; new ones are, see docs/own.md
  pictures) echo 'No automatic pictures in a project that was there before. Compare the texts, colours and sizes in the code with DESIGN.md, and put "look at <screen>" into the manual checks of your report.' ;;
  package) git archive --format=tar HEAD | git hash-object --stdin > "$PACKAGE/commit.txt"; echo 'It goes the way docs/own.md names under "upload it".' ;;
  publish) echo 'Now go the way docs/own.md names, step by step, and look at the real place.'; exit 8 ;;
  *) echo "Not known: $1"; exit 64 ;;
esac
