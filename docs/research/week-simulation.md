# Customer simulation: 1 week, 3 months, 6 months (v24, agent Sim)

Tags: [ran] = I ran it and saw the output, [seen] = read from a screenshot or a page log, [unverified] = inferred or not measured.
All times are PC times in `flutter test` (debug, JIT), NOT phone speed. The persona is a script, not a person: it checks logic, layout and flow, not taste.

## What was run

| Run | How | Where the log is |
|---|---|---|
| 7 days, 3 personas | UI-driven through `AkhadaApp`: Start, tick every set, rate, Finish, Summary, Done. Taps counted. Calm and Game switches for P3 through Settings. Skip-this-day on This week for P1. Text 100% and 200%, dark and light, phone size, at the end. | `docs/research/sim-logs/p1-week.md`, `p2-week.md`, `p3-week.md` |
| 4 weeks (normal suite) | Domain run with an injected clock, day by day. UI checkpoints at day 1, 4, 7, week 4. | `p*-4w.md` |
| 12 weeks (3 months) | Same, `--dart-define=SIM_WEEKS=12 --dart-define=SIM_WEEKPAGE=true` (P1 and P3 only, This week opened at weeks 4 and 12). | `p1-12w.md`, `p3-12w.md` |
| 26 weeks (6 months) | Same, `--dart-define=SIM_WEEKS=26`, all three personas. The week 12 checkpoint is inside it. | `p1-26w.md`, `p2-26w.md`, `p3-26w.md` |

Personas (all start Monday 1 June 2026): P1 beginner, trains Mon/Wed/Fri (skips Wed in week 1, every 5th session after), 2 weeks off (weeks 7 and 8), ratings 10% Easy, 80% Good, 10% Hard. P2 intermediate, Mon to Fri, 4 deload weeks (0.9 x the last weight, all Easy), 1 off week, Hard often (40%), adds one exercise on Mondays, one delete+undo of a set. P3 erratic, Tue/Sat, 7 off weeks (gaps of 10 to 26 days), abandons a workout half way once, Calm mode on and Game off from day 4.

How the domain run writes data: it makes the same calls the app makes (`data.plan`, `saveWorkout`, `addSet` with the app's own target from `nextTargetFor`, `finishWorkout`, `deleteSet`/`restoreSet`, `setRest`). After the first 28 days one day's sets go in as one batch insert of the same rows `addSet` writes, so the 26-week run is possible. The 7-day run uses real taps only.

Raw output [ran]:
```
flutter test test/simulation_core_test.dart test/simulation_week_test.dart test/simulation_long_test.dart
01:00 +7: All tests passed!        real 1m6.9s (includes about 7 s to start)
flutter test --dart-define=SIM_WEEKS=26 test/simulation_long_test.dart   (P1 3m09s, P2 3m44s, P3 0m16s)
flutter test --dart-define=SIM_WEEKS=12 --dart-define=SIM_WEEKPAGE=true --name "P[13]" ...   01:50 +2: All tests passed!
flutter analyze (3 tests + tool/sim_shots.dart): No issues found!
```
The normal suite takes about 60 s (4-week horizon). The 12 and 26-week runs are off by default (flag above) because the app itself is slow with that much data (finding F1). One assertion I relaxed: "at most 2 learning notes" is about what the screen shows (it takes the first 2); the raw list reached 9 (F3).

## 1. Page behaviour table

Words are visible text on the page excluding the four tab labels (and, for pushed pages, the page beneath). Taps are from Today.

| Page | What a customer sees | Worked | Confusing | Fix idea |
|---|---|---|---|---|
| Today (0 taps, 58 to 82 words) | Day, greeting, level and XP bar, hero "Full body A, 5 exercises, about 35 min", one reason line, Start, Change day, Energy chips, This week rings, last session card, Strength card | Answers "what to train" and "week status" on every checkpoint of every persona (3 personas x 6 checkpoints, all yes). "Last effort" is a card after the first session; on day 1 it is a placeholder, "Your first session starts the fills." | The reason line ("Chest not trained yet, shoulders due.") comes from the weekly planner but the workout under it comes from the split rotation (F2). "Teal dot: rested and ready." is always printed. After a long gap: "Shoulders rested 14 days, back due." | One plan source (F2). Say "last trained 14 days ago". Show the teal-dot caption only when a dot is shown. |
| Session (Start to Done) | Set logger, Log set, rating chips, rest bar, Finish | 15 sets took 28 taps, 12 sets 23, 18 sets 33: 1.83 to 1.92 taps per set (tick + rating). Rest bar and next-set suggestion were there. Unrated ticks never block. | Rating is a second tap per set. | A "same as last" quick rating or rate once per exercise (needs-owner-decision). |
| Summary | "Good session." stats, XP, rings, Done | 104 to 111 words, XP and rings hidden in calm mode (P3 day 6) | None found | |
| This week (1 tap, 180 to 250 words) | Headline ("31 sets over 2 days, by recovery."), Start, seven muscle rows with sets done of target and recovery word, planned days with exercise list, Skip this day, Why this?, Adjust | Skip this day showed calm wording: "Moved to Thu. The rest waits for next week." No banned words. Plan day count equals each persona's days (3, 5, 2) in every sampled week. No planned day ever went over the session cap (0 "OVER CAP" rows in 11 logs). | Start on this page opens the planner's day, not the day Today offers (F2). After one Skip the sets of two days land on one Thursday of "about 60 min" with 9 exercises. On a Sunday: "10 sets over 1 day, by recovery." | See F2. Spread a skipped day over 2 days when the cap is hit. |
| Muscles (1 tap, 39 words) | Body map with level colours, seven cards with level and bar | Levels only rose in all 3 x 182 days. Map legend is clear. | Almost no words: nothing says what raises a level | One line: "Level rises with working sets." |
| Growth (1 tap, 121 to 131 words) | 4 weeks / 12 weeks / All time, best lift chart, muscle rows with strength index | Directions matched the simulated weights (section 3). "Too early" is shown instead of a number in the first weeks. No NaN or odd decimals in any page. | Shows "Failed" as a rating name (F6). Core never gets an index (F9). | See F6, F9. |
| Growth pages (calendar, bests, lifts, hardness, 2 taps) | 26-week lists | Opened with 57 / 125 / 26 sessions without error. Calendar had 207 to 214 words with 57 sessions | Not checked visually (no screenshots at 26 weeks) [unverified] | |
| Muscle page (2 taps) | Chest and Legs pages | No errors, 183 to 209 words | | |
| Rank page | Rank and quests | 114 to 117 words, no errors | | |
| You (1 tap, 41 words) | Routine, Training setup, Settings, About | P3 reached Settings, Calm, Game in 4 taps; both stayed on next day | Nothing here for units, reminders or text size (section 5) | |
| Settings | Look, Game, Training, Feel, Tips, Data | Calm hid Level, XP bar and the Strength card on Today (day 5). Game off hid the badge. | | |

## 2. Findings

| # | Problem | Where | Severity | Evidence | Fix idea |
|---|---|---|---|---|---|
| F1 | Today and This week get slower with every week of history | `today_screen.dart` build (`planWeek` twice via `_planReason`, plus `weekStatus`), `plan.dart` `closeTheGap` calls `learn()` per group | **major, blocker if the phone confirms it** | PC debug, Today mount + 6 pumps: P1 week 4 4.8 s, week 12 14.4 s, week 26 26.1 s. `planWeek` alone at week 26: 7.4 s, `weekStatus` 3.6 s, `learn` 0.7 s (P1). This week page: 8.1 s at week 4, 27.4 s at week 12 (P1). P2 week 12 Today 20.8 s but week 26 5.4 s (cost follows how many muscles still have sets to close; unverified). A set tick rebuilds the hidden Today under the session (inference, unverified). `data.plan`, `muscleLevels`, `lastRecap`, `personalBests`: 0 to 1 ms. | Memoise the planner result per (set count, day). Call `_planReason` once. Read `learn()` once per `planWeek`, not per group. Limit planner history to the last 5 weeks. Measure on the phone first. |
| F2 | Two different plans for the same day | Today Start (`data.plan`, split rotation) vs This week Start (`planWeek`) | **major** | Today's exercises also in the planner's first day: P1 week 1 0 of 5, later 1 to 3 of 5 to 6; P3 week 1 0 of 5, later 3 to 4. Today says "about 35 min" while the planner day says 26 to 59 min. P1 day 7 screenshot: This week "Opens the exercises planned for today" vs Today "Full body A" (`sim-p1-day7-thisweek.png`, `sim-p1-day7-today.png`) [seen]. | D19 says the planner is the product: Start on Today should start the planner's day, or the reason line must come from the plan that is started. needs-owner-decision |
| F3 | Learning notes: too many, flip-flop | `learn()` rules c, d | **major** | P2: up to 9 notes in one week (screen shows 2), 23 distinct texts in 26 weeks, "Biceps curl is swapped for Cable curl" then later "Cable curl is swapped for Biceps curl", "Incline dumbbell press is swapped for Bench press" and back. P1: 8 distinct texts. P3: none in 26 weeks (26 sessions). Likely caused by F2 (planned exercises that Today never starts look skipped) [unverified]. | Count a plan day only if the workout was started from it. Sort notes by value and drop a swap that reverses a recent one. |
| F4 | After a deload week the suggestion stays low; Hard-rated sets never raise the load | `nextTargetFor` uses only the last session | **major for this persona, minor in general** | P2 mean kg per set in main-muscle sets, first 4 weeks to last 4: Chest 14.2 to 10.2, Shoulders 13.8 to 10.0, Legs 16.7 to 9.9. Growth strength index over 12 weeks agrees: Chest 15.0 to 13.3, Shoulders 15.0 to 13.3, Legs 21.3 to 18.6 (down). 5 "Hold this weight" notes. The deload is my script (0.9 x last weight, 4 times); the app has no way back to the old load. | "Back to 30 kg?" after a lighter session. Offer it once, calmly. needs-owner-decision |
| F5 | An abandoned workout earns no XP | `earned()` pays set XP only on days with a finished session | **major (P3 type)** | P3 7-day run: 7 sets logged on day 2, XP stayed 0 on days 2 to 5. 26-week run: day 9 abandoned at 7 of 15 sets. Next day Today says "Last time: Training" (no title) with "Good 5". [ran] | Pay set XP for any day with sets. Give an unfinished session its plan title. |
| F6 | "Failed" is a visible word | Growth (rating counts), Growth: hardness, Today last-session card ("Failed 1" for P2) | minor | Banned list includes fail/failed. It is the D5 rating name, so I did not count it as a violation. No other banned word appeared on any page in 3 personas x all checkpoints [ran]. | "Too heavy" or "Missed reps" is not allowed either ("missed"), so needs-owner-decision. |
| F7 | Adding one exercise takes 4 taps | Today | minor | Change day, See exercises, Add exercise, pick (P2, Mondays) [ran]. | Put Add exercise on the Change day sheet. |
| F8 | Weekly targets are met unevenly by Today's rotation | split rotation | minor | Average share of target at week end (trained weeks): P1 Chest 80%, Biceps 78%, Triceps 97%, Core 97%, Back 119%, Legs 138%. P2 Chest 101%, Legs 201%, Back 180%, Shoulders 168%. P3 all under 82% (Chest 50%, Biceps 45%). Target fully met: P1 Chest 6 of 24 weeks, P2 Chest 15 of 25. | Same as F2. |
| F9 | Core never gets a strength index | Growth | minor | All 3 runs: Core index "- to -", volume 0 kg (bodyweight work has no kg). Row text not read on screen [unverified]. | Show sets per week for Core instead of a blank index. |
| F10 | After a long gap the plan restarts at full size | planner | minor | P3 week 12 after 26 days: "Chest rested 26 days, back due.", planned day 7 exercises, 59 min. The "small start" welcome needs the game on, and P3 had it off. | Ease the first day back when the gap is over 14 days, game on or off. |
| F11 | The week panel barely moves for a beginner | Today rings | minor | P1 days 2 to 5: "Chest and back and 5 more still to do" after a 15-set full body session (all 7 groups still short of 8 sets). Looks like no progress [seen]. | Show done sets ("15 of 56 sets") or the nearest group to finish. |
| F12 | Wording "rested N days" after long gaps | Today reason, This week | minor | "Chest rested 26 days", "Shoulders rested 14 days". No banned words, but "rested" reads oddly for a gap. | "last trained 26 days ago". |

No overflow or exception at 100% and 200% text, dark and light, on Today, Muscles, Growth, You and This week, for all 3 personas after 7 days [ran: 12 combinations, 0 exceptions]. No overflow at phone size at day 7 or at 360 x 3200 at week 4, 12 and 26. No NaN, Infinity, null, negative or 3+ decimal value on any of the 3 x 11 to 55 pages read [ran].

## 3. Progress analysis

### XP, level, rank
XP and level never fell on any of 3 x 182 days, and no muscle level fell (hard asserts in the test, all passed) [ran].

| | P1 (3 d/wk) | P2 (5 d/wk) | P3 (erratic) |
|---|---|---|---|
| Sessions in 26 weeks | 57 | 125 | 26 (+1 abandoned) |
| Sets | 939 | 1698 | 436 |
| XP / level / rank at day 182 | 17050 / 26 / Platinum | 33380 / 38 / Platinum | 8840 / 18 / Gold |
| Silver (level 5) | day 12 | day 5 | day 13 |
| Gold (level 12) | day 57 | day 23 | day 104 |
| Platinum (level 22) | day 138 | day 66 | not reached |
| Diamond (level 50) | not reached | not reached | not reached |
| Days per level (overall) | 7.2 | 4.9 | 10.6 |
| XP per day | 94 | 183 | 49 |

Rank thresholds matched the level thresholds exactly (Silver at level 5, Gold 12, Platinum 22). Feel: the first levels come quickly (P2 level 5 on day 5, level 8 on day 11) and slow down because a level costs up to 1400 XP from level 31. Linear extrapolation [unverified estimate]: Diamond at about day 270 for P2, about day 530 for P1, about 2 years for P3. Reasonable as a long goal for P2, probably out of sight for a 3-day user, so the rank card should say how far the next rank is.

### Muscle levels (day 7 / week 4 / week 12 / week 26)
P1: Chest 2/3/5/8, Legs 2/4/6/10. P2: Chest 2/4/7/10, Legs 2/6/10/14, Back 3/5/9/13. P3: Chest 2/2/3/5, Legs 2/3/4/7. Never fell; rise matches sets done [ran].

### Weekly targets met
See F8 for the percentages. All three personas trained exactly their planned day count each week; the planner showed that many days in each sampled week.

### Growth direction against the simulated progression
P1 and P3: every muscle with kg data rose and the simulated weights rose (for example P1 Chest index 26.2 to 29.8 while the mean working weight went 14.4 to 22.3 kg). P2: Back, Biceps, Triceps up, Chest, Shoulders, Legs down, which matches the simulated weights (F4). Direction agreed in every case [ran]. Strength card: "Back +2.5 kg", "Biceps +0.5 kg" (rounded, no "+6.3333"). Personal bests listed 9 to 11.

### Planner over months
- Plan days per week matched the persona in every sampled week; carry sets 0 after week 1.
- P1 off weeks 7 and 8: week 8 plan still 3 days, reason "Chest rested 9 days", no catch-up pile-up (carry 0).
- Learning notes first appeared at week 4 (P1), week 2 (P2), never (P3). They repeat: longest run of the same notes was 2 weeks (P1, P2). Distinct texts: 8 / 23 / 0. They do not stay at 2 in the list (F3); the screen cuts to 2.
- 11 logs: planned day length 42 to 44 min (P1), 26 min (P2), 59 min (P3), cap 60: never over.

### Performance and data size (PC, debug, not phone)
Table of Today mount + 6 pumps: P1 day 7 0.2 s, week 4 4.8 s, week 12 14.4 s, week 26 26.1 s. P3 (fewest sets) 0.3 s, 0.7 s, 1.7 s. P2 2.2 s, 20.8 s, 5.4 s. Everything except the planner was under 1 ms (`muscleLevels`, `lastRecap`, `bestChange4w`, `personalBests`). Database size: 80 KB for 172 sets, 168 KB for 939 sets, 260 KB for 1698 sets and 125 sessions. Calendar, bests, lifts and hardness pages opened in 20 to 90 ms each at 26 weeks.

## 4. Per persona, short logs

P1, 7 days [ran]: Mon trained 15 sets (28 taps, XP 250, level 2). Tue/Thu: opened Today, nothing to do, no pressure words. Wed: opened This week, skipped the day: "Moved to Thu. The rest waits for next week." Fri trained 18 sets (33 taps), level 3. Sat/Sun: Today "Chest and biceps and 2 more still to do". 12 weeks: level 15, Gold, 378 sets. 26 weeks: level 26, Platinum.
P2, 7 days [ran]: five sessions of 12 to 15 sets, 23 to 29 taps each. Mon added an exercise (4 taps). Wed set deleted and restored (data layer only; the swipe was not driven). Silver on day 5. Sat/Sun: "Core still to do" and no reason line under a Leg day. 26 weeks: level 38, weights fell after deloads (F4), 9 notes in one week (F3).
P3, 7 days [ran]: Mon opened, nothing. Tue 7 of 15 sets, then left (F5). Wed: "Last time: Training". Day 4: Settings, Calm on, Game off (4 taps), both persisted; Today then showed no level, no XP bar, no Strength card. Sat trained 18 sets, level 2. 26 weeks: Gold (level 18), no notes, long gaps shown calmly (no banned words in 3 x 11 page reads).

## 5. Customisation and UI proposals (all needs-owner-decision)

Settings today has Theme, Style, Accent, Game, Calm, Sessions a week, Animations, Vibration, Daily line, Delete everything (read from `settings_screen.dart`). What a real user would want [proposals, not tested with people]:

| Proposal | Why (from the run) |
|---|---|
| Weekly set target per muscle in the UI (`plannerTargets` exists in the data layer) | F8: Chest 45 to 80% for three personas while Legs is 138 to 201% |
| Choose training days (today the planner only learns a weekday after 5 sessions) | P3 pattern: Tue/Sat |
| Units kg / lb | No lb setting found in `lib` (grep) |
| Reminders, off by default | None exist; the rule says off by default |
| Exercise swap on Today in one tap ("not today") | F7: adding is 4 taps; swaps are only suggested as notes |
| Rest timer default (all exercises, not per exercise) | `setRestFor` is per exercise, default 90 s |
| Text size inside the app | Only system size works; 200% had no overflow |
| "Back to my old weight" after a lighter week | F4 |
| Show or hide the "Failed" rating | F6 |
| Quick rating (rate the exercise once) | 1.9 taps per set |

## 6. What this could not test
Real speed on a phone (all times are PC debug), hands and thumb reach, motivation and boredom over 6 months, notifications, TalkBack, haptics, the sound of the rest timer, real gym weights and equipment (the weights are a script), the Resume pill on the same day (P3 left the workout and opened the next day), the swipe-to-delete gesture (done through the data layer), onboarding and Setup, the planner "Adjust" sheet, Why this? sheet text over time, and sampled planner state (the planner was run on Mondays of weeks 1 to 4 and every 4th week, so the "skipped exercise" rule saw fewer planned days than a user who opens This week daily). Screenshots at 26 weeks were not taken (8 images at day 1, day 7 and week 4 only): `docs/mockups/sim-p1-day1-today.png`, `sim-p1-day7-today.png`, `sim-p1-day7-thisweek.png`, `sim-p2-week4-today.png`, `sim-p2-week4-muscles.png`, `sim-p2-week4-growth.png`, `sim-p3-week4-today-calm.png`, `sim-p3-week4-you.png` (made by `flutter test tool/sim_shots.dart`, 360 x 800, dark).
