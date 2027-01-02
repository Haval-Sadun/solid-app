#!/bin/sh
# tool/photo.sh: what it measures in a drawing, each rule with a planted mistake: sh tests/drawing_test.sh   (needs Chrome or Edge)
project=$(cd "$(dirname "$0")/../plugins/solid/project" && pwd)
work=$(mktemp -d); cd "$work" || exit 1
mkdir tool design build; cp "$project"/tool/* tool/; cp -R "$project/design/." design/
failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
# The drawing itself
cat > design/preview.html <<'D'
<link rel="stylesheet" href="base.css"><div class="phone" id="s01_light" style="background:#fff">
<p style="color:#aaa">grey</p><p style="color:#767676">enough</p><p style="color:#777">toolittle</p><button style="height:30px;background:#1565c0;color:#fff">small</button><button style="height:48px;background:#1565c0;color:#fff">right one</button>
<div style="width:80px;overflow:hidden;white-space:nowrap">cutoff cutoff cutoff</div><div style="width:80px;overflow:hidden;white-space:nowrap;text-overflow:ellipsis">dotted dotted dotted</div>
<div style="position:relative;height:60px"><div style="position:absolute;inset:0;background:#000"></div><span style="position:absolute;color:#fff">whiteonblack</span></div><div style="background:linear-gradient(#000,#fff);color:#fff">gradient</div><button disabled style="height:48px;color:#ccc;background:#ddd">off for now</button></div>
D
sh tool/photo.sh preview > build/out.txt 2>&1
for word in grey toolittle small cutoff; do ok "drawing, found: $word" "$(grep -c "\"$word.*\" is " build/out.txt)" 1; done
ok 'drawing: what cannot be judged is said' "$(grep -c 'not judged.*"gradient"' build/out.txt) $(grep -c gradient build/out.txt)" '1 1'
for word in enough right dotted whiteonblack off; do ok "drawing, quiet: $word" "$(grep -c "\"$word" build/out.txt)" 0; done
# The measured rules of guides/look.md: each with a planted mistake, and a drawing that keeps them all
look() { echo "<link rel=\"stylesheet\" href=\"base.css\"><style>.phone{--primary:#1565c0;background:#fff;font-size:16px} .phone button{height:48px;padding:0 16px;border:0;font-size:16px} .main{background:var(--primary);color:#fff}</style><div class=\"phone\" id=\"s01_light\">$1</div>" > design/preview.html; sh tool/photo.sh preview 2>&1 | tail -n +2 > build/out.txt; }
good='<p style="margin:16px auto;padding:2px 8px;width:81%">Glasses today</p><h2 style="font-size:24px;margin:8px">Six</h2><button class="main">Drink a glass</button><button class="main">Drink a glass</button><button class="main" role="tab" aria-selected="true">Today</button><button>Undo it</button>'
look "$good"; ok 'look, all rules kept: quiet' "$(cat build/out.txt)" ''
look "$good<p style=\"margin:13px 16px;font-size:16px\">x</p>"; ok 'look, found: a space off the grid' "$(grep -c 'grid of 8: 13 ' build/out.txt)" 1
look "$good<p style=\"margin:20px 16px;font-size:16px\">x</p>"; ok 'look, found: 20 is off the grid too' "$(grep -c 'grid of 8: 20 ' build/out.txt)" 1
look "$good<p style=\"margin:16px;padding:4px 12px;font-size:16px\">x</p>"; ok 'look, quiet: 4 and 12 in small parts' "$(cat build/out.txt)" ''
look "$good<p style=\"font-size:15px;margin:8px\">x</p>"; ok 'look, found: two sizes alike' "$(grep -c 'tell apart: 15 and 16' build/out.txt)" 1
look "$good$(for size in 12 14 18 20 28 32; do echo "<p style=\"font-size:${size}px;margin:8px\">x</p>"; done)"; ok 'look, found: too many sizes' "$(grep -c '^8 text sizes on the phone' build/out.txt)" 1
look "$good</div><div class=\"phone large\"><p style=\"font-size:17px;margin:8px\">x</p>"; ok 'look, quiet: the sizes of a page with large text' "$(cat build/out.txt)" ''
look "$good<i class=\"icon\">home</i>"; ok 'look, found: an icon name the font does not know' "$(grep -c '"home" is no icon' build/out.txt) $(wc -l < build/out.txt | tr -d ' ')" '1 1'
look "$good<i class=\"icon\">home_baseline</i>"; ok 'look, quiet: a real icon' "$(cat build/out.txt)" ''
field() { look "$good<input placeholder=\"Name\" style=\"display:block;height:48px;margin:8px;font-size:16px;$1\">"; }
field 'background:#fff;border:1px solid #d9d3c8'; ok 'look, found: the edge of a field is faint' "$(grep -c 'the field "Name" has an edge.*contrast 1.4' build/out.txt) $(wc -l < build/out.txt | tr -d ' ')" '1 1'
field 'background:#fff;border:1px solid #767676'; ok 'look, quiet: a clear edge' "$(cat build/out.txt)" ''
field 'background:#fff;border:0;border-bottom:1px solid #767676'; ok 'look, quiet: a field with a line below' "$(cat build/out.txt)" ''
look "$good<div style=\"margin:8px;border:1px solid #767676\"><input placeholder=\"Name\" style=\"height:48px;border:0;background:none;font-size:16px\"></div>"; ok 'look, quiet: the edge is around the field' "$(cat build/out.txt)" ''
field 'background:#fff;border:1px solid #767676;color:#aaa" value="Anna'; ok 'look, found: a faint word in a field' "$(grep -c '"Anna" in a field is hard to read: contrast 2.3' build/out.txt) $(wc -l < build/out.txt | tr -d ' ')" '1 1'
look "$good<button aria-label=\"x\" style=\"width:30px;padding:0\">x</button>"; ok 'look, found: too narrow to tap' "$(grep -c '"x" is only 30 wide to tap' build/out.txt)" 1
look "$good<div style=\"opacity:.5;background:#000;margin:8px\"><p style=\"color:#fff;margin:8px\">half</p></div>"; ok 'look, found: white on black, but half see-through' "$(grep -c '"half" is hard to read: contrast 3.9.*#ffffff on #808080' build/out.txt)" 1
pair() { look "$good<div style=\"margin:8px\"><button aria-pressed=\"true\" style=\"$1\">$2One of it</button><button aria-pressed=\"false\" style=\"background:#fff\">Two of it</button></div>"; }
pair 'background:#dce9fb' ''; ok 'look, found: the chosen one differs only by a soft colour' "$(grep -c '"One of it" is chosen, but looks almost like "Two of it": contrast 1.2' build/out.txt)" 1
pair 'background:#1565c0;color:#fff' ''; ok 'look, quiet: chosen with a strong colour' "$(cat build/out.txt)" ''
pair 'background:#dce9fb' '<i class="icon">check_baseline</i>'; ok 'look, quiet: chosen with a tick' "$(cat build/out.txt)" ''
look "$good<button class=\"main\">Share it</button>"; ok 'look, found: two main buttons' "$(grep -c '2 main buttons ("Drink a glass", "Share it")' build/out.txt)" 1
look "$good<div style=\"position:absolute;inset:0;background:#0008\"></div><div style=\"position:absolute;top:200px;left:16px;background:#fff\"><button class=\"main\">Delete it</button></div>"; ok 'look, quiet: a dialog above the main button' "$(grep -c 'main buttons' build/out.txt)" 0
look "$good<button style=\"width:100px;padding:0;white-space:nowrap\">Reservieren</button>"; ok 'look, found: no room for longer words' "$(grep -c '"Reservieren" has no room' build/out.txt)" 1
cd / && rm -rf "$work"
exit $failed
