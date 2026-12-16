# R3 spec 3 of 3: UI agent 2 (You, Settings restyle, flat rule)

Runs in parallel with UI agent 1, after the Integrator. Goal: the You tab and a flat, style-aware Settings page, with the Chalk / Mitti switch and the Light / Dark / Follow phone choice.
Sources: docs/screens-v2.md section 4.7, docs/design-system-v2.md, docs/decisions.md (D2, D6, D7, D10, D11). Components: `lib/design/design.dart`. No new library. No git.

## Files owned (only these)
New `lib/screens/you_screen.dart` (class `YouScreen`, no required arguments, takes `AppData` the same way other screens do), `lib/screens/settings_screen.dart`, `lib/screens/akhada_screen.dart`,
`lib/glass.dart` (to remove blur; keep `Pressable`, `Toggle`, `Segments`, `CollapsingTitle`, `confirmDestructive` working for the screens that still import it: focus_screen, routine_screen), `lib/screens/setup_screen.dart` (flat only),
new `test/you_test.dart`; small Edit-only changes to `test/screen_test.dart` for these screens (never rewrite it). Not yours: shell.dart, routes.dart, tokens.dart, today/session/summary, app_data.dart, lib/design.
Available from the Integrator: `data.style`, `data.setStyle(AppStyle)`, `data.muscleLevels`. Do not edit `app_data.dart`; if a member is missing, stop and report.

## You screen (one idea: "me")
Rows, icon + one word, each 56 dp, ruled in Chalk or tonal in Mitti (`AkPanel`):
1. **Rank** (`RankBadge`, level, XP to next, the one cosmetic for the rank (D6: placeholder name text only, nothing locked), line "Rank names are working names." (D10)) -> opens `AkhadaScreen`.
2. **Quests** (today's optional quest from the existing quest logic, "Take it" / "Not this", no timer) -> keep the existing quest behaviour; no new rules.
3. **Routine** -> `/routine`. 4. **Training setup** -> `/setup`. 5. **Settings** -> Settings page. 6. **About** (version, "Stored on this phone", **Measure this phone** -> existing Measure screen).
Game off: Rank and Quests rows are not shown. Calm: Rank shows the name only. Empty: rank 1, no cosmetic yet. Loading: `Skeleton`. Large text: rows grow, nothing clips.

## Settings page (reuse the existing switches and behaviour; change the look)
Flat: no `Glass`, no blur, no shadow, no gradient (D2). Groups: **Look** (Theme: Light / Dark / Follow phone; **Style: Chalk / Mitti** with a small preview of each, calling `data.setStyle`),
**Game** (Game on/off, Calm mode), **Training** (weekly goal, units if present), **Feel** (Animations: Follow phone / Always / Off; Vibration), **Tips** (the old daily lines: off by default, D7), **Data** (Danger zone: Delete everything, with the existing confirmation).
Age: one line "For people 18 and over." in About (D11). Labels 8 words or fewer. Existing preference keys and their meaning must not change (the saved values keep working).
The Style switch changes the whole app live (the Integrator wired `StyleScope`).

## Akhada screen and setup
Restyle only (flat, tokens, `Ico`): no behaviour change. Replace text-glyph icons (`›`, `×`, `+`, `−`) in your files with `Ico`.

## Acceptance checks (run; paste raw tails, 20 lines max each)
1. `flutter analyze lib/screens lib/glass.dart test` no issues in your files.
2. `flutter test test/you_test.dart test/screen_test.dart`: pass. you_test covers: rows present; game off hides Rank and Quests; choosing Mitti changes the live accent and persists after reopening; Follow phone / Light / Dark choice persists; Delete everything still asks first.
3. Overflow at 200% text, dark, reduced motion for You and Settings in both styles.
4. Grep: no `BackdropFilter`, `ImageFilter`, `BoxShadow`, `Gradient` in lib/glass.dart, you_screen.dart, settings_screen.dart, akhada_screen.dart, setup_screen.dart. (focus_screen and routine_screen still call Glass: it must now draw flat.)
5. Say which text-glyph icons remain anywhere in your files.

## Report (150 words max): status, files changed, results (raw tails), unverified, blockers.

## Added by the orchestrator after the Integrator
`lib/glass.dart` still decides dark mode with `identical(t, Tokens.dark)` (see docs/issues.md). That breaks under Mitti, where tokens come from `Tokens.resolve`. Fix it in glass.dart (you own it): decide dark from the
`Brightness` of the context or a `Tokens` field, never `identical`.
