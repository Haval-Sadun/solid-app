#!/bin/sh
# A copy of the data, proven by restoring it: sh deploy/backup.sh <before | nightly>. `nightly` also brings it, encrypted, to another provider.
# Prints the name of the backup in its last line. Kit file, replaced by updates.
. "$(dirname "$0")/common.sh"
if [ "$1" = nightly ]; then only_one; fi
name=$(date -u +%Y%m%d-%H%M%S)-${1:-before}
failed() { say "BACKUP FAILED: $*"; exit 1; } # no sign of life → the watcher writes to the owner
# Copy and numbers show the same moment, while people go on working. The tool comes from the same image as the database.
{
  printf 'BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;\nSELECT pg_export_snapshot() AS moment \\gset\n\\setenv MOMENT :moment\n'
  # shellcheck disable=SC2016
  printf '\\! pg_dump -U postgres --snapshot="$MOMENT" --format=custom --file=/backups/%s.part %s\n' "$name" "$database"
  printf '\\if :SHELL_ERROR\nSELECT 1/0;\n\\endif\n\\o /backups/%s.counts\n' "$name"
  cat "$here/deploy/count.sql"
  echo "COMMIT;"
} | sql -d "$database" || failed "the copy could not be made"
inside mv "/backups/$name.part" "/backups/$name.dump" < /dev/null || failed "the copy could not be saved"
fill "$name" "${database}_check" || failed "the copy can't be restored"
drop "${database}_check"
# The newest five, and always the one that the way back needs
needed=$(cat "$PLACE/changed" "$PLACE/halfway" 2> /dev/null | grep -oE '[0-9]{8}-[0-9]{6}-[a-z]+' | tr '\n' ' ')
# shellcheck disable=SC2016
inside sh -c 'cd /backups && ls -r *.dump | tail -n +6 | while read -r old; do case " $1" in *" ${old%.dump} "*) ;; *) rm -f "$old" "${old%.dump}.counts" ;; esac; done; rm -f *.part' sh "$needed" < /dev/null
if [ "$1" = nightly ]; then
  far() { compose "$(running)" run --rm -T far "$@" < /dev/null; }
  grep -q '^RESTIC_REPOSITORY=.' "$PLACE/.backup.env" 2> /dev/null || failed "no other place for the backups in .backup.env"
  far cat config > /dev/null 2>&1; state=$?
  if [ $state = 10 ]; then far init > /dev/null || failed "the other place could not be set up"; elif [ $state != 0 ]; then failed "the other place refuses (restic $state; 12 = wrong key)"; fi
  far backup --quiet --host "$PRODUCT" --tag data "/backups/$name.dump" "/backups/$name.counts" || failed "sending it to the other place"
  far forget --quiet --host "$PRODUCT" --group-by host --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune || failed "tidying up the other place"
  date -u +%s > "$PLACE/last-backup"
  signal=$(sed -n 's/^SIGNAL=//p' "$PLACE/.backup.env" | tr -d '\r')
  if [ -n "$signal" ]; then curl -fsS -m 20 --retry 3 -o /dev/null "$signal" || echo "The watcher could not be reached"; fi
fi
say "backup $name is good"
echo "$name"
