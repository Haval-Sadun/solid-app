#!/bin/sh
# The instructions stay short enough to be followed: sh tests/text_test.sh
# Too long? A new rule replaces an old one or becomes a check (kits/README.md); these numbers only ever go down.
plugin=$(cd "$(dirname "$0")/../plugins/solid" && pwd)
work=$(mktemp -d); failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
length() { cat "$@" | LC_ALL=C tr -d '\r\200-\277' | wc -c | tr -d ' '; } # characters, not bytes, on every system
long() { # <folder of the plugin>: everything that is over its limit
  for file in "$1"/skills/*/SKILL.md; do if [ "$(length "$file")" -gt 10000 ]; then echo "${file#"$1"/} $(length "$file")"; fi; done
  for file in "$1"/guides/*.md; do if [ "$(length "$file")" -gt 7500 ]; then echo "${file#"$1"/} $(length "$file")"; fi; done
  # What Claude reads before it starts a normal piece: the build skill, the rules of the project, the technology. As long as on 2027-01-02.
  while read -r kit rules most; do
    sum=$(length "$1/skills/build/SKILL.md" "$1/$rules" "$1/kits/$kit/$kit.md"); if [ "$sum" -gt "$most" ]; then echo "start of a $kit piece $sum, at most $most"; fi
  done <<END
web project/docs/solid.md 19507
flutter project/docs/solid.md 20647
maui project/docs/solid.md 21363
django project/docs/solid.md 18797
own kits/own/rules.md 13437
END
}
# After "type /clear" the owner hears one command, always the same.
endings() { # <folder of the plugin>
  grep -rnE '[Tt]ype `/clear`' "$1/skills" "$1/guides" | awk '{ text = $0; sub(/.*ype `\/clear`/, "", text); other = text; gsub(/\/solid:go/, "", other); if (text !~ /\/solid:go/ || other ~ /\/solid:/) print $0 }' | sed "s|^$1/||" | cut -c1-120; }
ok 'every ending names /solid:go' "$(endings "$plugin")" ''
ok 'and there are some' "$(grep -rlE '[Tt]ype `/clear`.*/solid:go' "$plugin/skills" "$plugin/guides" | wc -l | tr -d ' ')" 8
ok 'go is short' "$([ -s "$plugin/skills/go/SKILL.md" ] && [ "$(length "$plugin/skills/go/SKILL.md")" -le 2500 ] && echo yes)" yes
ok 'nobody judges their own work: the builder starts no reviewer' "$(grep -ciE 'solid:reviewer|step 7|REVIEW:' "$plugin/agents/builder.md")" 0
ok 'the customer can change no file' "$(grep '^tools:' "$plugin/agents/customer.md" | grep -cE 'Write|Edit')" 0
ok 'the doctor can change no file' "$(grep '^tools:' "$plugin/agents/doctor.md" | grep -cE 'Write|Edit')" 0
letters() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "x" }'; }
ok 'nothing is too long' "$(long "$plugin")" ''
ok 'every technology has a limit' "$(for kit in "$plugin"/kits/*/; do kit=$(basename "$kit"); grep -cE "^$kit [a-z/.]+ [0-9]+\$" "$0"; done | sort -u)" 1
ok 'an umlaut is one character' "$(printf 'Übung – ß' > "$work/x"; length "$work/x")" 9
# The test itself: each limit with one character too many
fresh() { # only what the start of a piece needs
  rm -rf "$work/p"; mkdir -p "$work/p/skills" "$work/p/guides" "$work/p/project/docs"; cp -R "$plugin/skills/build" "$work/p/skills/"; cp "$plugin/project/docs/solid.md" "$work/p/project/docs/"
  for kit in web flutter maui django own; do mkdir -p "$work/p/kits/$kit"; cp "$plugin/kits/$kit/$kit.md" "$work/p/kits/$kit/"; done; cp "$plugin/kits/own/rules.md" "$work/p/kits/own/"; }
fresh; echo short > "$work/p/guides/short.md"
mkdir "$work/p/skills/big"; letters 10000 > "$work/p/skills/big/SKILL.md"; ok 'a skill with 10,000' "$(long "$work/p")" ''
letters 10001 > "$work/p/skills/big/SKILL.md"; ok 'a skill with 10,001 is found' "$(long "$work/p")" 'skills/big/SKILL.md 10001'
rm -r "$work/p/skills/big"; letters 7500 > "$work/p/guides/big.md"; ok 'a guide with 7,500' "$(long "$work/p")" ''
letters 7501 > "$work/p/guides/big.md"; ok 'a guide with 7,501 is found' "$(long "$work/p")" 'guides/big.md 7501'
rm "$work/p/guides/big.md"
echo 'Now type `/clear`. Then type `/solid:go`.' > "$work/p/guides/end.md"; ok 'an ending with /solid:go' "$(endings "$work/p")" ''
echo 'Now type `/clear`. Then type `/solid:plan`.' > "$work/p/guides/end.md"; ok 'one with another step is found' "$(endings "$work/p" | cut -d: -f1)" guides/end.md
echo 'Now type `/clear`. Then type `/solid:go` or `/solid:fix`.' > "$work/p/guides/end.md"; ok 'one with two steps too' "$(endings "$work/p" | cut -d: -f1)" guides/end.md
echo 'Type `/clear` before you go on.' > "$work/p/guides/end.md"; ok 'and one without any' "$(endings "$work/p" | cut -d: -f1)" guides/end.md; rm "$work/p/guides/end.md"
for name in web flutter maui django own; do
  most=$(sed -n "s/^$name [a-z/.]* \([0-9]*\)\$/\1/p" "$0"); rules=$(sed -n "s/^$name \([a-z/.]*\) [0-9]*\$/\1/p" "$0")
  rest=$((most - $(length "$work/p/skills/build/SKILL.md" "$work/p/$rules"))); letters $rest > "$work/p/kits/$name/$name.md"; before=$(long "$work/p" | grep -c "a $name piece")
  letters $((rest + 1)) > "$work/p/kits/$name/$name.md"; found=$(long "$work/p" | grep "a $name piece"); cp "$plugin/kits/$name/$name.md" "$work/p/kits/$name/"
  ok "the start of a $name piece, one too many is found" "$before $found" "0 start of a $name piece $((most + 1)), at most $most"
done
rm -rf "$work"
exit $failed
