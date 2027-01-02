#!/bin/sh
# On the owner's computer: packs the server part and leads the upload by SSH. Started by kit.sh for tool/upload.sh. Kit file, replaced by updates.
# The address stands in deploy/server: one line "user@address folder". No passwords, here or there.
cd "$(dirname "$0")/.." || exit 1
if [ ! -f deploy/server ]; then echo "No server yet (deploy/server): kits/django/server.md of the plugin leads through the first time"; exit 1; fi
read -r server place <<END
$(grep -v '^#' deploy/server | tr -d '\r' | head -1)
END
case "$server $place" in -* | *[!A-Za-z0-9@.:_\ /-]* | *' ') echo 'deploy/server: one line "user@address folder"'; exit 1 ;; esac
# An unknown or changed server is refused, and nobody is asked for a password: the key lies in the owner's ssh-agent
. ../tool/ssh.sh
# Names and addresses of people are not for the AI; the database puts whole rows behind "DETAIL"
hide() { sed 's/[A-Za-z0-9._%+-]*@[A-Za-z0-9.-]*[A-Za-z0-9]/<email>/g; s/DETAIL: .*/DETAIL: <hidden>/; s/Failing row contains.*/<hidden>/; s/\(Key ([^)]*)=\)(.*/\1<hidden>/'; }
there='$(cat current)' # the version that runs, asked in the folder there
follow() { # until the line "exit …"; a broken connection doesn't stop the server
  seen=0; lost=0
  while :; do
    if text=$(far "tail -n +$((seen + 1)) $place/last.log"); then
      lost=0
      if [ -n "$text" ]; then echo "$text" | grep -v '^exit [0-9]*$' | hide; seen=$((seen + $(echo "$text" | wc -l))); fi
      code=$(echo "$text" | sed -n 's/^exit \([0-9]*\)$/\1/p'); if [ -n "$code" ]; then return "$code"; fi
    else
      lost=$((lost + 1)); if [ $lost = 10 ]; then echo "The connection is gone. The server goes on by itself; how it ended: sh tool/upload.sh <part> --status"; return 9; fi
    fi
    sleep 3
  done
}
start() { far "cd $place && : > last.log && { nohup setsid sh -c 'sh releases/$1/deploy/release.sh $2 > last.log 2>&1; echo exit \$? >> last.log' > /dev/null 2>&1 < /dev/null & sleep 1; }" && follow; }
case $1 in
  package) # only what is saved in git arrives: no .env, no data, no half-finished piece
    git -c core.autocrlf=false -c core.eol=lf archive --format=tar HEAD . > "$PACKAGE/code.tar" || exit 1
    if tar -tf "$PACKAGE/code.tar" | sed 's|^\./||' | grep -qE '^\.(env$|database)|\.dump$|sqlite3$'; then echo "Secrets or data are in git"; exit 1; fi
    if git grep -nE 'models\.(File|Image)Field\(' -- '*.py' ':(exclude)*/migrations/*'; then echo "Uploaded files have no place on this server yet, and no backup: a piece of its own before this goes online (/solid:change)."; exit 1; fi
    if [ -n "$SINCE" ] && ! git diff --name-only "$SINCE" HEAD -- . | grep -q '/migrations/'; then echo "The database stays as it is: visitors notice nothing."
    else echo "The database changes: for about a minute visitors see a friendly page."; fi
    # What is online or on people's phones was made for the server of its day: does it still work with this one?
    python=.venv/bin/python; if [ -d .venv/Scripts ]; then python=.venv/Scripts/python.exe; fi
    for part in $(git tag --merged HEAD --list '*-v[0-9]*' | grep -v 'back$' | sed 's/-v[0-9.]*$//' | sort -u); do
      tag=$(git tag --merged HEAD --list "$part-v[0-9]*" --sort=-v:refname | grep -v 'back$' | head -1); then=$(mktemp -d)
      if git archive --format=tar "$tag" . 2> /dev/null | tar -xf - -C "$then" 2> /dev/null && [ -f "$then/manage.py" ]; then
        gone=$($python deploy/calls.py "$then" 2> /dev/null) || echo "Could not compare the calls with those of $tag: compare them by hand"
        if [ -n "$gone" ]; then echo "BREAKS what people have since $tag:"; echo "$gone"; fi
      fi; rm -rf "$then"
    done ;;
  publish)
    far "test -f $place/.env" || { echo "The server can't be reached, or $place/.env is missing there"; exit 1; }
    far "umask 022; cd $place && mkdir -p releases && rm -rf releases/.new && mkdir releases/.new && tar -xf - -C releases/.new && { rm -rf releases/$COMMIT.old; [ ! -d releases/$COMMIT ] || mv releases/$COMMIT releases/$COMMIT.old; mv releases/.new releases/$COMMIT; rm -rf releases/$COMMIT.old; }" < "$PACKAGE/code.tar" || { echo "The files did not arrive. Nothing was changed."; exit 1; }
    start "$COMMIT" "$COMMIT" ;;
  look) # from here, like a visitor
    address=$(far "sed -n 's/^ALLOWED_HOSTS=//p' $place/.env | cut -d, -f1" | tr -d '\r ')
    for _ in 1 2 3 4 5 6; do # one lost answer says nothing
      if [ "$(curl -sS -m 20 "https://$address/api/health" | tr -d ' ')" = '{"status":"ok"}' ]; then echo "https://$address answers"; exit 0; fi; sleep 5
    done
    echo "https://$address does not answer from here"; exit 1 ;;
  back) start "$there" "--back $2" ;;
  status) far "cd $place && sh releases/$there/deploy/release.sh --status" | hide ;;
esac
