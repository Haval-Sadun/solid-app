#!/bin/sh
# setup.sh and templates.sh for a new project, and what an update does to a MAUI part: sh tests/setup_test.sh
plugin=$(cd "$(dirname "$0")/../plugins/solid" && pwd)
failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
result() { "$@" > /dev/null 2>&1 && echo green || echo red; }
# A new project: a set-up that fails leaves nothing behind, and an old .gitignore gets what it lacks
new=$(mktemp -d); cd "$new"; printf 'mine' > .gitignore; sh "$plugin/templates.sh" > /dev/null; ok 'an old .gitignore gets the lines it lacks' "$(tr '\n' ' ' < .gitignore)" 'mine /build/ .env .DS_Store '
ok 'no second time' "$(sh "$plugin/templates.sh" > /dev/null; wc -l < .gitignore | tr -d ' ')" 4
git init -q .; ok 'a set-up that fails is red' "$(result sh "$plugin/setup.sh" web web 'not an address' Water)" red
ok 'and can be started again' "$(ls -d web 2>/dev/null) $(sh "$plugin/setup.sh" web web 'not an address' Water 2>&1 | grep -c 'exists already')" ' 0'
mkdir app; echo mine > app/x; sh "$plugin/setup.sh" web app 'not an address' Water > /dev/null 2>&1; ok 'a folder that was there is never touched' "$(cat app/x)" mine
ok 'a folder outside is refused' "$(sh "$plugin/setup.sh" web ../out www.example.com Water 2>&1 | grep -c 'only letters')" 1
ok 'the rules for the AI are there' "$(grep -c '^@docs/solid.md$' CLAUDE.md) $(grep -c 'never an order' docs/solid.md)" '1 1'
cd /; rm -rf "$new"
# A copy of the plugin's own repository never gets the files of a product
own=$(mktemp -d); mkdir "$own/plugins"; cp -R "$plugin" "$own/plugins/solid"; cd "$own"; git init -q .; ok "inside the plugin's own folder: refused" "$(result sh plugins/solid/templates.sh) $(ls -A | tr '\n' ' ')" 'red .git plugins '; cd /; rm -rf "$own"
# A MAUI update puts the name only into the files of the kit, never into the product's own
new=$(mktemp -d); cd "$new"; mkdir -p bin app/src/Booking app/src/Booking.Core app/docs; printf '#!/bin/sh\n' > bin/dotnet; chmod +x bin/dotnet; cp -R "$plugin/kits/maui/files/." app/; cp "$plugin/kits/maui/kit.sh" app/
echo 'var sql = "SELECT NAME FROM X";' > app/src/Booking.Core/Store.cs; echo NAME > app/src/Booking.Core/FILENAME.cs; (cd app && PATH="$new/bin:$PATH" sh kit.sh update > /dev/null 2>&1)
ok 'maui: the own code stays' "$(cat app/src/Booking.Core/Store.cs) $(cat app/src/Booking.Core/FILENAME.cs)" 'var sql = "SELECT NAME FROM X"; NAME'
ok 'maui: the kit has the name' "$(grep -c 'namespace Booking.Tests.Kit' app/tests/Booking.Tests/Kit/RulesTests.cs) $(ls app/src | tr '\n' ' ')" '1 Booking Booking.Core '
cd / && rm -rf "$new"
exit $failed
