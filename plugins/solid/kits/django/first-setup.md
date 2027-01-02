# First setup: a server on this computer

For `/solid:build`, when something is missing. Skip what is there, give **one step per message**: what to do, what they should see, "tell me when it is done". Never accept a licence or install a program for the owner.

1. **Python** 3.12 or newer: https://www.python.org/downloads/ (Windows: tick "Add python.exe to PATH"). Then close every terminal and Claude Code, open them again, and `python --version` (Mac: `python3 --version`) shows a number. Linux may need `python3-venv`.
2. **git** needs a name and an email address, they stand in every commit: `git config --global user.name "…"` and `user.email "…"`.
3. **The owner's login** for the office page, after the first model exists: they run `python manage.py createsuperuser` themself and type their own password.

No database program and no Docker is needed: PostgreSQL comes ready-made, once per computer (15 to 70 MB into `~/.cache/solid`), and runs only for this project. They have one of their own → its address into `.env` (`DATABASE_…`), and that one is used. Hosting, domain and email account come later; they are own `Owner: you` rows in the plan, right before they are needed.
