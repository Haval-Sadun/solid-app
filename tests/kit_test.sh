#!/bin/sh
# A brand-new part of one technology on this computer: it can be set up, its check is green, and a planted mistake makes it red: sh tests/kit_test.sh <web|flutter|maui|django>
plugin=$(cd "$(dirname "$0")/../plugins/solid" && pwd)
case $1 in
  web) sign=rule_styles_live_in_the_theme; folder=web; id=www.example.com; file=web/app/pages/wrong.vue; mistake='<template><p style="color: #ff0000">x</p></template>' ;;
  flutter) sign=wrong.dart; folder=app; id=com.example.water; file=app/lib/wrong.dart; mistake='int wrong( { return "x"; }' ;;
  maui) sign=Wrong.cs; folder=app; id=com.example.water; file=app/src/Water.Core/Wrong.cs; mistake='namespace Water.Core; public class Wrong { public int X => "x"; }' ;;
  django) sign=F401; folder=backend; id=water; file=backend/water/wrong.py; mistake='import os' ;;
  *) echo 'sh tests/kit_test.sh <web|flutter|maui|django>'; exit 64 ;;
esac
work=$(mktemp -d); log=$(mktemp); cd "$work" || exit 1 # the log stays outside: a changed file in the project is checked again
failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1 $4"; else echo "BAD  $1: $2, not $3"; cat "$log"; failed=1; fi; }
result() { "$@" > "$log" 2>&1 && echo green || echo red; }
git init -q . && git config user.email a@example.com && git config user.name a && git config core.autocrlf false
sh "$plugin/templates.sh" > /dev/null
ok "$1: set up" "$(result sh "$plugin/setup.sh" "$1" $folder $id Water)" green
ok "$1: check" "$(result sh tool/check.sh $folder)" green
ok "$1: remembered" "$(result sh tool/check.sh $folder; grep -c 'green before' "$log")" "green
1"
if [ "$1" = django ]; then
  ok "$1: no way back to SQLite" "$(grep -rl sqlite backend --include='*.py' --exclude-dir=.venv | tr '\n' ' ')$(sed -i.old '/DATABASE_PORT/d' backend/.env; sh tool/check.sh backend 2>&1 | grep -c 'DATABASE_PORT is missing' | sed 's/[1-9][0-9]*/said/'; mv backend/.env.old backend/.env)" said
  (cd backend && sh kit.sh stop); ok "$1: the database was off: the tests start it" "$(result sh tool/try.sh backend tests/test_health.py)" green
  python=backend/.venv/bin/python; if [ -d backend/.venv/Scripts ]; then python=backend/.venv/Scripts/python.exe; fi
  https() { (cd backend && DEBUG=0 HSTS_SECONDS=$1 DJANGO_SETTINGS_MODULE=water_api.settings "../$python" -c 'from django.conf import settings as s; print(s.SECURE_HSTS_SECONDS, s.SECURE_HSTS_INCLUDE_SUBDOMAINS, s.SECURE_HSTS_PRELOAD)' | tr -d '\r'); }
  ok "$1: HTTPS is asked for one hour at first, never for other sites" "$(https '') $(https 31536000)" '3600 False False 31536000 False False'
fi
mkdir -p "$(dirname "$file")"; echo "$mistake" > "$file"; ok "$1: a planted mistake" "$(result sh tool/check.sh $folder) $(grep -q "$sign" "$log" && echo named)" 'red named'; rm "$file"
git add -A; ok "$1: commit through the hook" "$(result git commit -qm start)" green
ok "$1: the file for GitHub" "$(result sh tool/ci.sh) $(result sh tool/check.sh rules)" 'green green'
# At GitHub also the very commands that an owner's project will run there, in a fresh copy of what was committed.
if [ -n "$CI_RUN" ]; then
  case $1-$(uname) in *-Linux) job= ;; maui-MINGW*) job=_windows ;; flutter-Darwin) job=_iphone ;; *) job=none ;; esac
  if [ "$job" != none ]; then git clone -q . copy && (cd copy && "$CI_RUN" "$plugin/../../tests/ci_run.py" "$1" $folder $job) || failed=1; fi
fi
if [ "$1" = django ]; then # a product from before, still on SQLite, gets the new checks and stays green
  (cd backend && sh kit.sh stop && "../$python" - <<'END'
import re
from pathlib import Path

place = Path('water_api/settings.py')
old = 'DATABASES = {"default": {"ENGINE": "django.db.backends.sqlite3", "NAME": BASE_DIR / "db.sqlite3"}}\n'
place.write_text(re.sub(r'DATABASES = \{.*?\n\}\n', lambda _: old, place.read_text('utf8'), flags=re.S), 'utf8')
place = Path('manage.py')
place.write_text(re.sub(r'    import database\n\n|    if settings.*?start\(\)[^\n]*\n|    from django.conf import settings\n', '', place.read_text('utf8'), flags=re.S), 'utf8')
place = Path('.env')
place.write_text(''.join(line for line in place.read_text('utf8').splitlines(True) if 'DATABASE' not in line), 'utf8')
END
  )
  ok "$1: an older product on SQLite stays as it is" "$(result sh "$plugin/setup.sh" --update) $(result sh tool/check.sh $folder) $(grep -c sqlite3 backend/water_api/settings.py)" 'green green 1'
  for one in backend copy/backend; do if [ -d $one ]; then (cd $one && "$work/$python" database.py stop > /dev/null 2>&1); fi; done; fi
cd / && rm -rf "$work" "$log"
exit $failed
