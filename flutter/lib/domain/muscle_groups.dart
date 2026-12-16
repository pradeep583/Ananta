// The seven muscle groups the screens show (decision D8). Pure Dart.
// The saved enums (Muscle, Group) are unchanged; this only maps them for display.
import 'exercises.dart';

enum MuscleGroup7 {
  chest('Chest', {Muscle.chest}),
  back('Back', {Muscle.lats, Muscle.upperBack}),
  shoulders('Shoulders', {Muscle.frontShoulders}),
  biceps('Biceps', {Muscle.biceps}),
  triceps('Triceps', {Muscle.triceps}),
  legs('Legs', {Muscle.quadriceps, Muscle.hamstrings, Muscle.glutes, Muscle.innerThighs}),
  core('Core', {Muscle.abs, Muscle.lowerBack});

  const MuscleGroup7(this.label, this.muscles);
  final String label;
  final Set<Muscle> muscles;
}
