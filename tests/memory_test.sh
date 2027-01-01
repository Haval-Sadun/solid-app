#!/bin/sh
# tool/check.sh may skip a part only when nothing that its check can read has changed: sh tests/memory_test.sh
tool=$(cd "$(dirname "$0")/../plugins/solid/project/tool" && pwd)
work=$(mktemp -d); cd "$work" || exit 1
mkdir tool app api design; cp "$tool"/*.sh "$tool"/rules.awk tool/
kit() { cat > "$1/kit.sh" <<S
case \$1 in
  check) echo run >> ../build/runs-$1; if [ -f during ]; then echo x >> code; fi; ! grep -q bad code ;;
  reads_plan) $2 ;;
esac
S
}
kit app 'exit 1'; kit api ':'; mkdir other; kit other 'exit 64'
echo '/build/
.env' > .gitignore
echo good > app/code; echo old > app/old; echo good > api/code; echo font > design/font; echo '# Spec' > SPEC.md; echo '# Plan' > PLAN.md; echo A=1 > app/.env
git init -q . && git config user.email a@example.com && git config user.name a && git config core.autocrlf false && git add -A && git commit -qm start
failed=0
runs() { cat "build/runs-$1" 2>/dev/null | wc -l | tr -d ' '; }
expect() { # <what> <part> <yes: must run, no: must be skipped> [arguments of check.sh]
  what=$1; part=$2; want=$3; shift 3
  before=$(runs "$part"); sh tool/check.sh "${@:-$part}" > /dev/null 2>&1
  if [ "$(runs "$part")" = "$before" ]; then got=no; else got=yes; fi
  if [ $got = "$want" ]; then echo "ok   $what"; else echo "BAD  $what: ran=$got"; failed=1; fi
}
mkdir -p build
expect 'the first time' app yes
expect 'nothing changed' app no
echo '# Spec 2' > SPEC.md;       expect 'only the spec changed' app no
echo '# Plan 2' > PLAN.md;       expect 'only the plan changed, not read by the check' app no
expect 'server: the first time' api yes
echo '# Plan 3' > PLAN.md;       expect 'the plan changed, the check reads it' api yes
expect 'a kit that does not know reads_plan' other yes; echo '# Plan 4' > PLAN.md; expect 'the plan changed for it' other yes
echo more >> app/code;           expect 'an edit' app yes
echo new > app/new;              expect 'a new file git does not know yet' app yes
rm app/new;                      expect 'back to files that were green before' app no
rm app/old;                      expect 'a deleted file' app yes
echo font2 > design/font;        expect 'a font of the design' app yes
echo A=2 > app/.env;             expect 'a setting in .env, which git ignores' app yes
echo '# x' >> tool/browser.sh;   expect 'a tool' app yes
expect '--all' app yes --all app
echo bad >> app/code;            expect 'a mistake' app yes
expect 'a red check is never remembered' app yes
if sh tool/check.sh app > /dev/null 2>&1; then echo 'BAD  red stays red'; failed=1; else echo 'ok   red stays red'; fi
echo good > app/code; touch app/during; expect 'a file changes while the check runs' app yes
expect 'so that was not remembered' app yes
rm app/during; expect 'quiet again' app yes; expect 'remembered again' app no
cp app/code build/saved; echo bad >> app/code; expect 'broken on purpose' app yes; cp build/saved app/code; expect 'put back exactly' app no
git add app; expect 'staging changes nothing' app no
git diff --cached --name-only > build/staged-before
sh tool/check.sh app > /dev/null 2>&1; git diff --cached --name-only | cmp -s - build/staged-before && echo 'ok   the staged files stay as they were' || { echo 'BAD  the staged files changed'; failed=1; }
printf '#!/bin/sh\nexec sh tool/check.sh app\n' > .git/hooks/pre-commit; chmod +x .git/hooks/pre-commit
before=$(runs app); git commit -qm two > /dev/null 2>&1; if [ "$(runs app)" = "$before" ]; then echo 'ok   the commit uses it'; else echo 'BAD  the commit runs it again'; failed=1; fi
expect 'after the commit' app no
echo bad >> app/code; if git commit -qam bad > /dev/null 2>&1; then echo 'BAD  a mistake was committed'; failed=1; else echo 'ok   a mistake cannot be committed'; fi
echo good > app/code; echo aaa > app/same; git add -A; git commit -qm same > /dev/null 2>&1; echo bbb > app/same; sleep 2; expect 'changed in the second of the commit, same size' app yes
rm -rf .git; expect 'without git' app yes; expect 'without git again' app yes
cd / && rm -rf "$work"
exit $failed
