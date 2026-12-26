# First setup: .NET MAUI and a phone

For `/solid:build`, when something is missing. Find out which computer it is, skip what is there, give **one step per message**: what to do, what they
should see, "tell me when it is done". Read the linked page first; if it differs from this file, the page wins. Never accept a licence, install a program or change a phone for the owner.

1. **.NET 11 and MAUI:** https://learn.microsoft.com/dotnet/maui/get-started/installation. Windows: Visual Studio with ".NET Multi-platform App UI development", which brings Android too.
   Without Visual Studio: the .NET SDK, then the owner runs `dotnet workload install maui` as administrator. `dotnet workload list` shows `android` and, on Windows, `maui-windows`.
2. **A phone to try it on:** own Android phone: Settings → About phone → tap "Build number" seven times → Developer options → USB debugging on → cable → "Allow" on the phone. Or an emulator from Visual Studio's Android Device Manager.
3. **iPhone:** needs a Mac with Xcode: https://learn.microsoft.com/dotnet/maui/ios/pair-to-mac. Only Windows → build for Android first.
4. **git** needs a name and an email address, they stand in every commit: `git config --global user.name "…"` and `user.email "…"`.
