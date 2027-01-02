#!/bin/sh
# Once a month, and before the first visitor: the newest backup comes back from the other provider and the product runs with it, beside the real one.
. "$(dirname "$0")/common.sh"
only_one
name=$(sh "$here/deploy/fetch.sh" "${1:-latest}" | tail -1)
case "$name" in *-nightly) ;; *) echo "No backup came back from the other place: ${name:-nothing}"; exit 1 ;; esac
fill "$name" "${database}_check" || { say "CHECK OF THE BACKUP FAILED: $name"; exit 1; }
compose "$(running)" run --rm -T -e "DATABASE_NAME=${database}_check" trial sh deploy/trial.sh < /dev/null > "$PLACE/check.log" 2>&1
case $? in 0 | 10) ;; *) say "CHECK OF THE BACKUP FAILED: the product does not run with $name"; exit 1 ;; esac
drop "${database}_check"
say "backup $name came back from the other place, and the product runs with it"
