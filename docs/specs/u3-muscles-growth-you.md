# U3 spec: Muscles, Growth, You, Settings, muscle page in the new look (agent "UI2b")
Runs after Stage 1 (System2 and Art are verified), in parallel with U2. Source: docs/ux-upgrade.md 4 and 4b, mockups docs/mockups/up-muscles-orange-light.png (layout intent only: its body drawing is broken, use the Art agent's `lib/design/body_art.dart` / `BodyMap`), up-growth-orange-light.png, docs/decisions.md. No new library. No git. No blur, glow, shadow or gradient.

## Files owned
`lib/screens/muscles_screen.dart`, `muscle_page.dart`, `growth_screen.dart`, `growth_pages.dart`, `you_screen.dart`, `settings_screen.dart`, `akhada_screen.dart`, `setup_screen.dart`, `library_screen.dart`, `focus_screen.dart`, `routine_screen.dart` (restyle only), `lib/design/line_chart.dart`, `lib/design/muscle_card.dart` (the Art and System2 agents are done with them by then), tests `muscles_test.dart`, `growth_screen_test.dart`, `you_test.dart`, small Edits to `screen_test.dart`. Not yours: tokens, other lib/design, Today/Session/Summary, domain, data.

## Muscles
Title row: "Muscles" + caption "Tap a muscle to open it" and the Front / Back `AkPill` pair (48 dp). One large `AkPanel` holding `BodyMap` (legend on: `legend: true`), as big as fits; below it ONE panel of seven rows: small muscle icon (the new filled-region icons), name, `AkBar` (no bar when the group has no progress), "Lv N". Game off / calm: outline body, rows show names only. States per docs/screens-v2.md 4.4.

## Muscle page
Same content as now (level and bar, how to train, common mistake, you should feel it in, exercises with kit and level words, growth line) laid out as: title, an `AkHero`-less top (no accent block here) with the body icon of the group and `AkStat` level, one `AkPanel` for the three guide lines (labels 13 px muted, text 16 px ink), the exercises as one `AkPanel` of 56 dp rows. Growth line shown as `DeltaChip` only when positive.

## Growth
Title + caption "Strength and training volume"; range `AkPill`s (4 weeks, 12 weeks, All time); ONE hero panel: the best-improving lift's name, the big change `AkStat` ("+10 kg"), "52 to 62 kg", and the `AkLineChart` with axis labels and an accent end dot (chart colours from tokens; line 3 to 4 dp); under it ONE panel of the seven muscle rows (small muscle icon, name, "9 hard sets a week", a `DeltaChip`: "lighter period" in neutral ink for a fall); then the four sub-page links (Lifts, Personal bests, How hard it felt, Calendar) as one panel of 56 dp rows with a `goForward` icon. Empty: the empty chart drawn plus "Log a session to see growth". Sub pages: restyle with the same components (their content stays).

## You and Settings
You: rows in tonal panels (Rank with `RankBadge`, Quests, Routine, Training setup, Settings with `AkIcon.settings`, About). Settings groups as panels with `AkPill` choices for Theme and Style and the accent swatches; all 48 dp. Remove any remaining outlined boxes and hairline-only rows from these screens. Akhada screen, setup, library, focus and routine: only swap to the new components/tone (no behaviour changes, no text changes except where a control moves).

## Acceptance (run; raw tails max 20 lines)
`flutter analyze lib test`; `flutter test test/muscles_test.dart test/growth_screen_test.dart test/you_test.dart test/screen_test.dart test/shell_test.dart`. Overflow at 200% text, dark, reduced motion, Chalk and Mitti for Muscles, muscle page, Growth (+ its sub pages), You, Settings. Grep your files for BackdropFilter, Gradient, BoxShadow, text-glyph icons: none. Report in 150 words and name every behaviour you touched.
