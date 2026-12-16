# v24 fixes (agent "Fix"): finish what was left wrong or unchecked in v23
Files owned: lib/design/body_art.dart, body_map.dart, lib/screens/today_screen.dart, growth_pages.dart, muscle_page.dart, tool/v24_shots.dart, tests for these. Not yours: tests/files of the Sim agent (test/simulation_*, docs/research), tokens.dart, button.dart, panel.dart, session/summary screens (only if a defect is found there: fix with a small Edit and list it).
Rules: CLAUDE.md, decisions D1 to D20 (D18 dark-first game look, no gradient/glass/blur/shadow, labels <= 8 words). No new packages, no git, no flutter build, targeted tests per step, tree green, full suite once at the end.
Do (render with a copy of tool/v21_shots.dart; dark default, light via platformBrightnessTestValue + data.setTheme(ThemeChoice.light); LOOK at each image with Read; at most 12 images):
1. Body map: hands and feet are blobby (see docs/mockups/u-v22-muscles.png): refine the hand and foot outlines in body_art.dart (smoother, a clear thumb-less mitten shape for hands, an arched foot), keep every region test and the proportions test green. Compare before/after.
2. Today: the Energy chips sit against the right edge; make the Change day / Energy row fit with 16 dp margins at 100% and wrap cleanly at 200%.
3. Light theme: render Session (entry and logged), Summary and Today in LIGHT (agent A's light shots rendered dark: set the theme preference to light in the tool) and fix any visible defect (contrast, muddy hero, hairlines).
4. Growth sub-pages (Lifts, Personal bests, How hard it felt, Calendar) were never rendered: render them in dark and light with demo data, fix defects; muscle page: faint progress, back label check.
5. TalkBack cannot be run here: instead write one widget test that every tappable on Today, This week, Session and Summary has a non-empty semantics label and a 48 dp target; fix misses.
Report <= 150 words: changes, [ran] tails, [seen] defects left, [unverified].
