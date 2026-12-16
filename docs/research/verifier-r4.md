# Verifier R4

Run 2026-12-15. No app source edited. Throwaway tool: flutter/tool/r4_shots.dart. Screenshots: docs/mockups/r4-*.png (DEMO data: made-up sets, not real progress).

## Commands
- `flutter analyze` (whole project): `No issues found! (ran in 3.3s)`
- `flutter test` (whole suite): `01:19 +345: All tests passed!` (no failures, no rerun needed)
- `flutter test test/library_test.dart`: 5 of 5 pass, incl. "triceps + back: pushdown, overhead extension, pull-up, pulldown and a row; no leg-only"

## Checks
| Check | Result | Evidence |
|---|---|---|
| 1 analyze | PASS | no issues |
| 2 tests | PASS | 345 passed, 0 failed |
| a Muscles tab: map + 7 rows; tap region or row opens /muscle/<group> | PASS | muscles_screen.dart:43-65 (BodyMap + MuscleCard x7, `open` pushes '/muscle/${g.name}'); body_map.dart:111-117 tap uses `hit`; muscles_test.dart tests "seven rows" and "Legs region opens page; row opens page". Real device tap not tried. |
| b fill step + Tokens.fill; game-off outlines only | PASS | body_map.dart:20-25 `fillStep` (0 / 1 / 2 / 3 / 3 / 4 by level), :240 `tokens.fill(step)`; muscles_screen.dart:45 `flat: !show`, body_map.dart:238 step 0 when flat; muscles_test fill-step test and game-off test; screenshot r4-chalk-light-gameoff-muscles.png shows outlines only |
| c muscle page: level, bar, 3 guide lines, group-only exercises, growth hidden unless positive | PASS | muscle_page.dart:48-61 level and AkBar, :67-69 three blocks, :44 `exercisesFor({group}, gear)`, :28-34 `growthLine` null for null or diff <= 0. Note: growthLine has no unit test of its own (only the code path); the "hidden when not positive" case is UNKNOWN by test, PASS by reading. |
| d triceps+back test | PASS | library_test.dart:8-15, result `+5 All tests passed`. Asserts pushdown, overheadExtension, pullUp, pulldown, a row (row, seatedRow or dumbbellRow), no leg-only exercise. |
| e cues <= 8, movements <= 14 | PASS | My Python count over lib/domain/exercises.dart: 63 exercises, 63 cue blocks each with exactly 3 cues, max cue 8 words ("Stand up with hips and chest rising together."), max movement 14 words ("Lying on a bench, the lifter lowers the bar to the chest, then presses."). Also enforced by test/content_test.dart. |
| f seven guides, each field <= 12 words | PASS | 21 fields counted, max 10 (chest howToTrain, legs feelIt), min 6. |
| f content flags | PASS with notes | Nothing medical, shaming, calorie or weight related. Low notes: "Pull your elbows down and back, not your hands" and "Letting the knees fall in" are very common gym-coaching phrases, so they may read as stock wording (cannot prove copying; coach/owner to judge). "Holding your breath or letting the lower back arch" edges toward technique advice; needs coach. "The rounded cap on top of each arm" for shoulders is loose anatomy (deltoid sits on the shoulder, not the arm). |
| g saved data safety | PARTIAL / UNKNOWN | Current file: 63 Exercise entries, 12 Muscle values (chest, frontShoulders, biceps, abs, quadriceps, innerThighs, upperBack, lats, triceps, lowerBack, glutes, hamstrings), 63 gear and 63 level fields. Matches docs/r0-audit.md counts (63, 12). I did not diff against the pre-R4 file because the brief says no git and no earlier copy is on disk, so renames are UNKNOWN beyond the identical counts and the enum names matching those the tests reference. The previous-name test coverage (migration_v3_test, database_test, rules_test) all pass. |
| h forbidden effects in 3 files | PASS | grep for BackdropFilter, ImageFilter, BoxShadow, Gradient, shadow, blur: only a comment line (body_map.dart:2 "no gradient, glow or shadow"). Grep for text-glyph icons: none. Icons use Ico/AkIcon. |
| i no new dependency | PASS | pubspec.yaml deps: drift, flutter, path_provider, sqlite3; dev: flutter_test, flutter_lints, drift_dev, build_runner. Nothing map-related added. (Cannot compare with earlier pubspec without git.) |
| j figures unchanged | PARTIAL | Whole suite incl. figure tests passes. Moves.dart gained `backFoot`, `backTurn`, `footTurn` as optional fields (moves.dart:50-72); rig.dart:173 and :239-270 branch only when those are set, so existing moves take the old path by reading. I could NOT diff old and new renders. In r4-figures-core.png the ten existing figures look plausible (squat, bench, deadlift, row, pulldown, curl, pushdown, pullUp, lunge, plank); no limb-through-body seen at this resolution. Pulldown bar is a tiny dot (as the report says). |

## Figure sheets (viewed)
- r4-figures-new.png: benDip, superman, birdDog, cableCrunch, stepUp, bulgarianSplitSquat read as their exercise at this size (bench dip: body hanging off bench, step-up on a box, split squat with rear foot on a bench, superman prone with arms and legs lifted, bird dog on all fours). Small image, so joint detail is UNKNOWN. Several figures are tiny relative to the sheet.
- r4-figures-core.png: lateralRaise still shows an arm forward (a front raise), matching the Figures report; correctly left flagged off. Lat pulldown, squat, bench look right.

## Visible defects (screenshots)
1. Body map is a crude mannequin: stick arms with no hands, legs end where the fill ends (no calves), thin sliver regions for shoulders and biceps. Reads as simple but not anatomical.
2. Map is only 200 dp wide on a 360 dp screen; wide empty margins left and right; the map pushes the rows down so only 2 rows show above the tab bar at 360x800 (rows are the accessible path).
3. At 200% text the map shrinks to 150 dp; regions (biceps, abs, shoulders) become about 8 to 15 dp wide. The 48 dp hit slop is by centre distance, so adjacent thin regions can compete. Not tested on a device (UNKNOWN).
4. Fill steps are hard to tell apart: levels 2 and 3 differ by a light vs mid orange; no legend on the map. In dark, filled regions have low contrast against the dark-grey body.
5. Level icon on the exercise rows (single, double, triple chevron) sits next to the go-forward chevron and can be mistaken for an expand arrow.
6. Muscle page: guide labels ("How to train it") are small grey caption text above body text; fine at 100%, but at 200% the header block (Level, bar, growth, three blocks) takes the whole first screen and the Exercises list starts off-screen.
7. Game off: the page still shows the growth line "+6.5 kg in 4 weeks" (spec does not forbid it). It sits right under the title with no label; with level and bar hidden the line reads as an orphan.
8. In my demo, every bar showed "0 of N sets" (chest, back, triceps). It may be a coincidence of the made-up counts landing on level boundaries; whether the bar renders partial progress correctly is UNKNOWN from screenshots (the unit test file muscle_level_test.dart passes).
9. Mitti: row cards are rounded boxes in a list (Mitti style choice); the first row is partly covered by the tab bar at scroll top (normal scroll).
No overflow, clipped labels or overlapping regions seen. Region boundaries do not overlap each other.

## Anti-slop checklist (design-taste.md)
| Item | Result | Note |
|---|---|---|
| No decorative gradient | PASS | flat fills |
| No glass, blur, glow, shadow | PASS | none in the 3 files |
| No emoji icons | PASS | |
| One icon set | PASS | AkIcon throughout |
| No identical card grid | PASS | list with dividers in Chalk; Mitti uses rounded rows by design |
| No Inter or default look | PASS | Barlow |
| No lorem or filler | PASS | real exercise names |
| No bounce or confetti | PASS | none seen; motion not exercised in stills (UNKNOWN) |
| One accent hue | PASS | orange only for fills and growth text; Mitti amber for fills |
| Flat surfaces, thin dividers | PASS | |
| Big tabular numbers | PASS | "Level 3" shown in heading type |
| Spacing from scale | PASS by reading (Space.* used); not measured |
| Targets 44 px+ | UNKNOWN | rows and toggle PASS (Sizes.primary, minWidth 96); map regions rely on slop, not measured on device |
| Reduced motion, 200% text | PASS | tests build without overflow; 200% screenshot viewed |
| Empty, loading, offline, error states | PARTIAL | empty viewed ("Your first sets fill the map."); loading is Skeleton (by reading); error state of the map is spec'd as "levels -" but not implemented in muscles_screen.dart (no such branch) |
| Calm / game off | PASS | outline map, rows names only (screenshot); calm uses same `showXp` |
| No guilt copy | PASS | |
| Squint test, one obvious next action | PARTIAL | the map is the focus; fine |

## Honesty: interim or needs a coach
- Growth tab is still the older screen (not part of R4); Fuel (food) is unchanged and still follows D1 vs CLAUDE.md wording difference.
- Map error state ("map drawn, levels -") is not built.
- Map is simple geometry from the 12 old regions; calves, forearms, traps and rear shoulders are not drawn (D8 note).
- Needs a coach: all 21 guide lines and all 63 x 3 cues and 63 movement lines; the 3 figures not drawn (lateralRaise, sidePlank, adductorMachine) and low-severity figure flags (deadBug, legRaise, gluteBridge feet).
- Not verified: any real phone, TalkBack, performance, release build.
