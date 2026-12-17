import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/game.dart';
import 'package:ananta/domain/muscle_groups.dart';
import 'package:ananta/domain/muscle_level.dart';
import 'package:ananta/domain/training.dart';
import 'package:flutter_test/flutter_test.dart';

var _id = 0;
List<SetRecord> sets(Exercise e, int n, {bool warm = false}) => [
  for (var i = 0; i < n; i++)
    SetRecord(id: ++_id, exercise: e, day: '2026-12-01', at: DateTime(2026, 12), kg: 40, reps: 8, warmUp: warm),
];

void main() {
  test('no sets is level 1 and needs 6 for level 2', () {
    final l = muscleLevel(const [], MuscleGroup7.chest);
    expect((l.level, l.setsIntoLevel, l.setsForNext), (1, 0, 6));
  });

  test('level follows the exerciseLevel curve', () {
    for (final n in [0, 5, 6, 17, 18, 35, 36, 100]) {
      expect(muscleLevel(sets(Exercise.bench, n), MuscleGroup7.chest).level, exerciseLevel(n));
    }
    final l = muscleLevel(sets(Exercise.bench, 8), MuscleGroup7.chest);
    expect((l.level, l.setsIntoLevel, l.setsForNext), (2, 2, 12));
  });

  test('helping muscles count half and warm-ups do not count', () {
    final l = muscleLevel([...sets(Exercise.bench, 12), ...sets(Exercise.bench, 5, warm: true)], MuscleGroup7.triceps);
    expect(l.level, 2);
    expect(l.setsIntoLevel, 0);
    expect(muscleLevel(sets(Exercise.bench, 3), MuscleGroup7.triceps).setsIntoLevel, 1.5);
    expect(muscleLevel(sets(Exercise.bench, 30), MuscleGroup7.biceps).level, 1);
  });

  test('a row levels back once per set', () {
    expect(muscleLevel(sets(Exercise.row, 6), MuscleGroup7.back).level, 2);
  });

  test('raiseOnly never lowers a level', () {
    final prev = {MuscleGroup7.chest: 5, MuscleGroup7.back: 2};
    final next = {MuscleGroup7.chest: 3, MuscleGroup7.back: 4};
    final r = raiseOnly(prev, next);
    expect(r[MuscleGroup7.chest], 5);
    expect(r[MuscleGroup7.back], 4);
    expect(r[MuscleGroup7.legs], 1);
    expect(r.length, 7);
  });
}
