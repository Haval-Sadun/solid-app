#!/bin/sh
# The hooks before a commit and a merge: what is saved is exactly what was checked: sh tests/commit_test.sh
tool=$(cd "$(dirname "$0")/../plugins/solid/project/tool" && pwd)
work=$(mktemp -d); cd "$work" || exit 1
mkdir tool; failed=0; a=abcdefghijklmnopqrstuvwxyz0123456789ABCD
git init -q . && git config user.email a@example.com && git config user.name a && git config core.autocrlf false; echo '/build/' > .gitignore
cp "$tool/secrets.sh" tool/
cp -R "$tool/../.githooks" .; cp "$tool/check.sh" "$tool/state.sh" "$tool/rules.awk" tool/; git config core.hooksPath .githooks; mkdir part; printf 'case $1 in check) ! grep -rq ^bad . ;; reads_plan) exit 1 ;; esac\n' > part/kit.sh
git add -A; git commit -qm hooks > /dev/null 2>&1
saves() { # <yes or no> <what> <files that must be named>
  before=$(git rev-parse HEAD); git commit -qm try > build/out.txt 2>&1; if [ "$before" = "$(git rev-parse HEAD)" ]; then got=no; else got=yes; fi
  if [ $got = "$1" ] && { [ -z "$3" ] || grep -qxF "$3" build/out.txt; }; then echo "ok   commit: $2"; else echo "BAD  commit: $2: $got"; cat build/out.txt; failed=1; fi; }
mkdir -p build; echo "sk_live_$a" > part/x; git add part; saves no 'a key'
echo harmless > part/x; saves no 'a key that was taken out again, but not staged' part/x
git add part; saves yes 'staged again'
echo bad > part/x; git add part; rm part/x; saves no 'a mistake that was deleted, but not staged' part/x; git add -A; saves yes 'staged again too'
echo bad > 'part/Übung.txt'; git add -A; saves no 'a mistake in a file with an umlaut'; echo good > 'part/Übung.txt'; git add -A; saves yes 'put right'
mkdir Büro; cp part/kit.sh Büro/; echo bad > Büro/x; git add -A; saves no 'a mistake in a part with an umlaut'; rm -r Büro; git add -A
echo one > part/used; echo uses > part/x; git add part/x; saves no 'a new file was forgotten' part/used
echo part/used > build/left-out.txt; saves yes 'left out on purpose'; ok=$(ls build/left-out.txt 2>/dev/null); echo two > part/x; git add part/x; saves no "but only once$ok" part/used
git add -A; saves yes 'with all files'
echo later > part/x; echo text > README.md; git add README.md; saves yes 'documents alone, while a piece is open'; git add -A; saves yes 'and that piece'
main=$(git symbolic-ref --short HEAD); git switch -qc other; echo bad > part/y; git add -A; git commit -qnm wrong; git switch -q "$main"; echo b > part/z; git add -A; git commit -qm more > /dev/null 2>&1
before=$(git rev-parse HEAD); git merge -q --no-edit other > /dev/null 2>&1; if [ "$before" = "$(git rev-parse HEAD)" ]; then echo 'ok   commit: a merge with a mistake'; else echo 'BAD  commit: a merge with a mistake went through'; failed=1; fi; git merge --abort
if sh tool/check.sh nothere > /dev/null 2>&1; then echo 'BAD  a part that is not there'; failed=1; else echo 'ok   a part that is not there is red'; fi
cd / && rm -rf "$work"
exit $failed
