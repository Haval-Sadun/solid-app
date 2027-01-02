# Shared by the scripts that run on the server. Kit file, replaced by updates. The folder there ("the place"):
#   .env .database.env .backup.env   only readable for the user      current, before   the version that runs, and the one before it
#   releases/<version>/              the code of the last three       caddy/            its settings; the file `closed` = friendly page
here=$(cd "$(dirname "$0")/.." && pwd)
PLACE=$(cd "$here/../.." && pwd)
for folder in "$here"/*_api; do PRODUCT=$(basename "$folder" _api); done
umask 077
# The same reading as in settings.py: one line, the value as it stands
setting() { sed -n "s/^$1=//p" "$PLACE/.env" | tail -1 | tr -d '\r' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'; }
SITE=$(setting ALLOWED_HOSTS | sed 's/[[:space:]]//g; s/,/, /g')
ADDRESS=${SITE%%,*}
database=$(setting DATABASE_NAME)
owner=$(setting DATABASE_USER)
export PLACE PRODUCT SITE

say() { echo "$(date -u +%FT%TZ) $*" | tee -a "$PLACE/releases.log"; }
for word in "$database" "$owner"; do
  case "$word" in '' | postgres | [0-9]* | *[!a-z0-9_]*) echo "DATABASE_NAME and DATABASE_USER in .env: only small letters, digits and _, and not postgres"; exit 1 ;; esac
done
# compose <version> <words…>
compose() (
  VERSION=$1; export VERSION; shift
  exec docker compose --env-file /dev/null -p "$PRODUCT" -f "$PLACE/releases/$VERSION/compose.yml" "$@"
)
running() { cat "$PLACE/current" 2> /dev/null || basename "$here"; }
inside() { compose "$(running)" exec -T database "$@"; } # a command in the container of the database
sql() { inside psql -U postgres -X -q -A -t -v ON_ERROR_STOP=1 "$@"; }
closed() { if [ "$1" = on ]; then : > "$PLACE/caddy/closed"; chmod 644 "$PLACE/caddy/closed"; else rm -f "$PLACE/caddy/closed"; fi; }
drop() { echo "DROP DATABASE IF EXISTS $1 WITH (FORCE);" | sql 2> /dev/null; }

# fill <backup> <database>: the backup in a new database, compared with what was counted when it was made
fill() {
  drop "$2" && echo "CREATE DATABASE $2 OWNER $owner;" | sql || return 1
  inside pg_restore -U postgres --exit-on-error --no-owner --role="$owner" -d "$2" "/backups/$1.dump" < /dev/null || { echo "The backup $1 is damaged"; return 1; }
  sql -d "$2" < "$here/deploy/count.sql" > "$PLACE/counted" && inside cat "/backups/$1.counts" < /dev/null | cmp -s - "$PLACE/counted" || { echo "The backup $1 does not hold the same number of rows"; return 1; }
}
# swap <name for what was there>: what fill put into <name>_new becomes the real data. What was there is never dropped here, only after the next good upload
there() { [ "$(echo "SELECT 1 FROM pg_database WHERE datname = '$1';" | sql)" = 1 ]; }
aside() { echo "${database}_old_$(date -u +%Y%m%d%H%M%S)"; }
tidy() { echo "SELECT datname FROM pg_database WHERE datname LIKE '${database}\_old\_%';" | sql | while read -r gone; do drop "$gone" < /dev/null; done; }
password() { echo "ALTER ROLE $owner LOGIN PASSWORD '$(setting DATABASE_PASSWORD | sed "s/'/''/g")';" | sql; }
swap() {
  sql > /dev/null <<END
SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$database';
BEGIN;
ALTER DATABASE $database RENAME TO $1;
ALTER DATABASE ${database}_new RENAME TO $database;
COMMIT;
END
}
page() { # page <version>: its settings of caddy and its friendly page; only a difference makes caddy start anew
  changed_page=0
  for file in Caddyfile closed.html; do
    if cmp -s "$PLACE/releases/$1/deploy/$file" "$PLACE/caddy/$file"; then continue; fi
    cat "$PLACE/releases/$1/deploy/$file" > "$PLACE/caddy/$file"; chmod 644 "$PLACE/caddy/$file"; changed_page=1
  done
  if [ $changed_page = 1 ] && [ -n "$(compose "$1" ps -q caddy)" ]; then compose "$1" restart caddy < /dev/null; fi
}
only_one() { # a second one at the same time stops; the lock goes with the program, also after a power cut
  exec 9> "$PLACE/lock"
  flock -n 9 || { echo "Another upload or backup is running. Nothing was changed."; exit 1; }
}
