# From the finished app to the store

For `/solid:build`, when every row is done. Go through section 9 of `PLAN.md` with the owner, **one step per message**, tick what is done and save it. Prices and store rules change: read the linked page before you
name one. The owner does these alone: accounts, payments, identity checks, contracts, passwords, the store's questions about data and content. Never ask for a password or a key, never write a legal text.

Before anything else: `sh tool/secrets.sh --history`. A key is found → the owner makes it invalid at its provider; deleting the file doesn't help.
**Security look:** start the `solid:reviewer` agent with the target `security`; `guides/security.md` of this plugin says what follows. A BLOCKER → nothing goes online.

1. **Try the real thing:** the Release version on the owner's phone (`dotnet build -c Release -f net11.0-android -t:Run`): it is trimmed and can fail where Debug works. Go through "Manual checks". A fault → `/solid:fix …`.
2. **Icon and name** on the home screen are the ones from `DESIGN.md`.
3. **Android:** https://learn.microsoft.com/dotnet/maui/android/deployment/publish-google-play. The owner makes the signing key, types the password themself, and keeps both in two safe places outside the project; `*.keystore` is in `.gitignore`.
   Google Play account: https://support.google.com/googleplay/android-developer/answer/6112435. A new personal account must first run a closed test with at least 12 testers for 14 days in a row:
   https://support.google.com/googleplay/android-developer/answer/14151465. Say this **early**.
4. **iPhone:** https://learn.microsoft.com/dotnet/maui/ios/deployment: a Mac with Xcode, the paid Apple Developer Program, first TestFlight, then the review.
5. **Store page:** name, texts in the owner's words, icon, screenshots of the real app, privacy policy address, answers about data and age. Draft the texts and list which data the app stores or sends (SPEC section 6 and the packages); the owner checks and enters them.
6. **After the start:** feedback → `/solid:change`, faults → `/solid:fix`. 

## Every upload
Only what is committed, with a green `sh tool/check.sh`. A higher `ApplicationVersion`, the release build of the steps above, tried once on a real phone over the old version (the data must still be there), then the owner uploads it. Write number and date into "Online since" in PLAN.md.
