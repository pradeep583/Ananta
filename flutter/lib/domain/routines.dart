// Splits and their days. Each slot lists alternatives, so the same day works with different kit.
// Pure Dart.
import 'exercises.dart';
import 'profile.dart';

enum TrainingSplit {
  fullBody('Full body'),
  upperLower('Upper and lower'),
  pushPullLegs('Push, pull, legs'),
  custom('My days');

  const TrainingSplit(this.label);
  final String label;

  /// What suits a number of days: each muscle about twice a week where the days allow it.
  static TrainingSplit forDays(int days) => days <= 3 ? fullBody : (days == 4 ? upperLower : pushPullLegs);
}

/// A day of a split: a name and the exercises that fit this person.
class Day {
  const Day(this.name, this.exercises);
  final String name;
  final List<Exercise> exercises;

  Day renamed(String next) => Day(next, exercises);

  Day withExercise(Exercise exercise) => exercises.contains(exercise) ? this : Day(name, [...exercises, exercise]);

  Day withoutExercise(Exercise exercise) => Day(name, [
    for (final e in exercises)
      if (e != exercise) e,
  ]);

  /// Moves the exercise at [from] so it ends up at [to].
  Day moveExercise(int from, int to) {
    if (from < 0 || from >= exercises.length || exercises.length < 2) return this;
    final list = [...exercises];
    final item = list.removeAt(from);
    list.insert(to.clamp(0, list.length), item);
    return Day(name, list);
  }
}

typedef _Slot = List<Exercise>;

const _squat = [Exercise.squat, Exercise.legPress, Exercise.gobletSquat, Exercise.lunge];
const _hinge = [Exercise.romanianDeadlift, Exercise.deadlift, Exercise.hipThrust, Exercise.backExtension];
const _lunge = [Exercise.lunge, Exercise.legExtension, Exercise.gobletSquat];
const _curlLeg = [Exercise.legCurl, Exercise.hipThrust, Exercise.backExtension];
const _flat = [Exercise.bench, Exercise.dumbbellBench, Exercise.chestPress, Exercise.pushUp];
const _incline = [Exercise.inclinePress, Exercise.chestPress, Exercise.pushUp, Exercise.dips];
const _overhead = [Exercise.press, Exercise.dumbbellPress, Exercise.frontRaise];
const _vertical = [Exercise.pulldown, Exercise.pullUp, Exercise.straightArmPulldown];
const _row = [Exercise.seatedRow, Exercise.row, Exercise.dumbbellRow];
const _rear = [Exercise.facePull, Exercise.dumbbellRow, Exercise.backExtension];
const _biceps = [Exercise.curl, Exercise.hammerCurl, Exercise.cableCurl];
const _triceps = [Exercise.pushdown, Exercise.overheadExtension, Exercise.skullCrusher, Exercise.dips];
const _core = [Exercise.plank, Exercise.crunch, Exercise.legRaise];

const Map<TrainingSplit, List<(String, List<_Slot>)>> _days = {
  TrainingSplit.fullBody: [
    ('Full body A', [_squat, _flat, _row, _overhead, _core]),
    ('Full body B', [_hinge, _incline, _vertical, _lunge, _biceps, _triceps]),
  ],
  TrainingSplit.upperLower: [
    ('Upper', [_flat, _row, _overhead, _vertical, _biceps, _triceps]),
    ('Lower', [_squat, _hinge, _lunge, _curlLeg, _core]),
  ],
  TrainingSplit.pushPullLegs: [
    ('Push day', [_flat, _overhead, _incline, _triceps]),
    ('Pull day', [_vertical, _row, _rear, _biceps]),
    ('Leg day', [_squat, _hinge, _lunge, _curlLeg, _core]),
  ],
};

/// The days of a split for this person. [custom] supplies the saved days.
List<Day> daysOf(TrainingSplit split, Profile profile, {List<Day> custom = const []}) {
  if (split == TrainingSplit.custom) return custom;
  return [for (final (name, slots) in _days[split]!) Day(name, _fill(slots, profile))];
}

/// The first usable choice of each slot, never the same exercise twice.
List<Exercise> _fill(List<_Slot> slots, Profile profile) {
  final chosen = <Exercise>[];
  for (final slot in slots) {
    final pick = slot.where((e) => profile.allows(e) && !chosen.contains(e)).firstOrNull;
    if (pick != null) chosen.add(pick);
  }
  return chosen;
}
