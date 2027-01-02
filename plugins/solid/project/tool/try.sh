#!/bin/sh
# sh tool/try.sh app test/viewModels/week_test.dart   runs only these tests of one part, while building; the full check is tool/check.sh.
# A MAUI app: also a part of the test names, like F03.
cd "$(dirname "$0")/.." || exit 1
. tool/state.sh
part=$1; shift
if [ ! -f "$part/kit.sh" ] || [ $# = 0 ]; then echo 'sh tool/try.sh <app|web|backend> <test file or name>'; exit 64; fi
STATE=$(state "$part"); export STATE
for test in "$@"; do shift; set -- "$@" "${test#"$part"/}"; done
(cd "$part" && sh kit.sh try "$@"); result=$?
sh tool/job.sh note tests "$(if [ $result = 0 ]; then echo green; else echo red; fi) $part: $*" 2>/dev/null; sh tool/job.sh over 2>/dev/null
exit $result
