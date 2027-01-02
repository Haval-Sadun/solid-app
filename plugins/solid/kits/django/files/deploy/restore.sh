#!/bin/sh
# Brings a backup back as the real data: sh deploy/restore.sh <name of a backup | latest> restore. What was entered since then is lost with it.
. "$(dirname "$0")/common.sh"
if [ "$2" != restore ]; then
  echo "This replaces the real data. Backups here:"; inside sh -c 'cd /backups && ls *.dump' < /dev/null | sed 's/\.dump$//'
  echo "latest = the newest one at the other provider. Sure? The word 'restore' behind the name."
  exit 1
fi
only_one
name=$1
if [ "$name" = latest ]; then name=$(sh "$here/deploy/fetch.sh" latest | tail -1); fi
inside test -f "/backups/$name.dump" < /dev/null || { echo "No backup with the name $name"; exit 1; }
version=$(running)
fill "$name" "${database}_new" || { say "$name can't be restored. Nothing was changed"; exit 1; } # before the visitors notice anything
closed on
compose "$version" stop server
if swap && compose "$version" run --rm -T trial python manage.py migrate --noinput < /dev/null && compose "$version" up -d --wait --wait-timeout 120 server; then
  closed off
  say "restored: $name. The data before is kept as ${database}_broken until the next good upload"
else
  say "RESTORING FAILED: $name. The friendly page stays on. The data before: ${database}_broken, or still ${database}"
  exit 1
fi
