# Verifier R3

Run 2026-12-15 by a verifier that did not write the code. Created one file besides this report: `flutter/tool/r3_shots.dart` (screenshot tool; `tool/screen_shots.dart` was stale: it uses the Eat tab and "Start workout"). Screenshots use DEMO data (6 made-up weeks of sets, a fixed clock of 2026-12-14); they are in `docs/mockups/r3-*.png`, 26 files, 360 x 800.

## Commands
- `flutter analyze` (whole project): `No issues found! (ran in 3.7s)`.
- `flutter test` (whole suite): `+326 -1`. The one failure: `test/session_flow_test.dart: the summary shows the counts, XP and the way on`. Rerun twice alone: fails both times with `Expected: [2] Actual: [null]` at session_flow_test.dart:141. Not flaky.
  Cause (read from code): shell.dart `_onTabRequest` sets `tabRequests.tab = null` as soon as it handles the request, so the test's own listener (line 139) sees null. The app behaviour (switch to Growth) is likely fine; the test is wrong or order-dependent. The R3 report must not say "all pass".

## Spec checks
| Check | Result | Evidence |
|---|---|---|
| a. Four tabs, Eat not in tab bar | PASS | `lib/design/tab_bar.dart:10` lists Today, Muscles, Growth, You; `shell.dart:72-75` maps 0..3; shell_test.dart:46 asserts four labels and no "Eat". `eat_screen.dart` still exists but nothing references `EatScreen` (grep). |
| b. Today content | PASS | `today_screen.dart:309-388`: title, subtitle, Start, recap (`_recap` 202), strength panel (`_strength` 245), RankBadge (329). Screenshots show it. No Fuel/fact/daily line/level card/how-it-works: grep for Fuel, FactStrip, dailyLine finds nothing in today_screen. Extra items present that the spec did not list: Energy chips, Change / Switch day / See exercises links, "Make today a rest day". |
| c. Tick then DifficultyRow; unrated saves; no waiting | PASS | `session_screen.dart:119` `addSet` with no difficulty (saved first), `:155-157` `_rate` calls `setDifficulty` after; row at `:320-322`. Tests session_flow_test.dart:76-98 pass. Taps Start to rated set: Start 1, tick 2, rating 3 (test comment line 76 agrees). |
| d. Failed earns normal XP | PASS | `domain/game.dart:84` XP is `setXp * min(sets per day, 20)` and never reads difficulty; `domain/difficulty.dart:2` says so. Test session_flow_test.dart:112-121 expects `data.xp == 110` for a Failed set. Note: the test compares with a literal 110, not with a Good set. |
| e. Summary: See growth, Done, zero state | PASS | `summary_screen.dart:141-143` "Nothing logged. Fine." + Done only; `:157-171` "Good session.", See growth, Done. Test at session_flow_test.dart:146 passes. The See growth test (123) is the one that fails (see above). |
| f. level_up.dart (D3) | PASS | `level_up.dart:19` 700 ms, `Curves.easeOutCubic` (line 22), `forward()` once (line 31), 12 px fade, no rays, no repeat. |
| g. Settings contents | PASS | `settings_screen.dart`: Style Chalk/Mitti (61-71), Theme Light/Dark/Follow phone (53-56), Game (81-88), Calm (92), Animations (113), Vibration (123), Tips (130-136), Delete everything with `confirmDestructive` (33-39, 147). Screenshots show Look, Game, Training; the rest are below the fold (not viewed). |
| h1. Banned effect grep (BackdropFilter, ImageFilter, BoxShadow, Linear/Radial/SweepGradient) in lib | PASS | Zero hits in `lib`. |
| h2. Text-glyph icons in lib/screens and lib/design | FAIL | Remaining (excluding a comment and the multiplication sign in text): `focus_screen.dart:261` ×; `parts.dart:128` ‹ (back trail, seen in every Session shot); `parts.dart:227` default `end='›'`; `routine_screen.dart:344` ↑, `:354` ↓, `:361` ×, `:522` ×; `session_options.dart:106` "−2.5"; `session_screen.dart:401` "−15", `:514` ›; `shell.dart:113` "Resume ›"; `today_screen.dart:611` ›, `:749` ×. Not in lib/design. (`akhada_screen.dart:104` is a comment; `session_screen.dart:266`, `today_screen.dart:102` use × as a times sign in text.) |
| i. Version | PASS | `pubspec.yaml:4` `16.0.0+16`; `you_screen.dart:14` `akhadaVersion = '16.0.0'`. `release/akhada-v16.apk` not checked. |
| j. No new dependency | PASS | pubspec deps: drift, flutter, path_provider; dev: flutter_test, flutter_lints, drift_dev, build_runner. sqlite3 is not listed directly (allowed, not required). |

## Visible defects (files viewed: chalk-light-1-today, chalk-light-2-session, chalk-dark-2-session, mitti-dark-1-today, mitti-dark-3-summary, mitti-light-4-muscles, chalk-dark-5-you, mitti-light-6-settings, chalk-light-200pct-1-today)
- Session (chalk-light-2, chalk-dark-2): back trail uses the text glyph ‹; the "›" on the next exercise is a text glyph; "30 kg x 8" shows a letter x. Swap and Skip sit mid-screen, not at the bottom as the spec says. The pinned Rest and "Set saved" and stepper dock takes about 40% of the 800 px height and squeezes the list. The "First time: start light" hint stays while the set is already logged.
- Today (chalk-light-1, mitti-dark-1): strength panel bars are all empty even though the rows say Lv 3 (bars at 0 for demo data, plausible but not confirmed). Start button: dark text on orange or amber, readable. Below the fold is empty space, about 200 px. "Make today a rest day" is an extra link.
- Today at 200% (chalk-light-200pct-1-today): tab bar labels "Muscles" and "Growth" nearly touch; the recap is cut by the tab bar, so the page must scroll (spec allows scrolling). No overflow stripes seen.
- Summary (mitti-dark-3): about 60% of the screen is empty; "No ratings yet." because the demo set was unrated, which is correct. "0 min · 1 set" reads oddly.
- You (chalk-dark-5): the Rank row mixes four text lines, so it is not a clean 56 dp row; "Settings" uses a "..." icon, which is vague. Row icons are consistent.
- Settings (mitti-light-6): the Mitti style preview has a stray vertical white sliver at its left edge. The Game row uses an empty-circle icon that does not say "game". The theme control reads "Follow phone" selected, fine.
- Muscles (mitti-light-4): Biceps and Triceps icons are near-identical rectangles and hard to tell apart. Bars are empty for Chest although it is Level 3.
- Demo data: level shows 1 and "90 XP to level 2" after 54 sets, because the demo has no finished-session rows. This is my data, not an app defect.

## Anti-slop checklist (docs/design-taste.md), from the screenshots and code grep
| Item | Result |
|---|---|
| No gradient, glass, blur, glow, shadow | PASS (grep zero, flat in all shots) |
| Emoji as icons | PASS (none seen) |
| Mixed icon sets/weights | FAIL: text glyphs ‹ › × − mixed with drawn icons (see h2) |
| Grid of identical cards / same rounded box around everything | PASS in Chalk; WARN in Mitti (Muscles is seven identical rounded cards, as the spec asks) |
| One accent hue | PASS (orange in Chalk, amber in Mitti) |
| Done state = ink tick plus word | UNKNOWN (tick drawn in orange in the Session shot, "Set saved" has an orange tick) |
| Big tabular numbers | PASS (weights, reps, XP) |
| Spacing from the scale | UNKNOWN (not measured) |
| Targets 44 px or more; primary 56 px | PASS by eye for Start, difficulty row, stepper; not measured; the tab bar at 200% is tight |
| Motion 300 ms or less, reduced motion honoured | UNKNOWN (level-up is 700 ms, within D3 1 s; page moves 380 ms per D3; reduced-motion shot of Today exists, `r3-chalk-light-reduced-1-today.png`, not viewed) |
| Empty/loading/error states | PASS for tested empty states; error and loading UNKNOWN visually |
| Calm mode and game off | PASS in tests (today_test.dart:99, shell_test.dart:76, you_test.dart:96-107); not seen on screenshots |
| No guilt copy | PASS (welcome-back text says "Good to see you.", no counts) |
| Squint test: one obvious action | PASS on Today (the Start button) |
| 200% text | PASS (overflow tests pass at 200% for Today, Session, Summary, You, Settings; one shot viewed) |

## Interim-screen honesty
- Muscles is a plain list of seven `MuscleCard`s under "Tap a muscle to see its page"; there is no body map (shell_test.dart:46-60). Tapping a card opens the old `/focus` picker.
- Growth is the old Progress screen (`shell.dart:73` `ProgressScreen`); the test looks for the text "Progress".
- Eat is gone from the tab bar and unreachable (no reference to `EatScreen`), but the file remains.
- The You > Settings Tips toggle (`dailyLineOn`, `setDailyLine`) has no visible effect: nothing outside settings_screen.dart and app_data.dart reads it, and Today no longer shows the daily line.
- Not viewed: the Settings screens below the fold (Feel, Tips, Data) were checked in code only.
