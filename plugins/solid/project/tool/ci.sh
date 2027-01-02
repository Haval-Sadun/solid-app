#!/bin/sh
# The same check at GitHub, on a clean computer. One yes of the owner, then:
# sh tool/ci.sh            writes .github/workflows/check.yml for the parts that are there (<part>/ci.yml says what each one needs)
# sh tool/ci.sh --same     is that file still what this script would write? Not there, or not ours → yes (tool/check.sh asks it)
# sh tool/ci.sh last       how the last run ended, in one or two lines; no answer within 10 seconds → nothing
# sh tool/ci.sh changed    only at GitHub: the parts that were changed since the last green run
cd "$(dirname "$0")/.." || exit 1
file=.github/workflows/check.yml; sign='# Made by tool/ci.sh'
ours() { head -1 "$file" 2>/dev/null | grep -q "^$sign"; }
parts() { for kit in */kit.sh; do if [ -f "$kit" ]; then echo "${kit%/kit.sh}"; fi; done; }
write() {
  cat <<E1
$sign: a change here is lost with the next /solid:update. Something of your own: a file of its own beside it.
name: check
on:
  push:
  pull_request:
  schedule:
    - cron: '0 5 * * 1' # once a week everything, with the test builds and a look for unsafe packages
  workflow_dispatch:
    inputs:
      part:
        description: Which part
        type: choice
        default: everything
        options: [everything$(parts | sed 's/^/, /' | tr -d '\n')]
permissions: # reads, and nothing else
  contents: read
  actions: read
concurrency: # a newer upload takes the place of the older one
  group: \${{ github.workflow }}-\${{ github.ref }}
  cancel-in-progress: true
defaults: { run: { shell: bash } }
jobs:
  rules:
    # The branches of the project itself are tested when they are uploaded; here only the ones from outside.
    if: github.event_name != 'pull_request' || github.event.pull_request.head.repo.full_name != github.repository
    runs-on: ubuntu-latest
    timeout-minutes: 10
    outputs: { parts: '\${{ steps.changed.outputs.parts }}' }
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with: { fetch-depth: 0, persist-credentials: false }
      - id: changed
        env: { GH_TOKEN: '\${{ github.token }}', PART: '\${{ inputs.part }}' }
        run: sh tool/ci.sh changed >> "\$GITHUB_OUTPUT"
      - run: sh tool/check.sh rules
      - if: \${{ !cancelled() }}
        run: sh tool/secrets.sh --history
E1
  for part in $(parts); do if [ -f "$part/ci.yml" ]; then tr -d '\r' < "$part/ci.yml" | sed "s/PART/$part/g"; fi; done
}
changed() {
  all=$(parts)
  if [ "$GITHUB_EVENT_NAME" = push ]; then # not "since the last upload": a run that was red or was stopped must not hide anything
    base=$(gh run list --workflow check.yml --branch "$GITHUB_REF_NAME" --event push --status success --limit 1 --json headSha --jq '.[0].headSha')
  elif [ -n "$PART" ] && [ "$PART" != everything ]; then echo "parts=,$PART,"; return; fi
  if [ -z "$base" ] || ! git merge-base --is-ancestor "$base" HEAD 2>/dev/null; then echo "parts=,$(echo "$all" | tr '\n' ',')"; return; fi
  list=,; others=$(echo "$all" | grep -vx solid | sed 's/.*/&\//' | tr '\n' '|'); others=${others%|}
  for part in $all; do
    (cd "$part" && sh kit.sh reads_plan > /dev/null); reads=$?
    if git -c core.quotePath=false diff --no-renames --name-only "$base" HEAD | awk -v part="$part/" -v others="^(${others:-/})" -v reads=$reads '
      index($0, part) == 1 { yes = 1 }
      $0 ~ others { next }
      /\.md$/ { if (reads == 2 || (reads != 1 && /^(PLAN\.md|plan\/)/)) yes = 1; next }
      { yes = 1 }
      END { exit !yes }'; then list="$list$part,"; fi
  done
  echo "parts=$list"
}
case $1 in
  '')
    if [ -f "$file" ] && ! ours; then echo "$file is the project's own and stays as it is. Nothing was written."; exit 1; fi
    mkdir -p .github/workflows && write > "$file.new" && mv "$file.new" "$file" && echo "$file: rules, $(parts | tr '\n' ' ')" ;;
  --same) if ours && [ "$(tr -d '\r' < "$file")" != "$(write)" ]; then echo "$file is not what the project needs now: sh tool/ci.sh writes it anew"; exit 1; fi ;;
  changed) changed ;;
  last)
    if ! ours; then exit 0; fi
    answer=$(mktemp); trap 'rm -f "$answer"' EXIT
    ask() { gh "$@" > "$answer" 2>/dev/null & asked=$!; for second in 1 2 3 4 5 6 7 8 9 10; do if ! kill -0 $asked 2>/dev/null; then tr -d '\r' < "$answer"; return; fi; sleep 1; done; kill $asked 2>/dev/null; }
    run=$(ask run list --workflow check.yml --event push --branch "$(git branch --show-current)" --limit 1 --json databaseId,status,conclusion,headSha,url --jq '.[0] | [.databaseId, .status, .conclusion // "", .headSha[0:7], .url] | join("|")')
    case $run in
      '') ;;
      *'|success|'*) echo "GitHub: green for $(echo "$run" | cut -d'|' -f4)" ;;
      *'|completed|'*) echo "GitHub: RED for $(echo "$run" | cut -d'|' -f4): $(ask run view "${run%%|*}" --json jobs --jq '[.jobs[] | select(.conclusion == "failure") | .name + ": " + ([.steps[] | select(.conclusion == "failure") | .name] | join(", "))] | join("; ")') $(echo "$run" | cut -d'|' -f5)" ;;
      *) echo "GitHub: still testing $(echo "$run" | cut -d'|' -f4)" ;;
    esac ;;
  *) echo 'sh tool/ci.sh [--same | last | changed]'; exit 64 ;;
esac
