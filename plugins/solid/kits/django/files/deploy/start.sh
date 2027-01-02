#!/bin/sh
# Starts the product in its container. It never changes the database by itself: deploy/release.sh does that, after a backup.
# One worker with threads: limits like "10 an hour" are counted in its memory. More workers → first a shared cache (D.. row).
for folder in *_api; do name=$folder; done
exec gunicorn "$name.wsgi" --bind 0.0.0.0:8000 --workers 1 --threads 8 --timeout 60 --graceful-timeout 20 --worker-tmp-dir /tmp --no-control-socket --access-logfile /dev/null --error-logfile -
