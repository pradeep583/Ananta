// Library query: which exercises train which muscle groups. Pure Dart.
import 'exercises.dart';
import 'muscle_groups.dart';

/// Exercises whose main muscles meet the groups' muscles (helping muscles do not count).
/// Order: more main matches first, then easy to hard, then label.
List<Exercise> exercisesFor(Set<MuscleGroup7> groups, {Set<Gear>? gear}) {
  final wanted = <Muscle>{for (final g in groups) ...g.muscles};
  int hits(Exercise e) => e.main.where(wanted.contains).length;
  final out = [
    for (final e in Exercise.values)
      if (hits(e) > 0 && (gear == null || gear.contains(e.gear))) e,
  ];
  out.sort((a, b) {
    final h = hits(b).compareTo(hits(a));
    if (h != 0) return h;
    final l = a.level.index.compareTo(b.level.index);
    if (l != 0) return l;
    return a.label.compareTo(b.label);
  });
  return out;
}

/// The groups of an exercise's main muscles.
Set<MuscleGroup7> groupsOf(Exercise e) => {
      for (final g in MuscleGroup7.values)
        if (g.muscles.any(e.main.contains)) g,
    };
