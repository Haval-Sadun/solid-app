# From this computer to a server

For `/solid:build`, when every row is done. Go through section 9 of `PLAN.md` with the owner, **one step per message**, tick what is done and save it. Prices change: read the provider's page before you name one.
The owner does these alone: accounts, payments, contracts, passwords. Never ask for a password or a key, never write a legal text.

Before anything else: `sh tool/secrets.sh --history`. A key is found → the owner makes it invalid at its provider; deleting the file doesn't help.
**Security look:** start the `solid:reviewer` agent with the target `security`; `guides/security.md` of this plugin says what follows. A BLOCKER → nothing goes online.

`settings.py` has no `HSTS_SECONDS` or no `axes` → a project from before 0.9: first a row "Safer settings" that takes both over from `kits/django/start/` of this plugin (settings, `core/caller.py`, `tests/test_office_login.py`, `requirements.txt`, `migrate`).

1. **Where:** two ways, with the price of today, who looks after updates, and where the data lies.
   **A: a small server of their own:** cheap, one product on it, and solid does the uploads, backups and the way back by itself → `server.md` beside this file, then "Every upload". Points 2, 3 and 5 are done by it.
   **B: a host that runs it all:** dearer, nobody looks after a server; uploads go by the host's own way, points 2, 3 and 5 by hand. It has PostgreSQL in the main version that `database.py` names, or a newer one with a test run on it. (An older product on SQLite needs a disk that stays.)
2. **Settings** at the host, typed in by the owner: `SECRET_KEY` (new, long, only there), `ALLOWED_HOSTS`, `WEBSITE_ORIGINS`, `DATABASE_…` (five lines, the host names them), email access, and `NUM_PROXIES`: how many servers the host puts in front (usually 1; 0 when the product is reached directly). `DEBUG` and `HSTS_SECONDS` stay empty.
   Limits like "10 an hour" are counted in the memory of each worker of `gunicorn`: with 3 workers up to three times as many get through. That matters (a login, something that costs money) → a shared cache (`CACHES`, with the database) as a `D..` row.
   **Prove it** at the real address: call a limited address too often → 429, also when the call brings a made-up `X-Forwarded-For`. `/api/docs` answers 404.
3. **Start:** `pip install -r requirements.lock`, `python manage.py migrate`, `python manage.py collectstatic --noinput`, `gunicorn NAME_api.wsgi`. HTTPS in front of it. `/api/health` answers `{"status": "ok"}`.
4. **Email:** its own sender address; SPF and DKIM at the domain, else mail lands in spam. Send one real mail to two different providers.
5. **Backup** every night to another place: `pg_dump --format=custom` with the tool of the same version, plus uploaded files. **Restore it once** and look at the data; a backup that was never restored doesn't count.
6. **Office page:** the owner logs in with a long password of their own; nobody shares a login. **Prove the limit** at the real address with a made-up name: the sixth wrong password answers 429.
7. **Personal data:** the scheduled command that deletes old data runs; the contract about data processing with the host is the owner's.
8. **Watching:** a free check that calls `/api/health` and mails the owner; where the log can be read.
9. **HTTPS for longer:** after two good weeks `HSTS_SECONDS=2592000` (30 days), after two more months a year, `31536000`. Subdomains or the preload list only if the owner asks: it then holds for all their sites under this domain, and can hardly be taken back.
10. **Updates:** security updates of Django every month: `sh kit.sh lock --upgrade` in the server's folder, `sh tool/check.sh`, commit, then "Every upload".

## Every upload (the first one too)
**Way A:** `sh tool/upload.sh backend` shows what would go online and why not, if something is missing. Tell the owner in everyday words, with whether visitors see the friendly page for a minute, and ask: "Shall I put this online now?" Only a clear yes, for this one time → the command it printed. It says ASK THE OWNER → explain both ways and wait. `--status` tells how it stands, `--back` brings the version before; if data would get lost it says so first. What people entered in the meantime is put aside on the server until the next good upload. Broken → `/solid:fix` for the cause afterwards.

**Way B:**
1. Before: a backup of the data, and a way back to the version that runs now; note it in `PLAN.md` section 8.
2. `sh tool/check.sh` green and everything committed, upload, `migrate`. The owner says when; note the date in section 8.
3. `/api/health` at the **real address**, then one real call that changed, and the office page. Look at the log. Again after about ten minutes.
4. Something is broken → first bring the version before back, then find the cause with `/solid:fix`. `migrate` has changed the tables → ask the owner before the backup goes back: what was entered since then is lost with it.
