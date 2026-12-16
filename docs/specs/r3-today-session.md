# R3 spec 2 of 3: UI agent 1 (Today, Session, Summary)

Runs after the Integrator (spec r3-integrator.md) is verified. Goal: the core loop. Someone told "train legs today" starts a workout in under 10 seconds;
a set is logged in 3 taps or fewer. Sources: docs/screens-v2.md sections 3, 4.1 to 4.3 (wireframes and all states), docs/design-system-v2.md, docs/decisions.md.
Components: `lib/design/design.dart` (AkButton, SetTile, DifficultyRow, DeltaChip, AkBar, RankBadge, Skeleton, AkPanel, AkTabBar, Ico/AkIcon). No new library. No git.

## Files owned (only these)
`lib/screens/today_screen.dart`, `lib/screens/session_screen.dart`, `lib/screens/session_options.dart`, `lib/screens/summary_screen.dart`, `lib/logger.dart`,
`lib/level_up.dart`, new `test/today_test.dart`, `test/session_flow_test.dart`; small Edit-only changes to `test/screen_test.dart` for these screens (never rewrite it;
another agent edits other parts). Not yours: shell.dart, routes.dart, tokens.dart, glass.dart (do NOT use `Glass` or any blur), app_data.dart, lib/design, You/Settings.
If you need a data member that does not exist, stop and report it; do not edit app_data.dart. Available from the Integrator: `data.lastRecap`, `data.muscleLevels`,
`data.bestChange4w`, `data.style`, and `addSet(... difficulty:)` from R2.

## Today (top to bottom, no scroll needed at 360 x 800)
1. Title = today's plan ("Legs today"; keep the existing plan logic and day switch), rank chip top right (`RankBadge` small, "Level N"); hidden when the game is off or calm.
2. One subtitle line: "5 exercises · about 45 min" (compute from the plan; omit minutes if unknown).
3. `AkButton` primary **Start** (or **Resume ...** when a workout is open, as today). Rest day: title "Rest day", button "Train anyway" (a rest day counts). Welcome-back (7+ days) stays as a
   dialog or panel with the existing copy rules: no missed-day counts, no guilt; buttons "Start small" and "Normal workout".
4. Last-session recap panel from `data.lastRecap`: "Last time: <title or Training>", days ago, and difficulty counts as `Ico` + number chips (Good 6, Hard 3, Easy 1). Tap opens Growth tab. Empty (no recap): one line "Your first session starts the fills."
5. Strength panel: three muscle rows (name, `AkBar`, "Lv N") for the three highest `data.muscleLevels`, and a `DeltaChip` from `data.bestChange4w` (e.g. "+7.5 kg"); a fall is never shown. Hidden in calm mode / game off (keep recap and plan).
6. Energy check-in: one optional chip row under the subtitle, hidden once chosen. "Change" opens the existing day sheet (equipment filter lives there).
Remove from Today: the old level card, "how it works" block, daily health line (it moves to Tips in You, R6), links to Routine and All exercises (they live in You and Muscles). Do not add Fuel cards or a fact (R6).
Labels 8 words or fewer. Loading = `Skeleton` blocks in the final layout. Error: plan still shows; recap line "Could not load history" with Retry. Large text: chips wrap, page scrolls. Reduced motion: no rise.

## Session
- Per set: (1) tap the tick on the prefilled row (weight and reps auto-filled from last time or the engine's target via the existing logic plus `nextTargetFor` from R2 for the suggestion line);
  (2) a `DifficultyRow` appears right under that set: tap Easy / Good / Hard / Failed. That is 2 taps; a changed weight or rep count adds stepper taps. If the user does not rate, the set stays
  saved as unrated (null), never blocks, and the rest timer starts on the tick. Show the rating as the small difficulty icon at the right of the set text.
- Save with `addSet(..., difficulty:)` on tick or `setDifficulty(id, d)` when rated after the tick. Never delay the save for the rating.
- After two Hard sets in a row at the same weight, show one line "Same weight next set" (from the R2 rule). A Failed set shows no negative text; it earns normal XP (D5).
- Header: "Exercise 2 of 5 · 7 of 20 sets", `AkBar`, rest chip with countdown, -15 / +15 / Skip, haptic at rest end when Vibration is on (keep existing logic). Swap and Skip are 48 dp buttons at the bottom.
- Finish passes the workout title and focus to `finishWorkout` (the Integrator stored title). Keep warm-ups, notes, delete and undo as they work today.
- States: empty first time ("First time: start light"), write error ("Not saved. Retry", nothing lost), large text (difficulty buttons 2 x 2), reduced motion (tick appears, bar jumps).

## Summary
"Good session." then, in order: duration and set count; a difficulty bar of counts for this session; one growth line when a lift rose ("Lat pulldown +2.5 kg"); XP and level-up as ONE moment; primary **See growth**
(opens the Growth tab), secondary **Done**. A personal best is a line, not a banner. No guilt text. Empty (zero sets): "Nothing logged. Fine." and Done only. Replace the old single "How did it feel?" with the per-set data.
`level_up.dart` (D3): one step, 800 ms or less, once; the new level number fades up 12 px; no elastic, no rays, no loop; reduced motion = appears.

## Style and flat rule
Everything uses `Ak.tokens(context)` / `Tokens.of(context)` and the design components so Chalk and Mitti both work. Flat (D2): no blur, no glow, no shadow, no gradient. No text characters as icons: use `Ico`.

## Acceptance checks (run; paste raw tails, 20 lines max each)
1. `flutter analyze lib/screens lib/logger.dart lib/level_up.dart test` no issues in your files.
2. `flutter test test/today_test.dart test/session_flow_test.dart test/screen_test.dart`: pass. today_test covers: plan title and Start present; recap shown with counts; empty first day; rest day; game-off hides the rank chip and strength panel; Mitti style builds.
   session_flow_test covers: tick then Good saves a set with difficulty good in 2 taps; unrated tick still saves; two Hard sets show the hold line; Failed saves and earns XP; summary shows the counts.
3. Overflow tests at 200% text, dark, and reduced motion for Today, Session, Summary in both styles (extend the existing screen_test loops with small edits).
4. Grep: no `Glass`, `BackdropFilter`, `LinearGradient`, `BoxShadow` in your files.
5. Count the taps from opening Today to a rated set: write it in your report (Start = 1, tick = 2, rating = 3).

## Report (150 words max): status, files changed, results (raw tails), unverified, blockers.
