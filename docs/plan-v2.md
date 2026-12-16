# Akhada: plan after the owner's first real feedback (2026-12-15)

## Why we are building it
A gym log and calm food tracker that works offline, needs no account and costs nothing. Log fast,
see how to do a movement, stop without guilt. The game is an *akhada*, a training ground you build by
showing up: XP and levels only go up, and there are no streaks to lose.

## Purpose (owner, 2026-12-15)
Someone tired from a 9 to 5 job goes to the gym. They want to see how they level up every day, stay
consistent towards their goal, and build their health carefully. The app should need few taps and do
the thinking for them (prefilled sets, a suggested next weight, a plan for the day), so they keep
moving forward, build a physique and look after their body.

## What the owner reported
1. A new user cannot tell what to do. The app feels like a puzzle.
2. The game is hard to see.
3. No special animations, weak transitions, smoothness very bad.
4. Too much text for a phone.

## Plan
| Step | Change | Fixes |
|---|---|---|
| A (now) | Ask Android for the screen's fastest refresh rate | 3 |
| A (now) | Full-width page slide, cards arriving one after another, press shrink, XP counting up | 3 |
| A (now) | Today: level card, one workout card with one button; the rest folded away | 1, 2, 4 |
| A (now) | A welcome screen that says what the app is, before the questions | 1 |
| B (next) | The same treatment for Eat, Progress and the workout screen: fewer words, pictures first | 1, 4 |
| C | Bigger rewards: level-up moment, training ground that visibly grows | 2 |
| D | Edit past sets, finish yesterday's workout, export and restore | trust |

## Not known yet
Whether the refresh-rate request is the cause of the poor smoothness. The phone was measured at 60 Hz
and supports more; only a test on the phone can confirm it. Flutter does not ask for the higher rate
itself ([flutter#160952](https://github.com/flutter/flutter/issues/160952), found by search, not read).

## Next phase (after v13)
- Daily levelling: XP earned today and this week on the Today card; Progress shows XP per week.
- Gamification: badges for milestones that cannot be lost, a bigger akhada that visibly grows.
- Low clicks: after Finish, offer the next day's workout; one-tap "same as last time" for a whole exercise.
- Health: a short daily check (sleep, energy) that changes the plan, never judges it.
- Drawings for the 27 text-only exercises (need figure poses and a coach to check the cues).
- Filters inside the muscle picker (Change), not only in All exercises.
