# R5 spec 1 of 4: Growth data (agent "GrowthDomain")
Pure Dart rules for the Growth screen, with tests. No UI. No new library. No git. Decisions: docs/decisions.md (D4: e1RM and PRs are display only, never XP). Label everything "strength and training volume", never muscle size.

## Files owned
New `lib/domain/growth.dart`, new `test/growth_test.dart`. In `lib/data/app_data.dart` only small Edit additions if a getter below is missing (another agent adds an `accent` preference there at the same time: never rewrite or format the file).
Existing pure functions to reuse (read them first): `lib/domain/muscle_stats.dart` (strengthIndex, beforeAfter, weeklyHardSets, groupWeeklyVolume, hardnessCounts), `lib/domain/overload.dart` (estimatedMax, history, isBest), `lib/domain/muscle_groups.dart`, `lib/domain/training.dart` (SetRecord), `lib/domain/recap.dart` (SessionInfo).

## Frozen interface (the Growth UI agent codes against these exact names)
```dart
enum GrowthRange { weeks4, weeks12, all }   // Duration? get window: 28 days, 84 days, null
class MuscleGrowth { final MuscleGroup7 group; final double? before; final double? after; final double hardSets; final double volumeKg; }
List<MuscleGrowth> muscleGrowth(Iterable<SetRecord> sets, GrowthRange range, {required DateTime now}); // all 7 groups, fixed order; hardSets = average per week in the window; volumeKg = average per week
class LiftPoint { final String day; final double e1rm; final double topKg; final int reps; }
List<LiftPoint> liftSeries(Iterable<SetRecord> sets, Exercise e, GrowthRange range, {required DateTime now}); // one point per day, best e1RM that day (1 to 10 reps only), oldest first
List<Exercise> trainedExercises(Iterable<SetRecord> sets); // most recently trained first, working sets only
class PersonalBest { final Exercise exercise; final String day; final double kg; final int reps; final double e1rm; }
List<PersonalBest> personalBests(Iterable<SetRecord> sets); // one per exercise: its best estimated max, newest day first
class HardnessWeek { final String weekStart; final Map<Difficulty,int> counts; final int unrated; }
List<HardnessWeek> hardnessByWeek(Iterable<SetRecord> sets, GrowthRange range, {required DateTime now}); // oldest first, weeks with working sets only
class CalendarEntry { final String day; final DateTime startedAt; final int? minutes; final String timeOfDay; final String? title; final int sets; }
List<CalendarEntry> calendarEntries(Iterable<SessionInfo> sessions, Iterable<SetRecord> sets); // newest first; timeOfDay: 'Morning' 05:00-11:59, 'Afternoon' 12:00-16:59, 'Evening' 17:00-20:59, else 'Night'; minutes = finish - start, null if unfinished; sets = working sets of that day
String strengthSummary(MuscleGrowth g); // one plain line for screen readers, e.g. "Back: strength index 52 to 62 kg, 9 hard sets a week." ; says "no data yet" when before/after are null; never says "gain" for a fall: "lighter period"
```
Rules: warm-ups never count; unrated sets count as working sets; a fall in strength is a normal value; no function ever returns negative XP-like values; no use of kg or PRs for XP (D4).

## Tests (test/growth_test.dart)
Empty input for every function; ranges choose the right window (28, 84 days, all); before/after null when one half has no data; hard sets exclude Easy and warm-ups; time-of-day buckets at 04:59, 05:00, 11:59, 12:00, 16:59, 17:00, 20:59, 21:00; unfinished session gives null minutes; personal best picks the best e1RM, ignores warm-ups and sets over 10 reps for e1RM; liftSeries is oldest first, one point a day; hardnessByWeek groups by week start; summary never says gain for a fall.
## Acceptance (run; raw tails max 20 lines)
`flutter analyze lib/domain test`; `flutter test test/growth_test.dart test/overload_test.dart test/overload_difficulty_test.dart test/muscle_stats_test.dart`. Report in 100 words.
