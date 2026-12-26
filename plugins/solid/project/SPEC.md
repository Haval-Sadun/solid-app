# {{AppName}}: Spec
Version: 0.1 · Status: DRAFT · Date: {{YYYY-MM-DD}}

Kind: {{website | phone app | both}}, {{data shared between people: yes | no}}

> **What** it does, in everyday words. No technology here. Written by `/solid:new` and `/solid:change`, approved by you.

## 1. Goal
{{2–3 sentences: who has which problem, how the product solves it, how you notice that it works.}}

## 2. Users
| Role | Who | What they mainly do |
|---|---|---|
| {{Customer}} | {{anyone}} | {{books an appointment}} |

## 3. Screens
| ID | Screen | Purpose | Features |
|---|---|---|---|
| S01 | {{Home}} | {{free times at a glance}} | F01 |

The look is in `DESIGN.md`.

## 4. Features
> **One feature = one user goal.** Every `v1` feature has at least one row that works and one that fails, with
> **real values** ("Haircut, Tue 14:00"), never "valid input". `later` features only need a title.

### F01 {{Feature name}}
As a **{{role}}** I want **{{action}}** so that **{{benefit}}**.

| # | Given | When | Then |
|---|---|---|---|
| 1 | {{start state}} | {{action}} | {{visible result}} |
| 2 | {{something goes wrong}} | {{action}} | {{visible result}} |

Release: v1 · Rules: BR01 · Screens: S01

### F02 {{Feature for later}}
Release: later

## 5. Rules
- **BR01** {{One clear sentence with numbers, units and limits.}}

## 6. Data (in plain words)
| Thing | Fields | Required? | Shared between people? | Notes |
|---|---|---|---|---|
| {{thing}} | {{field}} | yes / no | yes / no | {{limits, format}} |

## 7. Quality
- **NFR01** {{e.g. usable with one hand on a small phone}}
- **NFR02** {{e.g. German and English}}

## 8. Out of scope
- {{things somebody might expect but that are not built}}

## 9. Open
**Questions** (empty before APPROVED)
- {{question}}

**Assumptions** (suggested by the AI, accepted with your approval)
- {{assumption}}

**To be answered before going live**
- {{money, legal or personal-data point}}

## 10. Checklist (every line ticked, with the answer in a section above, or "n/a")
**People and data**
- [ ] Do users need an account? If yes: sign up, log in, forgotten password, delete the account (the stores demand it)
- [ ] What must be seen by more than one person or device, and by whom?
- [ ] Which personal data is stored, for how long, who can see it?
- [ ] Who changes the content (prices, texts, opening hours), and how?

**Every screen**
- [ ] First start, nothing there yet, loading, error, no internet
- [ ] Question before something is deleted for good

**Bookings or orders (if any)**
- [ ] What, how long, how far ahead, latest moment, cancelling
- [ ] Opening hours, breaks, holidays; one person or several at once
- [ ] Two people choose the same thing at the same moment

**Contact with the user**
- [ ] Which events notify whom, and how (on the phone, by email)?
- [ ] Which phone permissions, and what happens when the user says no?

**Money and law**
- [ ] Is anything paid, in the app or outside it? Ads?
- [ ] Who supplies the privacy policy and other legal texts? Which countries?
- [ ] Is it meant for children?

**Around it**
- [ ] Languages now and later; a language written from right to left?
- [ ] App: Android, iPhone or both; phones only or tablets too?
- [ ] Website: its address, is there an old one, what should people search for to find it, imprint and privacy page (who writes them)?
- [ ] Name; who supplies photos and texts?
- [ ] Who tests it before it is published?

## Changes
| Version | Date | What changed | Why |
|---|---|---|---|
| 0.1 | {{date}} | first draft | n/a |
