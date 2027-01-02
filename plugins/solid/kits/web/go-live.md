# From the finished website to its address

For `/solid:build`, when every row is done. Go through section 9 of `PLAN.md` with the owner, **one step per message**, tick what is done and save it. Prices and rules change: read the provider's
page before you name one. The owner does these alone: accounts, payments, contracts, passwords. Never write a legal text.

**Security look:** start the `solid:reviewer` agent with the target `security`; `guides/security.md` of this plugin says what follows. A BLOCKER → nothing goes online.

1. **Nothing secret left:** `sh tool/secrets.sh --history`. A key is found → the owner makes it invalid at its provider; deleting the file doesn't help.
   **A customer tries it first:** generate the pages, start `node tests/serve.mjs`, and start the `solid:customer` agent with only three things: who uses the site, what for, and `http://localhost:4173`. Compare what it says with `SPEC.md`: a fault → `/solid:fix`; something it only wished for → show the owner, build nothing unasked. It replaces neither the owner nor real people.
   **Nothing provisional left:** `grep -rn PLACEHOLDER app public` finds nothing; the owner has read every page. Imprint and privacy texts are theirs; many countries demand both (in Germany: `/impressum` and `/datenschutz`, reachable from every page).
2. **On real devices:** `node tests/serve.mjs`, the manual checks, and the site on the owner's own phone after step 4.
3. **Address (domain):** in the owner's own name and account, never in that of a helper. Then the right address in `app/utils/site.ts`.
4. **Hosting:** the site is a folder of files, `.output/public`; every web host can show it, many for free. Offer two or three that suit the owner's country, with price and who can see the visitors' data. HTTPS always on; `404.html` as error page.
   `tool/upload.sh` knows two ways; the place stands in `deploy/place` (one line, see `deploy/place.example`; commit it, no password in it):
   - **A web host with SSH:** `ssh user@address /path/to/the/web/folder`. That folder becomes a link to the newest version: a real one that is there is renamed once by the owner. Key with a passphrase and the first login by the owner, as in steps 3 and 6 of `kits/django/server.md`.
   - **Cloudflare:** `cloudflare <name>`. The owner logs in once with `npx wrangler login`. The domain must be managed by Cloudflare in the same account (its page, Add a domain); the upload then connects it by itself. An older website at this address → first ask what shall happen to it.
   Another host → its own way by hand. FTP only if it is encrypted (SFTP/FTPS).
5. **An old website exists** → list its addresses and lead each to its new page (301), else its place in the search results is lost.
6. **Being found:** the owner registers the site with Google Search Console and hands in `/sitemap.xml`; a business with an address also has its Google Business profile.
7. **Quality:** Lighthouse in Chrome (F12 → Lighthouse → Mobile) at the real address: 90 or more in all four. A form or booking was tried with a real message.
8. **After the start:** feedback → `/solid:change`, faults → `/solid:fix`; then "Every upload".

## Every upload (the first one too)
**With `deploy/place`:** `sh tool/upload.sh web` shows what would go online, or what is missing. Ask: "Shall I put this online now?" Only a clear yes, for this one time → the command it printed. It looks at every page of the real address, and the version before comes back by itself if something is wrong. `--back` brings it later too. Then look yourself at what is new, one form, and again after ten minutes.

**By hand:**
1. Before: the version that is online now can come back. The host keeps old versions → note in `PLAN.md` section 8 where; otherwise keep a copy of its folder outside `.output/`.
2. `sh tool/check.sh` green and everything committed, `nuxt generate`, upload. The owner says when; note the date in section 8.
3. Open the **real address** yourself, not the one on this computer: the start page, the page that changed, one form or link. Try exactly what is new. Look again after about ten minutes: old copies may have hidden a fault.
4. Something is broken → first bring the version before back and look that it is there, then find the cause with `/solid:fix`. Never repair while visitors see the fault.
