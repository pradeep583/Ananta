import 'package:ananta/domain/difficulty.dart';
import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/muscle_groups.dart';
import 'package:ananta/domain/muscle_stats.dart';
import 'package:ananta/domain/training.dart';
import 'package:flutter_test/flutter_test.dart';

var _id = 0;
SetRecord s(Exercise e, String day, {double kg = 40, int reps = 8, Difficulty? d, bool warm = false}) => SetRecord(
  id: ++_id,
  exercise: e,
  day: day,
  at: DateTime.parse(day),
  kg: kg,
  reps: reps,
  difficulty: d,
  warmUp: warm,
);

void main() {
  final now = DateTime(2026, 12, 15); // a Tuesday

  test('back is lats and upper back, core includes lower back, legs has four muscles', () {
    expect(MuscleGroup7.back.muscles, {Muscle.lats, Muscle.upperBack});
    expect(MuscleGroup7.core.muscles, {Muscle.abs, Muscle.lowerBack});
    expect(MuscleGroup7.legs.muscles, {Muscle.quadriceps, Muscle.hamstrings, Muscle.glutes, Muscle.innerThighs});
    expect(MuscleGroup7.shoulders.muscles, {Muscle.frontShoulders});
    final all = MuscleGroup7.values.expand((g) => g.muscles).toList();
    expect(all.toSet().length, all.length);
    expect(all.toSet(), Muscle.values.toSet());
  });

  test('a row counts once for back, though lats and upper back are both main', () {
    expect(weeklyHardSets([s(Exercise.row, '2026-12-14')], MuscleGroup7.back, now), 1);
  });

  test('helping muscles count half; main count one', () {
    final sets = [s(Exercise.bench, '2026-12-14'), s(Exercise.bench, '2026-12-15')];
    expect(weeklyHardSets(sets, MuscleGroup7.chest, now), 2);
    expect(weeklyHardSets(sets, MuscleGroup7.triceps, now), 1); // helping only
    expect(weeklyHardSets(sets, MuscleGroup7.shoulders, now), 1);
    expect(weeklyHardSets(sets, MuscleGroup7.biceps, now), 0);
  });

  test('Easy sets, warm-ups and other weeks are not counted; unrated and Failed are', () {
    final sets = [
      s(Exercise.bench, '2026-12-14', d: Difficulty.easy),
      s(Exercise.bench, '2026-12-14', warm: true),
      s(Exercise.bench, '2026-12-14'),
      s(Exercise.bench, '2026-12-14', d: Difficulty.failed),
      s(Exercise.bench, '2026-12-14', d: Difficulty.hard),
      s(Exercise.bench, '2026-12-07'),
    ];
    expect(weeklyHardSets(sets, MuscleGroup7.chest, now), 3);
  });

  test('weekly volume is kg x reps of working sets', () {
    final sets = [s(Exercise.bench, '2026-12-14', kg: 50, reps: 10), s(Exercise.bench, '2026-12-14', warm: true)];
    expect(groupWeeklyVolume(sets, MuscleGroup7.chest, now), 500);
  });

  test('strength index is the mean of each exercise best e1RM', () {
    final sets = [
      s(Exercise.bench, '2026-12-10', kg: 60, reps: 1),
      s(Exercise.dumbbellBench, '2026-12-11', kg: 30, reps: 10),
    ];
    expect(strengthIndex(sets, MuscleGroup7.chest, null, now: now), closeTo((60 + 30 * (1 + 10 / 30)) / 2, 1e-9));
    expect(strengthIndex(sets, MuscleGroup7.back, null, now: now), isNull);
  });

  test('strength index respects the window', () {
    final sets = [s(Exercise.bench, '2026-10-01', kg: 100, reps: 1), s(Exercise.bench, '2026-12-10', kg: 60, reps: 1)];
    expect(strengthIndex(sets, MuscleGroup7.chest, const Duration(days: 28), now: now), 60);
    expect(strengthIndex(sets, MuscleGroup7.chest, null, now: now), 100);
  });

  test('before and after compares the two halves; a fall is a value', () {
    final up = [s(Exercise.bench, '2026-11-20', kg: 50, reps: 1), s(Exercise.bench, '2026-12-10', kg: 60, reps: 1)];
    final r = beforeAfter(up, MuscleGroup7.chest, const Duration(days: 28), now: now)!;
    expect((r.before, r.after), (50, 60));
    final down = [s(Exercise.bench, '2026-11-20', kg: 60, reps: 1), s(Exercise.bench, '2026-12-10', kg: 50, reps: 1)];
    final f = beforeAfter(down, MuscleGroup7.chest, const Duration(days: 28), now: now)!;
    expect(f.after < f.before, isTrue);
  });

  test('before and after is null when a half is empty', () {
    final onlyAfter = [s(Exercise.bench, '2026-12-10', kg: 60, reps: 1)];
    expect(beforeAfter(onlyAfter, MuscleGroup7.chest, const Duration(days: 28), now: now), isNull);
    final onlyBefore = [s(Exercise.bench, '2026-11-20', kg: 60, reps: 1)];
    expect(beforeAfter(onlyBefore, MuscleGroup7.chest, const Duration(days: 28), now: now), isNull);
    expect(beforeAfter(const [], MuscleGroup7.chest, null, now: now), isNull);
  });

  test('hardness counts leave unrated sets out', () {
    final sets = [
      s(Exercise.bench, '2026-12-10', d: Difficulty.easy),
      s(Exercise.bench, '2026-12-10', d: Difficulty.hard),
      s(Exercise.bench, '2026-12-10', d: Difficulty.hard),
      s(Exercise.bench, '2026-12-10'),
      s(Exercise.bench, '2026-06-10', d: Difficulty.failed),
    ];
    final c = hardnessCounts(sets, const Duration(days: 28), now: now);
    expect(c, {Difficulty.easy: 1, Difficulty.good: 0, Difficulty.hard: 2, Difficulty.failed: 0});
    expect(hardnessCounts(sets, null, now: now)[Difficulty.failed], 1);
  });
}
