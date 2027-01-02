#!/bin/sh
# Brings a backup back from the other provider: sh deploy/fetch.sh <latest | id>. The last line is its name.
. "$(dirname "$0")/common.sh"
compose "$(running)" run --rm -T far restore --quiet "$1" --host "$PRODUCT" --target / < /dev/null || { echo "The other place did not give it back (wrong key?)"; exit 1; }
compose "$(running)" run --rm -T far ls "$1" --host "$PRODUCT" < /dev/null | sed -n 's|^/backups/\(.*\)\.dump$|\1|p'
