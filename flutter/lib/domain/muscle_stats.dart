// Muscle statistics, computed from the logged sets and never stored. Pure Dart.
//
// "Hard set" is Ananta's own definition (a working set that was not rated Easy) and is not a research term.
// Warm-up sets are never counted. A main muscle of the
// exercise counts a set as 1 for a group, a helping muscle as 0.5 (the same as weeklyVolume).
// A window is [Duration] back from [now]; null means all time.
import 'days.dart';
import 'difficulty.dart';
import 'exercises.dart';
import 'muscle_groups.dart';
import 'overload.dart';
import 'training.dart';

Iterable<SetRecord> _inWindow(Iterable<SetRecord> sets, DateTime now, Duration? window) {
  final to = dayKey(now);
  final from = window == null ? null : dayKey(now.subtract(window));
  return sets.where((s) => !s.warmUp && s.day.compareTo(to) <= 0 && (from == null || s.day.compareTo(from) >= 0));
}

bool _mainIn(SetRecord s, MuscleGroup7 g) => s.exercise.main.any(g.muscles.contains);

/// How much one set counts for a group: 1 for a main muscle, 0.5 for a helping one, else 0.
double _weight(SetRecord s, MuscleGroup7 g) =>
    _mainIn(s, g) ? 1 : (s.exercise.helping.any(g.muscles.contains) ? 0.5 : 0);

double? _best(Iterable<SetRecord> sets, MuscleGroup7 g) {
  final perExercise = <Exercise, double>{};
  for (final s in sets) {
    final e = _mainIn(s, g) ? estimatedMax(s) : null;
    if (e != null && e > (perExercise[s.exercise] ?? 0)) perExercise[s.exercise] = e;
  }
  if (perExercise.isEmpty) return null;
  return perExercise.values.fold(0.0, (a, b) => a + b) / perExercise.length;
}

/// The mean over exercises of each one's best estimated 1RM (1 to 10 reps) in the window, using
/// exercises whose main muscles are in [group]. Null when there is no data.
double? strengthIndex(Iterable<SetRecord> sets, MuscleGroup7 group, Duration? window, {required DateTime now}) =>
    _best(_inWindow(sets, now, window), group);

/// Hard sets in the week of [week]: working sets rated good, hard, failed or not rated; Easy ones
/// are left out.
double weeklyHardSets(Iterable<SetRecord> sets, MuscleGroup7 group, DateTime week) => sets
    .where((s) => !s.warmUp && s.difficulty != Difficulty.easy && inSameWeek(s.day, week))
    .fold(0.0, (sum, s) => sum + _weight(s, group));

/// Total kg x reps of working sets that train [group] (main muscles) in the week of [week].
double groupWeeklyVolume(Iterable<SetRecord> sets, MuscleGroup7 group, DateTime week) => sets
    .where((s) => !s.warmUp && inSameWeek(s.day, week) && _mainIn(s, group))
    .fold(0.0, (sum, s) => sum + (s.kg ?? 0) * (s.reps ?? 0));

/// The strength index of the first half of the window against the second half. Null when either
/// half has no data. A fall is a normal value, not an error.
({double before, double after})? beforeAfter(
  Iterable<SetRecord> sets,
  MuscleGroup7 group,
  Duration? window, {
  required DateTime now,
}) {
  final inside = _inWindow(sets, now, window).toList();
  if (inside.isEmpty) return null;
  final start = window != null
      ? now.subtract(window)
      : inside.map((s) => parseDay(s.day)).reduce((a, b) => a.isBefore(b) ? a : b);
  final mid = start.add(now.difference(start) ~/ 2);
  final cut = dayKey(mid);
  final before = _best(inside.where((s) => s.day.compareTo(cut) < 0), group);
  final after = _best(inside.where((s) => s.day.compareTo(cut) >= 0), group);
  return before == null || after == null ? null : (before: before, after: after);
}

/// How the sets felt in the window. Unrated sets are not counted.
Map<Difficulty, int> hardnessCounts(Iterable<SetRecord> sets, Duration? window, {required DateTime now}) {
  final counts = {for (final d in Difficulty.values) d: 0};
  for (final s in _inWindow(sets, now, window)) {
    final d = s.difficulty;
    if (d != null) counts[d] = counts[d]! + 1;
  }
  return counts;
}
