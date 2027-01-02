# Taking the pictures of a product that has none

Start the product as `docs/own.md` says, with example data. Take the pictures yourself where you can: a website in the browser, an app on an emulator that is already installed.
**Never on the owner's phone unless they say so:** install with the emulator's name (`adb -s <emulator> install -r …`, `flutter run -d <emulator>`), or with `ANDROID_SERIAL=<emulator>` before a command that installs on every device that is connected.
No way stands in `docs/own.md` yet → name the one that worked at the end of the review, and write it into its "Commands" together with what the owner decides.

**An Android emulator,** without a window: `emulator -avd <name> -no-window -no-snapshot-save`. Then **all pages in one go** instead of one command per tap:
1. Write the list of pages to `build/design/pages.txt`. Only pages where nothing is bought, sent, deleted or signed in.
2. `sh <plugin>/pictures/phone.sh emulator-5554 <app id> build/design/pages.txt` in the background, about a minute per page for the three looks (its first lines say how the list is written; `<plugin>` is the folder above the one of this file).
   It takes every page in light, dark and with large text, names what it can measure (too small to tap, one text over another, text that doesn't grow), makes the sheets, and puts the emulator back as it was.
3. "Doesn't respond" on a busy computer is no fault of the product: wait and start it again. Stop only the emulator you started.
