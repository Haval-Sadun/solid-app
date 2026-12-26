# From this computer to a server

For `/solid:build`, when every row is done. Go through section 9 of `PLAN.md` with the owner, **one step per message**, tick what is done and save it. Prices change: read the provider's page before you name one.
The owner does these alone: accounts, payments, contracts, passwords. Never ask for a password or a key, never write a legal text.

1. **Where:** offer two or three hosts that suit the owner's country, with price, who looks after updates, and where the data lies. SQLite needs a disk that stays (a small server or a host with a volume); a host that starts several copies needs PostgreSQL.
2. **Settings** at the host, typed in by the owner: `SECRET_KEY` (new, long, only there), `ALLOWED_HOSTS`, `WEBSITE_ORIGINS`, `DATABASE_PATH`, email access. `DEBUG` stays empty.
3. **Start:** `pip install -r requirements.txt`, `python manage.py migrate`, `python manage.py collectstatic --noinput`, `gunicorn NAME_api.wsgi`. HTTPS in front of it. `/api/health` answers `{"status": "ok"}`.
4. **Email:** its own sender address; SPF and DKIM at the domain, else mail lands in spam. Send one real mail to two different providers.
5. **Backup** every night to another place: `sqlite3 db.sqlite3 ".backup copy.sqlite3"`, plus uploaded files. **Restore it once** and look at the data; a backup that was never restored doesn't count.
6. **Office page:** the owner logs in with a long password of their own; nobody shares a login.
7. **Personal data:** the scheduled command that deletes old data runs; the contract about data processing with the host is the owner's.
8. **Watching:** a free check that calls `/api/health` and mails the owner; where the log can be read.
9. **Updates:** security updates of Django every month: raise `requirements.txt`, `sh tool/check.sh`, commit, upload, `migrate`. Before each: a backup.
