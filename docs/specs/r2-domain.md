# R2 spec: Domain (agent "Domain")

Goal: schema v3, difficulty-aware overload, muscle stats, muscle levels, the 7-group UI mapping. Pure Dart
rules first, with tests. **No UI. No new library.** Decisions: docs/decisions.md. Audit: docs/r0-audit.md
sections 4 and 6.

## Files owned (only these)
`lib/data/database.dart`, `lib/data/database.g.dart` (generated), `lib/data/app_data.dart` (additive
methods only, see below), `drift_schemas/drift_schema_v3.json`, `test/generated/schema_v3.dart` and
`test/generated/schema.dart` (generated), `lib/domain/training.dart` (add optional fields only),
`lib/domain/overload.dart`, new `lib/domain/muscle_groups.dart`, `lib/domain/muscle_stats.dart`,
`lib/domain/muscle_level.dart`, tests `test/migration_v3_test.dart`, `test/overload_difficulty_test.dart`,
`test/muscle_stats_test.dart`, `test/muscle_level_test.dart`, existing `test/database_test.dart` (update the
schema-version assertions only). **Not yours:** anything in `lib/design`, `lib/tokens.dart`, screens, `lib/domain/difficulty.dart`
(frozen, already written: `enum Difficulty {easy, good, hard, failed}` with `.label`, `Difficulty.parse(String?)`).

## 1. Schema v3 (add only; nothing the user saved is rewritten)
- `logged_sets.difficulty` TEXT nullable (a `Difficulty.name`); `logged_sets.session` INTEGER nullable.
- `sessions.title` TEXT nullable, `sessions.focus` TEXT nullable.
- New table `meal_logs`: id (auto), day TEXT, at DATETIME, slot TEXT ('pre' or 'post'), meal TEXT (a key),
  skipped BOOL default false. Index on day.
- `food_days` stays untouched and unused. "Delete everything" must also clear `meal_logs` (find the delete-all in
  app_data.dart).
- `schemaVersion` 3. Rewrite `onUpgrade` as one step per version: `if (from < 2) {...existing v2 step...}`
  then `if (from < 3) {...}`. Behaviour for 1 to 2 must stay identical.
- Dump the schema: `dart run drift_dev schema dump lib/data/database.dart drift_schemas/` then
  `dart run drift_dev schema generate drift_schemas/ test/generated/` (check README in flutter/ for the exact form).

## 2. SetRecord and AppData (additive)
- `SetRecord` gets optional `difficulty` (Difficulty?) and `session` (int?). Existing constructors still compile.
- `AppData.addSet(...)` gains an optional `Difficulty? difficulty` and `int? session`; add
  `Future<void> setDifficulty(int setId, Difficulty? d)`. `finishWorkout` accepts optional `title`, `focus`
  and stores them. Add `Future<void> logMeal({day, slot, meal, skipped})` and a stream or getter for meal logs.
  Do not change any existing signature or behaviour.

## 3. Overload engine (lib/domain/overload.dart; keep existing functions and tests passing)
Add `nextTargetFor(List<SetRecord> last, Exercise e, {range, step})` returning the existing `Target?` type
(or a documented extension of it), using double progression plus difficulty:
- Any set rated **Failed** at weight W: next target is W again (same weight), reps = max(low, fewest reps achieved).
- **Two Hard in a row** (last two working sets of the last session, same weight): hold the weight, aim for the same reps; never add load.
- **Easy** on every working set at the top of the rep range: add one step (raised: true) even if only one set
  was at the top weight.
- All other cases: existing `nextTarget` behaviour. Unrated (null) sets behave exactly as today.
- Never lowers the weight. Timed exercises unchanged.
Also add `bool suggestEasierWeek(...)` only if `hasHeldSteady` cannot serve; otherwise reuse it (soft suggestion, no new rule).

## 4. Muscle groups for the UI (D8) - lib/domain/muscle_groups.dart
`enum MuscleGroup7 { chest, back, shoulders, biceps, triceps, legs, core }` with `label` and
`Set<Muscle> muscles`: back = {lats, upperBack}; core = {abs, lowerBack}; legs = {quadriceps, hamstrings,
glutes, innerThighs}; shoulders = {frontShoulders}. Saved enums `Muscle` and `Group` stay unchanged.

## 5. Muscle stats (lib/domain/muscle_stats.dart), computed, never stored
Pure functions over `Iterable<SetRecord>` and a window (4 weeks, 12 weeks, all time as `Duration?`):
- `strengthIndex(sets, group, window)` = best estimated 1RM (existing `estimatedMax`, 1 to 10 reps) among working
  sets whose exercise's **main** muscles are in the group, per exercise then the mean of each exercise's best.
- `weeklyHardSets(sets, group, week)`: working sets (not warm-up) with difficulty good, hard, failed or null
  (old data); Easy sets are not counted. Main muscle = 1 set, helping = 0.5 (same as `weeklyVolume`).
- `weeklyVolume` per group: sum of kg x reps over working sets.
- `beforeAfter(sets, group, window)` returning (before, after) strength index: the best in the first half of the
  window vs the best in the second half; null when either half has no data. A fall is a normal value, not an error.
- `hardnessCounts(sets, window)` -> counts of Easy/Good/Hard/Failed (unrated excluded) for the "how hard I pushed" view.
Document in the file header that "hard set" is our definition and needs a coach's review.

## 6. Muscle levels (lib/domain/muscle_level.dart), pure
`muscleLevel(Iterable<SetRecord>, MuscleGroup7)` -> (level, setsIntoLevel, setsForNext). Set-based only (never kg,
never PRs, D4): each working set counts 1 for main muscles, 0.5 for helping; level n needs `3 * n * (n - 1)`
weighted sets (same curve as `exerciseLevel` in game.dart; reuse it, do not copy). `Level` starts at 1.
Also `Map<MuscleGroup7,int> raiseOnly(prev, next)` = per group max(prev, next), so levels never decrease when a
set is deleted. Storing the previous levels is R7's job.

## Frozen interfaces (change only through the orchestrator)
`Difficulty` (above); `MuscleGroup7`; the SetRecord additions; function names in sections 3 to 6.

## Acceptance checks (all must be run, raw tail pasted)
1. `flutter analyze lib/data lib/domain test` has no issues in your files.
2. `flutter test test/database_test.dart test/migration_v3_test.dart test/overload_test.dart test/overload_difficulty_test.dart test/muscle_stats_test.dart test/muscle_level_test.dart test/game_test.dart` passes.
3. Migration test: a v1 database and a v2 database, each filled with sets, a session, food, a rest day, prefs and a
   routine, migrate to v3 with every old row unchanged and the new columns null; a fresh database matches the saved v3 schema; the new table exists and "delete everything" clears it.
4. Overload tests cover: two Hard in a row holds; Failed holds; Easy at top adds a step; unrated behaves as before;
   weight never drops (property: for 200 random histories the target kg >= last top kg).
5. Muscle tests cover: back = lats + upperBack; core includes lowerBack; weekly sets half-counted for helping muscles;
   Easy excluded; before/after null with one empty half; raiseOnly never lowers.
No behaviour change anywhere else: the existing 111 tests still pass (run them once at the end).

## Report (150 words max): status, files changed, check results (raw tail 20 lines max), unverified, blockers.
Out-of-scope problems: one line each in docs/issues.md. Do not touch git.
