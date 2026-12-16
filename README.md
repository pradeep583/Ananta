# Ananta

A native Android gym tracker with a calm side: a weekly plan that fits your recovery, fast set logging,
and a quiet game (levels, ranks, muscle levels) you can turn off. Built in **Flutter**, offline, no account,
no ads, no cloud. Food is tracked in portions only (protein, veg/fruit, carbs, water), never calories or body weight.

> "Ananta" is the current name. It was "Akhada" while the project was a working title, so the Android
> package id (`app.akhada.akhada`), the database file and some Dart class names still say `akhada`.
> That is on purpose: changing them would stop updates installing over an old build and hide saved data.

## Status

Phone builds are numbered (`release/ananta-v<N>.apk`, not stored in git). Current: **v25**. Not yet run on
the owner's phone since the v20 series, so **speed, real-hand use and TalkBack are unverified**. Everything
else below was run in tests. See [docs/progress.md](docs/progress.md) for the log and
[docs/NEXT.md](docs/NEXT.md) for what comes next.

## What it does

- **Today:** one clear answer to "what do I train?" (from the weekly planner), the week as seven muscle rings, your last session.
- **This week:** the plan day by day, why each exercise is there, skip a day and the plan moves.
- **Session:** log a set in one tap, rest timer, a next-weight suggestion, a one-tap "Back to my heavy weight".
- **Muscles and Growth:** seven muscle groups with levels, personal bests, strength trend, calendar.
- **Game (optional):** XP and levels never go down, no streak loss, rest days count. Calm mode hides XP and numbers; the game has an off switch.

## Repository map

| Path | What it is |
|---|---|
| `flutter/` | The app. `lib/domain/` is pure Dart (rules, planner, XP), `lib/data/` Drift/SQLite, `lib/design/` tokens and components, `lib/screens/` UI, `test/` ~650 tests. |
| `docs/` | Decisions, research, specs, progress. Start with [docs/README.md](docs/README.md). |
| `app/` | An earlier Vite web slice. **Reference only** (tokens, copy, timing). Do not reuse its code. |
| `spikes/` | Phase 1 web-stack spikes, kept as evidence for the Flutter choice. |
| `CLAUDE.md` | Working rules for the AI assistant (and a good summary of the rules for people). |
| `DESIGN_BIBLE.md` | The visual rules every screen must follow. |

## Run, test, build

Needs Flutter (3.50 beta channel was used) and the Android SDK.

```powershell
cd flutter
flutter pub get
flutter analyze
flutter test                                   # about 1 minute
flutter build apk --release --split-per-abi    # arm64 is the one for modern phones
```

Longer customer simulations (3 and 6 months of data) are opt-in:

```powershell
flutter test test/simulation_long_test.dart --dart-define=SIM_WEEKS=12
```

Screenshots without a device: `flutter test tool/v24_shots.dart` renders the real screens with demo data
into `docs/mockups/`. Phone speed must still be measured on a real phone in release or profile mode.

## Rules that never change (details in CLAUDE.md and docs/decisions.md)

- XP and levels never decrease. No streak loss, no penalty quests, no guilt copy. Notifications are off by default.
- Rank, level and XP rules are pure Dart with unit tests, so they can move to web.
- Design tokens live in one file (`flutter/lib/tokens.dart`). Dark-first game look, calm content, no glass, blur or glow.
- All figure art is original. Fonts need a Rupee glyph fallback.
- Personalisation is on-device and rule-based. The app says so and makes no cloud or AI claims.
- Training numbers that are not backed by a source are labelled "App default, adjustable" (see docs/research/evidence.md).

## How the owner and the assistant work

- Work in phases; each phase ends with an update to `docs/progress.md`, raw test and build output, a list of what is unverified, and a stop for approval.
- Branches: `main` is what the owner has approved. `partner` is where the assistant pushes work for review. The owner reviews and merges to `main`. No other branches.
- Never claim something works without running it.

## Licences and sources

Libraries: Drift, sqlite3, path_provider (MIT / BSD style, free). Fonts: Barlow and Barlow Condensed (SIL OFL).
Research sources and their confidence are listed in `docs/research/evidence.md`.
