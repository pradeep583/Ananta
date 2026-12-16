// How a set felt. Pure Dart. Frozen interface for R2: shared by lib/domain and lib/design.
// A failed set earns normal XP and only changes the next suggestion (decision D5).

enum Difficulty {
  easy('Easy'),
  good('Good'),
  hard('Hard'),
  failed('Too heavy');

  const Difficulty(this.label);
  final String label;

  /// Stored in logged_sets.difficulty as [name]; null in the database means "not rated".
  static Difficulty? parse(String? stored) {
    for (final d in values) {
      if (d.name == stored) return d;
    }
    return null;
  }
}
