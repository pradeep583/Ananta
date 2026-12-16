// What to suggest today. Suggestions only: the user can always pick something else. Pure Dart.
import 'days.dart';
import 'exercises.dart';
import 'picker.dart';
import 'profile.dart';
import 'routines.dart';
import 'training.dart';

/// The optional check-in. It stays on the phone.
enum Energy {
  low('Low'),
  ok('OK'),
  high('High');

  const Energy(this.label);
  final String label;
}

class Planned {
  const Planned(this.exercise, this.sets, {this.extra = false});
  final Exercise exercise;
  final int sets;

  /// Added on a high-energy day; fine to leave.
  final bool extra;
}

class Plan {
  const Plan(this.title, this.items, {this.nudge, this.dayIndex, this.dayCount = 0, this.minutes, this.date});
  final String title;
  final List<Planned> items;
  final String? nudge;

  /// Index of the selected routine day within the split, or null when built from [focus].
  final int? dayIndex;

  /// Total usable days in the split (0 when built from [focus]).
  final int dayCount;

  /// Length from the week planner when the plan came from it, else null (Today estimates its own).
  final int? minutes;

  /// The day the week planner put these exercises on, when the plan came from it.
  final DateTime? date;
}

/// Gap after which a muscle group is worth mentioning.
const nudgeAfterDays = 5;

/// After this long away nothing about days is said at all.
const awayDays = 7;

int _daysBetween(String from, String to) => parseDay(to).difference(parseDay(from)).inHours ~/ 24;

/// The last day each group was a main target.
Map<Group, String> lastTrained(Iterable<SetRecord> sets) {
  final last = <Group, String>{};
  for (final s in sets) {
    for (final g in Group.values) {
      if (s.exercise.main.any(g.muscles.contains) && s.day.compareTo(last[g] ?? '') > 0) last[g] = s.day;
    }
  }
  return last;
}

/// Next in the rotation after the day that best matches the most recent earlier session. With no
/// match, the day whose muscles have waited longest.
Day nextDay(List<Day> days, Iterable<SetRecord> sets, String today) {
  final earlier = sets.where((s) => s.day.compareTo(today) < 0).toList();
  if (earlier.isEmpty) return days.first;
  final latest = earlier.map((s) => s.day).reduce((a, b) => a.compareTo(b) > 0 ? a : b);
  final done = {for (final s in earlier.where((s) => s.day == latest)) s.exercise};
  var best = -1, overlap = 0;
  for (final (i, day) in days.indexed) {
    final n = day.exercises.where(done.contains).length;
    if (n > overlap) (best, overlap) = (i, n);
  }
  if (best >= 0) return days[(best + 1) % days.length];
  final trained = lastTrained(earlier);
  String newest(Day d) => [
    for (final g in Group.values)
      if (d.exercises.any((e) => e.main.any(g.muscles.contains))) trained[g] ?? '',
  ].fold('', (a, b) => a.compareTo(b) > 0 ? a : b);
  return days.reduce((a, b) => newest(b).compareTo(newest(a)) < 0 ? b : a);
}

/// "Legs: last trained 6 days ago." Only for groups trained before, and only while the user has been
/// training within the last week.
String? nudge(Iterable<SetRecord> sets, String today) {
  final last = lastTrained(sets.where((s) => s.day.compareTo(today) < 0));
  if (last.isEmpty || sets.any((s) => s.day == today)) return null;
  final newest = last.values.reduce((a, b) => a.compareTo(b) > 0 ? a : b);
  if (_daysBetween(newest, today) >= awayDays) return null;
  const worth = [Group.legs, Group.chest, Group.lats, Group.shoulders];
  Group? oldest;
  for (final g in worth) {
    final day = last[g];
    if (day == null || _daysBetween(day, today) < nudgeAfterDays) continue;
    if (oldest == null || day.compareTo(last[oldest]!) < 0) oldest = g;
  }
  return oldest == null ? null : '${oldest.label}: last trained ${_daysBetween(last[oldest]!, today)} days ago.';
}

/// Today's suggestion, or null when the split has no usable day (no saved days, or no kit).
/// [focus] is the user's own pick for today and wins over the split.
/// [dayIndex] overrides which routine day is shown today without leaving the routine.
/// [added] and [removed] adjust today's exercises one-off while keeping the day's title.
Plan? planFor({
  required Profile profile,
  required TrainingSplit split,
  required Iterable<SetRecord> sets,
  required String today,
  List<Day> custom = const [],
  List<Exercise> focus = const [],
  Energy? energy,
  int? dayIndex,
  List<Exercise> added = const [],
  List<Exercise> removed = const [],
}) {
  final Day day;
  final int? selectedIndex;
  final int dayCount;
  if (focus.isNotEmpty) {
    day = Day('Your pick', focus);
    selectedIndex = null;
    dayCount = 0;
  } else {
    final days = daysOf(split, profile, custom: custom).where((d) => d.exercises.isNotEmpty).toList();
    if (days.isEmpty) return null;
    selectedIndex = dayIndex != null ? dayIndex % days.length : days.indexOf(nextDay(days, sets, today));
    day = days[selectedIndex];
    dayCount = days.length;
  }
  final unique = <Exercise>[];
  for (final e in day.exercises) {
    if (!removed.contains(e) && !unique.contains(e)) unique.add(e);
  }
  for (final e in added) {
    if (!unique.contains(e)) unique.add(e);
  }
  final count = energy == Energy.low ? profile.sets - 1 : profile.sets;
  final items = [for (final e in unique) Planned(e, count)];
  if (energy == Energy.high && focus.isEmpty) {
    final groups = {
      for (final g in Group.values)
        if (unique.any((e) => e.main.any(g.muscles.contains))) g,
    };
    final more = ranked(
      groups,
      profile,
      lastDone: lastDone(sets),
    ).where((e) => profile.allows(e) && !unique.contains(e) && !removed.contains(e));
    if (more.isNotEmpty) items.add(Planned(more.first, count, extra: true));
  }
  return Plan(day.name, items, nudge: nudge(sets, today), dayIndex: selectedIndex, dayCount: dayCount);
}

/// The last day each exercise was done.
Map<Exercise, String> lastDone(Iterable<SetRecord> sets) {
  final last = <Exercise, String>{};
  for (final s in sets) {
    if (s.day.compareTo(last[s.exercise] ?? '') > 0) last[s.exercise] = s.day;
  }
  return last;
}
