# solid: from an idea to a tested website or app

A plugin for [Claude Code](https://code.claude.com). You describe your idea and answer questions. Claude writes down what it should do, finds the look
together with you, makes the plan, and builds one tested piece after the other.

It makes **websites**, **phone apps** and, where people share data, the **server** behind them.

You don't need to know how software is structured. You do need to decide what it should do and how it should look, try it out, and take care of
accounts, costs and legal texts yourself.

## Install (only once)

You need [Claude Code](https://code.claude.com) and [git](https://git-scm.com) (on Windows [Git for Windows](https://git-scm.com/downloads/win)). In a terminal:

```text
claude plugin marketplace add Haval-Sadun/solid-app
```
```text
claude plugin install solid@solid-app
```

Everything else can wait: the first build step helps you with what your project needs.

## Walkthrough

The example is a small app that counts glasses of water. Make a **new empty folder**, open a terminal in it and start `claude`.

### Step 1: What should it do?

```text
/solid:new an app that counts my glasses of water
```

- Claude asks one question at a time and suggests an answer each time. Small questions at the end may come together.
- Reply "yes", give your own answer, or say "you decide".
- It may ask to add [settings for this folder](plugins/solid/settings-for-apps.json): a short list of allowed commands, so that it interrupts you less often, and the model Sonnet, which uses up your limit more slowly. No works too.

**At the end** you get a one-page summary and say yes to it. Saved in `SPEC.md`.

### Step 2: How should it look?

```text
/solid:design
```

- Claude asks about your taste: apps you like, the feeling, what it must never look like.
- No colours in mind? It draws 3 or 4 palettes to choose from.
- Then it draws your main screen in 3 or 4 styles. Pick one or mix them: "A with the buttons of C".

**At the end** you see a drawing of every screen and say yes. Saved in `DESIGN.md`.

### Step 3: How will it be built?

```text
/solid:plan
```

- Claude proposes the technology, names what costs money, and sets the order of building.

**At the end** you read it and say yes. Saved in `PLAN.md`. There is no app yet.

### Step 4: Build it, piece by piece

```text
/solid:build
```

Each time, it builds one piece:

1. It thinks the whole piece through, writes the tests, then the code.
2. It compares the screen with your approved drawing.
3. A second agent reviews the work.
4. It asks "Commit?": save it, try it first (it starts the product for you), or not yet.

The first piece is the empty app with your colours and icon. Type `/solid:build` again for each next piece. When the plan is done, it leads you online or to the store.

### Later

| You want | Type |
|---|---|
| Repair something | `/solid:fix the counter doesn't reset at midnight` |
| Something new or different | `/solid:change add a reminder` |
| Another look | `/solid:design rounder, warmer buttons` |
| Go on with a project you already have | `/solid:adopt` (see below) |
| Is everything in order? Tidy the code | `/solid:check` |
| The newest checks from this plugin | `/solid:update` |

### You already have a project?

Open its folder, start `claude` and type `/solid:adopt`. It works with any technology.

1. Claude looks at the project, runs its tests and tells you what it found. Nothing is changed.
2. On your yes it writes down what your product does today (`SPEC.md`), how it looks and how it is built, on a branch of its own. It asks where the code doesn't tell what you want.
3. You correct it and approve it. From then on `/solid:change`, `/solid:fix`, `/solid:build` and `/solid:check` work as above.

Your code, folders and packages stay as they are. Rows without a test are listed as known gaps; only new and changed things need their tests. A big project is taken over area by area.
The automatic comparison with a drawn design is not there for such projects.

### Good to know

- **Stop at any time.** Your answers are saved. Open the same folder and start `claude`: it shows where your project stands and what to type next.
- **Type `/clear` between steps**, also after every piece. It saves tokens and loses nothing.
- **Building uses the most tokens.** Keep your first app to 2 or 3 features, and use Sonnet: type `/model sonnet` if another model is on.
- **You approve** the spec, the design, the plan and every commit. Nothing goes online unless you say so.

## What it builds with

| For | Technology | Needed on your computer |
|---|---|---|
| Websites | Nuxt 4, TypeScript, plain CSS | Node.js 22 or newer; Chrome or Edge |
| Android and iPhone apps | Flutter, or .NET MAUI if you know C# | Flutter 3.50, or .NET 11 with the MAUI workload; for iPhone a Mac |
| Shared data, logins, emails, an office page | Django 6, Django Ninja | Python 3.12 or newer |

You have a preference? Say so in the interview. Each technology is [one folder](plugins/solid/kits/README.md); another one can be added the same way.

## How far it is

This is an early version, tried out on Windows only.

| Part | State |
|---|---|
| Flutter apps, websites | Test products built, all checks green |
| Projects you already have | Taking over tried on two real projects (.NET MAUI, Flutter); building on in them is not tried yet |
| .NET MAUI apps | First screens built; building features with their tests is not proven yet |
| Big projects | Spec, design, plan and first screen tried; not further |
| Django server | Tested alone, not yet inside a whole product |
| Mac, Linux, real phones, store release | Not tested yet |

## What keeps it solid

- **Tests come first**, for the lines of the spec that a test can judge; the rest is on a list for you to check by hand.
- **It looks like the approved design:** a colour or size that is not in it blocks the commit. Finished screens are laid over the approved picture;
  see both side by side in `build/look/index.html`. Pictures of MAUI apps need Windows.
- **One check blocks a bad commit:** untested spec lines, a drawn screen that was never checked, forgotten memory clean-up, code in the wrong place,
  packages nobody decided on.
- **Screens are tested** on a small phone, in dark mode, with large text and, if needed, right to left; websites also on a computer.

## Licence

[MIT](LICENSE): use it for anything, as long as the copyright notice stays in it.

## Credits

The interview builds on the "grilling" skill by [Matt Pocock](https://github.com/mattpocock/skills); the design pages use Google's Roboto and Material
Icons. See [THIRD-PARTY-NOTICES.md](plugins/solid/THIRD-PARTY-NOTICES.md).
