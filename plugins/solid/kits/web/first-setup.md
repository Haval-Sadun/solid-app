# First setup: a website

For `/solid:build`, when something is missing. Find out which computer it is, skip what is there, give **one step per message**: what to do, what they
should see, "tell me when it is done". If the linked page differs from this file, the page wins. Never accept a licence or install a program for the owner.

1. **Node.js** (LTS, 22 or newer): https://nodejs.org/en/download. Then close every terminal and Claude Code, open them again, and `node --version` shows a number.
2. **Chrome or Edge** for the pictures and tests. Windows has Edge already. Neither wanted → `npx playwright install chromium` in `web/` after the skeleton.
3. **git** needs a name and an email address, they stand in every commit: `git config --global user.name "…"` and `user.email "…"`.
4. Photos, logo and texts of the owner: into `design/examples/`; what is missing stays a placeholder and stands in "To be answered before going live".
