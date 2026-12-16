# R0 audit: where Akhada is today and where the redesign has to go

Date: 2026-12-15. Phase R0 of the redesign brief. **No app code was changed.** One throwaway test
file was created to ask the picker a question and deleted straight after (section 4.3).

How to read this: **Ran** = I ran it this session. **Read** = I opened the file or page. **Search only** =
seen in a web search summary, not opened; treat as unverified. Nothing here was run on a real phone.

## 0. Baseline (ran)

The working tree is at `pubspec.yaml` version `15.0.0+15`. v15 (Routine and Today redesign) was built
by other agents after my v14; I read its code and ran its tests, but I did not build it or see it on a
screen.

```
flutter analyze   No issues found! (ran in 18.9s)
flutter test      00:27 +111: All tests passed!
release/akhada-v15.apk          18,423,731 B
release/akhada-v15-32bit.apk    15,940,083 B
```

About 17,000 lines under `flutter/` (`wc -l` of lib, test, tool), 2,978 of them generated Drift code.
Dependencies: `drift`, `sqlite3`, `path_provider` (dev: `drift_dev`, `build_runner`, `flutter_lints`).
Fonts: Barlow, Barlow Condensed. No animation or Rive package.

## 1. Where the brief and the written rules disagree

These need the owner's decision before R1. My recommendation is first in each row.

| # | Conflict | Recommendation |
|---|---|---|
| D1 | CLAUDE.md: "Food is portions (protein, veg/fruit, carbs, water)". The brief replaces Eat and the portion counters with pre and post workout Fuel cards. | Change the CLAUDE.md line to "Food is only pre and post workout meal choices; no calories, grams or body weight". Only the owner edits CLAUDE.md. |
| D2 | `docs/design-taste.md` rejects glass, backdrop blur and spring motion. `DESIGN_BIBLE.md` (Settings, v15 cards) uses glass and 24 sigma blur. The brief says "anti-slop (design-taste.md)". | Follow design-taste. Drop blur and glass in R2; keep the flat, chalk look. |
| D3 | Brief and game doc: motion under 300 ms, no spring or particles. Today: page in 380 ms, level-up 1.1 s with an elastic pop and rays (`level_up.dart`), intro 1.9 s. | Pages 300 ms in and 220 out; level-up one step, 300 ms, no elastic, no rays; the daily intro stays the owner's single exception. |
| D4 | CLAUDE.md and game doc: no XP for weight lifted or personal records. The brief adds strength index and e1RM to Growth. | Fine as a display only. Never feed e1RM or PRs into XP. |
| D5 | The brief's "Failed" set difficulty must not punish. | A failed set earns the same set XP and counts as a working set; it only changes the next suggestion. |
| D6 | Game doc: no badge wall, one reward on screen, no features locked by level. The brief adds cosmetic rewards. | One deterministic cosmetic per rank step, shown only in You; nothing locked behind a level. |
| D7 | Brief: 150+ facts, each with a source in `docs/facts-sources.md`, drop what cannot be sourced. Today: 365 habit lines in `health_lines.dart`, none sourced, no muscle tags. `docs/facts-sources.md` does not exist. | Keep the old lines only as "tips" behind the same switch, off by default, and build the sourced facts separately (R6). Or retire them. Owner's call. |
| D8 | Brief: 7 muscle categories. Code: 8 picker groups (`Group`) over 12 muscles (`Muscle`): lats and upper back are separate, lower back sits in Core, there are no calves, forearms, traps or rear shoulders. | Merge lats and upper back into "Back". Keep lower back in Core. Say plainly on screen that the map has 12 regions. |
| D9 | Brief: labels of 8 words or fewer and one-line tips. Exercises have 3 cues each plus a long "movement" sentence (`exercises.dart`). | Shorten in R4; keep the "Needs coach review" flag. |
| D10 | Rank names are placeholders taken from akhada culture. The game doc says they are **unverified** with people who know it. | Keep as placeholders; flag on screen as working names. |
| D11 | Age rule (18+) is an open question in `ui-principles.md`. | Still open; not needed before R3. |
| D12 | The leftover git worktree `.claude/worktrees/agent-a679fabe7da7bc044` (made by mistake earlier) is still on disk. | Ask the owner before removing it (needs git). |

## 2. Current navigation (read)

Tabs, bottom bar, in `shell.dart`: **Today, Eat, Progress, Settings**. A "Resume" bar sits above the tabs
while a workout is open. Back links name the previous page (`motion.dart`, `Trail`).

Named routes (`screens/routes.dart`): `/akhada`, `/focus`, `/session`, `/exercises`, `/routine`, `/setup`,
`/exercise/<id>`. Pushed without a name: Summary (after Finish), Measure (from Settings).
Sheets: day picker and add-exercise (Today), exercise picker (Routine), session options, delete
confirmation.

```
Today ── Start/Resume ──> Session ── Finish ──> Summary ── Done ──> Today
  ├─ Change ──> Focus picker (muscles) ── Save as my day ──> Routine
  ├─ Routine ──> Routine editor        ├─ All exercises ──> Library ──> Exercise page
  ├─ level card ──> Your akhada        └─ Exercise rows ──> Exercise page
Eat        (ideas list, portion counters, water)
Progress ── Your akhada, Best lifts, Recent sessions, Muscles this week (heat map), Easier week
Settings ── Training (goal, setup, routine), Today/food/game switches, Appearance,
            Movement and touch, About (Measure this phone), Delete everything
```

## 3. Screens: keep, cut or merge

| Screen (file, lines) | What it does today | Verdict |
|---|---|---|
| Today (`today_screen.dart`, 785) | Level card, energy chips, workout card, day switcher, add/remove exercise, folded exercise list, how-it-works, daily line, welcome-back, rest day | **Rebuild (R3).** Keep the plan, day switch, add/remove and welcome logic. Add last-session recap, growth snapshot, Fuel cards, one fact. Today it shows no recap and nothing about how hard the last sets were, so the 3-second test fails. |
| Session (498) | Per-exercise logger, rest bar, warm-up, notes, options | **Keep, extend (R3).** Add the one-tap difficulty. |
| Summary (167) | XP, level-up, best yet, "how did it feel" per session | **Keep, extend (R3).** Per-set difficulty replaces the single feel. |
| Exercise page (223) | Figure, cues, muscle map, today's sets | **Keep (R4).** Reached from a muscle page. |
| Library (82) | All exercises with kit and energy filters | **Merge** into Muscles as a search and filter sheet. |
| Focus picker (324) | Muscle groups, ranked exercises, save as day | **Merge** into Muscles (the map becomes the picker). |
| Routine (589) | Splits, saved days, reorder, add | **Keep**, move under You. |
| Eat (187) | Meal ideas, portion counters, water | **Replace** with Fuel cards (R6). Idea list (27 meals, by diet) carries over. |
| Progress (243) | Akhada link, best lifts, recent sessions, weekly heat map, easier week | **Split:** charts to Growth (R5); akhada link to You. |
| Your akhada (175) | Rank, ground drawing, one quest | **Move** into You (R7). |
| Settings (407) | Five groups with glass cards | **Move** into You; restyle per D2. |
| Setup (192) | Welcome and 5 skippable questions | **Keep.** Diet still feeds Fuel. |
| Measure (136) | Frame and cold-start tool | **Keep** under About; needed for the phone-measurement rule. |
| Logo and intro | Animated opening | **Keep.** |

Leftovers to cut: `flutter/assets/rive/figure.riv`, `flutter/rive/`, `tool/make_rive.dart` (Rive is no longer
a dependency; `pubspec.yaml` declares no asset for it). `app/` (Vite slice) stays, reference only.

## 4. Data, rules and content (read unless marked)

### 4.1 Database: Drift, schema version 2

Tables: `logged_sets` (id, exercise, day, at, kg, reps, seconds, warm_up, note), `food_days` (day, protein,
veg_fruit, carbs, water, status), `rest_days`, `prefs` (key, value), `sessions` (id, day, started_at,
finished_at, feel, xp), `routines`, `routine_items`.

Preference keys: theme, calm, game, line, lineHidden, motion, haptics, onboarded, split, weeklyGoal, gear,
goal, experience, diet, energy, focus, dayIndex, todayAdded, todayRemoved, level, quest, welcome,
session (the open workout as JSON), plus `xp:*` (the XP ledger), `rest:<exercise>`, `step:<exercise>`,
`easy:<exercise>`.

Gaps for the brief:
- **A finished session keeps no title and no exercise list.** `finishWorkout` stores only day, start and
  finish. A recap or calendar can only rebuild what was done from the sets of that day.
- Sets are tied to a **day**, not a session. Two sessions in one day merge (XP allows one session a day).
- No per-set difficulty. `feel` is one word per session.
- No meal log. XP ledger lives in `prefs` as `xp:` rows.

### 4.2 Rules in pure Dart (tested)

- **Overload (`overload.dart`):** double progression (`nextTarget`), Epley e1RM for 1 to 10 reps,
  `isBest`, weekly muscle volume (helping muscle = half a set), plateau check (`hasHeldSteady`) behind
  "Make next week easier", plate maths. **Missing:** difficulty-aware rules (two Hard in a row hold the weight;
  Easy at the top of the range adds load). Brief calls for these.
- **Game (`game.dart`):** XP 100 per finished session, 10 per set (20 a day), 150 weekly goal, rest-day
  XP, comeback 150 once per 30 days after 7+ days away; level curve 200 + 40(L-1), cap 1,400; 5 ranks;
  per-exercise levels (3n(n-1) sets); 3 optional quests; level never lowered; calm mode and off switch.
  **Missing:** per-muscle levels, cosmetic rewards, a body-map fill.
- **Plan (`today.dart`, `routines.dart`, `picker.dart`):** day rotation, energy, one-off add/remove,
  muscle picker ranking, 3 built-in splits plus "My days".

### 4.3 Exercises (read, plus one probe I ran)

- **63 exercises**, each with kit, level, 3 cues, main and helping muscles. Per muscle group (main
  muscle): Chest 10, Lats 9, Upper back 7, Shoulders 7, Biceps 5, Triceps 7, Legs 15, Core 11.
- **55 have a moving figure**: 46 poses in `figure/moves.dart`, 7 hand-built in `figure/rig.dart`
  (deadlift, press, row, pulldown, curl, lunge, plank) and 2 scenes (squat, bench). **8 are text only**:
  bench dip, Bulgarian split squat, step-up, adductor machine, side plank, cable crunch, bird dog,
  superman.
- **Likely bug:** `lateralRaise` has a pose in `moves.dart` but is flagged `drawing: false`, so its page says
  "Drawing coming" while a figure exists. Not fixed (R0 is no code).
- **Probe (ran, then deleted):** with all kit allowed, picking Triceps and Lats lists row, lat pulldown, dips,
  pull-up, seated row, straight-arm pulldown, dumbbell row, pushdown, overhead extension, skull crusher and
  six more, with **no leg exercise**. The brief's R4 test case already holds for the list; pull-up is listed but
  not ticked for a new lifter (hard moves are never pre-ticked). The brief's test still needs to be written.
- Muscle map (`muscle_map.dart`): front and back body in CustomPaint, 12 regions, highlights main and helping,
  and a 3-step heat map. Not tappable yet; no per-muscle fill.

### 4.4 Content and rules text

- Daily lines: 365 original habit lines in four kinds (`health_lines.dart`); a lint test bans some phrases and
  caps length at 90 characters. No sources, no muscle tags (see D7).
- Meals: 27 Indian meal ideas by diet and meal time (`ideas.dart`), with portion tags. Not marked
  "needs dietitian review" yet.
- Exercise cues carry "Needs coach review" on screen.

### 4.5 Icons and components

- Tab icons: four SVG path strings drawn by `shell.dart`. Settings icons: separate path strings in
  `settings_screen.dart`. Tick, rays and logo are separate painters.
- Many controls use **text glyphs as icons** (`›`, `×`, `↑`, `↓`, `+`, `−`) in Today, Routine, Focus, Session,
  Settings and shared widgets, so there are two icon styles. No emoji found by a search of `lib/` (the
  search could not scan the whole Unicode range, so this is partial). No icons for muscles, equipment,
  difficulty, fuel or rank exist.
- Shared components: `Tap`, `OutlineAction`, `PrimaryAction`, `Chip`, `Choices`, `Section`, `Line`, `LinkRow`,
  `UndoBar`, `ProblemBanner`, `LoadingLine` (skeleton), `ProgressBar`, `Counter`, `SubPage`, `TabPage`,
  `PinnedBelow`, `BackLink`; glass set (`Glass`, `Pressable`, `Toggle`, `Segments`, `CollapsingTitle`,
  confirm sheet); motion (`Appear`, `TabEnter`, page route, `PressState`). Tokens are one file (`tokens.dart`).

## 5. Proposed navigation (R2 builds it, R3 to R7 fill it)

Four tabs, each one idea, icon plus a word of 8 or fewer:

| Tab | Holds | Pushes to |
|---|---|---|
| **Today** | Plan, last-session recap, growth snapshot, pre and post Fuel cards, one fact | Session, Summary, day picker sheet |
| **Muscles** | Tappable body map | Muscle page (`/muscle/<id>`): level, how to train, common mistakes, "you should feel it in", exercises, growth; then Exercise page |
| **Growth** | 4 weeks / 12 weeks / all time; per muscle: strength index, weekly hard sets, volume | Overload per exercise, PR list, "how hard I pushed", session calendar |
| **You** | Rank, quests, cosmetic rewards, settings, routine, training setup, About (Measure) | Routine, Setup, Measure |

Flow: Today, Session, Summary, Growth. One logged set updates the map, XP, quests and charts because every
screen already reads the same Drift streams in `AppData`.

## 6. Database changes (schema version 3) and migration plan

| Change | Why | Old data |
|---|---|---|
| `logged_sets.difficulty` TEXT null (easy, good, hard, failed) | Per-set difficulty | Old sets stay null |
| `logged_sets.session` INTEGER null, refers to `sessions.id` | Sets belong to a session | Old sets null; old views group by day |
| `sessions.title` TEXT null, `sessions.focus` TEXT null | Recap and calendar | Old sessions null; show the day only |
| New `meal_logs` (id, day, at, slot pre or post, meal key, skipped) | Fuel | New table |
| Muscle XP kept as ledger rows `mx:*` in `prefs`, like `xp:*` | Per-muscle levels, no new table | None needed |
| `food_days` **left in place, unused** | Never delete what people saved | Untouched; "Delete everything" still clears it |

Muscle stats (strength index, weekly sets, volume) are computed from `logged_sets` and not stored, so they
cannot drift from the log.

Migration steps:
1. Rewrite `onUpgrade` so it runs one step per version (today it throws unless the move is exactly 1 to 2).
2. Add the version 3 step (add columns, create `meal_logs`), raise `schemaVersion` to 3, dump
   `drift_schemas/drift_schema_v3.json`.
3. Tests: a fresh database matches the version 3 schema; a version 1 database and a version 2 database each
   filled with sets, sessions, food, rest days, prefs and routines migrate to 3 with every row unchanged
   (the existing test already does this for 1 to 2); "Delete everything" empties the new table.

## 7. Camera form feedback: future idea only, not built

**Verdict: not realistic as reliable form correction for a gym app now. A narrow version (rep counting
and a rough angle readout) is a plausible experiment later.** Everything below is **search only**.

- **What exists on a phone:** Google ML Kit pose detection runs on the device and returns 33 body
  landmarks per frame, with a likelihood for each, for one person. Two variants: faster, and more
  accurate but slower. It attaches no meaning to the points; rep and form logic would be ours. Google
  says the subject should be at least 256 x 256 px, fully in frame works best, and
  [at least 480 x 360 px frames help real-time use](https://developers.google.com/ml-kit/vision/pose-detection/android).
- **MediaPipe Pose Landmarker** has lite, full and heavy models; legacy benchmarks show heavy is the most
  accurate and slowest ([guide](https://developers.google.com/edge/mediapipe/solutions/vision/pose_landmarker)).
  I could not confirm model file sizes or its licence from the results.
- **Flutter route:** the community plugin
  [google_mlkit_pose_detection](https://pub.dev/packages/google_mlkit_pose_detection) (minSdk 21; not
  maintained by Google, per an older release page). It is a **new library**, so by the rules it needs your OK,
  with size and licence noted first. I did not measure its size.
- **Privacy and offline:** ML Kit processes images on the device, but its
  [terms](https://developers.google.com/ml-kit/terms) say it may contact Google servers for updates and sends
  usage metrics. That conflicts with the current "Akhada sends nothing" wording and would need review.
- **Evidence of accuracy:** I found **no study of a single phone measuring joint angles in a loaded barbell
  squat.** Adjacent findings: phone position and distance change detection and rep counting in a 2026
  [JMIR study](https://mhealth.jmir.org/2026/1/e82412/) (squats and push-ups); a pilot of the multi-camera
  OpenCap system found a barbell confused the model and lowered agreement with lab tracking.
- **Practical limits** (my reasoning, not from a source): a rack, bar and other lifters block the view; side
  view needs a propped phone; saying "your back is rounding" is advice with injury risk and needs a coach's
  sign-off.

If you want to pursue it: start with a recorded test of your own lifts, count reps only, label any angle as
a rough guide, and ask before adding the library.

## 8. Risks and open questions

1. **v15 is unverified.** It was built by other agents; I ran its tests only. Today now has 785 lines and many
   controls, which works against "one idea per screen".
2. Nothing since v3 has been measured on your phone. The brief asks for phone numbers every phase.
3. The `Group` and `Muscle` enums are saved by name in routines and prefs; renaming them breaks saved data.
   Muscle page ids should map onto them, not replace them.
4. Moving the Eat tab removes water tracking and portion counts (D1). Calm mode then hides only XP.
5. Per-set difficulty changes the suggestion rules, so the overload tests need new cases before R3.
6. Writing "how to train", "common mistakes" and "you should feel it in" for 7 muscle groups is content
   that needs a coach's review, the same as exercise cues.
7. 8 exercises have no drawing and `lateralRaise` is mis-flagged.

## 9. What carries into R1

`docs/screens-v2.md` (Phase 3A, 492 lines) already cites Hevy, Strong, Fitbod and others, and
`docs/design-system-v2.md` holds type, spacing, colour, components, motion, haptics and voice. R1 will update
those two files instead of starting over, and will add Apple Fitness, Duolingo and Finch. Both files describe
the old 4-tab layout, so they will be rewritten for the new one. Tell me if you would rather keep the old
versions: I would copy them into `docs/archive/` first.

## 10. Unverified in this phase

- Anything on a real phone, including v15.
- Screens: no screenshots were taken in R0.
- Camera feedback claims in section 7 (search summaries only).
- The "no emoji" check (partial).
- That the 8 text-only exercises and `lateralRaise` are the complete list of figure gaps (found by reading
  the drawing flag and the pose file, not by viewing every figure).
