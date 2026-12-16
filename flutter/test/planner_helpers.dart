import 'package:akhada/domain/difficulty.dart';
import 'package:akhada/domain/exercises.dart';
import 'package:akhada/domain/days.dart';
import 'package:akhada/domain/planner/planner.dart' as pl;
import 'package:akhada/domain/training.dart';

int _id = 0;

SetRecord logSet(Exercise e, DateTime at, {Difficulty? difficulty, bool warmUp = false}) => SetRecord(
  id: ++_id,
  exercise: e,
  day: dayKey(at),
  at: at,
  kg: 20,
  reps: 10,
  difficulty: difficulty,
  warmUp: warmUp,
);

List<SetRecord> logSets(Exercise e, DateTime at, int n, {Difficulty? difficulty}) => [
  for (var i = 0; i < n; i++) logSet(e, at.add(Duration(minutes: 3 * i)), difficulty: difficulty),
];

/// Wednesday 16 Dec 2026, noon. The week is Mon 14 to Sun 20 Dec.
final wed = DateTime(2026, 12, 16, 12);

pl.PlannerInput input({
  DateTime? today,
  List<SetRecord> sets = const [],
  int days = 4,
  int cap = 60,
  pl.Goal goal = pl.Goal.size,
  pl.Experience experience = pl.Experience.intermediate,
  List<pl.PlannedDay> planned = const [],
  Map<dynamic, int>? override,
  List<int> sessionMinutes = const [],
}) => pl.PlannerInput(
  today: today ?? wed,
  goal: goal,
  experience: experience,
  daysPerWeek: days,
  sessionCapMinutes: cap,
  sets: sets,
  planned: planned,
  sessionMinutes: sessionMinutes,
);
