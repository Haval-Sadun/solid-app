#!/bin/sh
# sh tool/changes.sh older_now older_new   what was changed from design/older_now.html to design/older_new.html, as a list to apply to the product:
#   s02_light "Save" [lib/views/form_page.dart]: height 40px → 48px; corners 24px → 16px
# In brackets the place in the code, where the drawing says it: <button data-from="lib/views/form_page.dart">
cd "$(dirname "$0")/.." || exit 1
. tool/browser.sh
for page in "$1" "$2"; do if [ ! -f "design/$page.html" ]; then echo "No such drawing: design/$page.html"; exit 64; fi; done
mkdir -p build/design; root=$(folder)
page_text "file:///${root#/}/tool/changes.html?$1&$2" "$root/build/design/changes.txt" && grep -q '^COMPARED' build/design/changes.txt || { echo 'The drawings could not be compared: Chrome or Edge is needed'; exit 1; }
list=$(sed '1,/<pre>/d; /^COMPARED/,$d; s/&lt;/</g; s/&gt;/>/g; s/&amp;/\&/g' build/design/changes.txt)
echo "${list:-No difference}"
