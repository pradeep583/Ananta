# Verifier R2

| # | check | result | evidence |
|---|---|---|---|
| 1 | flutter analyze (whole project) | PASS | "No issues found! (ran in 3.3s)" |
| 2 | flutter test (whole suite) | PASS | "00:24 +281: All tests passed!" (no failures, no rerun needed) |
| 3 | release split-per-abi build | PASS | armeabi-v7a 15972851 B (15.2MB), arm64-v8a 18423731 B (17.6MB), x86_64 19640391 B (18.7MB) |
| 4a | schemaVersion 3 | PASS | lib/data/database.dart:103 |
| 4b | onUpgrade one step per version, v1->v2 unchanged | PASS (read only) | database.dart:109-127: `if (from<2)` adds warmUp, note, creates sessions/routines/routineItems; `if (from<3)` follows. Identity with the old v2 step not proven (no git evidence); v1 test passes through it. Note: it throws unless to==3 (database.dart:110) |
| 4c | v1 and v2 DBs with data migrate, rows unchanged | PASS | test/migration_v3_test.dart:52 (v1), :67 (v2), :90 (fresh = saved schema); schemaAt + migrateAndValidate |
| 4d | meal_logs exists; delete-all clears it | PASS | database.dart:87-95; app_data.dart:127 in deleteEverything; test migration_v3_test.dart:98 |
| 4e | Difficulty rules | PASS | overload.dart:68-100; tests overload_difficulty_test.dart:27 (two Hard), :44 (Failed), :56 (Easy at top), :66 (unrated), :83 (200 random, kg never lower). Deviation: Failed holds the top kg of the session (overload.dart:84), not the failed set's own weight W; spec-ambiguous, comment says it never lowers. "Easy on every set" checks all sets passed in (overload.dart:94); warm-ups only excluded if caller filters. UNKNOWN whether callers filter |
| 4f | MuscleGroup7 mapping | PASS | muscle_groups.dart:7-14 (back = lats+upperBack, core = abs+lowerBack, legs 4, shoulders frontShoulders); test muscle_stats_test.dart:23 |
| 4g | raiseOnly | PASS | muscle_level.dart:33-35; test muscle_level_test.dart:39 |
| 4h | no kg / PRs in muscle level | PASS | muscle_level.dart uses only set counts; no kg, no isBest/PR |
| 4i | weekly hard sets, Easy excluded, half-count, before/after null, hardness counts | PASS | muscle_stats.dart:37-76; tests muscle_stats_test.dart:37,45,74,83,91 |
| 4j | SetRecord difficulty/session, addSet/setDifficulty/logMeal | PASS | training.dart:17-18,33,36; test migration_v3_test.dart:98+ |
| 5a | 51 AkIcon names match icon-spec | PASS | lib/design/icons.dart:12-70: 4+7+5+4+3+4+6+14+4 = 51. Naming differences only: actions "back" is `goBack`, "forward" is `goForward` (to avoid clash with muscle `back`); fuel "skip" is `skipMeal` |
| 5b | palette hex vs design-system-v2 s3, 4 palettes | PASS | tokens.dart:70-136, compared row by row (bg, surface, pressed, ink, muted, accent, onAccent, accentText, accentLine, control, danger): all match. `divider` is not in the doc: Chalk values (#D9D3C7/#35312B) match docs/slice-results.md:39; Mitti divider values are derived, marked [unverified] in tokens.dart:97 |
| 5c | Tokens.of / Chalk unchanged | PASS (with caveat) | tokens.dart:70-101 match design-taste.md:12-21 for every listed token; Tokens.of (line ~146) unchanged logic; regression test design_test.dart:36. Dividers and Sizes not listed in design-taste, old git values not checked |
| 5d | forbidden: BackdropFilter/ImageFilter/Gradient/BoxShadow/blur | PASS | grep over lib/design and lib/tokens.dart: no matches |
| 5e | emoji, Material imports | PASS | python scan: no emoji/symbol chars; only import is package:flutter/widgets.dart (17 uses) |
| 5f | new packages in pubspec | PASS | dependencies drift, sqlite3, path_provider; dev drift_dev, build_runner, flutter_lints: exactly the allowed list |
| 5g | nothing wired into screens | PASS | grep 'design/' and design.dart in lib/screens and lib/*.dart: no match |
| 5h | StyleScope, Ak.tokens, Tokens.resolve, Tokens.fill, shape tokens, AppStyle | PASS | style_scope.dart:6,18; tokens.dart fill, resolve, radius*, panelKind, tabMark |
| 6 | Visual check of PNGs | FAIL (defects) | r2-icons-mitti-dark.png and r2-components-chalk-light.png viewed. Defects: (a) Easy icon is a single tiny tick, hard to read as "1 bar", Good/Hard bars are tiny with no baseline, so the 4 difficulty icons look small next to the 24 dp set; (b) muscle icons: biceps and triceps are near-unreadable fragments, legs/back look dense and the highlighted region barely differs from the muted outline at 20 dp; (c) in SetTile the difficulty icon sits far from the number/tick and is tiny; (d) Skeleton blocks almost invisible against bg in Chalk light; (e) MuscleCard legs glyph looks heavy/filled; (f) both sheets have large empty space at the bottom (cosmetic). No clipping or overflow seen |
| 7 | Components all present | PASS | AkButton, SetTile, DifficultyRow, MuscleCard, DeltaChip, AkBar, RankBadge, FuelCard, FactStrip, QuestCard, Skeleton, AkTabBar, AkPanel, Ico all exist in lib/design and are exported in design.dart (design.dart also exports press.dart and text_action.dart, not in spec) |
| 8 | Domain acceptance runs 1-5 specific commands | UNKNOWN | I ran whole-project analyze and test (pass) rather than the spec's scoped commands; DB schema JSON/generated files not inspected |
| 9 | Design tests (contrast, 4 combos x 1.0/2.0 text, overflow) | UNKNOWN | included in the 281 passing tests; I did not read design_test.dart assertions in detail, nor re-run tool/design_sheet.dart |
| 10 | Mitti separate curved icon set, divider derivation | note | out of scope per spec; check docs/issues.md says so: UNKNOWN, not read |

Nothing was missing from the spec list (AkTabBar, Skeleton, FuelCard, FactStrip, QuestCard, Tokens.fill, StyleScope all exist).
