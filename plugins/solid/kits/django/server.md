# The first time: a small server of one's own

For Claude, led by `go-live.md`, when the owner chose a server of their own. **One step per message.** First say what it means: about 2 GB memory, one product on it, roughly the price of a few coffees a month (read today's price), and somebody who reads the mails of the watcher. Nobody will → a host that does it all (`go-live.md`, way B).

`<place>` = the folder on the server, like `shop`. Every command on the server is shown first and runs only after a yes. **Never:** read or print `.env`, `docker compose config`, `docker inspect`, `down -v`, `volume rm`, open the database to the internet, type a password.

| # | Step | Who |
|---|---|---|
| 1 | **Host:** two or three suggestions in a country that suits the data; the newest Debian or Ubuntu LTS | owner chooses |
| 2 | Account, payment, contract about data processing | owner alone |
| 3 | **SSH key with a passphrase:** `ssh-keygen -t ed25519`, its public half (`.pub`) goes into the host's page. Then `ssh-add`, so that the passphrase is typed once a day and never in this chat. **Windows:** everything in PowerShell, not in Git Bash, and before it once, in a PowerShell opened as administrator: `Set-Service ssh-agent -StartupType Automatic; Start-Service ssh-agent` | owner, guided |
| 4 | **Firewall at the host,** not only on the server (Docker goes past that one): 22, 80, 443 open, nothing else | owner, guided |
| 5 | **Domain:** `A` to the server's address; `AAAA` only if IPv6 really works | owner, guided |
| 6 | **First login** by the owner in their own terminal: they compare the shown fingerprint with the host's page and say yes. Then you: `ssh -o BatchMode=yes <user>@<address> true` must work without a question (Windows: in PowerShell) | owner, then Claude |
| 7 | **Set up:** the list below | Claude, after a yes |
| 8 | **Login by password off:** only after a *second* login with the key has worked while the first stays open | Claude, after its own yes |
| 9 | **`.env` on the server,** see below | both |
| 10 | **Backups at another provider,** see below | both |
| 11 | **Two watchers** (a free one, e.g. UptimeRobot and Healthchecks): one calls `https://<address>/api/health` and mails the owner; the other one mails when the nightly sign did **not** come | owner, guided |

Whoever can use Docker on the server can do everything there. So this login key counts like a master key: passphrase, a copy in a safe place, never in the project, never at GitHub.

## 7. Set up
1. A user of its own (`product`), the owner's public key for it, security updates by themselves (`unattended-upgrades`), `cron`, `curl`.
2. Docker from **Docker's own source**, as its page for this system says (read it now). `docker version` 25 or newer, `docker compose version` 2.30 or newer. The user goes into the group `docker`.
3. `mkdir -p <place>/caddy && chmod 700 <place> && chmod 755 <place>/caddy`.
4. On this computer: `deploy/server` after `deploy/server.example`; commit it.

## 9. `.env` there
Made on the server, readable only for this user (`umask 077`). The key is made there and never shown:
`printf 'SECRET_KEY=%s\n' "$(openssl rand -hex 40)" > <place>/.env`. Then `DATABASE_NAME` and `DATABASE_USER` (small letters, digits, `_`), `DATABASE_PASSWORD` the same way as the key, `ALLOWED_HOSTS` (the addresses, first the main one), `WEBSITE_ORIGINS`. Passwords for email the owner types themself with `nano <place>/.env`. Each value as it is, without quotation marks.
A new password later: change the line, then upload once; the database follows.

## 10. Backups
Another provider than the server's, with storage that speaks S3 or restic's own server. `<place>/.backup.env`, also typed by the owner:
```
RESTIC_REPOSITORY=s3:https://<address>/<name>
RESTIC_PASSWORD=<long, made up>
AWS_ACCESS_KEY_ID=…
AWS_SECRET_ACCESS_KEY=…
SIGNAL=<the address that the second watcher gave>
```
**`RESTIC_PASSWORD` in two places outside the server.** Without it every backup is worthless; say that, and ask whether it is done.
After the first upload, the times (server's clock, in `crontab -e` of this user). The last line is the pattern for each scheduled command of the product (django.md), one line per command:
```
15 3 * * * cd <place> && sh releases/$(cat current)/deploy/backup.sh nightly > nightly.log 2>&1
45 4 1 * * cd <place> && sh releases/$(cat current)/deploy/check-backup.sh > monthly.log 2>&1
30 2 * * * docker exec $(docker ps -qf label=com.docker.compose.project=<product> -f label=com.docker.compose.service=server) python manage.py <command> > <command>.log 2>&1
```
Kept: 7 days, 4 weeks, 6 months. So deleted personal data lives on there for up to 6 months: the owner needs that for the privacy text.

## The order at the end
The backup scripts arrive with the first upload, so:
1. The first upload with `go-live.md`. **Nobody gets the address yet.**
2. **The owner's login** for the office page, typed by them in their own terminal on the server, with a long password of their own: `docker exec -it <product>-server-1 python manage.py createsuperuser`
3. Both backup commands by hand, as in the two lines above. Only a green `check-backup.sh` counts as "restored once". Red → nobody gets the address.
4. Now people may come.

## Later
- **Each month:** newest Python and packages (`go-live.md`, Updates), and the images in `Dockerfile` and `compose.yml` by `/solid:update`.
- **A new main version of PostgreSQL** can't read the old data: a piece of its own, with backup, new database, restore and counting.
- **Ending it:** a last backup to the owner's computer, then server, backups and domain, step by step; what is deleted can't come back.
