#!/bin/sh
# kit=web: what this part can do for tool/check.sh, tool/look.sh and the plugin's setup.sh. Kit file, replaced by updates.
case $1 in
  setup) # <address, like www.linasalon.example> "<name>"
    if ! echo "$2" | grep -qE '^[a-z0-9-]+(\.[a-z0-9-]+)+$' || [ -z "$3" ]; then echo 'The address looks like www.linasalon.example, without https://'; exit 64; fi
    NAME=$3 ADDRESS=$2 node -e 'const fs = require("fs"), f = "app/utils/site.ts"; fs.writeFileSync(f, fs.readFileSync(f, "utf8").replace("NAME", () => JSON.stringify(process.env.NAME)).replace("ADDRESS", process.env.ADDRESS))' || exit 1
    npm install nuxt vue vue-router @nuxtjs/sitemap && npm install --save-dev @nuxt/eslint eslint typescript vue-tsc @playwright/test @axe-core/playwright && npx nuxt prepare ;;
  update) ;; # nothing beyond the copied files
  check)
    failed=0
    npx nuxt typecheck > build-types.log 2>&1 || { cat build-types.log; echo 'types: FAILED'; failed=1; }
    npx eslint . --max-warnings 0 || failed=1
    if npx nuxt generate > build-pages.log 2>&1; then npx playwright test --reporter=line || failed=1; else tail -40 build-pages.log; echo 'pages: FAILED'; failed=1; fi
    rm -f build-types.log build-pages.log
    exit $failed ;;
  tests) find tests -name '*.test.ts' ! -name rules.test.ts -exec cat {} + ;;
  theme) sed -nE 's/.*--([A-Za-z0-9]+): *(-?[0-9.]+)px;.*/\1 \2/p; s/.*--[A-Za-z0-9]+: *(#[0-9a-fA-F]{6});.*/colour \1/p' app/assets/theme.css ;;
  packages) node -p 'Object.keys(require("./package.json").dependencies ?? {}).filter((name) => !["nuxt", "vue", "vue-router", "@nuxtjs/sitemap"].includes(name)).join("\n")' ;;
  pictures)
    shift
    npx nuxt generate > build-pages.log 2>&1 || { tail -40 build-pages.log; exit 1; }
    rm -f build-pages.log
    PICTURES="${*:-s}" npx playwright test --reporter=line --grep page_ ;;
  *) echo "Not known: $1"; exit 64 ;;
esac
