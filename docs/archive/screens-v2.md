# Akhada screens v2

Phase 3A draft for review (2026-12-14). No code. Tokens, motion and haptics:
[design-system-v2.md](design-system-v2.md). Game rules: [gamification-design.md](gamification-design.md).
Names, weights and foods are examples.

## 1. Research

All pages accessed 2026-12-14. **Read** = page opened and read. **Search only** = seen in a search
summary because the page refused the fetch or was not opened; treat as **unverified**. "Page date"
is what the page itself shows.

### Set logging and rest timers

| # | Claim | Source | Status, page date |
|---|---|---|---|
| R1 | Hevy adds the sets, weight and reps done before, and you adjust them | [hevyapp.com/features/track-workouts](https://www.hevyapp.com/features/track-workouts/) | Read, none |
| R2 | Hevy's rest timer starts when a set is marked done; per exercise, or off | same page | Read, none |
| R3 | Hevy can show previous values from any session or from the same routine; has a keep-awake setting | [hevyapp.com/features/workout-settings](https://www.hevyapp.com/features/workout-settings/) | Read, none |
| R4 | Hevy has warm-up, normal, failure and drop sets, and rep ranges in routines | [hevyapp.com/features/exercise-programming-options](https://www.hevyapp.com/features/exercise-programming-options/) | Read, none |
| R5 | Hevy's rest countdown has −15 s and +15 s | [help.hevyapp.com 35385404949143](https://help.hevyapp.com/hc/en-us/articles/35385404949143) | Search only |
| R6 | Strong: enter weight and reps, tick a checkbox | [help.strongapp.io/article/229](https://help.strongapp.io/article/229-my-first-workout) | Read, 2022-02-14 |
| R7 | Strong's timer starts after a set, 2:00 by default, with Skip and separate warm-up durations | [help.strongapp.io/article/231](https://help.strongapp.io/article/231-rest-timer) | Read, 2021-02-08 |

### Plans, overload and muscle focus

| # | Claim | Source | Status, page date |
|---|---|---|---|
| R8 | Strong graphs volume and estimated one-rep max | [App Store: Strong](https://apps.apple.com/us/app/strong-workout-tracker-gym-log/id464254577) | Read, none |
| R9 | Fitbod suggests workouts and lets you search exercises by muscle or equipment | [App Store: Fitbod](https://apps.apple.com/us/app/fitbod-gym-fitness-planner/id1041517543) | Read, none |
| R10 | Fitbod's "Swap" changes the day's focus (recovered muscles, push, pull, upper, lower, full body) | [help.fitbod.me 38318585683991](https://help.fitbod.me/hc/en-us/articles/38318585683991) | Search only |
| R11 | Fitbod shows a recovery percentage per muscle; the formula was not found | [help.fitbod.me 360006269014](https://help.fitbod.me/hc/en-us/articles/360006269014-Muscle-Recovery) | Search only (403) |
| R12 | Gymshark Training offers plans, your own workouts and a rest timer | [support.gymshark.com](https://support.gymshark.com/en-US/article/the-gymshark-training-app) | Search only (404 on fetch) |
| R13 | Apple's Fitness app shows training load and a Summary tab; it is not a set-by-set lifting log | [App Store: Apple Fitness](https://apps.apple.com/app/id1208224953) | Read, none |
| R14 | Apple lets you pause activity rings for rest days | same listing | Search only |

### Daily patterns and gentle game design

| # | Claim | Source | Status, page date |
|---|---|---|---|
| R15 | Duolingo: letting one lesson keep the streak raised day-14 retention 3.3% in their test | [blog.duolingo.com/improving-the-streak](https://blog.duolingo.com/improving-the-streak) | Read, 2020-11-19 |
| R16 | Duolingo offers a pause for a missed day (Streak Freeze), up to two held at once | [blog.duolingo.com/how-duolingo-streak-builds-habit](https://blog.duolingo.com/how-duolingo-streak-builds-habit) | Read, 2022-01-31 |
| R17 | Finch: small goals, a morning mood check, a pet that grows as you finish tasks | [App Store: Finch](https://apps.apple.com/app/id1528595748) | Read, none |
| R18 | Finch does count a daily streak, and repairs it with in-app stones | [help.finchcare.com Streaks](https://help.finchcare.com/hc/en-us/articles/37780736136205-Understanding-Streaks) | Search only (403) |

### Training science

| # | Claim | Source | Status, page date |
|---|---|---|---|
| R19 | ACSM 2026: about 10 sets per muscle a week for growth; about 80% of max, 2–3 sets, for strength; all major muscles twice a week | [acsm.org guidelines update 2026](https://acsm.org/resistance-training-guidelines-update-2026/) | Search only (403) |
| R20 | One-rep-max formulas can be off by 10% or more and diverge after about 10 reps | [Wikipedia: One-repetition maximum](https://en.wikipedia.org/wiki/One-repetition_maximum) | Read, edited 2026-10-18 |

**Not found:** a primary source for any exact "double progression" rule or load step; daily-tip
design in any of the seven apps; Duolingo's quest rules.

### What this means for Akhada (my conclusions)

| Conclusion | Because |
|---|---|
| Fill in last time's numbers | R1 (Hevy; Strong's pages did not say) |
| One tick logs a set and starts rest | R2, R6, R7: Hevy and Strong |
| Default rest 90 s, editable per exercise, −15 / +15 / Skip | Our v1 value; controls from R5, R7 |
| Show "last trained N days ago", not a recovery percentage | R11: no published formula, so a percentage would look more exact than it is |
| Let the user swap the whole day's focus in one tap | R10 |
| One logged set makes a session count | R15: a low bar helped |
| No streak at all, so nothing to freeze or repair | R16, R18 |
| Optional, skippable energy check-in | R17 |
| Show estimated 1RM only for 1–10 reps, labelled "estimate" | R20 |
| Double progression is **our design choice**, not a researched rule | none found |
| Add a **full-body** routine | R19: with 2 days a week, upper/lower or push/pull/legs trains each muscle only once. Needs your OK; your brief lists only the other three |

## 2. Rules shared by all screens

- **Navigation:** Today · Eat · Progress · Settings. "Train" is renamed **Today**. Quests and rank live
  inside Progress, with one line on Today. No fifth tab.
- **Offline:** everything is on the phone and the app has no networking library, so offline looks the
  same as online. No offline banner.
- **Loading:** only the first database read. Static grey rows after 150 ms, nothing shimmering.
- **Save error:** the value stays on screen with "Couldn't save that. Try again." and a Retry button.
- **Large text (200%):** rows wrap to two lines, steppers stack, the primary button stays pinned.
- **Reduced motion:** see the motion table in the design system.
- **Calm mode** hides XP, levels, ranks, quests and food counts. **Game off** hides XP, levels, ranks
  and quests. Data is kept in both.

Where a screen's table leaves out loading or offline, these shared rules apply.

## 3. Today

```
┌──────────────────────────────┐
│ Today                        │
│ 1 of 3 sessions this week    │
│──────────────────────────────│
│ Start light. You can add.  ✕ │  daily health line
│──────────────────────────────│
│ Energy?  [Low] [OK] [High]   │  optional
│                              │
│ Pull day            [Change] │
│ Back and biceps · about 40 min
│  Lat pulldown     3 × 8–12   │
│  40 kg                       │
│  Barbell row      3 × 8–10   │
│  30 kg                       │
│  Biceps curl      3 × 10–15  │
│  10 kg                       │
│ Legs: last trained 6 days ago│  nudge, text only
│ ┌──────────────────────────┐ │
│ │     Start pull day       │ │
│ └──────────────────────────┘ │
│ Today   Eat  Progress  Set.  │
└──────────────────────────────┘
```

**What gets suggested**, in order: (1) the next day in your routine's rotation; (2) if no routine,
the muscle groups trained longest ago; (3) only exercises your equipment and experience allow;
(4) energy: low = one set fewer and no load increase, OK = the plan, high = the plan plus one optional
exercise. [Change] always overrides, and the app never asks why.

| State | What shows |
|---|---|
| Empty (first day) | "Your first session." Three starter exercises, or "Pick muscles" |
| Rest day chosen | "Rest day. It counts." Link: Train anyway |
| Done already | "Done for today." Link: Add more |
| Back after 7+ days | Welcome-back screen from gamification-design.md §6; **no days-since nudges** |
| Loading / error | Shared rules; error keeps "Pick an exercise" usable |
| Large text | Exercise rows wrap; "about 40 min" drops to its own line |
| Reduced motion / offline | No motion on this screen / same |

**Taps to first logged set:** Start (1), Done (1) = 2. Motion: none beyond press. Haptic: none.

## 4. Focus picker (sheet from [Change] or "Pick muscles")

```
┌──────────────────────────────┐
│ What are you training?     ✕ │
│ Pick up to 3                 │
│ [Chest] [Lats ✓] [Upper back]│
│ [Shoulders] [Biceps]         │
│ [Triceps ✓] [Legs] [Core]    │
│──────────────────────────────│
│ Triceps pushdown     Triceps │
│ Overhead extension   Triceps │
│ Pull-up                 Lats │
│ Lat pulldown            Lats │
│ Seated row              Lats │
│ Dips                 Triceps │
│ ┌──────────────────────────┐ │
│ │     Use 4 exercises      │ │
│ └──────────────────────────┘ │
└──────────────────────────────┘
```

**Ranking:** show an exercise only if at least one of its **main** muscles is picked. Score = 2 ×
picked main muscles + 1 × picked helping muscles. Ties: least recently done first. So bench press
(triceps only helps) and lunges never appear for triceps + lats. The top 2 per picked group are
pre-ticked, at most 6.

| State | What shows |
|---|---|
| Empty (nothing picked) | "Pick a muscle group to see exercises." Button off |
| Fourth pick | "Up to 3. Remove one first." |
| No match for your equipment | "Nothing with your equipment. Show all" |
| Loading / error | List is built in; nothing to load. Save error: shared rule |
| Large text | Chips wrap to more lines; the list scrolls under them |
| Reduced motion / offline | Sheet appears without sliding / same |

**Taps:** Change, 2 chips, Use = 4 to build a workout. Haptic: none.

## 5. Session

```
┌──────────────────────────────┐
│ Pull day · 18 min          ⋯ │
│ ▓▓▓▓▓▓░░░░░░░░  4 of 9 sets  │
│──────────────────────────────│
│ ✓ Lat pulldown        3 of 3 │
│ Barbell row   1 of 3  [How]  │
│ Last time 30 kg × 10, 10, 9  │
│ Target   30 kg × 10 each     │
│                              │
│        30 kg  ×  10          │  display size
│   [−2.5] [+2.5]  [−1] [+1]   │
│                              │
│  W  20 kg × 8            ✓   │
│  1  30 kg × 10           ✓   │
│  2  30 kg × 10           ○   │
│ + Add set  + Warm-up  Note   │
│   Biceps curl         0 of 3 │
│ ┌──────────────────────────┐ │
│ │       Done, set 2        │ │
│ └──────────────────────────┘ │
│ Rest 1:12   [−15] [+15] Skip │
└──────────────────────────────┘
```

- **Auto-fill:** the same set number from last time, moved to the target if one is due. First time
  ever: a light starting weight, editable.
- **Next target (double progression, our choice):** each exercise has a rep range and a weight step
  (2.5 kg; 5 kg for leg press; editable). When every working set reaches the top of the range, add one
  step and go back to the bottom. Otherwise keep the weight and aim one rep higher. The app never
  lowers the weight by itself. Pull-ups and dips progress in reps first, then added kg.
- **Planned vs done:** warm-ups don't count. Skipping an exercise removes its sets from the plan.
  Extra sets show as "10 of 9"; the bar stays full.
- **⋯:** swap (offers the same main muscle), skip, move up or down, plate calculator, finish.
- **Plate calculator:** bar 20 / 15 / 10 kg; plates 25, 20, 15, 10, 5, 2.5, 1.25 per side.
  Example: 60 kg on a 20 kg bar = one 20 per side.
- **Personal best:** heaviest working weight, or most reps at that weight. The first session of an
  exercise is a starting point, not a best. One line under the set: "Best yet at 30 kg."
- **Note:** one line per set, typed.

| Case | Taps to log a set |
|---|---|
| Same as filled in | **1** |
| One weight step different | **2** |
| Weight and reps one step each | **3** |
| Big jump | hold a stepper to run it, then Done: **2**. Typing the number instead takes more |

| State | What shows |
|---|---|
| Empty (no exercises) | "Add an exercise to start." |
| App closed mid-session | Reopens on the same set; rest clock shows true time left |
| Loading / save error | Shared rules; the typed set is never lost |
| Large text | Steppers stack in two rows; set rows wrap; Done stays pinned |
| Reduced motion | Tick and bar change at once |
| Offline | Same |

Motion: tick 150 ms, bar 250 ms, rest bar 200 ms. Haptics: set done, rest over, best.

## 6. Exercise detail ([How])

```
┌──────────────────────────────┐
│ ← Barbell row                │
│ [ looping figure ]   [❚❚]    │
│ Main: lats, upper back       │
│ Helps: biceps, lower back    │
│ Barbell · medium             │
│ 1. Hinge at the hips…        │
│ 2. Pull elbows back…         │
│ 3. Lower under control…      │
│ Cues need a coach's review.  │
│──────────────────────────────│
│ Next: 30 kg × 10             │
│ Best: 30 kg × 10             │
│ Last 5 sessions   [list]     │
│ Squat · level 5  (practice)  │
│ ┌──────────────────────────┐ │
│ │      Back to session     │ │
│ └──────────────────────────┘ │
└──────────────────────────────┘
```

| State | What shows |
|---|---|
| No history | "Your sets will appear here." |
| Figure not ready or flagged | Cues only, "Drawing coming" |
| Load error | Cues stay; "Couldn't show history. Retry" |
| Large text | Figure keeps its size, text scrolls |
| Reduced motion | Start and end poses side by side, Play button |
| Offline | Same |

Taps: 0 to log here; 1 to go back. Haptic: none.

## 7. Summary

```
┌──────────────────────────────┐
│ Pull day                     │
│ 42 min · 9 sets              │
│ Lat pulldown  3 × 40 kg      │
│ Barbell row   3 × 30 kg      │
│ Biceps curl   3 × 10 kg      │
│ Best yet: row, 30 kg × 10    │
│──────────────────────────────│
│ +190 XP                      │
│ Level 3  ▓▓▓▓▓░░░  → 4       │
│──────────────────────────────│
│ How did it feel?             │
│  [Easy]  [Fine]  [Hard]      │
│ Done for today.              │
│ ┌──────────────────────────┐ │
│ │           Done           │ │
│ └──────────────────────────┘ │
└──────────────────────────────┘
```

Done works from the first frame. No share, rating or "one more" prompt.

| State | What shows |
|---|---|
| Zero sets | No summary; back to Today with nothing recorded |
| Calm mode or game off | XP block gone, the rest unchanged |
| Level up or unlock | One line and one drawing, combined if several |
| Save error | "Your sets are saved. Couldn't save how it felt. Retry" |
| Large text / reduced motion / offline | Scrolls, Done pinned / bar appears full / same |

Motion 300 ms per step, 900 ms at most, tap skips. Haptic: one click on level up only.

## 8. Progress

```
┌──────────────────────────────┐
│ Progress      [4 wk] 3 mo 1 y│
│ Your akhada: Shagird · lv 6 >│
│──────────────────────────────│
│ This week                    │
│   front body     back body   │  heat map
│ Lats 6 · Biceps 6 · Chest 3  │
│ Legs: none yet this week     │
│──────────────────────────────│
│ Barbell row        +5 kg     │
│ in 6 weeks   ╱‾‾╱‾           │
│ Lat pulldown      +2.5 kg  > │
│──────────────────────────────│
│ Personal bests             > │
│ Workouts per week  2,3,3,1   │
└──────────────────────────────┘
```

- **Overload chart:** top working weight per session. Headline "+X kg in N weeks". If flat or down,
  show the weights with no headline; never a minus in bold.
- **Bodyweight exercises** chart reps.
- **Volume:** main muscle = 1 set, helping = ½. Untrained areas are plain outline and the words
  "none yet", no colour or warning.
- **Easier week:** when the estimated max has not risen for 4 sessions (with at least 6 recorded),
  one quiet line: "Row has held steady. An easier week can help: same weight, one set fewer." with
  [Use it] and [No thanks]. These numbers are our choice, not from research.

| State | What shows |
|---|---|
| Empty | "Your trends appear after a few workouts." Outline body |
| Under 2 sessions of an exercise | The one value, no line |
| Loading / error | "Couldn't load charts. Your logs are safe. Retry" |
| Large text | Body map above, list below; charts become the number list |
| Reduced motion / offline | No drawing-in of lines / same |
| Screen reader | Each chart has a one-sentence summary and "View as list" |
| Calm mode | Akhada line hidden; lifting charts stay |

Taps: 1 to an exercise history. Haptic: none.

## 9. Eat

```
┌──────────────────────────────┐
│ Eat              ‹ Today ›   │
│ Protein            ● ● ○  [+]│
│ Vegetables, fruit  ● ○ ○  [+]│
│ Carbs              ● ● ●  [+]│
│ Water              ●●●●○  [+]│
│──────────────────────────────│
│ Ideas for dinner · veg       │
│  Dal, 1 roti, bhindi sabzi   │
│  Curd rice, cucumber salad   │
│  Paneer bhurji, 2 roti       │
│  Show others                 │
│ Ideas need dietitian review. │
│ Today was: [Enough] [Not     │
│ tracking]                    │
└──────────────────────────────┘
```

- Ideas come from a local list tagged veg, egg or non-veg, by meal slot picked from the clock.
  Portions only: no calories, grams or targets. Nothing is called good or bad.
- "Add these" on an idea adds its portions, with Undo.

| State | What shows |
|---|---|
| Empty day | Empty dots, ideas shown, no "you haven't" text |
| Diet not set | Vegetarian ideas, with "Set your diet" |
| Calm mode | No dots or counts; ideas and water glass button stay |
| Not tracking | Counters folded away; "Turn back on" |
| Loading / error / offline | Shared rules; same offline |
| Large text | Dots become "2 portions"; buttons stay 48 |
| Reduced motion | No motion here anyway |

Taps: 1 per portion, 1 per idea. Haptic: none.

## 10. Quests and rank ("Your akhada", from Progress)

```
┌──────────────────────────────┐
│ ← Your akhada                │
│ [ line drawing of the ground]│
│ Shagird · level 6            │
│ ▓▓▓▓░░░░░░  240 XP to lv 7   │
│ Next rank: Pattha at 12      │
│──────────────────────────────│
│ A quest, if you like         │
│ Try one new exercise         │
│ [Take it]        [Not this]  │
│──────────────────────────────│
│ Game              ( on )     │
└──────────────────────────────┘
```

XP and limits are unchanged from gamification-design.md: 100 per session once a day, 10 per working
set up to 20, 150 for the weekly goal, 20 per rest day, 150 comeback once per 30 days. At most one
quest; none about food, weight or lifting more; an ignored one is quietly replaced. Rank names are
placeholders until someone who knows akhada culture reviews them.

| State | What shows |
|---|---|
| Empty | "Naya · level 1. Your ground is ready." |
| Game off or calm mode | The row in Progress is gone; Settings turns it back on |
| Error | "Couldn't show your akhada. Your XP is safe." |
| Large text / reduced motion / offline | Drawing shrinks first / drawing just appears / same |

## 11. Daily health line

One line on Today, under the week count. 365 or more original lines in a local file, four categories:
training, food, recovery, mindset.

- **Pick:** a fixed shuffled order of all lines; today's is number (days since 1 Jan 2026) modulo the
  count. Same day, same line; no repeat within the count. No network, no account.
- ✕ hides it until tomorrow. Settings: "Daily line" on or off. No notification.
- **Banned (a test will check):** disease or cure claims, "guaranteed", weight loss, calories, body
  shape words, "no pain no gain", "excuses", "lazy", "cheat meal", "earn your food", "burn off".

Examples: "Warm up with the lift you are about to do." · "Add water before you add coffee." ·
"Sleep is where today's work settles." · "A short session still counts."

| State | What shows |
|---|---|
| Dismissed or off | Nothing; no gap |
| File missing or unreadable | Nothing; no error for a tip |
| Calm mode | Food lines that mention counts are skipped |
| Large text / reduced motion / offline | Wraps / fades not used / same |

Taps: 1 to dismiss. Lines need review by a coach and a dietitian before release.

## 12. Onboarding (every step skippable, 5 short screens)

```
┌──────────────────────────────┐
│ ●○○○○                  Skip  │
│ What do you want from it?    │
│ ( ) Get stronger             │
│ ( ) Build muscle             │
│ ( ) General fitness          │
│ ( ) Show up regularly        │
│ ┌──────────────────────────┐ │
│ │           Next           │ │
│ └──────────────────────────┘ │
│ Skip all                     │
└──────────────────────────────┘
```

| Step | Choices | If skipped |
|---|---|---|
| 1 Goal | strength, muscle, general fitness, consistency | general fitness |
| 2 Experience | new, some, years | new |
| 3 Equipment (many) | machine, dumbbell, barbell, cable, bodyweight | all |
| 4 Days per week | 1 to 7 | 2 |
| 5 Food | vegetarian, egg, non-veg; "Hide numbers (calm mode)" | vegetarian ideas, calm off |

No body measurements, no weight goals, no account, no permissions.

| State | What shows |
|---|---|
| Nothing chosen | Next still works and uses the default |
| Closed half-way | What was answered is kept; not asked again |
| Save error | "Couldn't save your choices. Continue anyway" |
| Large text / reduced motion / offline | Scrolls, Next pinned / no slide / same |

Taps: "Skip all" = 1; full answers about 10.

## 13. Data these screens need (for the v2 migration)

Add, without changing existing rows: a session table (day, start, finish, feel, XP fixed at finish);
on logged sets a warm-up flag and a note; routines and their exercises; profile answers in `Prefs`.
Old sets have no warm-up flag or note and count as working sets.

## 14. Anti-slop check on this design

| Check | Result |
|---|---|
| One accent; no gradient, glow, glass or emoji | pass in the spec |
| Lists and dividers, not card grids | pass |
| One primary button per screen | pass (Quests has none filled) |
| Motion 300 ms or less, no bounce or confetti | pass; intro is the known exception |
| No streak, guilt or food-judgement wording | pass |
| Empty, loading, error, offline states | listed for each screen |
| Looks like Akhada, not a template | **cannot judge from text**; needs screenshots in 3B/3C |

## 15. For your review

1. Add a full-body routine (see §1)?
2. Rename the Train tab to Today?
3. Rest alert only while the app is open (screen kept on), or also with the screen off (needs
   notifications and native code)?
4. Phase 3B has no screens of its own in your list. I suggest it includes the focus picker and
   onboarding screens so the data work can be seen on the phone.
