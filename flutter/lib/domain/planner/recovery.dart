// Week status and recovery. Pure Dart. Recovery is advice only: nothing here blocks a set.
import '../difficulty.dart';
import '../muscle_groups.dart';
import '../muscle_stats.dart';
import 'plan.dart';
import 'targets.dart';

enum Recovery { rested, recovering, untrained }

class MuscleWeek {
  const MuscleWeek({
    required this.target,
    required this.done,
    required this.remaining,
    required this.recovery,
    this.lastHard,
    this.nextExercise,
  });

  final double target, done;

  /// max(0, target - done).
  final double remaining;
  final Recovery recovery;

  /// The latest hard set whose main muscle is this group (any week), or null.
  final DateTime? lastHard;

  /// The label of the first exercise suggested to close the gap; null when nothing is left.
  final String? nextExercise;
}

class WeekStatus {
  const WeekStatus(this.muscles);
  final Map<MuscleGroup7, MuscleWeek> muscles;
}

/// The latest hard set (working, not rated Easy, not in the future) with [g] as a main group.
DateTime? lastHardOf(PlannerInput input, MuscleGroup7 g) {
  DateTime? last;
  for (final s in input.workingSets) {
    if (s.difficulty == Difficulty.easy || s.at.isAfter(input.today)) continue;
    if (!s.exercise.main.any(g.muscles.contains)) continue;
    if (last == null || s.at.isAfter(last)) last = s.at;
  }
  return last;
}

/// Done, remaining and recovery for each of the 7 groups, for the week (Monday to Sunday) of today.
/// Recovery: `recovering` when the last hard set is inside the gap (any week), `untrained` when there
/// is no hard set this week, else `rested`.
final _statusMemo = Expando<WeekStatus>('weekStatus');

WeekStatus weekStatus(PlannerInput input) => _statusMemo[input] ??= _weekStatus(input);

WeekStatus _weekStatus(PlannerInput input) {
  final gap = clampGap(input.recoveryGap);
  final start = weekStartOf(input.today);
  final out = <MuscleGroup7, MuscleWeek>{};
  for (final g in MuscleGroup7.values) {
    final target = targetFor(input, g).toDouble();
    final done = weeklyHardSets(input.workingSets, g, input.today);
    final remaining = done >= target ? 0.0 : target - done;
    final last = lastHardOf(input, g);
    final Recovery recovery;
    if (last != null && input.today.difference(last) < gap) {
      recovery = Recovery.recovering;
    } else if (last == null || last.isBefore(start)) {
      recovery = Recovery.untrained;
    } else {
      recovery = Recovery.rested;
    }
    final gapItems = remaining > 0 ? closeTheGap(g, remaining, input) : const <PlanItem>[];
    out[g] = MuscleWeek(
      target: target,
      done: done,
      remaining: remaining,
      recovery: recovery,
      lastHard: last,
      nextExercise: gapItems.isEmpty ? null : gapItems.first.exercise.label,
    );
  }
  return WeekStatus(out);
}
