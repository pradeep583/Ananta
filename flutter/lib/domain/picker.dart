// "What are you training?": muscle groups and the exercises that fit them. Pure Dart.
import 'exercises.dart';
import 'profile.dart';

enum Group {
  chest('Chest', {Muscle.chest}),
  lats('Lats', {Muscle.lats}),
  upperBack('Upper back', {Muscle.upperBack}),
  shoulders('Shoulders', {Muscle.frontShoulders}),
  biceps('Biceps', {Muscle.biceps}),
  triceps('Triceps', {Muscle.triceps}),
  legs('Legs', {Muscle.quadriceps, Muscle.hamstrings, Muscle.glutes, Muscle.innerThighs}),
  core('Core', {Muscle.abs, Muscle.lowerBack});

  const Group(this.label, this.muscles);
  final String label;
  final Set<Muscle> muscles;
}

const maxGroups = 3;
const perGroup = 2, maxPreselected = 6;

/// How well an exercise fits the picked groups. Zero means it is not shown: at least one of its
/// main muscles has to be picked, so an exercise that only helps a muscle stays out.
int fit(Exercise e, Set<Group> picked) {
  final wanted = {for (final g in picked) ...g.muscles};
  final main = e.main.intersection(wanted).length;
  return main == 0 ? 0 : 2 * main + e.helping.intersection(wanted).length;
}

/// The picked group this exercise is listed under.
Group groupOf(Exercise e, Set<Group> picked) => picked.firstWhere((g) => e.main.any(g.muscles.contains));

/// Best fit first; among equals, the one done longest ago (never done counts as longest).
List<Exercise> ranked(Set<Group> picked, Profile profile, {Map<Exercise, String> lastDone = const {}}) {
  final list = [
    for (final e in Exercise.values)
      if (profile.gear.contains(e.gear) && fit(e, picked) > 0) e,
  ];
  list.sort((a, b) {
    final score = fit(b, picked).compareTo(fit(a, picked));
    if (score != 0) return score;
    final age = (lastDone[a] ?? '').compareTo(lastDone[b] ?? '');
    return age != 0 ? age : a.index.compareTo(b.index);
  });
  return list;
}

/// What is ticked to begin with: the best two for each picked group, six at most. Hard movements
/// are listed for someone new, but never ticked for them.
List<Exercise> preselected(List<Exercise> rankedList, Set<Group> picked, Profile profile) {
  final count = <Group, int>{};
  final chosen = <Exercise>[];
  for (final e in rankedList.where(profile.allows)) {
    final g = groupOf(e, picked);
    if ((count[g] ?? 0) >= perGroup || chosen.length >= maxPreselected) continue;
    count[g] = (count[g] ?? 0) + 1;
    chosen.add(e);
  }
  return chosen;
}
