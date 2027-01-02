#!/bin/sh
# Brings a saved version to the people who use it. Nothing goes out without the owner's clear yes, each time.
# sh tool/upload.sh <part> [<part> …]               makes the package and shows what would go online; changes nothing there
# sh tool/upload.sh <part> [<part> …] --yes <code>  after the yes: exactly this package goes online, is looked at, and the old version comes back if it is broken
# sh tool/upload.sh <part> --status | --back        how it stands | the version before
cd "$(dirname "$0")/.." || exit 1
parts=; yes=; wish=show; extra=
while [ $# -gt 0 ]; do
  case $1 in
    --yes) yes=$2; wish=publish; shift ;;
    --status) wish=status ;;
    --back) wish=back; extra=$2; if [ $# -gt 1 ]; then shift; fi ;;
    -*) echo "Not known: $1"; exit 64 ;;
    *) if [ ! -f "$1/kit.sh" ]; then echo "There is no part \"$1\" here"; exit 1; fi; parts="$parts $1" ;;
  esac
  if [ $# -gt 0 ]; then shift; fi
done
if [ -z "$parts" ]; then sed -n '3,5s/^# //p' "$0"; exit 64; fi
can() { grep -qE "^  ([a-z]+ \| )*$2( \| [a-z]+)*\)" "$1/kit.sh"; }
for part in $parts; do if ! can "$part" publish; then echo "$part: this kit can't bring it online by itself. How it goes stands in go-live.md of the kit, or in docs/own.md."; exit 1; fi; done
# The server first: the old website and the old app must still work with it. Then the website, then the apps.
rank() { case $(sed -n 's/^# kit=\([a-z]*\).*/\1/p' "$1/kit.sh") in django | own) echo 1 ;; web) echo 2 ;; *) echo 3 ;; esac; }
parts=$(for part in $parts; do echo "$(rank "$part") $part"; done | sort | cut -d' ' -f2)
COMMIT=$(git rev-parse --short=12 HEAD); export COMMIT
kit() ( PACKAGE=$PWD/build/package/$1; export PACKAGE; cd "$1" && shift && sh kit.sh "$@" )
tags() { git tag --merged HEAD --list "$1-v[0-9]*" --sort=-v:refname | grep -v 'back$'; } # <part>-v1.2.0-back = it was taken back
last() { tags "$1" | while read -r tag; do if ! git rev-parse -q --verify "refs/tags/$tag-back" > /dev/null; then echo "$tag"; break; fi; done; }
note() { # one line per part in PLAN.md section 8
  if [ ! -f PLAN.md ]; then return; fi
  awk -v part="$1" -v line="- \`$1\` online: $2, $(date +%Y-%m-%d)" '
    /^## / { if (on && !done) { print line; print ""; done = 1 } on = /Run & publish/ }
    on && index($0, "- `" part "` online:") == 1 { if (!done) print line; done = 1; next }
    { print } END { if (on && !done) print line }' PLAN.md > build/plan.new && cat build/plan.new > PLAN.md; rm -f build/plan.new; }

if [ $wish = status ]; then for part in $parts; do echo "== $part, newest here: $(last "$part")"; kit "$part" status; done; exit; fi
if [ $wish = back ]; then
  if [ "$(echo "$parts" | wc -l)" -gt 1 ]; then echo "One part at a time"; exit 64; fi
  kit "$parts" back $extra; result=$?
  if [ $result = 0 ]; then
    newest=$(tags "$parts" | head -1) # back a second time = forward again, where a kit can do that
    if [ -n "$newest" ] && ! git tag -d "$newest-back" > /dev/null 2>&1; then git tag "$newest-back" "$newest^{commit}"; fi
    online=$(last "$parts"); note "$parts" "${online:-the version before $newest}, brought back"
  fi
  exit $result
fi

if [ -n "$(git status --porcelain)" ]; then echo "Not everything is saved in git: only saved pieces go online."; exit 1; fi
sh tool/job.sh over > /dev/null 2>&1 # closes the slip of a piece that is saved; a clean folder and no new commit = put aside
if [ -f build/job.txt ] && [ "$(head -1 build/job.txt | cut -d'|' -f4)" != "$(git rev-parse HEAD)" ]; then echo "A piece is still open: finish it first."; exit 1; fi
sh tool/secrets.sh --history || exit 1

# The security look: before the first time, and when a risky row was finished since. Its result stands in PLAN.md with the commit it looked at.
looked=$(cat PLAN.md plan/*.md 2> /dev/null | sed -n 's/.*Security look: PASS[^0-9a-f]*\([0-9a-f]\{7,40\}\).*/\1/p' | tail -1)
if [ -z "$looked" ] || ! git merge-base --is-ancestor "$looked" HEAD 2> /dev/null; then echo 'First the security look (guides/security.md of the plugin). Its result goes into section 9 of PLAN.md: "Security look: PASS <commit>"'; exit 1; fi
if git diff "$looked" HEAD -- PLAN.md plan | grep '^+|' | grep '(risky)' | grep -qE '\| *(done|fixed|saved) *\|'; then echo "A risky piece was finished since the last security look: look again first (guides/security.md of the plugin)."; exit 1; fi

# Green for exactly this commit: GitHub says so, or everything is checked here
green() {
  if [ -f .github/workflows/check.yml ] && [ -n "$(git remote)" ] && command -v gh > /dev/null; then
    answer=$(GH_PROMPT_DISABLED=1 gh run list --workflow check.yml --event push --commit "$(git rev-parse HEAD)" --limit 1 --json status,conclusion --jq '.[0] | (.status // "none") + "|" + (.conclusion // "")' 2> /dev/null) || answer=gone
    case $answer in
      'completed|success') echo "GitHub: green for $COMMIT"; return ;;
      'completed|'*) echo "GitHub: RED for $COMMIT. Nothing goes online."; return 1 ;;
      'none|'*) echo "GitHub has not tested $COMMIT: push it first."; return 1 ;;
      gone) echo "GitHub can't be reached: everything is checked here." ;;
      *) echo "GitHub is still testing $COMMIT: wait for it."; return 1 ;;
    esac
  fi
  sh tool/check.sh
}
green || exit 1

sum() { (cd build/package && for part in $parts; do find "$part" -type f | LC_ALL=C sort | while read -r file; do echo "$file $(git hash-object --no-filters "$file")"; done; done | git hash-object --stdin | cut -c1-10); }
number() { # the app's own number, else the next one: a new feature → 1.2.0, only repairs → 1.1.1
  own=; if can "$1" number; then own=$(kit "$1" number); fi; before=$(tags "$1" | head -1); before=${before##*-v}
  if [ -n "$own" ]; then echo "$own"; return; fi
  if [ -z "$before" ]; then echo 1.0.0; return; fi
  if git log --format=%s "$1-v$before..HEAD" -- "$1" | grep -qvE '^(FB-|TIDY)'; then echo "$before" | awk -F. '{ print $1 "." $2 + 1 ".0" }'; else echo "$before" | awk -F. '{ print $1 "." $2 "." $3 + 1 }'; fi
}
if [ $wish = show ]; then
  rm -rf build/package; list=
  for part in $parts; do
    SINCE=$(last "$part"); export SINCE; VERSION=$(number "$part"); export VERSION
    if git rev-parse -q --verify "refs/tags/$part-v$VERSION" > /dev/null && [ "$(git rev-parse "$part-v$VERSION^{commit}")" != "$(git rev-parse HEAD)" ]; then
      if can "$part" raise && kit "$part" raise; then echo "$part: the number $VERSION was used already. A higher one is written now: save it in git, then start again."; else echo "$part: the number $VERSION was used already for something else (git tag $part-v$VERSION)"; fi; exit 1
    fi
    mkdir -p "build/package/$part"
    echo "== $part: $VERSION${SINCE:+, online now: $SINCE}"
    if [ -n "$SINCE" ]; then git log --format='   %s' "$SINCE..HEAD" -- "$part" | head -30; else echo "   for the first time"; fi
    kit "$part" package || { echo "$part: the package could not be made"; rm -rf build/package; exit 1; }
    list="$list$part $VERSION
"
  done
  printf '%s' "$list" > build/package.txt; echo "commit $COMMIT" >> build/package.txt
  echo
  echo "Nothing is online yet. Only after the owner's clear yes to this list: sh tool/upload.sh $(echo $parts) --yes $(sum)"
  exit 0
fi

if [ ! -d build/package ] || [ "$(tail -1 build/package.txt 2> /dev/null)" != "commit $COMMIT" ] || [ -z "$yes" ] || [ "$yes" != "$(sum)" ]; then echo "This is not what was shown. First: sh tool/upload.sh $(echo $parts)"; exit 1; fi
for part in $parts; do
  VERSION=$(awk -v part="$part" '$1 == part { print $2 }' build/package.txt); SINCE=$(last "$part"); export VERSION SINCE
  if [ -z "$VERSION" ]; then echo "$part was not shown"; exit 1; fi
  kit "$part" publish; result=$?
  if [ $result = 0 ] || [ $result = 8 ]; then # 8 = in the owner's hands now, there is nothing to look at yet
    if [ $result = 8 ] || kit "$part" look; then
      if ! git rev-parse -q --verify "refs/tags/$part-v$VERSION" > /dev/null; then git tag -a "$part-v$VERSION" -m "$part $VERSION online, package $yes"; fi
      if [ $result = 8 ]; then note "$part" "v$VERSION ($COMMIT), handed to the owner"; echo "$part: v$VERSION IS IN THE OWNER'S HANDS"; else note "$part" "v$VERSION ($COMMIT)"; echo "$part: v$VERSION IS ONLINE"; fi; continue
    fi
    echo "$part: it does not work as it should. The version before comes back."
    kit "$part" back auto || echo "$part: IT DID NOT COME BACK BY ITSELF: the owner decides now."
  elif [ $result = 7 ]; then echo "$part: it is online, but something is wrong, and people may have entered something already. ASK THE OWNER: repair it, or go back and lose that (--back lose)."
  elif [ $result = 9 ]; then echo "$part: nobody knows yet how it ended: --status tells it"
  else echo "$part: NOT ONLINE, the version before stays."; fi
  rest=$(echo "$parts" | awk -v part="$part" 'after; $0 == part { after = 1 }'); if [ -n "$rest" ]; then echo "Not started: $(echo $rest)"; fi
  exit 1
done
rm -rf build/package build/package.txt
echo "PLAN.md section 8 has the note; save it in git."
