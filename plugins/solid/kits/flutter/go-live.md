# From the finished app to the store

For `/solid:build`, when every row is done. Go through section 9 of `PLAN.md` with the owner, **one step per message**, tick what is done and save it, so that
they can stop at any time. Prices and store rules change: read the linked page before you name one.
The owner does these alone: accounts, payments, identity checks, contracts, passwords, the store's questions about data and content. You prepare
the texts and files. Never ask for a password or a key, never write a legal text.

Before anything else: `sh tool/secrets.sh --history`. A key is found → the owner makes it invalid at its provider; deleting the file doesn't help.
**Security look:** start the `solid:reviewer` agent with the target `security`; `guides/security.md` of this plugin says what follows. A BLOCKER → nothing goes online.

1. **Try the real thing.** `flutter build apk --release`, then `flutter install` on the owner's phone: the published kind of app, without the cable
   afterwards. Go through "Manual checks" with them. A fault → `/solid:fix …`.
2. **Icon and name** on the phone's home screen are the ones from `DESIGN.md`, not Flutter's logo.
3. **Android** (https://docs.flutter.dev/deployment/android)
   - **Signing key:** the owner types in their own terminal `sh tool/phone.sh key <app ID>` and makes up a password. It lies outside the project in `~/.signing/`; a copy in two safe places. Never read that folder. Nothing in `build.gradle.kts` changes.
   - **Play App Signing stays on:** then Google can replace a lost upload key; without it a lost key means no update ever again.
   - Google Play account: https://support.google.com/googleplay/android-developer/answer/6112435. A new personal account must first run a closed test with
     at least 12 testers for 14 days in a row: https://support.google.com/googleplay/android-developer/answer/14151465. Say this **early**, they must find the people.
4. **iPhone** (https://docs.flutter.dev/deployment/ios): needs a Mac with Xcode and the paid Apple Developer Program. `flutter build ipa`, upload with Transporter,
   first to TestFlight for the testers, then the review.
5. **Store page:** name, short and long text in the owner's words, icon, screenshots of the real app, privacy policy address, answers about data and age. Draft the
   texts and list which data the app really stores or sends (from `SPEC.md` section 6 and the packages); the owner checks and enters them.
6. **After the start:** feedback → `/solid:change`, faults → `/solid:fix`. 

## Every upload
`sh tool/upload.sh app` shows what would go out, or what is still missing: everything saved, green, the security look, a number that was never used (it raises it by itself: save that, then start again), signed with the owner's key.
1. **Try it over the version before:** `build/package/app/…-try.apk` on the emulator, then once on the owner's phone: it starts, and the data is still there.
2. Ask: "Shall this version go out now?" Only a clear yes → the command it printed. The finished files then lie in `build/for-the-owner/`.
3. The owner uploads the `.aab` in the Play Console themself: first the internal test, later a small share of people, then all. Look at the crash numbers in between.
4. **A phone app can't be taken back:** the share can be stopped, repaired is forward with a higher number. So the server must still understand the version before; `upload.sh` of the server says what would break.

**iPhone** (not done by the command yet): on a Mac, from the commit of the same tag, `flutter build ipa`, TestFlight, then the review; released in phases.
