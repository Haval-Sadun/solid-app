# First setup: Flutter and a phone

For `/solid:build`, when something is missing. Find out which computer it is, skip what `flutter doctor` already shows as fine, and give **one step per
message**: what to do, what they should see, "tell me when it is done". Read the linked page first; if it differs from this file, the page wins.
Never accept a licence, install a program or change a phone for the owner.

1. **Flutter:** https://docs.flutter.dev/install/quick (VS Code, its Flutter extension, "Download SDK", "Add SDK to PATH"). Mac: `xcode-select --install` first.
   Then close every terminal and Claude Code, open them again, and `flutter --version` shows a number.
2. **Android** (Windows, Mac, Linux): https://docs.flutter.dev/platform-integration/android/setup. Android Studio, the SDK parts listed there, then
   the owner reads and accepts the licences: `flutter doctor --android-licenses`.
3. **A phone to try it on**, either of them:
   - Own Android phone: Settings → About phone → tap "Build number" seven times → Developer options → USB debugging on → cable → "Allow" on the phone.
     Windows may need the maker's USB driver.
   - Emulator: Android Studio → Device Manager → "+" → a phone → start it.
4. **iPhone:** needs a Mac with Xcode: https://docs.flutter.dev/platform-integration/ios/setup. Only Windows or Linux → build and try it on Android first; for
   the iPhone version later a borrowed, rented or cloud Mac.
5. **git** needs a name and an email address, they stand in every commit: `git config --global user.name "…"` and `user.email "…"`.

Done when `flutter doctor` has a green tick at Flutter and at the wanted platform, and `flutter devices` lists the phone.
