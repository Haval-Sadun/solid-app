# solid: from an idea to a tested website or app

**You can't code, but you want a real app you can trust.**

A plugin for [Claude Code](https://code.claude.com). You describe your idea and answer questions. Claude writes down what it should do, finds the look
together with you, makes the plan, and builds one tested piece after the other.

It makes **websites**, **phone apps** and, where people share data, the **server** behind them.

You don't need to know how software is structured. You do need to decide what it should do and how it should look, try it out, and take care of
accounts, costs and legal texts yourself.

**Nothing locks you in.** Everything is plain text and normal code in your own folder. Remove the plugin and your project still works, with its checks.

## Install (only once)

**What you need before:**

- [Claude Code](https://code.claude.com), with its paid access (a Claude plan or a pay-per-use account). Building is what uses it up most.
- [git](https://git-scm.com), on Windows [Git for Windows](https://git-scm.com/downloads/win).
- Later, for building: the programs in the table ["What it builds with"](#what-it-builds-with). Claude helps you install them when it is time.

Then in a terminal:

```text
claude plugin marketplace add Haval-Sadun/solid-app
```
```text
claude plugin install solid@solid-app
```

Everything else can wait: the first build step helps you with what your project needs.

## Walkthrough

**You only need to remember two commands:** `/solid:go` goes on, wherever your product stands. `/clear` empties the conversation between two steps: it saves tokens and loses nothing.

The example is a small app that counts glasses of water. Make a **new empty folder**, open a terminal in it and start `claude`.

### Step 1: What should it do?

```text
/solid:go an app that counts my glasses of water
```

- First you choose: **short** (about five questions, then a full draft with every assumption marked) or **thorough** (every point, one by one).
- Claude asks one question at a time and suggests an answer each time. Small questions at the end may come together.
- Reply "yes", give your own answer, or say "you decide".
- On the short way, after the third question, a **first sketch** opens in your browser: grey, with your own words, to click through. You say what is wrong or missing. On the thorough way it is offered.
- It may ask to add [settings for this folder](plugins/solid/settings-for-apps.json): Claude then runs the usual build and test commands without asking each time (they run the code of your project), git commands that throw away work are blocked, and it takes the model Sonnet, which uses up your limit more slowly. No works too.

**At the end** a second agent that hasn't heard your conversation reads the result and looks for gaps and contradictions. Then you get a one-page summary and say yes to it. Saved in `SPEC.md`.

### Step 2: How should it look?

```text
/solid:go
```

- Claude asks about your taste: apps you like, the feeling, what it must never look like.
- No colours in mind? It draws 3 or 4 palettes to choose from.
- Then it draws your main screen in 3 or 4 styles. Pick one or mix them: "A with the buttons of C".

**At the end** you see a drawing of every screen and say yes. Saved in `DESIGN.md`.

### Step 3: How will it be built?

```text
/solid:go
```

- Claude proposes the technology, names what costs money, and sets the order of building.

**At the end** you read it and say yes. Saved in `PLAN.md`. There is no app yet.

### Step 4: Build it, piece by piece

```text
/solid:go
```

Each time, it builds one piece:

1. It thinks the whole piece through, writes the tests, then the code.
2. It compares the screen with your approved drawing.
3. A second agent reviews the work. You are told when an existing test was changed.
4. It asks "Shall I save this piece?": save it, try it first (it starts the product for you), or not yet.

The first piece is the empty app with your colours and icon. Type `/clear` and `/solid:go` again for each next piece. Was it cut off, for example by a used-up limit? `/solid:go` goes on where it stopped. When the plan is done, it leads you online or to the store.

**Don't want to be asked each time?** Once your first real feature is saved, type `/solid:build all`. You say yes once, then the next pieces are built, reviewed and saved one after the other. It stops when it needs you.

### Later

Write behind `/solid:go` what you want. It first says how it understood you; a wrong guess is put right with one word.

| You want | Type |
|---|---|
| Repair something (it first looks whether your spec really says so; if yes, it starts at once) | `/solid:go the counter doesn't reset at midnight` |
| Correct a typing mistake or a colour (the quick way, without the long steps) | `/solid:go it says Wensday on the start page` |
| Something new or different (a small wish needs only one yes, then it is built) | `/solid:go add a reminder` |
| Another look | `/solid:go rounder, warmer buttons` |
| Take the last piece back | `undo the last piece` |
| Set an unfinished piece aside | `put this piece aside` |

### If you want to choose yourself

`/solid:go` starts one of these for you. Each can also be typed by itself.

| You want | Type |
|---|---|
| A new product | `/solid:new <your idea>` |
| The look, the plan, the next piece | `/solid:design`, `/solid:plan`, `/solid:build` |
| Something repaired, something changed | `/solid:fix <what is wrong>`, `/solid:change <your wish>` |
| Have your own change by hand checked | `/solid:fix I fixed it myself` |
| Have an older look checked against [the principles](plugins/solid/guides/look.md), see sketches with every point put right, and have it rebuilt after your yes | `/solid:design review` |
| Go on with a project you already have | `/solid:adopt` (see below) |
| Is everything in order? Tidy the code | `/solid:check` |
| The newest checks from this plugin | `/solid:update` |

### You already have a project?

Open its folder, start `claude` and type `/solid:go`. It works with any technology.

1. Claude looks at the project, runs its tests and tells you what it found. Nothing is changed.
2. On your yes it writes down what your product does today (`SPEC.md`), how it looks and how it is built, on a branch of its own. It asks where the code doesn't tell what you want.
3. You correct it and approve it. From then on `/solid:go` works as above.

Your code, folders and packages stay as they are. Rows without a test are listed as known gaps; only new and changed things need their tests. A big project is taken over area by area.
The automatic comparison with a drawn design is not there for such projects.

### Good to know

- **Stop at any time.** Your answers are saved. Open the same folder and start `claude`: it tells you when you last saved and what, how many pieces are done, and what comes next.
- **Building uses the most tokens.** Keep your first app to 2 or 3 features, and use Sonnet: type `/model sonnet` if another model is on.
- **You approve** the spec, the design, the plan and every commit. Nothing goes online unless you say so.

## What it builds with

| For | Technology | Needed on your computer |
|---|---|---|
| Websites | Nuxt 4, TypeScript, plain CSS | Node.js 22 or newer; Chrome or Edge |
| Android and iPhone apps | Flutter, or .NET MAUI if you know C# | Flutter 3.50, or .NET 11 with the MAUI workload; for iPhone a Mac |
| Shared data, logins, emails, an office page | Django 6, Django Ninja, PostgreSQL | Python 3.12 or newer; the database comes by itself, nothing to install |

You have a preference? Say so in the interview. Each technology is [one folder](plugins/solid/kits/README.md); another one can be added the same way.

## How far it is

This is an early version, tried out mostly on Windows.

| Part | State |
|---|---|
| Flutter apps, websites | Test products built, all checks green |
| Several pieces in one go (`/solid:build all`) | Tried once: two pieces of a website, built, checked and saved without a question in between |
| Projects you already have | Taking over tried on two real projects (.NET MAUI, Flutter); in a copy of the Flutter one a new feature was built on, with tests and review; no pictures there, the look is compared by reading |
| .NET MAUI apps | First screens and one whole feature built: entry, refusals, saving, list, with tests and review; not yet tried on a phone |
| Big projects | Spec, design, plan and first screen tried; not further |
| Django server | Tested alone with PostgreSQL, not yet inside a whole product |
| Server going online (`tool/upload.sh`) | Tried on a test machine with Docker: first upload, new versions without a break, ten planted failures, backups and bringing them back. Not yet on a rented server with a real address |
| Website going online | The way over SSH tried against a made-up host; Cloudflare not tried yet |
| Files for the stores | Android files are built and signed on a test machine; never yet handed in at a store. iPhone: only a guide |
| The customer who tries your website | Tried on one test website |
| Is it better than without solid? | [Not measured yet](proof/README.md) |
| Linux | The checks, a new website and a new server tested; no whole product yet |
| Mac | The checks run there on a test machine; no whole product yet |
| Real phones, store release | Not tested yet |

## What keeps it solid

- **Tests come first**, for the lines of the spec that a test can judge; the rest is on a list for you to check by hand.
- **It looks like the approved design:** a colour or size that is not in it blocks the commit. Finished screens are laid over the approved picture;
  see both side by side in `build/look/index.html`. Pictures of MAUI apps need Windows.
- **One check blocks a bad commit:** untested spec lines, files that were forgotten in the commit, a feature the plan left out, a drawn screen that was never checked, forgotten memory clean-up, code in the wrong place,
  packages nobody decided on.
- **Several pairs of eyes:** one reads the spec without knowing the conversation, one writes the tests of risky parts without seeing the code, one reviews every piece, one looks for the cause when a repair failed twice, and before a website goes online a "customer" tries it who knows nothing about it.
- **GitHub checks every upload too,** if you want a private copy there: on a clean machine, not only on yours.
- **Going online takes one yes, each time.** You see what would go out; exactly that goes out. It looks at the real address afterwards, and the version before comes back if the new one doesn't work. Two exceptions: if stored data was changed, you decide first, because what people entered since then would be taken out; and an app on a phone can't be taken back.
- **Passwords and keys stay out of git:** a commit that holds one is stopped, and old commits are searched before you go online.
- **Your work stays:** with the settings from step 1, the usual git commands that throw away unsaved work are blocked, and an update must still open the data of the version before.
- **The drawing is measured** before you approve it: text that is hard to read or cut off, buttons too small to tap, spaces off the grid, too many text sizes, two main buttons on one screen, no room for longer words.
- **Screens are tested** on a small phone and in dark mode; Flutter apps also with large text and, if needed, right to left, websites also on a computer. MAUI screens only on Windows, and less of it: [what each check covers](plugins/solid/kits/README.md).

## Licence

[MIT](LICENSE): use it for anything, as long as the copyright notice stays in it.

## Credits

The interview builds on the "grilling" skill by [Matt Pocock](https://github.com/mattpocock/skills); the design pages use Google's Roboto and Material
Icons. See [THIRD-PARTY-NOTICES.md](plugins/solid/THIRD-PARTY-NOTICES.md).
