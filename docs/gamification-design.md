# Akhada game design

Phase 0C draft, awaiting review. Read before any UI work. Evidence: [research-gamification.md](research-gamification.md). Nothing here is tested; all numbers are starting values.

**The idea:** an *akhada* is a traditional Indian training ground. You build yours by showing up. It only grows.

## 1. Hard rules

1. **XP never decreases.** Levels, ranks and unlocks are permanent.
2. **No streaks**, so none can be lost.
3. **Rest days count.**
4. **No penalties** and no penalty quests.
5. **No guilt copy**, no countdowns, no fake urgency.
6. **Notifications off** by default.
7. **No paying for XP** or for repairing anything.
8. **No XP** for food logging, calories, body weight, weight lifted, personal records, session length or opening the app.
9. The game can be switched off without losing data.

## 2. XP

| Source | XP | Limit |
|---|---|---|
| Finish a session with at least 1 set | 100 | Once a day |
| Each logged working set | 10 | 20 sets a day |
| Meet your weekly goal | 150 | Once a week |
| Rest day, in a week with at least 1 session | 20 | 4 a week, added when the week closes |
| Comeback session | 150 | See section 6; once per 30 days |

Most a single session can earn: 300. The limits stop extra volume from being rewarded.

**Keeping "never decreases" true**
- XP is fixed when you tap Finish. Deleting or editing sets later removes nothing.
- Sets added later the same day can add XP up to the daily limit.
- Store the highest level reached; a change to the curve must never lower it.
- "Delete everything" is the only reset, because you asked for it.

## 3. Level curve

XP from level L to L+1: **200 + 40 × (L − 1), capped at 1,400.**

Estimated time at 15 sets a session, weekly goal met, rest XP included:

| Level | Total XP | 2×/week | 3×/week | 5×/week |
|---|---|---|---|---|
| 2 | 200 | first session | first session | first session |
| 5 | 1,040 | 1.4 wk | 1.1 wk | 0.7 wk |
| 12 | 4,400 | 6 wk | 4.5 wk | 3 wk |
| 22 | 12,600 | 17 wk | 13 wk | 9 wk |
| 31 | 23,400 | 32 wk | 24 wk | 16 wk |
| 50 | 50,000 | 68 wk | 51 wk | 35 wk |

No level cap. After level 31 every level costs 1,400, about 1.4 weeks at 3×.

## 4. Ranks and unlocks

| Rank | Level | Meaning | Appears in your akhada |
|---|---|---|---|
| Naya | 1 | newcomer | turned soil |
| Shagird | 5 | student | *nal*, a stone lifting ring |
| Pattha | 12 | trainee | *jori*, a pair of clubs |
| Pehlwan | 22 | wrestler | *mallakhamb*, the wooden pole |
| Ustad | 50 | master | a neem tree for shade |

- Flat line art in ink, one orange detail. No characters, no fantasy armour, no glow.
- One unlock per screen. The akhada view lives in Progress.
- Religious imagery is deliberately left out.
- **To verify with people who know akhada culture:** that these words and objects are used correctly and respectfully. **Unverified.**

## 5. Per-exercise levels

- 1 exercise XP per working set, at most 6 counted per exercise per day.
- Sets needed to reach level n: **3 × n × (n − 1)**.

| Level | 2 | 3 | 5 | 10 | 20 |
|---|---|---|---|---|---|
| Total sets | 6 | 18 | 60 | 270 | 1,140 |
| At 9 sets a week | 1 wk | 2 wk | 7 wk | 30 wk | 127 wk |

Shown on the exercise detail screen as "Squat · level 5". Level measures practice, **not strength**, and never suggests adding load.

## 6. Comeback after 7 or more days

```
┌──────────────────────────────┐
│ Good to see you.             │
│ Your akhada is as you left it│
│ Pattha · level 14            │
│                              │
│ A small start:               │
│ 1 set of Goblet squat        │
│ Go lighter if you like.      │
│                              │
│ ┌──────────────────────────┐ │
│ │     Start small quest    │ │
│ └──────────────────────────┘ │
│   Do a normal workout        │
│   Not today                  │
└──────────────────────────────┘
```

- Exercise: the one they did most; editable.
- Finishing any session here gives the **150 XP** comeback bonus, once per 30 days.
- After 14 or more days, ask once: "Keep 3 sessions a week, or make it 2?"
- Never show days away, lost anything, or an old goal marked missed.
- "Not today" closes it for that day with no follow-up.
- A line under the bonus: "Welcome-back bonus". No multiplier, no timer.

**Risk:** a comeback bonus could reward gaps. It is small and limited for that reason.

## 7. Quests

- Optional, at most one at a time. Examples: "Try one new exercise", "Two sessions this week", "Log how a workout felt".
- No expiry penalty; an unfinished quest quietly gives way to a new one.
- No daily quests. No quests about food, weight or training harder than planned.

## 8. Session-end screen

```
┌──────────────────────────────┐
│ Push day                     │
│ 42 min      15 sets          │
│ Bench press: 3 sets at 40 kg │
│                              │
│ +250 XP                      │
│ Level 13 ▓▓▓▓▓▓▓░░░  → 14    │
│                              │
│ How did it feel?             │
│  Easy    Fine    Hard        │
│                              │
│ Done for today.              │
│ ┌──────────────────────────┐ │
│ │           Done           │ │
│ └──────────────────────────┘ │
└──────────────────────────────┘
```

1. Summary appears at once; Done is tappable from the first frame.
2. XP bar fills.
3. If a level or unlock happened, one line and one drawing. Several at once are combined into one.
4. "Done for today." Done returns to Train, which now reads "Done for today".

No share prompt, no next quest, no upsell, no rating request.

## 9. Smoothness spec

| Moment | Duration | Motion | Haptic (Android) |
|---|---|---|---|
| Press | 100 ms | opacity | none |
| Set done | 150 ms | tick opacity and scale 0.9→1 | light system "confirm" |
| Rest over | 200 ms | opacity | two short pulses |
| Sheet in / out | 250 / 200 ms | translateY, ease-out / ease-in | none |
| XP bar fill | 300 ms | scaleX | none |
| Level up | 300 ms | opacity and translateY 8px | one medium click |
| Unlock drawing | 300 ms | opacity | none |

- Each step 300 ms or less; the whole end sequence 900 ms or less; a tap skips it.
- No spring, bounce, confetti or particles.
- **Haptics:** use `performAndroidHapticsAsync` with system types; on web a short vibration where supported, otherwise nothing. Off switch in Settings.
- **Sound:** off by default; if on, one soft sound under 400 ms for rest end and level up, never stopping the user's music (**to test**).
- **Reduce motion:** values change instantly, bars appear full, no translation or scale. Haptics follow their own switch.

## 10. Performance budget for game animations

| Item | Limit |
|---|---|
| Animated properties | `transform` and `opacity` only |
| Frame rate | 60 fps; fail below 55 or over 5% dropped at 4× CPU |
| Layers moving at once | 3 |
| Game code | lazy chunk, 30 KB compressed or less |
| Each rank drawing | SVG, 10 KB or less |
| Completion screen interactive | within 100 ms of Finish |
| Animation libraries | none added for the game |

XP numbers cross-fade from old to new; no per-frame counting up, which redraws text.

## 11. Calm mode, game off, notifications

- **Calm mode** hides XP numbers, levels and the level-up moment along with food numbers and weight. XP still accrues silently.
- **Game off** hides all of section 2 to 8 but keeps the data.
- **Notifications:** off. If turned on: you pick days and time, one a day at most, plain text ("Push day is planned for today"), never XP, rank or absence. Web needs separate web push; not planned.

## 12. Anti-slop check

- [ ] No confetti, particles or screen shake
- [ ] No neon, glow or gradient
- [ ] No timers, "last chance", or limited-time rewards
- [ ] No badge wall, red dots or trophy shelf
- [ ] One celebration per session at most
- [ ] No locked feature behind a level
- [ ] No comparison with other people
- [ ] Copy reads like a calm coach, not a game announcer

## 13. What to measure

With consent, and without tracking food or weight for the game: share of users finishing a session in weeks 2, 4 and 12; return after a 7-day gap; how often the game is turned off; a short question, "Does this make training feel better, worse or no different?" If possible, compare game on and off. If it does not help, remove it.
