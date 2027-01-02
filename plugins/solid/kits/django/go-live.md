# From this computer to a server

For `/solid:build`, when every row is done. Go through section 9 of `PLAN.md` with the owner, **one step per message**, tick what is done and save it. Prices change: read the provider's page before you name one.
The owner does these alone: accounts, payments, contracts, passwords. Never ask for a password or a key, never write a legal text.

Before anything else: `sh tool/secrets.sh --history`. A key is found → the owner makes it invalid at its provider; deleting the file doesn't help.

1. **Where:** offer two or three hosts that suit the owner's country, with price, who looks after updates, and where the data lies. SQLite needs a disk that stays (a small server or a host with a volume); a host that starts several copies needs PostgreSQL.
2. **Settings** at the host, typed in by the owner: `SECRET_KEY` (new, long, only there), `ALLOWED_HOSTS`, `WEBSITE_ORIGINS`, `DATABASE_PATH`, email access, and `NUM_PROXIES`: how many servers the host puts in front (usually 1; 0 when the product is reached directly). `DEBUG` stays empty.
   Limits like "10 an hour" are counted in the memory of each worker of `gunicorn`: with 3 workers up to three times as many get through. That matters (a login, something that costs money) → a shared cache (`CACHES`, with the database) as a `D..` row.
   **Prove it** at the real address: call a limited address too often → 429, also when the call brings a made-up `X-Forwarded-For`. `/api/docs` answers 404.
3. **Start:** `pip install -r requirements.txt`, `python manage.py migrate`, `python manage.py collectstatic --noinput`, `gunicorn NAME_api.wsgi`. HTTPS in front of it. `/api/health` answers `{"status": "ok"}`.
4. **Email:** its own sender address; SPF and DKIM at the domain, else mail lands in spam. Send one real mail to two different providers.
5. **Backup** every night to another place: `sqlite3 db.sqlite3 ".backup copy.sqlite3"`, plus uploaded files. **Restore it once** and look at the data; a backup that was never restored doesn't count.
6. **Office page:** the owner logs in with a long password of their own; nobody shares a login.
7. **Personal data:** the scheduled command that deletes old data runs; the contract about data processing with the host is the owner's.
8. **Watching:** a free check that calls `/api/health` and mails the owner; where the log can be read.
9. **Updates:** security updates of Django every month: raise `requirements.txt`, `sh tool/check.sh`, commit, then "Every upload".

## Every upload (the first one too)
1. Before: a backup of the data, and a way back to the version that runs now; note it in `PLAN.md` section 8.
2. `sh tool/check.sh` green and everything committed, upload, `migrate`. The owner says when; note the date in section 8.
3. `/api/health` at the **real address**, then one real call that changed, and the office page. Look at the log. Again after about ten minutes.
4. Something is broken → first bring the version before back, then find the cause with `/solid:fix`. `migrate` has changed the tables → ask the owner before the backup goes back: what was entered since then is lost with it.
