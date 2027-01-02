#!/bin/sh
# kit=web: what this part can do for tool/check.sh, tool/look.sh and the plugin's setup.sh. Kit file, replaced by updates.
pages() { # the finished pages in .output, unless they were made from exactly these files
  if [ -n "$STATE" ] && [ "$STATE" = "$(cat .output/state 2>/dev/null)" ]; then return 0; fi
  rm -f .output/state
  npx nuxt generate > build-pages.log 2>&1 || { tail -40 build-pages.log; rm -f build-pages.log; echo 'pages: FAILED'; return 1; }
  rm -f build-pages.log
  # A file was changed meanwhile → the pages are not remembered.
  if [ -n "$STATE" ] && [ "$STATE" = "$(cd .. && . tool/state.sh && state web)" ]; then echo "$STATE" > .output/state; fi
}
case $1 in
  setup) # <address, like www.linasalon.example> "<name>"
    if ! echo "$2" | grep -qE '^[a-z0-9-]+(\.[a-z0-9-]+)+$' || [ -z "$3" ]; then echo 'The address looks like www.linasalon.example, without https://'; exit 64; fi
    NAME=$3 ADDRESS=$2 node -e 'const fs = require("fs"), f = "app/utils/site.ts"; fs.writeFileSync(f, fs.readFileSync(f, "utf8").replace("NAME", () => JSON.stringify(process.env.NAME)).replace("ADDRESS", process.env.ADDRESS))' || exit 1
    npm install nuxt vue vue-router @nuxtjs/sitemap && npm install --save-dev @nuxt/eslint eslint typescript vue-tsc @playwright/test @axe-core/playwright && npx nuxt prepare ;;
  update) if [ ! -f .nvmrc ]; then node -p process.versions.node > .nvmrc; fi ;;
  version) echo ".nvmrc $(node -p process.versions.node)" ;; # the file that holds the version of the tool, and the one of this computer
  check)
    failed=0
    npx nuxt typecheck > build-types.log 2>&1 || { cat build-types.log; echo 'types: FAILED'; failed=1; }
    pages; made=$?
    # Only now at the same time: the two steps above both write .nuxt, which eslint reads.
    npx eslint . --max-warnings 0 > build-lint.log 2>&1 & lint=$!
    if [ $made = 0 ]; then npx playwright test --reporter=line || failed=1; else failed=1; fi
    wait $lint || { cat build-lint.log; echo 'eslint: FAILED'; failed=1; }
    rm -f build-types.log build-lint.log
    exit $failed ;;
  try) shift; pages && npx playwright test --reporter=line "$@" ;;
  reads_plan) exit 1 ;;
  tests) find tests -name '*.test.ts' ! -name rules.test.ts -exec cat {} + ;;
  theme) sed -nE 's/.*--([A-Za-z0-9]+): *(-?[0-9.]+)px;.*/\1 \2/p; s/.*--[A-Za-z0-9]+: *(#[0-9a-fA-F]{6});.*/colour \1/p' app/assets/theme.css ;;
  packages) node -p 'Object.keys(require("./package.json").dependencies ?? {}).filter((name) => !["nuxt", "vue", "vue-router", "@nuxtjs/sitemap"].includes(name)).join("\n")' ;;
  holes) # packages with known holes: red for what visitors load, the others are named; the finished pages hold no build tool
    npm audit --omit=dev --json > build-holes.json; sh kit.sh packages > build-own.txt
    node -e 'const fs = require("fs"), own = fs.readFileSync("build-own.txt", "utf8").split(/\s+/), all = JSON.parse(fs.readFileSync("build-holes.json", "utf8")).vulnerabilities; if (!all) { console.log("npm audit gave no answer"); process.exit(1) }; const names = Object.keys(all), red = names.filter(name => /^(vue|vue-router|@vue\/.*)$/.test(name) || own.includes(name)); console.log(`Only for building, no hurry: ${names.filter(name => !red.includes(name)).join(", ") || "none"}`); if (red.length) console.log(`In the product: ${red.join(", ")}`); process.exitCode = red.length ? 1 : 0'; result=$?
    rm -f build-holes.json build-own.txt; exit $result ;;
  pages) pages ;;
  package | publish | look | back | status) sh deploy/send.sh "$@" ;; # for tool/upload.sh
  pictures)
    shift
    pages || exit 1
    PICTURES="${*:-s}" npx playwright test --reporter=line --grep page_ ;;
  *) echo "Not known: $1"; exit 64 ;;
esac
