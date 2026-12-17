import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/library.dart';
import 'package:ananta/domain/muscle_groups.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const legMuscles = {Muscle.quadriceps, Muscle.hamstrings, Muscle.glutes, Muscle.innerThighs};

  test('triceps + back: pushdown, overhead extension, pull-up, pulldown and a row; no leg-only', () {
    final list = exercisesFor({MuscleGroup7.triceps, MuscleGroup7.back});
    expect(list, containsAll([Exercise.pushdown, Exercise.overheadExtension, Exercise.pullUp, Exercise.pulldown]));
    expect(list.any((e) => e == Exercise.row || e == Exercise.seatedRow || e == Exercise.dumbbellRow), isTrue);
    for (final e in list) {
      expect(e.main.every(legMuscles.contains), isFalse, reason: e.label);
    }
  });

  test('legs has no triceps-only exercise; empty set is empty', () {
    final legs = exercisesFor({MuscleGroup7.legs});
    expect(legs, isNotEmpty);
    expect(legs.contains(Exercise.pushdown), isFalse);
    for (final e in legs) {
      expect(e.main.any(legMuscles.contains), isTrue, reason: e.label);
    }
    expect(exercisesFor({}), isEmpty);
  });

  test('gear filter works and helping muscles do not qualify', () {
    final cable = exercisesFor({MuscleGroup7.triceps}, gear: {Gear.cable});
    expect(cable, isNotEmpty);
    expect(cable.every((e) => e.gear == Gear.cable), isTrue);
    expect(cable, contains(Exercise.pushdown));
    // bench press has triceps only as a helper
    expect(exercisesFor({MuscleGroup7.triceps}).contains(Exercise.bench), isFalse);
  });

  test('ordered by main matches, then level, then label', () {
    final list = exercisesFor({MuscleGroup7.legs});
    int hits(Exercise e) => e.main.where(MuscleGroup7.legs.muscles.contains).length;
    for (var i = 1; i < list.length; i++) {
      final a = list[i - 1], b = list[i];
      if (hits(a) != hits(b)) {
        expect(hits(a), greaterThan(hits(b)));
      } else if (a.level != b.level) {
        expect(a.level.index, lessThan(b.level.index));
      } else {
        expect(a.label.compareTo(b.label), lessThanOrEqualTo(0));
      }
    }
  });

  test('every exercise belongs to at least one group', () {
    for (final e in Exercise.values) {
      expect(groupsOf(e), isNotEmpty, reason: e.label);
      expect(exercisesFor(groupsOf(e)), contains(e));
    }
    expect(groupsOf(Exercise.pushdown), {MuscleGroup7.triceps});
  });
}
