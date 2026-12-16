// Growth screen rules: strength and training volume per muscle group, lift series, personal bests,
// how sets felt, and a session calendar. Pure Dart, computed from logged sets, never stored.
// Display only: nothing here feeds XP (decision D4). Warm-ups never count; unrated sets are working
// sets. A fall in strength is a normal value. Never muscle size.
import 'days.dart';
import 'difficulty.dart';
import 'exercises.dart';
import 'muscle_groups.dart';
import 'muscle_stats.dart';
import 'overload.dart';
import 'recap.dart';
import 'training.dart';

enum GrowthRange {
  weeks4,
  weeks12,
  all;

  /// Null means all time.
  Duration? get window => switch (this) {
        GrowthRange.weeks4 => const Duration(days: 28),
        GrowthRange.weeks12 => const Duration(days: 84),
        GrowthRange.all => null,
      };
}

class MuscleGrowth {
  const MuscleGrowth({
    required this.group,
    required this.before,
    required this.after,
    required this.hardSets,
    required this.volumeKg,
  });
  final MuscleGroup7 group;

  /// Strength index of the first half of the range, null when a half has no data.
  final double? before;
  final double? after;

  /// Average hard sets per week in the range.
  final double hardSets;

  /// Average kg x reps per week in the range.
  final double volumeKg;
}

Iterable<SetRecord> _working(Iterable<SetRecord> sets, DateTime now, Duration? window) {
  final to = dayKey(now);
  final from = window == null ? null : dayKey(now.subtract(window));
  return sets.where((s) => !s.warmUp && s.day.compareTo(to) <= 0 && (from == null || s.day.compareTo(from) >= 0));
}

bool _main(SetRecord s, MuscleGroup7 g) => s.exercise.main.any(g.muscles.contains);

double _w(SetRecord s, MuscleGroup7 g) =>
    _main(s, g) ? 1 : (s.exercise.helping.any(g.muscles.contains) ? 0.5 : 0);

/// All 7 groups in fixed order. Weekly averages divide by the weeks in the range (all time: weeks
/// since the first working set, at least 1).
List<MuscleGrowth> muscleGrowth(Iterable<SetRecord> sets, GrowthRange range, {required DateTime now}) {
  final window = range.window;
  final inside = _working(sets, now, window).toList();
  double weeks;
  if (window != null) {
    weeks = window.inDays / 7;
  } else if (inside.isEmpty) {
    weeks = 1;
  } else {
    final first = inside.map((s) => parseDay(s.day)).reduce((a, b) => a.isBefore(b) ? a : b);
    final days = DateTime(now.year, now.month, now.day).difference(first).inDays + 1;
    weeks = (days / 7).clamp(1, double.infinity).toDouble();
  }
  return [
    for (final g in MuscleGroup7.values)
      () {
        final ba = beforeAfter(sets, g, window, now: now);
        var hard = 0.0, vol = 0.0;
        for (final s in inside) {
          if (s.difficulty != Difficulty.easy) hard += _w(s, g);
          if (_main(s, g)) vol += (s.kg ?? 0) * (s.reps ?? 0);
        }
        return MuscleGrowth(
          group: g,
          before: ba?.before,
          after: ba?.after,
          hardSets: hard / weeks,
          volumeKg: vol / weeks,
        );
      }(),
  ];
}

class LiftPoint {
  const LiftPoint({required this.day, required this.e1rm, required this.topKg, required this.reps});
  final String day;
  final double e1rm;
  final double topKg;
  final int reps;
}

/// One point per day: the set with the best estimated max that day (1 to 10 reps only). Oldest first.
List<LiftPoint> liftSeries(Iterable<SetRecord> sets, Exercise e, GrowthRange range, {required DateTime now}) {
  final best = <String, (double, SetRecord)>{};
  for (final s in _working(sets, now, range.window)) {
    if (s.exercise != e) continue;
    final m = estimatedMax(s);
    if (m == null) continue;
    final cur = best[s.day];
    if (cur == null || m > cur.$1) best[s.day] = (m, s);
  }
  final days = best.keys.toList()..sort();
  return [
    for (final d in days)
      LiftPoint(day: d, e1rm: best[d]!.$1, topKg: best[d]!.$2.kg ?? 0, reps: best[d]!.$2.reps ?? 0),
  ];
}

/// Most recently trained first, working sets only.
List<Exercise> trainedExercises(Iterable<SetRecord> sets) {
  final last = <Exercise, SetRecord>{};
  for (final s in sets) {
    if (s.warmUp) continue;
    final cur = last[s.exercise];
    if (cur == null || s.at.isAfter(cur.at) || (s.at == cur.at && s.id > cur.id)) last[s.exercise] = s;
  }
  final list = last.entries.toList()
    ..sort((a, b) {
      final c = b.value.at.compareTo(a.value.at);
      return c != 0 ? c : b.value.id.compareTo(a.value.id);
    });
  return [for (final e in list) e.key];
}

class PersonalBest {
  const PersonalBest({
    required this.exercise,
    required this.day,
    required this.kg,
    required this.reps,
    required this.e1rm,
  });
  final Exercise exercise;
  final String day;
  final double kg;
  final int reps;
  final double e1rm;
}

/// One per exercise: its best estimated max (1 to 10 reps, working sets). Newest day first.
List<PersonalBest> personalBests(Iterable<SetRecord> sets) {
  final best = <Exercise, (double, SetRecord)>{};
  for (final s in sets) {
    if (s.warmUp) continue;
    final m = estimatedMax(s);
    if (m == null) continue;
    final cur = best[s.exercise];
    // On a tie the earlier set stays: the first time the best was reached.
    if (cur == null || m > cur.$1) best[s.exercise] = (m, s);
  }
  final list = [
    for (final en in best.entries)
      PersonalBest(
        exercise: en.key,
        day: en.value.$2.day,
        kg: en.value.$2.kg ?? 0,
        reps: en.value.$2.reps ?? 0,
        e1rm: en.value.$1,
      ),
  ]..sort((a, b) => b.day.compareTo(a.day));
  return list;
}

class HardnessWeek {
  const HardnessWeek({required this.weekStart, required this.counts, required this.unrated});
  final String weekStart;
  final Map<Difficulty, int> counts;
  final int unrated;
}

/// How working sets felt, per week (Monday start). Oldest first, weeks with working sets only.
List<HardnessWeek> hardnessByWeek(Iterable<SetRecord> sets, GrowthRange range, {required DateTime now}) {
  final weeks = <String, Map<Difficulty, int>>{};
  final unrated = <String, int>{};
  for (final s in _working(sets, now, range.window)) {
    final w = weekStartKey(parseDay(s.day));
    final c = weeks.putIfAbsent(w, () => {for (final d in Difficulty.values) d: 0});
    final d = s.difficulty;
    if (d == null) {
      unrated[w] = (unrated[w] ?? 0) + 1;
    } else {
      c[d] = c[d]! + 1;
    }
  }
  final keys = weeks.keys.toList()..sort();
  return [for (final k in keys) HardnessWeek(weekStart: k, counts: weeks[k]!, unrated: unrated[k] ?? 0)];
}

class CalendarEntry {
  const CalendarEntry({
    required this.day,
    required this.startedAt,
    required this.minutes,
    required this.timeOfDay,
    required this.title,
    required this.sets,
  });
  final String day;
  final DateTime startedAt;
  final int? minutes;
  final String timeOfDay;
  final String? title;
  final int sets;
}

String _timeOfDay(DateTime t) {
  final h = t.hour;
  if (h >= 5 && h < 12) return 'Morning';
  if (h >= 12 && h < 17) return 'Afternoon';
  if (h >= 17 && h < 21) return 'Evening';
  return 'Night';
}

/// One entry per session, newest first. [sets] is working sets of that day.
List<CalendarEntry> calendarEntries(Iterable<SessionInfo> sessions, Iterable<SetRecord> sets) {
  final perDay = <String, int>{};
  for (final s in sets) {
    if (!s.warmUp) perDay[s.day] = (perDay[s.day] ?? 0) + 1;
  }
  final list = [
    for (final s in sessions)
      CalendarEntry(
        day: s.day,
        startedAt: s.startedAt,
        minutes: s.finishedAt?.difference(s.startedAt).inMinutes,
        timeOfDay: _timeOfDay(s.startedAt),
        title: s.title,
        sets: perDay[s.day] ?? 0,
      ),
  ]..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  return list;
}

String _kg(double v) => v.round().toString();

/// One plain line for screen readers.
String strengthSummary(MuscleGrowth g) {
  final name = g.group.label;
  final sets = g.hardSets.round();
  final setsText = '$sets hard ${sets == 1 ? 'set' : 'sets'} a week';
  final b = g.before, a = g.after;
  if (b == null || a == null) return '$name: no data yet, $setsText.';
  final index = 'strength index ${_kg(b)} to ${_kg(a)} kg';
  final note = _kg(a) == _kg(b) ? ', steady' : (a < b ? ', a lighter period' : '');
  return '$name: $index$note, $setsText.';
}
