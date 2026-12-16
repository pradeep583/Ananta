// Planner input, weekly targets and the ranking of exercises for a muscle. Pure Dart.
// A week is Monday to Sunday of PlannerInput.today (the same as days.dart).
import '../exercises.dart';
import '../library.dart';
import '../muscle_groups.dart';
import '../muscle_stats.dart';
import '../training.dart';
import 'constants.dart';

/// A day the planner proposed, kept so rule c can see which planned exercises were never logged.
class PlannedDay {
  const PlannedDay(this.day, this.exercises);
  final DateTime day;
  final List<Exercise> exercises;
}

class PlannerInput {
  const PlannerInput({
    required this.today,
    this.goal = Goal.size,
    this.experience = Experience.beginner,
    this.daysPerWeek = 3,
    this.equipment = const {Gear.machine, Gear.dumbbell, Gear.barbell, Gear.cable, Gear.bodyweight},
    this.sessionCapMinutes = defaultSessionCapMinutes,
    this.sets = const [],
    this.planned = const [],
    this.recoveryGap = defaultRecoveryGap,
    this.targetOverride,
    this.sessionMinutes = const [],
  });

  final Goal goal;
  final Experience experience;
  final int daysPerWeek;
  final Set<Equipment> equipment;
  final int sessionCapMinutes;

  /// The injected clock: every rule reads "now" from here.
  final DateTime today;

  /// Logged sets (warm-ups are ignored). Each has a time, an exercise and a difficulty.
  final List<LoggedSet> sets;
  final List<PlannedDay> planned;
  final Duration recoveryGap;
  final Map<MuscleGroup7, int>? targetOverride;

  /// Lengths of finished workouts in minutes, oldest first. Optional: rule b falls back to set times.
  final List<int> sessionMinutes;

  List<LoggedSet> get workingSets => [
    for (final s in sets)
      if (!s.warmUp) s,
  ];
}

DateTime dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);

/// Monday 00:00 of the week of [t].
DateTime weekStartOf(DateTime t) => DateTime(t.year, t.month, t.day - (t.weekday - 1));

/// The recovery gap, clamped to 24 to 96 hours.
Duration clampGap(Duration gap) => Duration(hours: gap.inHours.clamp(minRecoveryHours, maxRecoveryHours));

/// The weekly hard-set target of a group: the override (4 to 30), else the default for the
/// experience, less 2 (minimum 6) for general fitness.
int targetFor(PlannerInput input, MuscleGroup7 g) {
  final o = input.targetOverride?[g];
  if (o != null) return o.clamp(minTarget, maxTarget);
  final base = targetByExperience[input.experience]!;
  return input.goal == Goal.general ? (base - generalTargetCut).clamp(generalTargetFloor, maxTarget) : base;
}

Map<MuscleGroup7, int> weeklyTargets(PlannerInput input) => {
  for (final g in MuscleGroup7.values) g: targetFor(input, g),
};

/// How much one set of [e] counts for [g]: 1 main, 0.5 helping (the weighting of muscle_stats.dart).
double setWeight(Exercise e, MuscleGroup7 g) {
  final day = DateTime(2001, 1, 1);
  return weeklyHardSets([SetRecord(id: 0, exercise: e, day: '2001-01-01', at: day)], g, day);
}

bool isCompound(Exercise e) => e.main.length >= 2 || e.helping.length >= 2;

/// Exercises that train [g] as a main group, best first: done before, then compound before isolation,
/// then the library order. Equipment is filtered; beginners skip Hard exercises.
List<Exercise> rankedExercises(PlannerInput input, MuscleGroup7 g, {Set<Exercise> exclude = const {}}) {
  final done = {for (final s in input.workingSets) s.exercise};
  final pool = [
    for (final e in exercisesFor({g}, gear: input.equipment))
      if (!exclude.contains(e) && (input.experience != Experience.beginner || e.level != Level.hard)) e,
  ];
  final order = {for (var i = 0; i < pool.length; i++) pool[i]: i};
  pool.sort((a, b) {
    final d = (done.contains(b) ? 1 : 0) - (done.contains(a) ? 1 : 0);
    if (d != 0) return d;
    final c = (isCompound(b) ? 1 : 0) - (isCompound(a) ? 1 : 0);
    if (c != 0) return c;
    return order[a]!.compareTo(order[b]!);
  });
  return pool;
}
