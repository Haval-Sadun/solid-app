#!/bin/sh
# Runs in the new image with a copy of the data and without internet. Exit 0 = it works; 10 = it works and changes the database.
python manage.py check --deploy --fail-level WARNING || exit 1
changes=0
python manage.py migrate --check > /dev/null 2>&1 || changes=10
python manage.py migrate --noinput || exit 1
sh deploy/start.sh & program=$!
for _ in $(seq 40); do
  if python deploy/health.py; then kill $program; exit $changes; fi
  kill -0 $program 2> /dev/null || exit 1
  sleep 1
done
echo "It started, but /api/health does not answer"
exit 1
