# R5 spec 2 of 4: Growth screens (agent "GrowthUI")
Replace the old Progress screen in the Growth tab with the Growth screen from docs/screens-v2.md 4.6 (all states). Components: lib/design/design.dart. Flat, no new library, no git. Decisions: docs/decisions.md (D2, D3, D4). Header text: "Strength and training volume", never "muscle size".

## Files owned
New `lib/screens/growth_screen.dart` (+ sub pages in new `lib/screens/growth_pages.dart`), new `lib/design/line_chart.dart`, `lib/screens/shell.dart` (ONLY the Growth tab line: use `GrowthScreen(data: data)` instead of `ProgressScreen`), `lib/screens/routes.dart` (add `/growth/lifts`, `/growth/bests`, `/growth/hard`, `/growth/calendar` only), new `test/growth_screen_test.dart`, small Edits to `test/shell_test.dart` and `test/screen_test.dart` if the swap breaks them. The old `progress_screen.dart` stays in the repo unused (do not delete).
Frozen data interface from GrowthDomain (`lib/domain/growth.dart`, may appear a few minutes after you start: build the chart and layout first, then wire; if a name is missing after 10 minutes stop and report): `GrowthRange`, `muscleGrowth`, `liftSeries`, `trainedExercises`, `personalBests`, `hardnessByWeek`, `calendarEntries`, `strengthSummary`. Sessions are in `data.sessions` (see lib/data/app_data.dart: a list with day, title, startedAt, finishedAt; build `SessionInfo` as recap.dart does).

## Screen
Title "Growth", caption "Strength and training volume". Range chips (4 weeks, 12 weeks, All time; 48 dp; selected = ink fill). Then, top to bottom, one idea each:
1. **Muscles**: seven rows (icon, name, `DeltaChip` for strength index change, "9 hard sets a week"); tap opens that muscle page (`/muscle/<name>`). A fall shows "lighter period" in neutral ink, never red. No data: "no data yet".
2. **Lifts** row -> `/growth/lifts`: pick an exercise (chips of `trainedExercises`), line chart of `liftSeries` with y axis labels (min and max kg), x axis labels (first, middle, last date), dots, a one-line text summary under it and a table of the same numbers shown by default at 200% text.
3. **Personal bests** row -> list from `personalBests` (exercise, "60 kg x 8", date); a best is a line of text, no banner, no XP.
4. **How hard it felt** row -> stacked weekly bars of Easy / Good / Hard / Failed from `hardnessByWeek`, each segment a different shape or pattern plus a legend with icons (never colour alone), counts as text.
5. **Session calendar** row -> month grid with a dot on days with a session; tapping a day (or the list under the grid) shows date, time of day ("Morning") and duration ("48 min"), and title.
Each row shows its latest number so the screen answers "how is my progress" without opening anything.
States: Empty: "Log a session to see growth" plus one drawn empty chart; Loading: `Skeleton` blocks in the final layout; Error: block-level "Could not load. Retry" with nothing lost; Large text: charts keep height, tables replace tooltips, rows wrap, 48 dp targets; Reduced motion: chart appears drawn. Calm mode / game off: numbers stay (this is not XP); no level or XP text on this screen.
`line_chart.dart`: a flat CustomPainter chart (`AkLineChart`) with axes, gridlines in `divider`, line in `accentLine`, dots, optional animated draw-in of 300 ms (stroke trim; disabled by reduced motion); semantic label from a summary string. No gradient, no glow, no shadow.

## Acceptance (run; raw tails max 20 lines)
`flutter analyze lib test`; `flutter test test/growth_screen_test.dart test/shell_test.dart test/screen_test.dart`. growth_screen_test: empty state; with demo sets the seven rows, a range switch changes the numbers; chart has axis labels; hard-felt legend has icons; calendar shows time of day and minutes; 200% text, dark, reduced motion, Chalk and Mitti build without overflow. Grep for BackdropFilter, Gradient, BoxShadow, text-glyph icons in your files. Report in 150 words.
