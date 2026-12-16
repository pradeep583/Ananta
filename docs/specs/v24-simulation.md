# v24 plan: one-week customer simulation and review (NOT STARTED)

Goal: feel the product the way a real person would over 7 days, find what is confusing, slow or wrong, and fix the top issues. Honest limit: a simulation is scripted and cannot replace the owner's own use on the phone; it checks logic, layout and flow, not taste or speed.

## Method (no new packages)
- A test-driven simulation in test/simulation_week_test.dart using the real app (AkhadaApp) with an injected clock (AppData(db, clock:)), advancing day by day for 7 days.
- Three personas, each run for 7 days, each on a fresh database:
  1. Beginner, 3 days a week (Mon, Wed, Fri), rates sets mostly Good, skips one day (Wed) to test re-plan wording.
  2. Intermediate, 5 days a week, uses Hard often, does one extra exercise, deletes one set and undoes.
  3. Casual / erratic: opens the app 7 days, trains 2 days, once abandons a workout midway (Resume), uses calm mode and game-off on day 4.
- Each day the script does what a person does: open Today, read what is shown, tap Start, log sets (taps counted), rate, finish, look at Summary, open This week, sometimes Growth/Muscles. Record: taps to first rated set, screens visited, text shown on Today (words), the planner's reason line, XP/level, week rings state.

## Checks (assert, not just look)
- XP and levels never decrease across days; no streak loss; rest days and skipped days show calm words only (banned-word scan on every rendered screen: missed, behind, lazy, fail, penalty, should have).
- Planner: the week status adds up (remaining = target - done), no day over the session cap, a skipped day moves sets with "Moved to ..." and carry-over; the plan changes sensibly after real training (muscles trained recently show recovering, then rested after the gap).
- Today's three questions answered from data on day 1, 4 and 7 (what to train; week status; last effort), counted in words and taps.
- Learning rules (docs/specs/s1-learning-rules.md) fire only after their N sessions and show at most 2 notes.
- Calm mode hides XP and rings numbers; game off hides the game; both persist.
- No overflow or exceptions at 100% and 200% text, dark and light, on days 1, 4, 7 (screenshots at 360x800 for day 1, 4, 7 of persona 1 only: at most 9 images).

## Review output
docs/research/week-simulation.md: per persona and day a 3-line log; a table of findings (problem | where | severity | fix); what the simulation could NOT test (real speed, hands, motivation, notifications, TalkBack). Then fix the top 5 findings, rebuild as v24, update progress.md and NEXT.md.
Do not start before the owner confirms v23 on the phone, unless told to.
