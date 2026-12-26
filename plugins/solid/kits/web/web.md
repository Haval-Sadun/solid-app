# How the website is built

> Part of the starter kit; `/solid:update` replaces this file, so project decisions belong in `PLAN.md`.
> **This file wins** over every other skill, plugin or website for structure and naming. All paths and commands are inside `web/`.

## Base
- Nuxt 4 (Vue 3, `<script setup lang="ts">`, TypeScript strict), Node 22 or newer
- **Finished HTML files** (`nuxt generate`): fast, found by search engines, cheap hosting anywhere. A page that needs a server at run time → `D..` row.
- Plain CSS, no CSS framework: the HTML and CSS of the approved `design/preview.html` become the real page.
- Every other package (state library, UI kit, CMS, analytics, translations `@nuxtjs/i18n`) needs a `D..` row in `PLAN.md` (the check sees it).

## Structure
```
app/
  pages/            one file per S.. page, small-letter addresses in the site's language: index.vue, preise.vue
  layouts/          header, navigation, footer with the legal pages
  components/       parts of DESIGN.md section 4, one file each: MainButton.vue; groups in folders: booking/SlotList.vue
  composables/      useXxxApi.ts: the only place that calls the server; logic with state
  utils/            pure functions; site.ts = the facts about the business (name, address, hours, prices), one place
  assets/theme.css  the colours and sizes of DESIGN.md, nothing else
  assets/main.css   base for all pages
public/             favicon, robots.txt, pictures, fonts
tests/              one <page or feature>.test.ts each; the kit's checks
```
`pages` → `components` → `composables` → `utils`, never upwards.

## Look
- `theme.css` holds the variables of the preview with the same names: `--primary: #1565C0;` `--radiusCard: 16px;`. Dark values under `@media (prefers-color-scheme: dark) { :root { … } }`.
- Everywhere else only `var(--…)`: no colour, no number with a unit (the check blocks it). Styles stand `<style scoped>` in the component.
- Phone first; wider: `@container (min-width: 900px)`, as in the preview. The preview's `<div class="site …">` is the `.site` in `app.vue`.
- A font: its file from `design/fonts/` to `public/fonts/`, with `@font-face` in `main.css`. Never from another server.
- Links and buttons show when the mouse is over them and when the keyboard is on them (`:focus-visible`).

## Every page
- `useSeoMeta({ title, description })`: its own title, with name and place of the business; exactly one `<h1>`; `ogImage` once there is a picture.
- Facts come from `utils/site.ts`, never typed into a page. A business with an address: `LocalBusiness` data (`useHead`, `application/ld+json`) from the same facts.
- Pictures have `width`, `height`, `alt`, `loading="lazy"` below the first screen, as WebP or AVIF under 300 KB. Missing photo → plain box with its text from the preview.
- An own `app/error.vue` for "not found", in the look of the site.
- **A link to a page of a later row:** make that page now with only its heading; never leave a dead link and never switch the link check off.
- **Legal pages** (imprint, privacy …) exist from the skeleton on and are linked in the footer. Their text comes from the owner; until then the placeholder text of the approved preview, and `<!-- PLACEHOLDER: <what belongs here> -->` above it, so that going live finds it.
- **Page not found:** `app/error.vue`, checked with `checkPage('s06', '/404.html')`.

## Privacy and security
- **Asks no other server without a click**: no Google Fonts, maps, videos or analytics on opening; a picture with a link, or load on click. The check blocks it.
- Cookies or storage of personal data only with a `D..` row. No secrets in `web/`: everything here is public.
- `v-html` is forbidden. Texts by users are shown as text.

## Data
- The server's address: `runtimeConfig.public.apiBase` (`NUXT_PUBLIC_API_BASE`). Live data (free times) is loaded in the browser, with a state for loading, error and "nothing there".
- Texts and prices the owner changes themself come from the server while generating (`useAsyncData`), so that search engines see them; a change then needs a new `nuxt generate` (`D..` row: how it starts).
- A form checks in the browser for comfort; the server decides. Its `error_code` becomes a sentence from the spec. Every public form has a hidden trap field against spam and links the privacy page.
- Without a server: phone, email and map links, no form service of a third party.

## Clean-up
Listeners, timers, observers and connections end in `onBeforeUnmount` (the check looks for it).

## Testing
- Playwright does all: `tests/*.test.ts`, one test per acceptance row, named `test('f02 row3: …')`; pure functions the same way without `page`.
- Every page and every drawn state: `checkPage('s01', '/')`, `checkPage('s02_error', '/kontakt', async page => { … })` (`tests/page_checks.ts`): on phone and computer, in every look:
  accessible (axe, WCAG 2.2 AA), title and description, no errors, no strangers, nothing sticks out at a width of 320. The name is the id in the preview without width and look.
- Server answers are faked with `page.route('**/api/…', …)` in the fourth parameter or the test, with the exact shape of PLAN.md section 4. The whole way with the real server is a manual check or an own test, decided in the plan.
- An accepted exception is a `D..` row plus a line in `tests/project_rules.ts`.

## Commands
```bash
npm run dev                          # try it: http://localhost:3000
npx nuxt generate                    # the finished pages in .output/public; must work after a new package
node tests/serve.mjs                 # shows them: http://localhost:4173
npx playwright test --ui             # look into a failing test
```
Icon: the drawing of `design/icon.html` as `public/favicon.svg`. `npm audit` reports about build tools say nothing about the finished pages, which are only files.
`setup.sh` needs the address of the site; not known yet → `www.<name>.example`, and change it in `utils/site.ts` later.
