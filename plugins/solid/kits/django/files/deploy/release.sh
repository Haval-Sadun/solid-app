#!/bin/sh
# One upload, on the server: sh deploy/release.sh <version> (its code lies in releases/<version>). Started by send.sh. Kit file, replaced by updates.
#   release.sh <version>   brings it online        release.sh --back   the version before        release.sh --status   how it stands
. "$(dirname "$0")/common.sh"
new=$1
old=$(cat "$PLACE/current" 2> /dev/null)
goal() { sed -n "s/^$1 //p" "$PLACE/halfway" 2> /dev/null; } # what stands in the note for the way back
free() { df -Pk /var/lib/docker "$PLACE" 2> /dev/null | awk 'NR > 1 && (!low || $4 < low) { low = $4 } END { print int(low / 1024) }'; }

if [ "$new" = --status ]; then
  echo "version: ${old:-none}, since $(sed -n "s/ ONLINE $old.*//p" "$PLACE/releases.log" 2> /dev/null | tail -1)"
  echo "last words: $(tail -1 "$PLACE/releases.log" 2> /dev/null)"
  if [ -f "$PLACE/caddy/closed" ]; then echo "THE FRIENDLY PAGE IS ON"; fi
  if [ -f "$PLACE/halfway" ] && flock -n "$PLACE/lock" true; then echo "STOPPED HALFWAY on the way to $(goal target). Next step: --back"; fi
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
# The note "halfway": target = the version that shall run, changed = the backup that belongs to it, kept = the data of now were put aside under this name
mark() { { echo "target $1"; if [ -n "$2" ]; then echo "changed $2"; fi; if [ -n "$3" ]; then echo "kept $3"; fi; } > "$PLACE/halfway.new" && mv "$PLACE/halfway.new" "$PLACE/halfway"; }
# back: to what stands in the note. It can be cut off anywhere and started again. The backup is proven first, and what people entered is only put aside.
back() {
  target=$(goal target); backup=$(goal changed); kept=$(goal kept)
  if [ -z "$target" ]; then compose "$(running)" stop server < /dev/null; say "FAILED: there is no version before; the friendly page stays on"; closed on; rm -f "$PLACE/halfway"; exit 1; fi
  if [ -n "$backup" ] && [ -z "$kept" ]; then
    fill "$backup" "${database}_new" || { say "THE WAY BACK FAILED: the backup $backup can't be used. Nothing more was changed"; exit 1; }
    kept=$(aside); mark "$target" "$backup" "$kept"
  fi
  if [ -n "$backup" ]; then closed on; fi
  compose "$target" stop server < /dev/null
  if [ -n "$backup" ] && ! there "$kept" && ! swap "$kept"; then say "THE WAY BACK FAILED: the data could not be changed over; friendly page on. Try --back again"; exit 1; fi
  password; page "$target"
  if ! start "$target"; then say "THE WAY BACK FAILED: $target does not start; friendly page on. What was entered lies in ${kept:-the same data}"; closed on; exit 1; fi
  closed off
  if [ "$(cat "$PLACE/current" 2> /dev/null)" != "$target" ]; then rm -f "$PLACE/before" "$PLACE/changed"; echo "$target" > "$PLACE/current"; fi
  rm -f "$PLACE/halfway"; say "BACK to $target${kept:+. What was entered since then is kept as $kept until the next good upload}"
}

if [ "$new" = --back ]; then
  if [ -f "$PLACE/halfway" ]; then back; exit 0; fi # an upload or a way back was cut off, for example by a power cut
  before=$(cat "$PLACE/before" 2> /dev/null)
  if [ -z "$before" ]; then echo "There is no version before"; exit 1; fi
  if [ -f "$PLACE/changed" ] && [ "$2" != lose ]; then
    echo "The last upload changed the database. Going back loses what was entered since $(cut -d' ' -f2 "$PLACE/changed"). Sure → --back lose"; exit 1
  fi
  backup=$(cut -d' ' -f1 "$PLACE/changed" 2> /dev/null)
  if [ -n "$backup" ] && ! fill "$backup" "${database}_new"; then say "CAN'T GO BACK: the backup $backup can't be used. Nothing was changed, $old is online as before"; exit 1; fi
  mark "$before" "$backup" "${backup:+$(aside)}"; back
  exit 0
fi

stop() { say "STOPPED $new: $*. Nothing was changed, ${old:-nothing} is online as before"; exit 1; }
if [ -n "$old" ] && [ -f "$PLACE/halfway" ]; then echo "The last upload was cut off: first --back"; exit 1; fi
say "step 1 of 8: $new, after ${old:-nothing}"
say "step 2 of 8: is there room"
if [ "$(free)" -lt "${ROOM:-2000}" ]; then stop "less than ${ROOM:-2000} MB free"; fi
if [ "$(stat -c %a "$PLACE/.env")" != 600 ]; then stop ".env can be read by others: chmod 600"; fi
ours=$(docker ps -q -f "label=com.docker.compose.project=$PRODUCT" -f label=com.docker.compose.service=caddy) # from a first upload that failed
if [ -z "$old$ours" ] && ss -Hltn 2> /dev/null | grep -qE '[:.](80|443)[[:space:]]'; then stop "something else uses the ports 80 or 443"; fi

say "step 3 of 8: build"
docker build --quiet --pull=false -t "$PRODUCT:$new" "$here" < /dev/null > "$PLACE/build.log" 2>&1 || { tail -5 "$PLACE/build.log"; stop "the image can't be built"; }
mkdir -p "$PLACE/caddy"; chmod 755 "$PLACE/caddy"
if [ ! -f "$PLACE/.database.env" ]; then printf 'POSTGRES_PASSWORD=%s\n' "$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')" > "$PLACE/.database.env"; fi
touch "$PLACE/.backup.env"
compose "$new" up -d --wait --wait-timeout 120 database < /dev/null || stop "the database does not start"
# The user of the product has no rights over the others
sql <<END || stop "the database refuses its user"
SELECT 'CREATE ROLE $owner' WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '$owner') \gexec
SELECT 'CREATE DATABASE $database OWNER $owner' WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = '$database') \gexec
END

say "step 4 of 8: try it with a copy of the data"
backup=$(sh "$here/deploy/backup.sh" before | tail -1)
case "$backup" in *-before) ;; *) stop "the backup failed" ;; esac
# With a user of its own: .env may hold a new password, and the version that is online still needs the old one
drop "${database}_trial"; echo "DROP ROLE IF EXISTS ${owner}_trial; CREATE ROLE ${owner}_trial;" | sql 2> /dev/null && (owner=${owner}_trial; password && fill "$backup" "${database}_trial") || stop "the copy for the trial failed"
compose "$new" run --rm -T -e "DATABASE_NAME=${database}_trial" -e "DATABASE_USER=${owner}_trial" trial sh deploy/trial.sh < /dev/null > "$PLACE/trial.log" 2>&1; changes=$?
drop "${database}_trial"; echo "DROP ROLE ${owner}_trial;" | sql
if [ $changes != 0 ] && [ $changes != 10 ]; then tail -15 "$PLACE/trial.log"; stop "the new version does not work with the data"; fi

changed=""
mark "$old"
page "$new"
if [ $changes = 10 ]; then
  say "step 5 of 8: the database changes, friendly page on"
  closed on
  if [ -n "$old" ]; then compose "$old" stop server < /dev/null; fi
  backup=$(sh "$here/deploy/backup.sh" before | tail -1) # nobody can enter anything now: nothing gets lost
  case "$backup" in *-before) ;; *) say "the backup failed"; back; exit 1 ;; esac
  changed=$backup; mark "$old" "$backup"
  password # from here on the one in .env counts; the way back sets it too
  compose "$new" run --rm -T trial python manage.py migrate --noinput < /dev/null > "$PLACE/migrate.log" 2>&1 || { tail -15 "$PLACE/migrate.log"; say "FAILED $new: the change of the database"; back; exit 1; }
else
  say "step 5 of 8: the database stays as it is"
  password
fi
say "step 6 of 8: the new version starts"
if ! start "$new"; then
  compose "$new" logs --no-log-prefix --tail 15 server; say "FAILED $new: it does not start"; back; exit 1
fi
closed off
say "step 7 of 8: look at https://$ADDRESS"
if ! outside; then
  if [ -z "$changed" ]; then say "FAILED $new: not reachable from outside"; back; exit 1; fi
  echo "$changed $(date -u +%FT%TZ)" > "$PLACE/changed"; echo "$old" > "$PLACE/before"; echo "$new" > "$PLACE/current"; rm -f "$PLACE/halfway"
  say "ASK THE OWNER: $new is online but does not answer as it should. People may have entered something since then. Repair forward, or --back lose"
  exit 7
fi
rm -f "$PLACE/changed" "$PLACE/halfway"
if [ -n "$changed" ]; then echo "$changed $(date -u +%FT%TZ)" > "$PLACE/changed"; fi
keep=$(cat "$PLACE/before" 2> /dev/null)
if [ "$old" != "$new" ]; then echo "$old" > "$PLACE/before"; fi
echo "$new" > "$PLACE/current"
tidy
say "ONLINE $new"
# The last three stay
ls "$PLACE/releases" | grep -vxF -e "$new" -e "${old:-$new}" -e "${keep:-$new}" | while read -r gone; do
  docker image rm "$PRODUCT:$gone" > /dev/null 2>&1; rm -rf "${PLACE:?}/releases/$gone"
done
docker image prune -f > /dev/null
