// What the user told us about themselves, all optional. No body measurements. Pure Dart.
import 'exercises.dart';

enum Goal {
  strength('Get stronger'),
  muscle('Build muscle'),
  fitness('General fitness'),
  consistency('Show up regularly');

  const Goal(this.label);
  final String label;
}

enum Experience {
  starting('New to the gym'),
  some('Some experience'),
  years('Years of training');

  const Experience(this.label);
  final String label;
}

/// Collected now; meal ideas use it in a later phase.
enum Diet {
  veg('Vegetarian'),
  egg('Vegetarian and eggs'),
  nonVeg('Non-vegetarian');

  const Diet(this.label);
  final String label;
}

class Profile {
  const Profile({
    this.goal = Goal.fitness,
    this.experience = Experience.starting,
    this.gear = const {Gear.machine, Gear.dumbbell, Gear.barbell, Gear.cable, Gear.bodyweight},
    this.diet,
  });

  final Goal goal;
  final Experience experience;
  final Set<Gear> gear;
  final Diet? diet;

  /// Whether the user has the kit, and is not too new for the movement.
  bool allows(Exercise e) => gear.contains(e.gear) && (experience != Experience.starting || e.level != Level.hard);

  /// Sets planned for each exercise.
  int get sets => goal == Goal.consistency ? 2 : 3;

  /// The rep range: heavier and fewer on the barbell when strength is the goal.
  (int, int) repsFor(Exercise e) => goal == Goal.strength && e.gear == Gear.barbell ? (5, 8) : e.reps;

  Profile copyWith({Goal? goal, Experience? experience, Set<Gear>? gear, Diet? diet}) => Profile(
    goal: goal ?? this.goal,
    experience: experience ?? this.experience,
    gear: gear ?? this.gear,
    diet: diet ?? this.diet,
  );
}
