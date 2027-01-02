#!/bin/sh
# A server part goes online with Docker, is changed, breaks in every planned way and comes back: sh tests/deploy_test.sh
# The "server" is a folder on this computer, reached through a made-up ssh. Linux with Docker and sudo only, and only where the ports 80 and 443 are free: it starts Docker anew.
if [ "$(uname)" != Linux ] || ! docker info > /dev/null 2>&1; then echo "not checked here: needs Linux with Docker"; exit 0; fi
if [ -z "$GITHUB_ACTIONS" ] && [ "$1" != --here ]; then echo "not checked here: it starts Docker anew. Sure? --here"; exit 0; fi
plugin=$(cd "$(dirname "$0")/../plugins/solid" && pwd)
work=$(mktemp -d); far=$(mktemp -d); tools=$(mktemp -d); log=$work.log
failed=0; began=$(date +%s)
ok() { if [ "$2" = "$3" ]; then echo "ok   $1 ($(($(date +%s) - began)) s)"; else echo "BAD  $1: $2, not $3"; tail -25 "$log"; failed=1; fi; }
has() { if grep -qE "$1" "$log"; then echo yes; else echo no; fi; }
cd "$work" || exit 1
git init -q . && git config user.email a@example.com && git config user.name a
git remote add origin https://github.com/example/shop.git
sh "$plugin/templates.sh" > /dev/null && sh "$plugin/setup.sh" django backend shop Shop > "$log" 2>&1 || { tail -20 "$log"; exit 1; }
(cd backend && sh kit.sh stop)
sh tool/ci.sh > /dev/null

cat > "$tools/ssh" <<'END'
#!/bin/sh
if [ -f "$FAR/cut" ] && [ -s "$FAR/shop/last.log" ]; then exit 255; fi
while [ "${1#-}" != "$1" ]; do shift 2; done; shift
cd "$FAR" && HOME=$FAR exec sh -c "$*"
END
printf '#!/bin/sh\necho "completed|success"\n' > "$tools/gh"
chmod +x "$tools"/*; FAR=$far; PATH=$tools:$PATH; export PATH FAR
printf 'insecure\nresolve = "shop.localhost:443:127.0.0.1"\n' > "$far/.curlrc"; cp "$far/.curlrc" "$tools/.curlrc"; CURL_HOME=$tools; export CURL_HOME
word="a\$HOME #=b'c\"d \${X}"
mkdir -p "$far/shop/caddy"; chmod 755 "$far/shop/caddy"; echo local_certs > "$far/shop/caddy/extra-test.caddy"; chmod 644 "$far/shop/caddy/extra-test.caddy"
printf 'SECRET_KEY=%s\nALLOWED_HOSTS=shop.localhost\nDATABASE_NAME=shop\nDATABASE_USER=shop\nDATABASE_PASSWORD=%s\n' "$(od -An -N40 -tx1 /dev/urandom | tr -d ' \n')" "$word" > "$far/shop/.env"; chmod 600 "$far/shop/.env"
echo 'owner@shop.example shop' > backend/deploy/server

save() { git add -A && git -c core.hooksPath=/dev/null commit -qm "$1" > /dev/null; }
upload() { # the first call shows, the second one is the yes
  sh tool/upload.sh backend > "$log" 2>&1 || return 1
  code=$(sed -n 's/.*--yes //p' "$log"); sh tool/upload.sh backend --yes "$code" > "$log" 2>&1; result=$?
  save note; return $result
}
version() { cat "$far/shop/current"; }
compose() { PLACE=$far/shop PRODUCT=shop SITE=shop.localhost VERSION=$(version) docker compose --env-file /dev/null -p shop -f "$far/shop/releases/$(version)/compose.yml" "$@"; }
data() { compose exec -T database pg_dump -U postgres --data-only --inserts "${1:-shop}" < /dev/null | grep '^INSERT' | grep -v django_migrations | sort | cksum; }
visit() { curl -s -m 40 -o /dev/null -w '%{http_code}' "$@"; }
migration() { # migration <number> <what it does>
  before=$(ls backend/shop/migrations | grep '^0' | sort | tail -1); before=${before%.py}
  if [ -n "$before" ]; then before="(\"shop\", \"$before\")"; fi
  cat > "backend/shop/migrations/$1_step.py" <<END
from django.db import connection, migrations


def real():
    return not connection.settings_dict["NAME"].endswith("_trial")


def change(apps, editor):
    $2


class Migration(migrations.Migration):
    dependencies = [$before]
    operations = [migrations.RunSQL("CREATE TABLE extra_$1 (id int)"), migrations.RunPython(change)]
END
}
blind() { # healthy from inside, broken for everybody who comes through caddy
  sed -i 's/    with connection.cursor/    if "HTTP_X_FORWARDED_FOR" in request.META:\n        raise ValueError\n    with connection.cursor/' backend/shop/endpoints/health.py; }

save start
sh tool/upload.sh backend > "$log" 2>&1; ok "no security look: refused" "$? $(has 'First the security look')" '1 yes'
echo "- [x] Security look: PASS $(git rev-parse --short HEAD)" >> PLAN.md; save look
sh tool/upload.sh backend > "$log" 2>&1; ok "shown, nothing online" "$? $(has 'Nothing is online yet') $(ls "$far/shop/releases" 2> /dev/null)" '0 yes '
sh tool/upload.sh backend --yes 1234567890 > "$log" 2>&1; ok "another code than the shown one" $? 1
sed -i 's/^application = /raise RuntimeError("never") if __import__("os").environ["DATABASE_NAME"] == "shop" else None\napplication = /' backend/shop_api/wsgi.py; save 'F01 x'
upload; ok "the first upload fails after the doors were opened" "$? $(has 'no version before') $(docker ps --format '{{.Names}}' | grep -c caddy)" '1 yes 1'; git reset -q --hard HEAD~1
upload; ok "the first time online" "$? $(visit https://shop.localhost/api/health) $(visit https://shop.localhost/admin/login/) $(visit https://shop.localhost/api/docs) $(visit http://shop.localhost/ --resolve shop.localhost:80:127.0.0.1)" '0 200 200 404 308'
ok "tag and note" "$(git tag) $(grep -c '^- `backend` online: v1.0.0' PLAN.md)" 'backend-v1.0.0 1'
first=$(version)

ok "only caddy has doors" "$(docker ps --format '{{.Names}} {{.Ports}}' | grep '0.0.0.0' | cut -d' ' -f1)" shop-caddy-1
ok "no rights for the program" "$(compose exec -T server id -u < /dev/null) $(compose exec -T server touch /app/x < /dev/null 2> /dev/null || echo closed) $(compose exec -T server touch /tmp/x < /dev/null && echo open)" '10001 closed open'
ok "the database is hidden from caddy" "$(compose exec -T caddy nc -w 3 -z database 5432 < /dev/null 2> /dev/null && echo open || echo hidden)" hidden
secret=$(sed -n 's/^SECRET_KEY=//p' "$far/shop/.env")
ok "no secret in image, history or logs" "$(docker history --no-trunc "shop:$first" | grep -cF "$secret") $(docker run --rm "shop:$first" sh -c 'ls -a /app' | grep -cE '^(\.env|tests|\.git)$') $(cat "$far"/shop/*.log | grep -cF -e "$secret" -e "$word") $(compose logs 2>&1 | grep -cF -e "$secret" -e "$word")" '0 0 0 0'
wrong() { # six wrong passwords, each with another made-up address of the caller
  for n in 1 2 3 4 5 6; do
    jar=$(mktemp); token=$(curl -s -c "$jar" https://shop.localhost/admin/login/ | sed -n 's/.*csrfmiddlewaretoken" value="\([^"]*\).*/\1/p')
    visit -b "$jar" -H "Referer: https://shop.localhost/admin/login/" -H "X-Forwarded-For: 10.9.8.$n" --data-urlencode "csrfmiddlewaretoken=$token" -d 'username=nobody&password=wrong' https://shop.localhost/admin/login/; echo
  done | tail -1; }
ok "a made-up address doesn't get round the limit" "$(wrong)" 429
compose exec -T server python manage.py shell -c "from django.contrib.auth.models import User; [User.objects.create_user(f'person{n}', password='x') for n in range(3)]" < /dev/null > "$log" 2>&1
full=$(data)

echo '# a new line' >> backend/shop/admin.py; save 'F01 something'
(while [ ! -f "$tools/stop" ]; do visit https://shop.localhost/api/health; echo; done > "$tools/seen") & watcher=$!
upload; result=$?; touch "$tools/stop"; wait $watcher
ok "second upload, nobody sees an error" "$result $(sort -u "$tools/seen" | tr '\n' ' ')$([ "$(data)" = "$full" ] && echo same)" '0 200 same'
ok "the number goes up" "$(git tag | tail -1)" backend-v1.1.0
migration 0001 pass; save 'F02 a new table'; upload
ok "with a change of the database" "$? $([ "$(data)" = "$full" ] && echo same) $(visit https://shop.localhost/api/health) $(docker image ls --format '{{.Tag}}' shop | wc -l)" '0 same 200 3'
third=$(version)

broken() { # broken <what> <words in the log>: after it everything is as before
  upload; ok "$1" "$? $(has "$2") $(version) $(visit https://shop.localhost/api/health) $([ "$(data)" = "$full" ] && echo same) $([ -e "$far/shop/caddy/closed" ] && echo closed)" "1 yes $third 200 same "
  git reset -q --hard "$good"; }
good=$(git rev-parse HEAD)
echo 'nothing-like-this==1.0' >> backend/requirements.lock; save 'F03 x'; broken "the image can't be built" "the image can't be built"
echo 'raise RuntimeError("does not start")' >> backend/shop_api/wsgi.py; save 'F03 x'; broken "it doesn't start: the trial sees it" 'does not work with the data'
migration 0002 '1 / 0'; save 'F03 x'; broken "the change of the database fails: the trial sees it" 'does not work with the data'
migration 0002 '1 / (0 if real() else 1)'; save 'F03 x'; broken "the change fails only with the real data" 'BACK to'
migration 0002 pass; printf '\nif os.environ["DATABASE_NAME"] == "shop":\n    raise RuntimeError("only online")\n' >> backend/shop_api/wsgi.py; save 'F03 x'; broken "changed, then it doesn't start" 'BACK to'
blind; save 'F03 x'; broken "healthy inside, broken outside" 'BACK to'
ROOM=99999999; export ROOM; echo '# room' >> backend/shop/admin.py; save 'F03 x'; broken "the disk is full" 'MB free'; unset ROOM
echo '# lock' >> backend/shop/admin.py; save 'F03 x'; flock "$far/shop/lock" sleep 45 & sleep 1
broken "a second one at the same time" 'Another upload or backup is running'; flock "$far/shop/lock" true

migration 0002 pass; blind; save 'F03 x'
upload; ok "changed and broken outside: nobody decides but the owner" "$? $(has 'ASK THE OWNER') $([ "$(version)" != "$third" ] && echo new)" '1 yes new'
later() { compose exec -T database psql -q -U postgres -d shop -c "INSERT INTO auth_user (password, is_superuser, username, first_name, last_name, email, is_staff, is_active, date_joined) VALUES ('x', false, 'later', '', '', '', false, true, now())" < /dev/null; }; later
kept() { compose exec -T database sh -c "for one in \$(psql -U postgres -Atc \"SELECT datname FROM pg_database WHERE datname LIKE 'shop\\_old\\_%'\"); do psql -U postgres -d \$one -Atc \"SELECT 'kept' FROM auth_user WHERE username = 'later'\"; done" < /dev/null; }
for n in 1 2 3 4 5 6; do sh "$far/shop/releases/$(version)/deploy/backup.sh" before > /dev/null 2>&1; done
backup=$(cut -d' ' -f1 "$far/shop/changed"); ok "six backups later the one for the way back is still there" "$(compose exec -T database sh -c "ls /backups/*.dump | grep -c . ; ls /backups/$backup.dump | grep -c ." < /dev/null | tr '\n' ' ')" '6 1 '
compose exec -T database mv "/backups/$backup.dump" /backups/away < /dev/null; now=$(version)
sh tool/upload.sh backend --back lose > "$log" 2>&1; ok "its backup is gone: nothing is touched" "$? $(has 'Nothing was changed') $([ "$(version)" = "$now" ] && echo same) $(docker ps --format '{{.Names}}' | grep -c server) $([ -e "$far/shop/halfway" ] && echo halfway)" '1 yes same 1 '
compose exec -T database mv /backups/away "/backups/$backup.dump" < /dev/null
sh tool/upload.sh backend --back > "$log" 2>&1; ok "going back says what gets lost" "$? $(has 'loses what was entered')" '1 yes'
# The old version doesn't start the first time: nothing is lost, and the second try ends at the same place
docker tag "shop:$third" shop:saved; printf 'FROM shop:saved\nCMD ["false"]\n' | docker build -q -t "shop:$third" - > /dev/null
sh tool/upload.sh backend --back lose > "$log" 2>&1; ok "the way back fails: said, and what was entered is kept" "$? $(has 'does not start') $(kept)" '1 yes kept'
docker tag shop:saved "shop:$third"; docker rmi shop:saved > /dev/null
sh tool/upload.sh backend --back lose > "$log" 2>&1; ok "once more: the right version, and it is still kept" "$? $(kept) $([ -e "$far/shop/halfway" ] && echo halfway)" '0 kept '
ok "going back" "0 $(version) $(visit https://shop.localhost/api/health) $([ "$(data)" = "$full" ] && echo same)" "0 $third 200 same"
git reset -q --hard "$good"

echo '# cut' >> backend/shop/admin.py; save 'F03 cut'; sh tool/upload.sh backend > "$log" 2>&1; code=$(sed -n 's/.*--yes //p' "$log")
rm -f "$far/shop/last.log"; touch "$far/cut"; sh tool/upload.sh backend --yes "$code" > "$log" 2>&1; result=$?; rm -f "$far/cut"
for n in $(seq 40); do if grep -q '^exit' "$far/shop/last.log"; then break; fi; sleep 2; done
sh tool/upload.sh backend --status >> "$log" 2>&1; ok "the connection breaks: the server goes on" "$result $(has 'goes on by itself') $(has "version: $(git rev-parse --short=12 HEAD)")" '1 yes yes'

run() { sh "$far/shop/releases/$(version)/deploy/$1.sh" "$2" "$3" > "$log" 2>&1; }
run backup nightly; ok "no other place for the backups: said" "$? $(has 'no other place')" '1 yes'
docker run -d --name far --network shop_front -e DISABLE_AUTHENTICATION=1 restic/rest-server:0.15.0 > /dev/null
printf 'RESTIC_REPOSITORY=rest:http://far:8000/shop\nRESTIC_PASSWORD=right\n' > "$far/shop/.backup.env"
run backup nightly; ok "nightly backup to another place" "$? $(has 'nightly is good')" '0 yes'
run check-backup; ok "it comes back from there and the product runs with it" "$? $(has 'the product runs with it')" '0 yes'
name=$(compose exec -T database sh -c 'ls /backups/*-nightly.dump' < /dev/null | tail -1)
compose exec -T database sh -c "head -c 3000 $name > /backups/cut.dump; cp ${name%.dump}.counts /backups/cut.counts" < /dev/null
run restore cut restore; ok "a cut backup is refused, the data stays" "$? $(has 'Nothing was changed') $(visit https://shop.localhost/api/health) $([ "$(data)" = "$full" ] && echo same)" '1 yes 200 same'
compose exec -T database psql -q -U postgres -d shop -c 'DELETE FROM auth_user' < /dev/null > /dev/null 2>&1
compose exec -T database rm -f "$name" < /dev/null
run restore latest restore; ok "deleted data come back from the other place" "$? $([ "$(data)" = "$full" ] && echo same) $(visit https://shop.localhost/api/health)" '0 same 200'
sed -i 's/right/wrong/' "$far/shop/.backup.env"; run backup nightly; ok "a wrong key is said" "$? $(has '12 = wrong key')" '1 yes'

sed -i 's/^DATABASE_PASSWORD=.*/DATABASE_PASSWORD=another one/' "$far/shop/.env"; good=$(git rev-parse HEAD); third=$(version)
echo 'raise RuntimeError("does not start")' >> backend/shop_api/wsgi.py; save 'F03 x'; broken "a new password and a failed trial: the old version goes on" 'does not work with the data'
ok "and it can still open new connections" "$(compose exec -T server python manage.py shell -c 'from django.db import connection; connection.ensure_connection(); print("open")' < /dev/null 2> /dev/null | tail -1)" open
echo '# password' >> backend/shop/admin.py; save 'FB-01 password'; upload; ok "a new password of the database needs only an upload" "$? $(visit https://shop.localhost/api/health)" '0 200'
docker rm -f shop-database-1 > /dev/null; compose up -d --wait database > /dev/null 2>&1; ok "a new container of the database finds the data" "$([ "$(data)" = "$full" ] && echo same)" same
sudo systemctl restart docker
for n in $(seq 40); do if [ "$(visit https://shop.localhost/api/health)" = 200 ]; then break; fi; sleep 2; done
ok "after a restart everything comes back by itself" "$(visit https://shop.localhost/api/health) $([ "$(data)" = "$full" ] && echo same)" '200 same'
ok "the last three images stay" "$(docker image ls --format '{{.Tag}}' shop | wc -l)" 3
ok "under 10 minutes" "$([ $(($(date +%s) - began)) -lt 600 ] && echo yes)" yes
exit $failed
