#!/bin/sh
# One upload, on the server: sh deploy/release.sh <version> (its code lies in releases/<version>). Started by send.sh. Kit file, replaced by updates.
#   release.sh <version>   brings it online        release.sh --back   the version before        release.sh --status   how it stands
. "$(dirname "$0")/common.sh"
new=$1
old=$(cat "$PLACE/current" 2> /dev/null)
free() { df -Pk /var/lib/docker "$PLACE" 2> /dev/null | awk 'NR > 1 && (!low || $4 < low) { low = $4 } END { print int(low / 1024) }'; }

if [ "$new" = --status ]; then
  echo "version: ${old:-none}, since $(sed -n "s/ ONLINE $old.*//p" "$PLACE/releases.log" 2> /dev/null | tail -1)"
  echo "last words: $(tail -1 "$PLACE/releases.log" 2> /dev/null)"
  if [ -f "$PLACE/caddy/closed" ]; then echo "THE FRIENDLY PAGE IS ON"; fi
  if [ -f "$PLACE/halfway" ] && flock -n "$PLACE/lock" true; then echo "STOPPED HALFWAY: $(cat "$PLACE/halfway"). Next step: --back"; fi
  echo "free disk: $(free) MB"
  if [ -f "$PLACE/last-backup" ]; then echo "last backup at the other provider: $((($(date +%s) - $(cat "$PLACE/last-backup")) / 3600)) hours ago"; else echo "last backup at the other provider: NEVER"; fi
  echo "certificate ends: $(echo | openssl s_client -connect 127.0.0.1:443 -servername "$ADDRESS" 2> /dev/null | openssl x509 -noout -enddate 2> /dev/null | cut -d= -f2)"
  compose "$(running)" ps --format '{{.Service}}: {{.Status}}'
  exit 0
fi

only_one
outside() { # like a visitor, at the real address
  for _ in 1 2 3 4 5 6; do
    if [ "$(curl -sS -m 20 "https://$ADDRESS/api/health" 2> /dev/null | tr -d ' ')" = '{"status":"ok"}' ] && [ "$(answer /admin/login/)" = 200 ] && [ "$(answer /api/docs)" = 404 ]; then return 0; fi
    sleep 5
  done
  return 1
}
answer() { curl -s -m 20 -o /dev/null -w '%{http_code}' "https://$ADDRESS$1"; }
start() { compose "$1" up -d --no-build --wait --wait-timeout 120 server caddy < /dev/null; }
back() { # back <backup or nothing>: the old image, and the data if it was changed
  compose "${new:-$old}" stop server < /dev/null
  if [ -z "$old" ]; then say "FAILED $new: there is no version before; the friendly page stays on"; rm -f "$PLACE/halfway"; exit 1; fi
  if [ -n "$1" ] && ! { closed on && fill "$1" "${database}_new" && swap; }; then say "THE WAY BACK FAILED TOO: friendly page on. Backup: $1. By hand: sh $PLACE/releases/$old/deploy/restore.sh $1 restore"; exit 1; fi
  page "$old"
  if start "$old"; then closed off; rm -f "$PLACE/halfway"; say "BACK to $old"; else say "THE WAY BACK FAILED TOO: $old does not start; friendly page on. Backup: ${1:-none needed}"; closed on; exit 1; fi
}

if [ "$new" = --back ]; then
  new=""; backup=""; if [ "$2" = auto ]; then set -- --back; fi
  if [ -f "$PLACE/halfway" ]; then # an upload was cut off, for example by a power cut: the running version is still the one before
    backup=$(sed -n 's/^changed //p' "$PLACE/halfway")
    back "$backup"; exit 0
  fi
  before=$(cat "$PLACE/before" 2> /dev/null)
  if [ -z "$before" ]; then echo "There is no version before"; exit 1; fi
  if [ -f "$PLACE/changed" ] && [ "$2" != lose ]; then
    echo "The last upload changed the database. Going back loses what was entered since $(cut -d' ' -f2 "$PLACE/changed"). Sure → --back lose"; exit 1
  fi
  backup=$(cut -d' ' -f1 "$PLACE/changed" 2> /dev/null)
  new=$old; old=$before; echo "${backup:+changed $backup}" > "$PLACE/halfway"
  back "$backup"; echo "$old" > "$PLACE/current"; rm -f "$PLACE/before" "$PLACE/changed"
  exit 0
fi

stop() { say "STOPPED $new: $*. Nothing was changed, ${old:-nothing} is online as before"; exit 1; }
if [ -n "$old" ] && [ -f "$PLACE/halfway" ]; then echo "The last upload was cut off: first --back"; exit 1; fi
say "step 1 of 8: $new, after ${old:-nothing}"
say "step 2 of 8: is there room"
if [ "$(free)" -lt "${ROOM:-2000}" ]; then stop "less than ${ROOM:-2000} MB free"; fi
if [ "$(stat -c %a "$PLACE/.env")" != 600 ]; then stop ".env can be read by others: chmod 600"; fi
if [ -z "$old" ] && ss -Hltn 2> /dev/null | grep -qE '[:.](80|443)[[:space:]]'; then stop "something else uses the ports 80 or 443"; fi

say "step 3 of 8: build"
docker build --quiet --pull=false -t "$PRODUCT:$new" "$here" < /dev/null > "$PLACE/build.log" 2>&1 || { tail -5 "$PLACE/build.log"; stop "the image can't be built"; }
mkdir -p "$PLACE/caddy"; chmod 755 "$PLACE/caddy"
if [ ! -f "$PLACE/.database.env" ]; then printf 'POSTGRES_PASSWORD=%s\n' "$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')" > "$PLACE/.database.env"; fi
touch "$PLACE/.backup.env"
compose "$new" up -d --wait --wait-timeout 120 database < /dev/null || stop "the database does not start"
# The user of the product has no rights over the others. The password follows .env, so a new one needs only an upload.
sql <<END || stop "the database refuses its user"
SELECT 'CREATE ROLE $owner' WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '$owner') \gexec
ALTER ROLE $owner LOGIN PASSWORD '$(setting DATABASE_PASSWORD | sed "s/'/''/g")';
SELECT 'CREATE DATABASE $database OWNER $owner' WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = '$database') \gexec
END

say "step 4 of 8: try it with a copy of the data"
backup=$(sh "$here/deploy/backup.sh" before | tail -1)
case "$backup" in *-before) ;; *) stop "the backup failed" ;; esac
fill "$backup" "${database}_trial" || stop "the copy for the trial failed"
compose "$new" run --rm -T -e "DATABASE_NAME=${database}_trial" trial sh deploy/trial.sh < /dev/null > "$PLACE/trial.log" 2>&1; changes=$?
drop "${database}_trial"
if [ $changes != 0 ] && [ $changes != 10 ]; then tail -15 "$PLACE/trial.log"; stop "the new version does not work with the data"; fi

changed=""
echo started > "$PLACE/halfway"
page "$new"
if [ $changes = 10 ]; then
  say "step 5 of 8: the database changes, friendly page on"
  closed on
  if [ -n "$old" ]; then compose "$old" stop server < /dev/null; fi
  backup=$(sh "$here/deploy/backup.sh" before | tail -1) # nobody can enter anything now: nothing gets lost
  case "$backup" in *-before) ;; *) say "the backup failed"; back ""; exit 1 ;; esac
  changed=$backup; echo "changed $backup" > "$PLACE/halfway"
  compose "$new" run --rm -T trial python manage.py migrate --noinput < /dev/null > "$PLACE/migrate.log" 2>&1 || { tail -15 "$PLACE/migrate.log"; say "FAILED $new: the change of the database"; back "$changed"; exit 1; }
else
  say "step 5 of 8: the database stays as it is"
fi
say "step 6 of 8: the new version starts"
if ! start "$new"; then
  compose "$new" logs --no-log-prefix --tail 15 server; say "FAILED $new: it does not start"; back "$changed"; exit 1
fi
closed off
say "step 7 of 8: look at https://$ADDRESS"
if ! outside; then
  if [ -z "$changed" ]; then say "FAILED $new: not reachable from outside"; back ""; exit 1; fi
  echo "$changed $(date -u +%FT%TZ)" > "$PLACE/changed"; echo "$old" > "$PLACE/before"; echo "$new" > "$PLACE/current"; rm -f "$PLACE/halfway"
  say "ASK THE OWNER: $new is online but does not answer as it should. People may have entered something since then. Repair forward, or --back lose"
  exit 7
fi
rm -f "$PLACE/changed" "$PLACE/halfway"
if [ -n "$changed" ]; then echo "$changed $(date -u +%FT%TZ)" > "$PLACE/changed"; fi
keep=$(cat "$PLACE/before" 2> /dev/null)
if [ "$old" != "$new" ]; then echo "$old" > "$PLACE/before"; fi
echo "$new" > "$PLACE/current"
drop "${database}_broken"
say "ONLINE $new"
# The last three stay
ls "$PLACE/releases" | grep -vxF -e "$new" -e "${old:-$new}" -e "${keep:-$new}" | while read -r gone; do
  docker image rm "$PRODUCT:$gone" > /dev/null 2>&1; rm -rf "${PLACE:?}/releases/$gone"
done
docker image prune -f > /dev/null
