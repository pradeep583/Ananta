// One short guide per muscle group, shown on the muscle page. Pure Dart.
// FROZEN interface (R4): the Content agent fills the text; the UI agent only reads it.
// General guidance for healthy adults, not medical advice. No sourced claims inside.
import '../domain/muscle_groups.dart';

class MuscleGuide {
  const MuscleGuide({required this.howToTrain, required this.mistake, required this.feelIt});

  /// One line, 12 words or fewer.
  final String howToTrain;

  /// One line: the most common mistake, 12 words or fewer.
  final String mistake;

  /// "You should feel it in ...": one line, 12 words or fewer.
  final String feelIt;
}

/// Filled in by the Content agent: every [MuscleGroup7] has an entry.
const Map<MuscleGroup7, MuscleGuide> muscleGuides = {
  MuscleGroup7.chest: MuscleGuide(
    howToTrain: 'Press your hands forward, shoulder blades pulled back and down.',
    mistake: 'Letting the shoulders roll forward as the arms push.',
    feelIt: 'The middle of your chest, across the front.',
  ),
  MuscleGroup7.back: MuscleGuide(
    howToTrain: 'Pull your elbows down and back, not your hands.',
    mistake: 'Shrugging the shoulders up towards your ears.',
    feelIt: 'Between your shoulder blades and along your sides.',
  ),
  MuscleGroup7.shoulders: MuscleGuide(
    howToTrain: 'Raise the weight smoothly with your ribs down.',
    mistake: 'Swinging the body to lift the weight.',
    feelIt: 'The rounded cap on top of each arm.',
  ),
  MuscleGroup7.biceps: MuscleGuide(
    howToTrain: 'Keep your elbows by your sides and curl slowly.',
    mistake: 'Swinging the hips to throw the weight up.',
    feelIt: 'The front of your upper arm.',
  ),
  MuscleGroup7.triceps: MuscleGuide(
    howToTrain: 'Keep your elbows still and straighten your arms.',
    mistake: 'Letting the elbows drift out or forward.',
    feelIt: 'The back of your upper arm.',
  ),
  MuscleGroup7.legs: MuscleGuide(
    howToTrain: 'Push through your whole foot and stand tall.',
    mistake: 'Letting the knees fall in towards each other.',
    feelIt: 'The front and back of your thighs, and your hips.',
  ),
  MuscleGroup7.core: MuscleGuide(
    howToTrain: 'Keep your ribs down and breathe steadily.',
    mistake: 'Holding your breath or letting the lower back arch.',
    feelIt: 'Across your stomach and the sides of your waist.',
  ),
};

MuscleGuide? guideFor(MuscleGroup7 group) => muscleGuides[group];
