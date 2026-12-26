# From the finished website to its address

For `/solid:build`, when every row is done. Go through section 9 of `PLAN.md` with the owner, **one step per message**, tick what is done and save it. Prices and rules change: read the provider's
page before you name one. The owner does these alone: accounts, payments, contracts, passwords. Never write a legal text.

1. **Nothing provisional left:** `grep -rn PLACEHOLDER app public` finds nothing; the owner has read every page. Imprint and privacy texts are theirs; many countries demand both (in Germany: `/impressum` and `/datenschutz`, reachable from every page).
2. **On real devices:** `node tests/serve.mjs`, the manual checks, and the site on the owner's own phone after step 4.
3. **Address (domain):** in the owner's own name and account, never in that of a helper. Then the right address in `app/utils/site.ts`.
4. **Hosting:** the site is a folder of files, `.output/public`; every web host can show it, many for free. Offer two or three that suit the owner's country, with price and who can see the visitors' data. HTTPS on; `404.html` as error page.
5. **An old website exists** → list its addresses and lead each to its new page (301), else its place in the search results is lost.
6. **Being found:** the owner registers the site with Google Search Console and hands in `/sitemap.xml`; a business with an address also has its Google Business profile.
7. **Quality:** Lighthouse in Chrome (F12 → Lighthouse → Mobile) at the real address: 90 or more in all four. A form or booking was tried with a real message.
8. **After the start:** feedback → `/solid:change`, faults → `/solid:fix`; then `nuxt generate` and upload again.
