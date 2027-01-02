# How the server is built

> Part of the starter kit; `/solid:update` replaces this file, so project decisions belong in `PLAN.md`.
> **It wins** over every other skill or website for structure and naming. Paths and commands are inside `backend/`; `NAME` = the short name of the product.

## Base
- Python 3.12 or newer, Django 6, **Django Ninja** for the calls
- **PostgreSQL**, the same version here and online (`VERSION` in `database.py`, which fetches and starts it here; nothing to install). `settings.py` still names `sqlite3` → an older product: it stays so; changing over is a row of its own, with every table's rows counted before and after.
- The **Django admin is the owner's office page**. No admin panel of our own unless the spec asks.
- Wrong passwords are limited for every login that goes through Django (`django-axes`, `settings.py`); locked out by mistake: `python manage.py axes_reset`. Another way to log in → `throttle=` on its call.
- Logins only if the spec has them: people who use the office page → Django's own; users of an app → a `D..` row for the token method.
- Instead of background workers: a management command on a schedule, if that does it.

## Structure: exactly two Django apps
```
NAME_api/             configuration only: settings.py, urls.py, wsgi.py
NAME/                 all logic
  api.py              the NinjaAPI, registers every router
  admin.py            the office page
  models/             one file per domain, imported in __init__.py
  schemas/            requests and answers, one file per domain
  endpoints/          one router per domain, thin
  services/           the rules of the spec (BR..), one file per domain
  core/               errors, login, email helpers
  management/commands/  example data, reminders, deleting old data
  migrations/
tests/                test_<domain>.py; the kit's checks; project_rules.py
```
`endpoints` → `services` → `models`; services know no request. New domains get new files, never a third app.

## Conventions
- An endpoint reads the input (schema), checks the right, calls one service, returns a schema.
- Any other answer than 200: `response={201: BookingOut}` and `return Status(201, booking)`.
- A rule that says no: `raise RuleError("slot_taken", "…")` with the `error_code` of PLAN.md section 4. Every error has the shape `{"status_code", "message", "error_code", "details"}`.
- Names of calls and fields exactly as in PLAN.md section 4, fields in `snake_case`.
- **Every call has `auth=`** or a line with the reason in `PUBLIC` (`tests/project_rules.py`). A public call that writes has `throttle=[AnonRateThrottle("10/h")]` and a hidden trap field against spam (checked).
- A user asks for somebody else's data → 404, and a test for it.
- Several writes together: `transaction.atomic()`; emails after it: `transaction.on_commit(…)`.
- **Two at the same moment:** the database forbids it (`UniqueConstraint`; times that may not overlap: `ExclusionConstraint`), saved in an `atomic()` of its own, its `IntegrityError` outside that becomes a `RuleError`; or the row they fight for is locked first (`select_for_update()`). Looking first is never enough (`test_kit_two_at_once.py` shows why). Its test calls twice at once: `@pytest.mark.django_db(transaction=True)`, a `ThreadPoolExecutor(2)`, each thread its own `Client()` and `connection.close()`; expected `[201, 409]`.
- Money: `DecimalField`. Times: stored in UTC, `timezone.now()`; shown in the zone of the business (`TIME_ZONE`).
- Anything in an address or email has a UUID, no running number.
- Secrets only in `.env` (its names in `.env.example`). Never log names, emails, phone numbers.
- What the spec says about deleting old personal data is a management command with a test.

## The owner's office page
Every model with names and help texts in the owner's language, `list_editable` for what changes often. The owner edits fields, never page layouts.
Texts and prices for a website: `GET /api/content`; the website reads them while it is generated.

## Testing
- `pytest`: one test per acceptance row, `def test_f02_row3_…(api):`, through the call (`api.post("/api/bookings", {...}, content_type="application/json")`); edges of a rule directly on the service.
- The time is an argument of the service (`now: datetime`), never read inside a rule.
- Logged in, in a test: `client.force_login(user)`, not `client.login()`.
- For each call with a login: without login → 401, somebody else's data → 404.
- Accepted exception: a `D..` row and a line in `tests/project_rules.py`.

## Commands
On Windows `.venv/Scripts/python`, elsewhere `.venv/bin/python`:
```bash
python manage.py runserver                 # try it: http://localhost:8000/admin/ and /api/docs
python manage.py createsuperuser           # the owner types their own password
python manage.py makemigrations && python manage.py migrate     # after a change of a model; read the new file first
python -m ruff format .
```
A new clone needs: `python -m venv .venv`, `pip install -r requirements.lock -r requirements-dev.lock`, `sh kit.sh check` (writes its own `.env`). New package: its line into `requirements.txt`, then `sh kit.sh lock`.
A website while developing: `NUXT_PUBLIC_API_BASE=http://localhost:8000`. An Android emulator reaches this computer at `http://10.0.2.2:8000`.
