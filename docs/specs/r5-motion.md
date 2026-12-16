# R5 spec 4 of 4: Animations and loader (agent "Motion")
Owner: "a loading animation or some more animations". Decision D14: motion inside D3. Micro motion 300 ms or less, only transform and opacity, no spring or bounce, no looping except the loader while something is loading. Everything must respect reduced motion / the Animations setting (read how lib/motion.dart and the existing components decide this; reuse it). Flat: no glow, gradient or shadow. No new library. No git.

## Files owned
`lib/design/body_map.dart`, `lib/design/difficulty_row.dart`, `lib/design/bar.dart`, `lib/design/skeleton.dart`, new `lib/design/loader.dart` (export it from `lib/design/design.dart` with one line), `lib/design/set_tile.dart`, `lib/screens/summary_screen.dart`, `lib/screens/today_screen.dart`, `lib/screens/muscles_screen.dart`, the loading placeholder in `lib/main.dart` (small Edit only), new `test/motion_test.dart`, small Edits to other tests if needed. Not yours: tokens.dart, icons.dart, game.dart, settings/you/akhada, growth files, shell.dart.

## What to build
1. **AkLoader**: a small drawn loader (about 48 dp, flat, ink and accent line only): a barbell whose plates slide up and down in a 1.2 s loop, or a similar simple lifting motion you can draw with CustomPainter. Loops only while mounted; reduced motion = a still drawing with no loop. Semantics label "Loading". Use it (with `Skeleton`) where data is still loading: the not-yet-loaded state in main.dart, Today, Muscles. Never show it for less than 200 ms (delay appearance by 200 ms so fast loads show nothing).
2. **Body map fills ease in**: when the map first appears or a level changes, each region's fill animates from the previous step to the new one in 260 ms (opacity or colour lerp).
3. **DifficultyRow**: on selection the chosen button scales 0.94 to 1.0 in 150 ms and its icon bars draw in; the others fade to normal.
4. **AkBar**: fill animates to the new value in 260 ms (scaleX), also on first appearance (from 0).
5. **SetTile tick**: the check mark draws in 200 ms when a set is saved (there is a `DrawnTick` in lib/drawn_tick.dart to reuse if it fits).
6. **Summary**: numbers (XP, sets, minutes) count up to their value in 300 ms once; the level number from the existing level-up moment is untouched (D3: one step).
7. **Today panels**: on first arrival each panel fades in and rises 12 px, staggered 40 ms apart, total under 300 ms for the last one's own motion; never replays on tab switches (once per app open).
Reduced motion: no loops, no stagger, values appear final.

## Acceptance (run; raw tails max 20 lines)
`flutter analyze lib test`; `flutter test test/motion_test.dart test/design_test.dart test/today_test.dart test/session_flow_test.dart test/muscles_test.dart test/screen_test.dart`. motion_test: loader absent before 200 ms and present after, no animation controller left running after dispose, reduced motion shows no loop; bar reaches its value after 260 ms; count-up ends at the exact value; every new duration constant is <= 300 ms except the loader loop (assert in one place). Grep your files for BackdropFilter, Gradient, BoxShadow: none. Report in 150 words, with an honest list of what you could only check in widget tests and not on a phone.
