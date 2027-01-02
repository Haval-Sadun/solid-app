#!/bin/sh
# Brings the finished pages online and looks whether they arrived. Started by kit.sh for tool/upload.sh. Kit file, replaced by updates.
# The place stands in deploy/place, one line, no passwords:   ssh user@address /path/to/the/web/folder   or   cloudflare <name>
cd "$(dirname "$0")/.." || exit 1
if [ ! -f deploy/place ]; then echo "No place yet (deploy/place): go-live.md of the web kit, step 4, says how"; exit 1; fi
read -r way server place <<END
$(grep -v '^#' deploy/place | tr -d '\r' | head -1)
END
kept=../build/online/web # the last three finished folders
case "$way $server $place" in
  'ssh '*' /'*) case "$server$place" in -* | *[!A-Za-z0-9@.:_/-]* | */) echo 'deploy/place: only letters, digits and . _ - / in address and folder, no / at the end'; exit 1 ;; esac ;;
  'cloudflare '?*) case "$server" in *[!a-z0-9-]*) echo 'deploy/place: the name at Cloudflare has only small letters, digits and -'; exit 1 ;; esac ;;
  ftp*) echo 'FTP sends the password openly: ask the host for SSH'; exit 1 ;;
  *) echo 'deploy/place: "ssh user@address /path/to/the/web/folder" or "cloudflare name"'; exit 1 ;;
esac
. ../tool/ssh.sh
sums() { find . -type f -exec cksum {} + | LC_ALL=C sort -k 3; }
cloudflare() { # cloudflare <folder>: the address is connected by it too
  domain=$(address | sed 's|^[a-z]*://||; s|/.*||')
  printf '{ "name": "%s", "compatibility_date": "2026-12-01", "routes": [{ "pattern": "'"$domain"'", "custom_domain": true }], "assets": { "directory": "%s", "not_found_handling": "404-page" } }\n' "$server" "$(cd "$1" && { pwd -W 2> /dev/null || pwd; })" > ../build/wrangler.json
  npx --yes wrangler@4.177.0 deploy --config ../build/wrangler.json
}
address() { sed -n "s/.*url: '\(http[^']*\)'.*/\1/p" app/utils/site.ts; }
case $1 in
  package)
    if grep -rn PLACEHOLDER app public 2> /dev/null; then echo "These are still placeholders"; exit 1; fi
    # The pages that were checked, if they are still there; else made now from the same files
    STATE=$(part=$(basename "$PWD"); cd .. && . tool/state.sh && state "$part"); export STATE; sh kit.sh pages || exit 1
    cp -R .output/public "$PACKAGE/site" || exit 1
    echo "$VERSION $COMMIT" > "$PACKAGE/site/version.txt" # so that an old copy in between is noticed
    for file in index.html 404.html; do if [ ! -f "$PACKAGE/site/$file" ]; then echo "$file is missing"; exit 1; fi; done
    echo "For $(address): $(find "$PACKAGE/site" -name '*.html' | wc -l | tr -d ' ') pages. No break for visitors." ;;
  publish)
    if [ "$way" = cloudflare ]; then cloudflare "$PACKAGE/site" || exit 1
    else # into a folder of its own, compared, then switched over in one step
      far "if [ -e $place ] && [ ! -L $place ]; then echo 'There is a real folder at $place. Rename it once yourself (the old website stays in it), then try again'; exit 1; fi; rm -rf $place.releases/.new && mkdir -p $place.releases/.new" || exit 1
      (cd "$PACKAGE/site" && tar -cf - .) | far "tar -xf - -C $place.releases/.new"
      if [ "$(far "cd $place.releases/.new && find . -type f -exec cksum {} + | LC_ALL=C sort -k 3")" != "$(cd "$PACKAGE/site" && sums)" ]; then echo "Not everything arrived. Nothing was changed."; exit 1; fi
      new=v$VERSION.$(date +%s)
      far "cd $place.releases && chmod -R a+rX .new && mv .new $new && { cp before before.old 2> /dev/null; readlink $place > before; touch $new; rm -f next; ln -s $place.releases/$new next && { mv -T next $place 2> /dev/null || mv -h next $place; }; } && ls -t | grep '^v' | tail -n +4 | while read -r old; do rm -rf \"\$old\"; done" || exit 1
    fi
    mkdir -p "$kept" && rm -rf "$kept/v$VERSION" && cp -R "$PACKAGE/site" "$kept/v$VERSION"
    (cd "$kept" && ls -t | tail -n +4 | while read -r old; do rm -rf "$old"; done) ;;
  look) if [ -z "$SINCE" ]; then LOOK_ROUNDS=${LOOK_ROUNDS:-120}; export LOOK_ROUNDS; fi # the first time a provider needs some minutes for the certificate
    node deploy/look.mjs "$(address)" "$kept/v$VERSION" ;;
  back)
    # after a failed upload (auto) the broken version is forgotten, so that --back never brings it
    if [ "$way" = ssh ]; then far "before=\$(cat $place.releases/before 2> /dev/null); [ -n \"\$before\" ] && [ -d \"\$before\" ] || { echo 'There is no version before'; exit 1; }; cd $place.releases && readlink $place > before.new && touch \"\$before\" && rm -f next && ln -s \"\$before\" next && { mv -T next $place 2> /dev/null || mv -h next $place; } && mv before.new before && { if [ '$2' = auto ]; then rm -rf \"\$(cat before)\" before; mv before.old before 2> /dev/null; fi; true; } && echo \"Online again: \${before##*/}\""
    else
      old=$(ls -t "$kept" | sed -n 2p); if [ -z "$old" ]; then echo "No finished folder of the version before is on this computer. The old one can be switched on at Cloudflare: Workers, $server, Deployments"; exit 1; fi
      cloudflare "$kept/$old" && { if [ "$2" = auto ]; then rm -rf "$kept/$(ls -t "$kept" | head -1)"; fi; touch "$kept/$old"; } && echo "Online again: $old"
    fi ;;
  status) curl -fsS -m 20 "$(address)/version.txt?$(date +%s)" ;;
esac
