#!/bin/sh
# kit=django: what this part can do for tool/check.sh, tool/look.sh and the plugin's setup.sh. Kit file, replaced by updates.
export PYTHONUTF8=1
python=.venv/bin/python
if [ -d .venv/Scripts ]; then python=.venv/Scripts/python.exe; fi
version() { $python -c 'import platform; print(platform.python_version())' | tr -d '\r'; }
postgres() { grep -q 'backends.postgresql' ./*_api/settings.py; } # older products may still run on SQLite
ready() { # before tests: a fresh copy has no .env yet, and the database may be off
  if [ ! -f .env ]; then
    $python - <<'END' || return 1
from pathlib import Path
from secrets import token_urlsafe

import database

folder = next(Path().glob('*_api/settings.py')).parent
name = folder.name.removesuffix('_api')
lines = ['DEBUG=1', f'SECRET_KEY={token_urlsafe(50)}']
if 'backends.postgresql' in (folder / 'settings.py').read_text('utf8'):
    lines += [f'DATABASE_NAME={name}', f'DATABASE_USER={name}', f'DATABASE_PASSWORD={token_urlsafe(20)}', 'DATABASE_HOST=localhost', f'DATABASE_PORT={database.free_port()}']
Path('.env').write_text('\n'.join(lines) + '\n', 'utf8')
END
  fi
  if postgres; then $python database.py > .database.out 2>&1 || { cat .database.out; rm -f .database.out; return 1; }; rm -f .database.out; fi; }
case $1 in
  setup) # <short name in small letters, like salon> "<name>"
    if ! echo "$2" | grep -qE '^[a-z][a-z0-9]*$' || [ -z "$3" ]; then echo 'The short name has only small letters and digits, like salon'; exit 64; fi
    mv PARTNAME_api "$2_api" && mv PARTNAME "$2"
    grep -rl PARTNAME . | while read -r file; do sed "s/PARTNAME/$2/g" "$file" > "$file.new" && mv "$file.new" "$file"; done
    system=python3; if ! python3 -c 'import venv' 2>/dev/null; then system=python; fi
    $system -c 'import sys; sys.exit(sys.version_info < (3, 12))' || { echo "Python 3.12 or newer is needed, here is $($system --version 2>&1): kits/django/first-setup.md says how"; exit 1; }
    $system -m venv .venv || exit 1
    if [ -d .venv/Scripts ]; then python=.venv/Scripts/python.exe; fi
    sh kit.sh lock || exit 1
    ready || exit 1
    $python manage.py makemigrations && $python manage.py migrate ;;
  update) if [ -f "$python" ]; then if [ ! -f .python-version ]; then version > .python-version; fi; if [ ! -f requirements.lock ]; then sh kit.sh lock; fi; fi ;;
  version) echo ".python-version $(version)" ;; # the file that holds the version of the tool, and the one of this computer
  lock) # after a change in requirements*.txt: writes the exact versions, for every system, and installs them; "lock --upgrade" takes the newest allowed ones
    shift; $python -m pip install --quiet --disable-pip-version-check uv || exit 1
    $python -m uv pip compile --quiet --universal --generate-hashes --custom-compile-command 'sh kit.sh lock' "$@" requirements.txt -o requirements.lock || exit 1
    $python -m uv pip compile --quiet --universal --generate-hashes --custom-compile-command 'sh kit.sh lock' "$@" -c requirements.lock requirements-dev.txt -o requirements-dev.lock || exit 1
    $python -m pip install --quiet --disable-pip-version-check -r requirements.lock -r requirements-dev.lock ;;
  check)
    if [ ! -f "$python" ]; then echo 'No .venv here: python -m venv .venv, then .venv… -m pip install -r requirements.lock -r requirements-dev.lock'; exit 1; fi
    ready || exit 1
    failed=0
    $python -m ruff check --quiet . || failed=1
    $python -m ruff format --check --quiet . || { echo 'format: ruff format .'; failed=1; }
    if [ -f requirements.lock ]; then $python - <<'END' || failed=1
import re, sys
from pathlib import Path
from packaging.requirements import Requirement
from packaging.utils import canonicalize_name as name
bad = []
for part in ('requirements', 'requirements-dev'):
    exact = {name(m[1]): m[2] for m in re.finditer(r'^([\w.-]+)(?:\[[^\]]*\])?==([^ ;\\]+)', Path(part + '.lock').read_text(), re.M)}
    lines = [line.split('#')[0].strip() for line in Path(part + '.txt').read_text().splitlines()]
    wanted = [Requirement(line) for line in lines if line and line[0] != '-']
    bad += [f'{one} is not in {part}.lock: sh kit.sh lock' for one in wanted if name(one.name) not in exact or exact[name(one.name)] not in one.specifier]
print(*bad, sep='\n', end='\n' if bad else '')
sys.exit(bool(bad))
END
    fi
    output=$($python manage.py makemigrations --check --dry-run 2>&1) || { echo "$output" | tail -5; echo 'A change of the models has no migration: manage.py makemigrations'; failed=1; }
    key=$($python -c 'from secrets import token_urlsafe; print(token_urlsafe(50))')
    output=$(DEBUG=0 SECRET_KEY=$key ALLOWED_HOSTS=example.com $python manage.py check --deploy --fail-level WARNING 2>&1) || { echo "$output"; failed=1; }
    $python -m pytest -q --no-header --tb=short || failed=1
    exit $failed ;;
  try) shift; ready || exit 1; $python -m pytest -q --no-header --tb=short "$@" ;;
  stop) if postgres; then $python database.py stop; fi ;;
  package | publish | look | back | status) sh deploy/send.sh "$@" ;; # for tool/upload.sh
  reads_plan) ;; # its tests compare the calls with PLAN.md
  tests) find tests -name '*.py' ! -name 'test_kit_*' -exec cat {} + ;;
  theme) ;; # no look of its own
  packages) sed -nE 's/^([A-Za-z0-9_.-]+).*/\1/p' requirements.txt | grep -vixE 'django|django-ninja|django-cors-headers|django-axes|whitenoise|gunicorn|psycopg' || true ;;
  pictures) ;;
  *) echo "Not known: $1"; exit 64 ;;
esac
