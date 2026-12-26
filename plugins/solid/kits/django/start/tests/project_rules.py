"""This project's settings for the checks; updates never touch this file."""

# Calls that anybody may make without a login, each with the reason: {"POST /api/bookings": "guests book without an account (BR04)"}
PUBLIC: dict[str, str] = {"GET /api/health": "the host asks here"}

# Accepted exceptions, each with its decision row in PLAN.md: {"layers PARTNAME/endpoints/x.py": "D07: why"}
ACCEPTED: dict[str, str] = {}
