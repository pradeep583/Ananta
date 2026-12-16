// Muscle levels. Pure Dart. Set-based only: never kg, never records (decision D4).
//
// A working set counts 1 for a main muscle of its exercise and 0.5 for a helping one, in each of
// the groups it touches. The curve is the one `exerciseLevel` uses: level n needs 3 x n x (n - 1)
// weighted sets.
import 'game.dart';
import 'muscle_groups.dart';
import 'training.dart';

typedef MuscleLevel = ({int level, double setsIntoLevel, int setsForNext});

MuscleLevel muscleLevel(Iterable<SetRecord> sets, MuscleGroup7 group) {
  var weighted = 0.0;
  for (final s in sets) {
    if (s.warmUp) continue;
    if (s.exercise.main.any(group.muscles.contains)) {
      weighted += 1;
    } else if (s.exercise.helping.any(group.muscles.contains)) {
      weighted += 0.5;
    }
  }
  final level = exerciseLevel(weighted.floor());
  final floorSets = 3 * level * (level - 1);
  // Sets needed to reach level + 1, counted from the start of this level.
  final span = 3 * (level + 1) * level - floorSets;
  return (level: level, setsIntoLevel: weighted - floorSets, setsForNext: span);
}

/// The higher level of each group, so a deleted set never lowers a level.
Map<MuscleGroup7, int> raiseOnly(Map<MuscleGroup7, int> prev, Map<MuscleGroup7, int> next) => {
  for (final g in MuscleGroup7.values) g: [prev[g] ?? 1, next[g] ?? 1].reduce((a, b) => a > b ? a : b),
};
