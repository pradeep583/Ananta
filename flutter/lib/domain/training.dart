// Training rules. Pure Dart. A session is a day with at least one set.
import 'days.dart';
import 'difficulty.dart';
import 'exercises.dart';

class SetRecord {
  const SetRecord({
    required this.id,
    required this.exercise,
    required this.day,
    required this.at,
    this.kg,
    this.reps,
    this.seconds,
    this.warmUp = false,
    this.note,
    this.difficulty,
    this.session,
  });

  final int id;
  final Exercise exercise;
  final String day;
  final DateTime at;
  final double? kg;
  final int? reps, seconds;

  /// Warm-ups are shown in the workout and left out of every record and count.
  final bool warmUp;
  final String? note;

  /// How the set felt; null means not rated (all older sets).
  final Difficulty? difficulty;

  /// The id of the finished workout this set belongs to, when known.
  final int? session;
}

const defaultWeeklyGoal = 2;
const minWeeklyGoal = 1, maxWeeklyGoal = 7;

/// "40 kg × 8", "Bodyweight × 12" or "45 s".
String describeSet(SetRecord set) {
  if (set.seconds != null) return '${set.seconds} s';
  final kg = set.kg ?? 0;
  final weight = kg == 0 ? 'Bodyweight' : '${kg == kg.roundToDouble() ? kg.toInt() : kg} kg';
  return '$weight × ${set.reps}';
}

List<SetRecord> setsOn(Iterable<SetRecord> all, String day, Exercise exercise) =>
    all.where((s) => s.day == day && s.exercise == exercise).toList()..sort(_byTime);

int _byTime(SetRecord a, SetRecord b) {
  final time = a.at.compareTo(b.at);
  return time != 0 ? time : a.id.compareTo(b.id);
}

SetRecord? latestSet(Iterable<SetRecord> all, Exercise exercise) =>
    (all.where((s) => s.exercise == exercise).toList()..sort(_byTime)).lastOrNull;

/// The final set of the most recent earlier day.
SetRecord? lastTime(Iterable<SetRecord> all, Exercise exercise, String today) =>
    latestSet(all.where((s) => s.day.compareTo(today) < 0), exercise);

int sessionsThisWeek(Iterable<SetRecord> all, DateTime now) => {
  for (final s in all)
    if (inSameWeek(s.day, now)) s.day,
}.length;

String weekLine(int sessions, int goal) =>
    sessions >= goal ? "That's your week. Anything more is optional." : '$sessions of $goal sessions this week';

/// Heavier beats lighter, then more reps. For timed exercises, the longest hold.
bool _better(SetRecord a, SetRecord b) {
  if (a.seconds != null) return a.seconds! > (b.seconds ?? 0);
  if ((a.kg ?? 0) != (b.kg ?? 0)) return (a.kg ?? 0) > (b.kg ?? 0);
  return (a.reps ?? 0) > (b.reps ?? 0);
}

SetRecord? bestSet(Iterable<SetRecord> sets) {
  SetRecord? best;
  for (final s in sets) {
    if (best == null || _better(s, best)) best = s;
  }
  return best;
}

/// The best set of each of the last [count] days this exercise was done, oldest first.
List<SetRecord> trend(Iterable<SetRecord> all, Exercise exercise, {int count = 8}) {
  final byDay = <String, List<SetRecord>>{};
  for (final s in all) {
    if (s.exercise == exercise) byDay.putIfAbsent(s.day, () => []).add(s);
  }
  final days = byDay.keys.toList()..sort();
  return [for (final day in days.skip(days.length > count ? days.length - count : 0)) bestSet(byDay[day]!)!];
}

/// The number a trend is drawn from: seconds, weight, or reps for bodyweight.
double trendValue(SetRecord set) =>
    set.seconds?.toDouble() ?? ((set.kg ?? 0) > 0 ? set.kg! : (set.reps ?? 0).toDouble());

String trendUnit(SetRecord set) => set.seconds != null ? 's' : ((set.kg ?? 0) > 0 ? 'kg' : 'reps');
