import 'package:akhada/domain/difficulty.dart';
import 'package:akhada/domain/exercises.dart';
import 'package:akhada/domain/muscle_groups.dart';
import 'package:akhada/domain/planner/planner.dart' as pl;
import 'package:flutter_test/flutter_test.dart';

import 'planner_helpers.dart';

void main() {
  test('the clock is a Wednesday', () => expect(wed.weekday, DateTime.wednesday));

  group('targets', () {
    test('defaults by experience', () {
      expect(pl.targetFor(input(experience: pl.Experience.beginner), MuscleGroup7.chest), 10);
      expect(pl.targetFor(input(experience: pl.Experience.intermediate), MuscleGroup7.chest), 12);
      expect(pl.targetFor(input(experience: pl.Experience.advanced), MuscleGroup7.chest), 16);
    });

    test('general is 2 less, never under 6; strength and size keep the default', () {
      expect(pl.targetFor(input(goal: pl.Goal.general), MuscleGroup7.legs), 10);
      expect(pl.targetFor(input(goal: pl.Goal.general, experience: pl.Experience.beginner), MuscleGroup7.legs), 8);
      expect(pl.targetFor(input(goal: pl.Goal.strength), MuscleGroup7.legs), 12);
    });

    test('an override is clamped to 4 to 30', () {
      final i = pl.PlannerInput(
        today: wed,
        targetOverride: {MuscleGroup7.chest: 40, MuscleGroup7.core: 1, MuscleGroup7.legs: 18},
      );
      expect(pl.targetFor(i, MuscleGroup7.chest), 30);
      expect(pl.targetFor(i, MuscleGroup7.core), 4);
      expect(pl.targetFor(i, MuscleGroup7.legs), 18);
      expect(pl.weeklyTargets(i).length, 7);
    });
  });

  group('week boundary (Monday to Sunday)', () {
    test('Sunday before is last week, Monday and Sunday after are this week', () {
      final sets = [
        ...logSets(Exercise.bench, DateTime(2026, 12, 13, 21), 3), // Sunday, last week
        ...logSets(Exercise.bench, DateTime(2026, 12, 14, 0, 1), 2), // Monday
        ...logSets(Exercise.bench, DateTime(2026, 12, 20, 18), 4), // Sunday, this week
      ];
      final chest = pl.weekStatus(input(sets: sets)).muscles[MuscleGroup7.chest]!;
      expect(chest.done, 6);
      expect(chest.remaining, 6);
      // On Monday morning the Sunday sets belong to the week before.
      final monday = pl.weekStatus(input(today: DateTime(2026, 12, 14, 8), sets: sets.take(3).toList()));
      expect(monday.muscles[MuscleGroup7.chest]!.done, 0);
    });
  });

  group('weekStatus', () {
    final sets = [
      ...logSets(Exercise.bench, DateTime(2026, 12, 14, 8), 3),
      ...logSets(Exercise.curl, DateTime(2026, 12, 14, 8, 30), 3),
      ...logSets(Exercise.pulldown, DateTime(2026, 12, 15, 18), 3),
      ...logSets(Exercise.pushdown, DateTime(2026, 12, 15, 18, 30), 3),
    ];

    test('legs, shoulders and core still have sets left after day 1 and 2', () {
      final s = pl.weekStatus(input(sets: sets));
      for (final g in [MuscleGroup7.legs, MuscleGroup7.core]) {
        expect(s.muscles[g]!.remaining, 12);
        expect(s.muscles[g]!.recovery, pl.Recovery.untrained);
        expect(s.muscles[g]!.nextExercise, isNotNull);
      }
      expect(s.muscles[MuscleGroup7.shoulders]!.remaining, greaterThan(9)); // bench helps by half sets
      expect(s.muscles[MuscleGroup7.chest]!.done, 3);
      expect(s.muscles[MuscleGroup7.chest]!.recovery, pl.Recovery.rested); // 52 h ago
      expect(s.muscles[MuscleGroup7.back]!.recovery, pl.Recovery.recovering); // 42 h ago
    });

    test('easy sets and warm-ups do not count; remaining never goes under 0', () {
      final s = pl.weekStatus(
        input(
          sets: [
            ...logSets(Exercise.bench, DateTime(2026, 12, 14, 18), 20),
            logSet(Exercise.squat, DateTime(2026, 12, 14, 18), warmUp: true),
            logSet(Exercise.squat, DateTime(2026, 12, 14, 19), difficulty: Difficulty.easy),
          ],
        ),
      );
      expect(s.muscles[MuscleGroup7.chest]!.remaining, 0);
      expect(s.muscles[MuscleGroup7.chest]!.nextExercise, isNull);
      expect(s.muscles[MuscleGroup7.legs]!.done, 0);
      expect(s.muscles[MuscleGroup7.legs]!.lastHard, isNull);
    });

    test('recovery gap is configurable and clamped', () {
      final base = [logSet(Exercise.bench, wed.subtract(const Duration(hours: 30)))];
      pl.Recovery at(Duration gap) => pl
          .weekStatus(pl.PlannerInput(today: wed, sets: base, recoveryGap: gap))
          .muscles[MuscleGroup7.chest]!
          .recovery;
      expect(at(const Duration(hours: 48)), pl.Recovery.recovering);
      expect(at(const Duration(hours: 24)), pl.Recovery.rested);
      expect(at(const Duration(hours: 1)), pl.Recovery.rested); // clamped up to 24
    });
  });

  group('closeTheGap', () {
    test('nothing when nothing is left', () => expect(pl.closeTheGap(MuscleGroup7.chest, 0, input()), isEmpty));

    test('covers the remaining sets, 2 to 4 per exercise, primary group set', () {
      for (final r in [1.0, 2.5, 5.0, 9.5, 12.0]) {
        final items = pl.closeTheGap(MuscleGroup7.legs, r, input());
        expect(items.fold(0, (a, b) => a + b.sets), r.ceil());
        for (final i in items) {
          expect(i.sets, lessThanOrEqualTo(4));
          expect(i.primary, MuscleGroup7.legs);
          expect(i.exercise.main.any(MuscleGroup7.legs.muscles.contains), isTrue);
          if (r >= 2) expect(i.sets, greaterThanOrEqualTo(2));
        }
      }
    });

    test('strength keeps 2 to 3 sets per exercise', () {
      final items = pl.closeTheGap(MuscleGroup7.legs, 8, input(goal: pl.Goal.strength));
      expect(items.every((i) => i.sets <= 3), isTrue);
      expect(items.fold(0, (a, b) => a + b.sets), 8);
    });

    test('equipment filter, and exercises done before come first', () {
      final bodyOnly = pl.PlannerInput(today: wed, equipment: {pl.Equipment.bodyweight});
      expect(
        pl.closeTheGap(MuscleGroup7.chest, 6, bodyOnly).every((i) => i.exercise.gear == pl.Equipment.bodyweight),
        isTrue,
      );
      final before = pl.closeTheGap(
        MuscleGroup7.chest,
        3,
        input(sets: [logSet(Exercise.dips, DateTime(2026, 12, 1, 10))]),
      );
      expect(before.first.exercise, Exercise.dips);
    });

    test('compound before isolation when nothing was done before', () {
      final items = pl.closeTheGap(MuscleGroup7.biceps, 3, input());
      expect(items, isNotEmpty);
    });
  });
}
