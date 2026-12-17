// Progressive overload. Pure Dart. Warm-up sets are never passed in.
//
// The rules (double progression, the easier week, volume counting) are Ananta's own choices, not
// taken from research.
import 'days.dart';
import 'difficulty.dart';
import 'exercises.dart';
import 'training.dart';

/// The default weight jump. Editable per exercise.
double defaultStep(Exercise e) => e == Exercise.legPress ? 5 : 2.5;

/// Bodyweight movements where added weight comes after the reps.
const _weightable = {Exercise.pullUp, Exercise.dips};

/// What to aim for next time.
class Target {
  const Target({this.kg = 0, this.reps, this.seconds, this.raised = false});
  final double kg;
  final int? reps, seconds;

  /// The weight went up, so the reps start again from the bottom of the range.
  final bool raised;
}

/// The sets of each day this exercise was done before [today], oldest day first.
List<List<SetRecord>> history(Iterable<SetRecord> all, Exercise e, {String? before}) {
  final byDay = <String, List<SetRecord>>{};
  for (final s in all) {
    if (s.exercise == e && (before == null || s.day.compareTo(before) < 0)) byDay.putIfAbsent(s.day, () => []).add(s);
  }
  final days = byDay.keys.toList()..sort();
  return [for (final d in days) byDay[d]!..sort((a, b) => a.at.compareTo(b.at))];
}

double _topKg(Iterable<SetRecord> sets) => sets.fold(0.0, (top, s) => (s.kg ?? 0) > top ? s.kg! : top);

/// Double progression: when every set at the top weight reaches the top of the range, add one step
/// and go back to the bottom; otherwise keep the weight and aim one rep higher. Never lowers the
/// weight. Null when there is nothing to go on.
Target? nextTarget(List<SetRecord> last, Exercise e, {required (int, int) range, double? step}) {
  if (last.isEmpty) return null;
  final (low, high) = range;
  if (e.timed) {
    final best = last.fold(0, (m, s) => (s.seconds ?? 0) > m ? s.seconds! : m);
    return Target(seconds: best >= high ? best : (best + 5).clamp(low, high));
  }
  final kg = _topKg(last);
  final atTop = last.where((s) => (s.kg ?? 0) == kg).toList();
  final fewest = atTop.fold(1000, (m, s) => (s.reps ?? 0) < m ? (s.reps ?? 0) : m);
  // One good set is not enough to move up.
  if (atTop.length >= 2 && fewest >= high) {
    if (kg > 0 || _weightable.contains(e)) {
      return Target(kg: kg + (step ?? defaultStep(e)), reps: low, raised: true);
    }
    return Target(kg: kg, reps: high);
  }
  return Target(kg: kg, reps: fewest >= high ? high : fewest + 1);
}

/// [nextTarget] that also listens to how the sets felt (last session's sets, working sets only):
/// - a Failed set: the same weight again, reps from the fewest achieved there (not below the range);
/// - the last two sets both Hard at one weight: hold the weight and the reps, never add load;
/// - every set Easy and every set at the top weight at the top of the range: one step up, even if
///   only one set was at that weight;
/// - anything else, including unrated sets: exactly [nextTarget].
/// Never lowers the weight. Timed exercises are unchanged. These rules are Ananta's own choices.
Target? nextTargetFor(List<SetRecord> all, Exercise e, {required (int, int) range, double? step}) {
  // Warm-ups never count, whatever they were rated.
  final last = all.where((s) => !s.warmUp).toList();
  final base = nextTarget(last, e, range: range, step: step);
  if (base == null || e.timed) return base;
  final (low, high) = range;
  final sets = [...last]
    ..sort((a, b) {
      final t = a.at.compareTo(b.at);
      return t != 0 ? t : a.id.compareTo(b.id);
    });
  final kg = _topKg(sets);
  int fewestAt(double w, Iterable<SetRecord> from) =>
      from.where((s) => (s.kg ?? 0) == w).fold(1000, (m, s) => (s.reps ?? 0) < m ? (s.reps ?? 0) : m);
  int inRange(int reps) => reps.clamp(low, high);

  final failed = sets.where((s) => s.difficulty == Difficulty.failed).toList();
  if (failed.isNotEmpty) {
    // A failure at a lighter weight than the top one never lowers the target.
    return Target(kg: kg, reps: inRange(fewestAt(kg, sets)));
  }
  if (sets.length >= 2) {
    final a = sets[sets.length - 2], b = sets.last;
    if (a.difficulty == Difficulty.hard && b.difficulty == Difficulty.hard && (a.kg ?? 0) == (b.kg ?? 0)) {
      final reps = inRange(((a.reps ?? 0) < (b.reps ?? 0) ? a.reps : b.reps) ?? low);
      return Target(kg: kg, reps: reps);
    }
  }
  final atTop = sets.where((s) => (s.kg ?? 0) == kg).toList();
  if (sets.every((s) => s.difficulty == Difficulty.easy) && atTop.every((s) => (s.reps ?? 0) >= high)) {
    if (kg > 0 || _weightable.contains(e)) {
      return Target(kg: kg + (step ?? defaultStep(e)), reps: low, raised: true);
    }
  }
  return base;
}

/// A heavier working weight lifted in the 8 weeks before [today] than [aimKg], by at least one [step],
/// or null. The aim follows the last session, so after a lighter week it stays low; this lets the
/// user go back to the heavier weight with one tap. A suggestion only: never forced, never lowers
/// anything. Warm-ups, Failed sets, timed and bodyweight work do not count.
double? heavierRecently(
  Iterable<SetRecord> all,
  Exercise e, {
  required String today,
  required double aimKg,
  required double step,
}) {
  if (e.timed) return null;
  final from = DateTime.parse(today).subtract(const Duration(days: 56));
  double best = 0;
  for (final s in all) {
    if (s.exercise != e || s.warmUp || s.difficulty == Difficulty.failed) continue;
    if (s.day.compareTo(today) >= 0 || DateTime.parse(s.day).isBefore(from)) continue;
    final kg = s.kg ?? 0;
    if (kg > best) best = kg;
  }
  return best >= aimKg + step - 1e-9 && best > 0 ? best : null;
}

/// Epley's estimate of a one-rep best. Only for 1 to 10 reps, where the formulas roughly agree.
double? estimatedMax(SetRecord s) {
  final kg = s.kg ?? 0, reps = s.reps ?? 0;
  if (kg <= 0 || reps < 1 || reps > 10) return null;
  return reps == 1 ? kg : kg * (1 + reps / 30);
}

/// Whether [set] beats everything from earlier days: a heavier weight, or more reps at that weight
/// (a longer hold for timed ones). The first day of an exercise is a starting point, not a best.
bool isBest(SetRecord set, Iterable<SetRecord> all) {
  final before = all.where((s) => s.exercise == set.exercise && s.day.compareTo(set.day) < 0).toList();
  if (before.isEmpty) return false;
  // Earlier sets today count too, so the same best is not announced twice.
  final earlier = [...before, ...all.where((s) => s.exercise == set.exercise && s.day == set.day && s.id < set.id)];
  if (set.seconds != null) return earlier.every((s) => set.seconds! > (s.seconds ?? 0));
  final kg = set.kg ?? 0;
  if (earlier.every((s) => kg > (s.kg ?? 0))) return true;
  final sameWeight = earlier.where((s) => (s.kg ?? 0) == kg);
  return sameWeight.isNotEmpty && sameWeight.every((s) => (set.reps ?? 0) > (s.reps ?? 0));
}

/// Sets per muscle in the week of [now]: a main muscle counts 1, a helping one a half.
Map<Muscle, double> weeklyVolume(Iterable<SetRecord> all, DateTime now) {
  final volume = <Muscle, double>{};
  for (final s in all.where((s) => inSameWeek(s.day, now))) {
    for (final m in s.exercise.main) {
      volume[m] = (volume[m] ?? 0) + 1;
    }
    for (final m in s.exercise.helping) {
      volume[m] = (volume[m] ?? 0) + 0.5;
    }
  }
  return volume;
}

/// The heat map step: none, up to 4, 5 to 9, 10 and more.
int heatStep(double sets) => sets <= 0 ? 0 : (sets < 5 ? 1 : (sets < 10 ? 2 : 3));

const plateauSessions = 4, plateauHistory = 6;

/// The estimated max has not risen over the last four sessions, with at least six to look at.
bool hasHeldSteady(Iterable<SetRecord> all, Exercise e) {
  final best = [
    for (final day in history(all, e)) day.map(estimatedMax).nonNulls.fold<double>(0, (m, v) => v > m ? v : m),
  ].where((v) => v > 0).toList();
  if (best.length < plateauHistory) return false;
  double top(Iterable<double> v) => v.fold(0, (m, x) => x > m ? x : m);
  final split = best.length - plateauSessions;
  return top(best.skip(split)) <= top(best.take(split));
}

/// "+5 kg in 6 weeks" from the first session to the latest. Null unless the weight went up over at
/// least a week, so a flat or lighter stretch is never announced.
(double, int)? gain(Iterable<SetRecord> all, Exercise e) {
  final days = history(all, e);
  if (days.length < 2) return null;
  final kg = _topKg(days.last) - _topKg(days.first);
  final span = parseDay(days.last.first.day).difference(parseDay(days.first.first.day)).inHours ~/ 24;
  if (kg <= 0 || span < 7) return null;
  return (kg, (span / 7).round());
}

const bars = [20.0, 15.0, 10.0];
const _plates = [25.0, 20.0, 15.0, 10.0, 5.0, 2.5, 1.25];

/// The plates for one side of the bar, heaviest first, and what cannot be made up on that side.
(List<double>, double) platesFor(double total, double bar) {
  var side = (total - bar) / 2;
  final plates = <double>[];
  if (side <= 0) return (plates, 0);
  for (final plate in _plates) {
    while (side >= plate - 0.001) {
      plates.add(plate);
      side -= plate;
    }
  }
  return (plates, side < 0.001 ? 0 : side);
}
