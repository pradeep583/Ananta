# Akhada: mission and vision (working name; 2026-12-16)

## 1. Mission
Help a person who lifts decide what to train today, train it with few taps, and see real progress, calmly and offline.

## 2. Vision
Open the app, know in 3 seconds what to train, how the week looks and how hard the last sets were. Someone told "train legs today" starts a workout in under 10 seconds with no explanation. Growth feels earned: it only goes up, rest days count, nothing punishes.

## 3. Principles (from CLAUDE.md and D1 to D20)
Weekly planner first (D19): plan, train, growth. One idea per screen, labels 8 words or fewer. Gym only; no calories or body weight (D1). XP and levels never fall; no streak loss; no guilt copy. Everything on the phone, rule-based, honest about what it is (D20). Sources or "App default", never invented claims (D9). Original art; no franchise names. Free tools only; ask before libraries or cost.

## 4. Are we aligned? (honest check, from files and runs; phone use is unmeasured)
| Goal | Status | Evidence |
|------|--------|----------|
| Know what to train today | PARTLY | Planner + This week exist [ran: 639 tests]. Not seen on a phone. Today recap/Strength layout had defects in v19 |
| Start in under 10 s, 3 taps per set | PARTLY | Test path Start, Log set, rating = 3 taps [ran widget test]. Emulator tap count never finished |
| Progress feels earned | PARTLY | Levels/high-water rules exist and tested; game look not built (S2/R7) |
| Calm, clean, good-looking | NOT YET | Owner says it still feels flat/rushed. v19 critic: still template-like. Biggest gap |
| No guilt, rest counts | ACHIEVED in rules | Domain tests; skip wording "Moved to", banned-word test |
| Honest evidence | ACHIEVED | evidence.md: 3 confirmed, 3 partly, several claims unsupported and labelled |
| Personalisation | PARTLY | 5 rules written and tested on synthetic data; unproven on real sessions |
| Works fast on the owner's phone | UNKNOWN | Only the early spike (60 fps); nothing since |
**Where we drifted:** three rounds of look changes (Chalk/Mitti, accents, body art) before the core loop was proven on a phone. The owner's pause (S1) fixed the order.

## 5. Improvements needed (priority)
1. Prove the loop on a phone: use v20 for real workouts; fix what breaks (bugs before looks).
2. Sheet bug, then one coherent dark look, one button set, one icon set, motion fixed (= v21 task).
3. Today answers three questions in 3 s (what to train, week status, last effort) with data, not demo.
4. Session: no dead space, entry always reachable, rating visible at large text.
5. Measure: cold start, frame times and taps on the owner's phone each release.
6. Game layer only after (2) and (3): rank emblem, XP bar, muscle map with set rings (S2, two mockups first).
7. Learning rules: review after 5+ real sessions; drop any that do not help.

## 6. Next versions
- v21 Look and feel foundation (docs/specs/v21-task.md).
- v22 Fixes from real workouts + Today/Session layout defects + goal check on emulator (tap and word counts).
- v23 S2: Today in the game look (D18), two mockups first, owner chooses.
- v24 Growth and Muscles polish; decide body art (keep or simplify).
- Later: Fuel/nutrition (HELD per owner; needs verified portions and dietitian-level sources), facts library (D7), weekly recap, backup/export.

## 7. How we work (token-efficient)
Small steps, one owner per file, targeted tests per step, full suite once per release, screenshots only at the end, no agent unless the job is large and independent. Stop at a green tree and write NEXT.md.
