#!/bin/sh
# kit=django: what this part can do for tool/check.sh, tool/look.sh and the plugin's setup.sh. Kit file, replaced by updates.
export PYTHONUTF8=1
python=.venv/bin/python
if [ -d .venv/Scripts ]; then python=.venv/Scripts/python.exe; fi
case $1 in
  setup) # <short name in small letters, like salon> "<name>"
    if ! echo "$2" | grep -qE '^[a-z][a-z0-9]*$' || [ -z "$3" ]; then echo 'The short name has only small letters and digits, like salon'; exit 64; fi
    mv PARTNAME_api "$2_api" && mv PARTNAME "$2"
    grep -rl PARTNAME . | while read -r file; do sed "s/PARTNAME/$2/g" "$file" > "$file.new" && mv "$file.new" "$file"; done
    system=python3; if ! python3 -c 'import venv' 2>/dev/null; then system=python; fi
    $system -c 'import sys; sys.exit(sys.version_info < (3, 12))' || { echo "Python 3.12 or newer is needed, here is $($system --version 2>&1): kits/django/first-setup.md says how"; exit 1; }
    $system -m venv .venv || exit 1
    if [ -d .venv/Scripts ]; then python=.venv/Scripts/python.exe; fi
    $python -m pip install --quiet --disable-pip-version-check -r requirements.txt -r requirements-dev.txt || exit 1
    $python -c "from pathlib import Path; from secrets import token_urlsafe; Path('.env').write_text(f'DEBUG=1\nSECRET_KEY={token_urlsafe(50)}\n')"
    $python manage.py makemigrations && $python manage.py migrate ;;
  update) ;; # nothing beyond the copied files
  check)
    if [ ! -f "$python" ]; then echo 'No .venv here: python -m venv .venv, then .venv… -m pip install -r requirements.txt -r requirements-dev.txt'; exit 1; fi
    failed=0
    $python -m ruff check --quiet . || failed=1
    $python -m ruff format --check --quiet . || { echo 'format: ruff format .'; failed=1; }
    output=$($python manage.py makemigrations --check --dry-run 2>&1) || { echo "$output" | tail -5; echo 'A change of the models has no migration: manage.py makemigrations'; failed=1; }
    key=$($python -c 'from secrets import token_urlsafe; print(token_urlsafe(50))')
    output=$(DEBUG=0 SECRET_KEY=$key ALLOWED_HOSTS=example.com $python manage.py check --deploy --fail-level WARNING 2>&1) || { echo "$output"; failed=1; }
    $python -m pytest -q --no-header --tb=short || failed=1
    exit $failed ;;
  try) shift; $python -m pytest -q --no-header --tb=short "$@" ;;
  reads_plan) ;; # its tests compare the calls with PLAN.md
  tests) find tests -name '*.py' ! -name 'test_kit_*' -exec cat {} + ;;
  theme) ;; # no look of its own
  packages) sed -nE 's/^([A-Za-z0-9_.-]+).*/\1/p' requirements.txt | grep -vixE 'django|django-ninja|django-cors-headers|django-axes|whitenoise|gunicorn' || true ;;
  pictures) ;;
  *) echo "Not known: $1"; exit 64 ;;
esac
