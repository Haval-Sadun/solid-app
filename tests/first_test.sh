#!/bin/sh
# guides/first.html, the frame of the first sketch: every button leads somewhere, nothing is cut off on a small phone: sh tests/first_test.sh [<another sketch>]   (needs Chrome or Edge)
plugin=$(cd "$(dirname "$0")/../plugins/solid" && pwd)
sketch=${1:-$plugin/guides/first.html}; sketch=$(cd "$(dirname "$sketch")" && pwd)/$(basename "$sketch")
work=$(mktemp -d); cd "$work" || exit 1
failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
. "$plugin/project/tool/browser.sh"
# Opens each screen by its address, as a click does, 360 wide, and names what is wrong.
cat > measure.html <<'M'
<script>
addEventListener('load', async () => {
  const wrong = new Set(), screens = [...document.querySelectorAll('section')], ids = screens.map(screen => screen.id);
  const links = [...document.querySelectorAll('a')], shown = () => screens.filter(screen => screen.offsetParent !== null).map(screen => screen.id).join();
  if (shown() !== ids[0]) wrong.add(`opened first: ${shown()}`);
  for (const link of links) if (!ids.includes((link.getAttribute('href') || '').slice(1))) wrong.add(`leads nowhere: ${link.textContent.trim()}`);
  for (const button of document.querySelectorAll('button')) wrong.add(`no link: ${button.textContent.trim()}`);
  const reached = new Set([ids[0]]); for (const id of reached) for (const link of document.getElementById(id)?.querySelectorAll('a') || []) reached.add(link.getAttribute('href').slice(1));
  for (const id of ids) if (!reached.has(id)) wrong.add(`never reached: ${id}`);
  for (const id of ids) {
    location.hash = id; await new Promise(done => setTimeout(done, 50));
    if (shown() !== id) wrong.add(`${id} shows: ${shown()}`);
    if (!document.getElementById(id).querySelector('a')) wrong.add(`no way out: ${id}`);
    if (document.documentElement.scrollWidth > innerWidth) wrong.add(`wider than the phone: ${id}`);
    for (const part of document.querySelectorAll(`#${CSS.escape(id)} *, .banner`)) {
      const box = part.getBoundingClientRect();
      if (box.right > innerWidth + 1 || box.left < -1 || part.scrollWidth > part.clientWidth + 1 && getComputedStyle(part).display !== 'inline' && !/INPUT|SELECT|OPTION/.test(part.tagName)) wrong.add(`cut off in ${id}: ${part.textContent.trim().slice(0, 30)}`);
      if (/^(A|INPUT|SELECT)$/.test(part.tagName) && box.height < 48) wrong.add(`too low to tap in ${id}: ${part.textContent.trim()}`);
    }
  }
  const list = document.createElement('pre');
  list.textContent = [...wrong].map(line => `\nWRONG ${line}`).join('') + `\nWIDTH ${innerWidth}\nMEASURED\n`; document.body.replaceChildren(list);
});
</script>
M
# A window is never narrower than about 500, so the page is put into a frame of 360.
wrong() { # <file>
  cat "$1" measure.html > page.html
  echo '<!doctype html><body><iframe src="page.html" style="width:360px;height:700px;border:0"></iframe><script>addEventListener("load", () => setTimeout(() => { const list = document.createElement("pre"); list.textContent = document.querySelector("iframe").contentDocument.body.textContent; document.body.replaceChildren(list); }, 1500))</script></html>' > outer.html
  root=$(folder); page_text "file:///${root#/}/outer.html" "$root/out.txt"
  grep -q '^WIDTH 360' out.txt && grep -q '^MEASURED' out.txt || echo 'not measured'
  sed -n 's/^WRONG //p' out.txt; }
ok 'every button leads to a screen, nothing is cut off at 360' "$(wrong "$sketch")" ''
ok 'at most 200 lines, 2 to 4 screens' "$([ "$(wc -l < "$sketch")" -le 200 ] && grep -c '<section id=' "$sketch" | grep -c '^[234]$')" 1
ok 'nothing from the internet, no script, no picture' "$(grep -ciE 'https?:|<script|<img|url\(|@import' "$sketch")" 0
ok 'only grey' "$(sed 's/href="#[^"]*"//g' "$sketch" | grep -oE '#[0-9a-fA-F]{3}([0-9a-fA-F]{3})?\b' | tr -d '#' | awk 'length($0) == 3 { same = substr($0, 1, 1) == substr($0, 2, 1) && substr($0, 2, 1) == substr($0, 3, 1) } length($0) == 6 { same = substr($0, 1, 2) == substr($0, 3, 2) && substr($0, 3, 2) == substr($0, 5, 2) } !same')" ''
if [ -n "$1" ]; then cd / && rm -rf "$work"; exit $failed; fi
ok 'says that it is a sketch' "$(grep -c 'class="banner">Sketch' "$sketch")" 1
plant() { sed "$1" "$sketch" > planted.html; if cmp -s planted.html "$sketch"; then echo 'nothing planted'; else wrong planted.html; fi; }
ok 'found: a button that leads nowhere' "$(plant 's/href="#goal"/href="#gaol"/' | grep -c 'leads nowhere: Change my goal')" 1
ok 'found: a screen nobody reaches' "$(plant 's/href="#goal"/href="#done"/')" 'never reached: goal'
ok 'found: a text that is cut off' "$(plant 's/<p>3 of 8 glasses/<p style="width:600px">3 of 8 glasses/' | grep -c 'today')" 2
cd / && rm -rf "$work"
exit $failed
