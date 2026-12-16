// Planner constants. Pure Dart. Every number carries a source tag.
// [src: <id>] = verified in docs/research/evidence.md. [unverified default] = the app's own choice.
// Tags were checked against docs/research/evidence.md on 2026-12-16. Never invent a citation.
import '../exercises.dart';
import '../training.dart';

/// What the user wants from training. (Not the same enum as profile.dart's Goal: import with a prefix.)
enum Goal { strength, size, general }

enum Experience { beginner, intermediate, advanced }

/// The planner's names for the existing kit and set types.
typedef Equipment = Gear;
typedef LoggedSet = SetRecord;

/// Hard sets per muscle group per week, by experience.
/// Beginner 10 [src: ev-acsm2026, partly: "about 10 sets" for hypertrophy, full paper not read].
/// Intermediate 12 and advanced 16 (ceiling 20) are [unverified default]: evidence.md found no source for tiers.
const Map<Experience, int> targetByExperience = {
  Experience.beginner: 10,
  Experience.intermediate: 12,
  Experience.advanced: 16,
};

/// General fitness trains a little less per group. [unverified default]
const int generalTargetCut = 2, generalTargetFloor = 6;

/// The editable range of a weekly target. [unverified default]
const int minTarget = 4, maxTarget = 30;

/// Hours between hard sets of one muscle before it counts as rested. Editable 24 to 96.
/// [unverified default] evidence.md: the 48 h figure is NOT supported (ev-garber2011 does not state it).
const int defaultRecoveryHours = 48, minRecoveryHours = 24, maxRecoveryHours = 96;
const Duration defaultRecoveryGap = Duration(hours: defaultRecoveryHours);

/// Sets per exercise when closing a gap. Strength work stays at 2 to 3 [src: ev-acsm2026, partly].
/// The 2 to 4 range for other goals is [unverified default].
const int minSetsPerExercise = 2, maxSetsPerExercise = 4, maxSetsPerExerciseStrength = 3;

/// A muscle is aimed at twice a week where the days and sets allow it. A preference only.
/// [src: ev-schoenfeld2019] frequency matters little when weekly sets are equal, so twice is a preference.
const int preferredSessionsPerMuscle = 2;

/// Time per set in seconds: the work itself, and the rest after it. [unverified default]
/// Rest: 90 s for 6 to 12 reps, 150 s for heavy work. [unverified default] evidence.md: ev-acsm2009 abstract has no
/// rest figures, so these are the app's own estimates for planning time only, never shown as advice.
const int workSecondsPerSet = 40, timedWorkSecondsPerSet = 45;
const int restSecondsMedium = 90, restSecondsHeavy = 150, restSecondsTimed = 60;

/// The default length of one session, in minutes, and the smallest cap the planner will use. [unverified default]
const int defaultSessionCapMinutes = 60, minSessionCapMinutes = 15;

/// Learning (docs/specs/s1-learning-rules.md). All [unverified default]: the app's own thresholds.
const int learnMinSessions = 5; // fewer working-set days than this: learn() says nothing
const int prefWeekdayWindowWeeks = 4, prefWeekdayNeeded = 3; // rule a
const int sessionLengthSamples = 5; // rule b
const double sessionLengthUnderCap = 0.25; // rule b: at least 25% under the cap
const int skippedExerciseRun = 3; // rule c
const int difficultyRun = 3; // rule d
const double laggingShare = 0.6; // rule e: below 60% of target
const int laggingWeeks = 2, laggingMinSessionsInWeek = 2; // rule e

/// Words that never appear in a reason or a note.
const List<String> bannedWords = ['missed', 'behind', 'lazy', 'fail', 'penalty', 'should have'];

/// Minutes of one set of [e] for a [goal] (work plus rest).
double setMinutes(Exercise e, Goal goal) {
  final work = e.timed ? timedWorkSecondsPerSet : workSecondsPerSet;
  final rest = e.timed
      ? restSecondsTimed
      : (goal == Goal.strength && e.gear == Gear.barbell ? restSecondsHeavy : restSecondsMedium);
  return (work + rest) / 60;
}
