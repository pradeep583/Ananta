// Learning: plain rules over the logged sets, on the device. No model, nothing leaves the phone.
// Each rule, its trigger and its test are written in docs/specs/s1-learning-rules.md.
import '../days.dart';
import '../difficulty.dart';
import '../exercises.dart';
import '../library.dart';
import '../muscle_groups.dart';
import '../muscle_stats.dart';
import 'constants.dart';
import 'targets.dart';

class Suggestions {
  const Suggestions({
    this.suggestedCapMinutes,
    this.preferredWeekday,
    this.dropped = const {},
    this.replacements = const {},
    this.heavier = const {},
    this.hold = const {},
    this.boosted = const {},
    this.notes = const [],
  });

  static const empty = Suggestions();

  /// Rule b: a smaller session cap that fits how long sessions really run.
  final int? suggestedCapMinutes;

  /// Rule a: DateTime.monday..sunday. The hardest day goes here.
  final int? preferredWeekday;

  /// Rule c: exercises left out of suggestions, and what replaces each.
  final Set<Exercise> dropped;
  final Map<Exercise, Exercise> replacements;

  /// Rule d: easy three times running (try more weight), and hard three times running (hold).
  final Set<Exercise> heavier, hold;

  /// Rule e: groups that go first next week.
  final Set<MuscleGroup7> boosted;

  /// One calm line per suggestion, ready to show under "Why this?".
  final List<String> notes;

  bool get isEmpty =>
      suggestedCapMinutes == null &&
      preferredWeekday == null &&
      dropped.isEmpty &&
      heavier.isEmpty &&
      hold.isEmpty &&
      boosted.isEmpty;
}

const _dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
String weekdayName(int weekday) => _dayNames[weekday - 1];

/// Days with at least one working set, up to today, oldest first.
List<String> _sessionDays(PlannerInput input) {
  final to = dayKey(input.today);
  return ({
    for (final s in input.workingSets)
      if (s.day.compareTo(to) <= 0) s.day,
  }.toList()..sort());
}

/// One answer per input object, so the planner asks the same question once, not once per muscle.
final _learnMemo = Expando<Suggestions>('learn');

Suggestions learn(PlannerInput input) => _learnMemo[input] ??= _learn(input);

Suggestions _learn(PlannerInput input) {
  final days = _sessionDays(input);
  if (days.length < learnMinSessions) return Suggestions.empty;
  final notes = <String>[];

  // Rule a: preferred weekday.
  int? weekday;
  final thisWeek = weekStartOf(input.today);
  final perWeekday = List.filled(8, 0);
  for (var k = 0; k < prefWeekdayWindowWeeks; k++) {
    final start = DateTime(thisWeek.year, thisWeek.month, thisWeek.day - 7 * k);
    final seen = <int>{
      for (final d in days)
        if (weekStartKey(parseDay(d)) == dayKey(start)) parseDay(d).weekday,
    };
    for (final w in seen) {
      perWeekday[w]++;
    }
  }
  var bestCount = prefWeekdayNeeded - 1;
  for (var w = 1; w <= 7; w++) {
    if (perWeekday[w] > bestCount) {
      bestCount = perWeekday[w];
      weekday = w;
    }
  }
  if (weekday != null) notes.add('You often train on ${weekdayName(weekday)}. Your biggest day can go there.');

  // Rule b: typical session length.
  int? cap;
  final lengths = _lastSessionLengths(input, days);
  if (lengths.length >= sessionLengthSamples) {
    final sorted = [...lengths]..sort();
    final mid = sorted.length ~/ 2;
    final median = sorted.length.isOdd ? sorted[mid].toDouble() : (sorted[mid - 1] + sorted[mid]) / 2;
    if (median <= input.sessionCapMinutes * (1 - sessionLengthUnderCap)) {
      cap = ((median * 1.1 / 5).ceil() * 5).clamp(minSessionCapMinutes, input.sessionCapMinutes);
      notes.add('Your sessions run about ${median.round()} minutes. A $cap minute plan fits.');
    }
  }

  // Rule c: an exercise planned and not logged in 3 sessions in a row.
  final trained = days.toSet();
  final todayDate = dateOnly(input.today);
  final loggedOn = <String, Set<Exercise>>{};
  for (final s in input.workingSets) {
    loggedOn.putIfAbsent(s.day, () => {}).add(s.exercise);
  }
  final plannedFor = <Exercise, List<String>>{};
  for (final p in input.planned) {
    final key = dayKey(p.day);
    if (!dateOnly(p.day).isBefore(todayDate) || !trained.contains(key)) continue;
    for (final e in p.exercises) {
      plannedFor.putIfAbsent(e, () => []).add(key);
    }
  }
  final dropped = <Exercise>{};
  for (final entry in plannedFor.entries) {
    final keys = entry.value.toSet().toList()..sort();
    if (keys.length < skippedExerciseRun) continue;
    final last = keys.sublist(keys.length - skippedExerciseRun);
    if (last.every((k) => !(loggedOn[k]?.contains(entry.key) ?? false))) dropped.add(entry.key);
  }
  final replacements = <Exercise, Exercise>{};
  for (final e in dropped.toList()..sort((a, b) => a.index.compareTo(b.index))) {
    final g = MuscleGroup7.values.firstWhere((g) => groupsOf(e).contains(g), orElse: () => MuscleGroup7.core);
    final next = rankedExercises(input, g, exclude: {...dropped, e}).firstOrNull;
    if (next != null) {
      replacements[e] = next;
      notes.add('${e.label} is swapped for ${next.label}.');
    } else {
      notes.add('${e.label} is left out for now.');
    }
  }

  // Rule d: repeated difficulty.
  final heavier = <Exercise>{}, hold = <Exercise>{};
  final byExercise = <Exercise, Map<String, List<Difficulty>>>{};
  for (final s in input.workingSets) {
    final d = s.difficulty;
    if (d != null) byExercise.putIfAbsent(s.exercise, () => {}).putIfAbsent(s.day, () => []).add(d);
  }
  for (final e in Exercise.values) {
    final perDay = byExercise[e];
    if (perDay == null) continue;
    final keys = perDay.keys.toList()..sort();
    if (keys.length < difficultyRun) continue;
    final last = [for (final k in keys.sublist(keys.length - difficultyRun)) perDay[k]!];
    if (last.every((r) => r.every((d) => d == Difficulty.easy))) {
      heavier.add(e);
      notes.add('${e.label} felt easy $difficultyRun sessions running. A little more weight is next.');
    } else if (last.every(
      (r) => r.where((d) => d == Difficulty.hard || d == Difficulty.failed).length * 2 >= r.length,
    )) {
      hold.add(e);
      notes.add('${e.label} felt hard $difficultyRun sessions running. Hold this weight for now.');
    }
  }

  // Rule e: lagging muscle.
  final boosted = <MuscleGroup7>{};
  final weekDays = [
    for (var k = 1; k <= laggingWeeks; k++) DateTime(thisWeek.year, thisWeek.month, thisWeek.day - 7 * k),
  ];
  final enoughSessions = weekDays.every(
    (w) => days.where((d) => weekStartKey(parseDay(d)) == dayKey(w)).length >= laggingMinSessionsInWeek,
  );
  if (enoughSessions) {
    for (final g in MuscleGroup7.values) {
      final target = targetFor(input, g);
      if (weekDays.every((w) => weeklyHardSets(input.workingSets, g, w) < target * laggingShare)) boosted.add(g);
    }
    for (final g in boosted) {
      notes.add('${g.label} had fewer sets for $laggingWeeks weeks. It goes first this week.');
    }
  }

  return Suggestions(
    suggestedCapMinutes: cap,
    preferredWeekday: weekday,
    dropped: dropped,
    replacements: replacements,
    heavier: heavier,
    hold: hold,
    boosted: boosted,
    notes: notes,
  );
}

/// Minutes of the last sessions, oldest first. Saved workout lengths when given, else the time from
/// the first to the last set of the day plus about 2 minutes for the last set.
List<int> _lastSessionLengths(PlannerInput input, List<String> days) {
  if (input.sessionMinutes.isNotEmpty) {
    final m = input.sessionMinutes;
    return m.sublist(m.length > sessionLengthSamples ? m.length - sessionLengthSamples : 0);
  }
  final recent = days.sublist(days.length > sessionLengthSamples ? days.length - sessionLengthSamples : 0);
  return [
    for (final d in recent)
      () {
        final times = [
          for (final s in input.workingSets)
            if (s.day == d) s.at,
        ]..sort();
        return times.last.difference(times.first).inMinutes + 2;
      }(),
  ];
}
