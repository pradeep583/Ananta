# R3 spec 1 of 3: Integrator (shared files), runs FIRST

Goal: the shared pieces every R3 screen needs, so the two UI agents (specs r3-today-session.md and r3-you-settings.md) never edit the
same file. Decisions: docs/decisions.md. Look: docs/design-system-v2.md. Components: lib/design/design.dart (R2, frozen).
No new library. No git. Out-of-scope problems: one line in docs/issues.md.

## Files owned
`lib/data/app_data.dart` (additive only), `lib/domain/recap.dart` (new) + `test/recap_test.dart`, `lib/tokens.dart` (only `Tokens.of`),
`lib/main.dart`, `lib/screens/shell.dart`, `lib/screens/routes.dart`, new `lib/screens/muscles_screen.dart` (interim), `test/shell_test.dart` (new).
Not yours: today/session/summary/settings/you screens, `lib/design/*`, `lib/glass.dart`.

## 1. Frozen interfaces you must provide (UI agents code against these exact names)
- `lib/domain/recap.dart`: `class Recap { final String day; final String? title; final int sets; final Map<Difficulty,int> counts; final int unrated; final int? minutes; }`
  and `Recap? lastRecap(Iterable<SetRecord> sets, {required String before, Iterable<SessionRow>? sessions})` (pure Dart: the latest day strictly before
  `before` that has working sets (warm-ups excluded); `minutes` and `title` come from the matching session row when there is one, else null).
  Check the real name of the session row class in lib/data/database.g.dart before using it; if domain must stay Flutter/Drift free, take plain values instead and
  say so. Tests: empty, unrated only, mixed counts, ignores warm-ups, picks the latest day, ignores today.
- `AppData` additions: `AppStyle get style` + `Future<void> setStyle(AppStyle)` (prefs key `style`, values 'chalk'/'mitti', default chalk);
  `Map<MuscleGroup7, MuscleLevel> get muscleLevels` (all 7 keys, from the logged sets, using `muscleLevel`; never lower than a stored high-water mark:
  store `mlevel:<group>` ints in prefs and merge with `raiseOnly`, updating after each set write); `Recap? get lastRecap` (relative to today);
  `({MuscleGroup7 group, double kg})? get bestChange4w` (the group with the biggest positive `beforeAfter` strength change over 4 weeks, null if none);
  `finishWorkout` also stores the workout's `title` in `sessions.title` and links the day's sets logged since `startedAt` to the new session id
  (`logged_sets.session`), in the same transaction. `addSet` already accepts `difficulty` (R2); do not change it.
  Do not rename or change any existing member.
- `Tokens.of(context)`: return `Tokens.resolve(StyleScope.of(context), brightness)` instead of always Chalk (Chalk stays the default when no scope). The existing
  tests for Chalk must still pass.
- `main.dart`: wrap the app in `StyleScope(style: data.style, ...)` so changing `setStyle` restyles everything live. Keep the existing theme and motion wiring.
- `Routes`: keep every existing name. Add `/muscles-list` only if you need one; do not rename anything.

## 2. Shell (shell.dart): four tabs
Today, Muscles, Growth, You, using `AkTabBar` (R2) and the `AkIcon` tab icons. Eat is removed from navigation (the file stays; Fuel is R6).
- Today: `TodayScreen` (UI agent 1 rebuilds it; for now it is the existing widget).
- Muscles: new `MusclesScreen` (interim, yours): title "Muscles", one line "Tap a muscle to see its page", then seven `MuscleCard`s from `data.muscleLevels`
  (name, level, bar `setsIntoLevel` of `setsForNext`). Tapping a card opens the existing `/focus` picker for now. Empty state: levels 1, bars 0. Game off or calm:
  cards show names only (no level, no bar). R4 replaces this screen with the body map.
- Growth: the existing `ProgressScreen` unchanged for now (R5 replaces it).
- You: `YouScreen` from UI agent 2 (`lib/screens/you_screen.dart`, class `YouScreen`, no required arguments, takes `AppData` the same way other screens do). Until it exists,
  use the existing `SettingsScreen` and switch to `YouScreen` as your last step if the file exists by then; otherwise leave a one-line note in docs/issues.md.
- Keep the Resume bar and its behaviour. Keep tab state and the existing back-link Trail.

## 3. Acceptance checks (run; paste raw tails, 20 lines max)
1. `flutter analyze lib test`: no new issues in your files (other agents may be mid-edit later; this step runs alone).
2. `flutter test test/recap_test.dart test/shell_test.dart test/database_test.dart test/game_test.dart test/rules_test.dart`: pass. `shell_test.dart`: the shell shows four tabs
   named Today, Muscles, Growth, You; tapping each shows its screen; Eat is gone; Muscles lists seven groups.
3. `flutter test test/screen_test.dart`: fix only what the removal of the Eat tab breaks, with small Edit edits (do not rewrite the file); list what you changed.
4. Switching style in a test (`data.setStyle(AppStyle.mitti)`) changes `Tokens.of` accent for a widget built under the app root.

## Report (150 words max): status, files changed, results (raw tails), unverified, blockers.
