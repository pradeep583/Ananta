// XP, levels, ranks and quests. Pure Dart, so it can be ported to the web.
//
// XP is kept as a ledger of entries such as "sets:2026-12-14". An entry is only ever added or
// raised, so nothing that is later edited or deleted can take XP away, and each limit (once a day,
// once a week) falls out of the entry's name. All numbers are from docs/gamification-design.md.
import 'days.dart';
import 'exercises.dart';
import 'training.dart';

const sessionXp = 100, setXp = 10, setsPerDay = 20, goalXp = 150, restXp = 20, restsPerWeek = 4;
const comebackXp = 150, comebackGapDays = 7, comebackEveryDays = 30, goalQuestionDays = 14;

int daysBetween(String from, String to) => (parseDay(to).difference(parseDay(from)).inHours / 24).round();

/// XP needed to go from [level] to the next one.
int stepFrom(int level) => (200 + 40 * (level - 1)).clamp(0, 1400);

/// The level for a total, and how far into it that total is.
({int level, int into, int step}) levelFor(int xp) {
  var level = 1, left = xp;
  while (left >= stepFrom(level)) {
    left -= stepFrom(level);
    level++;
  }
  return (level: level, into: left, step: stepFrom(level));
}

enum Rank {
  bronze('Bronze', 'You are getting started.', 1, 'a bronze badge'),
  silver('Silver', 'You are showing up.', 5, 'a silver badge'),
  gold('Gold', 'Training is a habit now.', 12, 'a gold badge'),
  platinum('Platinum', 'You are going strong.', 22, 'a platinum badge'),
  diamond('Diamond', 'The long game is yours.', 50, 'a diamond badge');

  const Rank(this.label, this.meaning, this.level, this.unlock);
  final String label, meaning;
  final int level;
  final String unlock;

  static Rank at(int level) => values.lastWhere((r) => level >= r.level);
  Rank? get next => this == diamond ? null : values[index + 1];
}

/// Practice with one movement. Level n needs 3 × n × (n − 1) sets, counting at most 6 a day.
int exerciseLevel(int sets) {
  var n = 1;
  while (sets >= 3 * (n + 1) * n) {
    n++;
  }
  return n;
}

const exerciseSetsPerDay = 6;

/// Every entry the history has earned. [finished] are the days a workout was finished.
/// [ledger] is what is already stored, needed to space out welcome-back bonuses.
Map<String, int> earned({
  required List<SetRecord> sets,
  required Set<String> finished,
  required Set<String> rests,
  required int weeklyGoal,
  required String today,
  Map<String, int> ledger = const {},
}) {
  final out = <String, int>{};
  final byDay = <String, int>{}, byExercise = <String, int>{};
  for (final s in sets) {
    byDay[s.day] = (byDay[s.day] ?? 0) + 1;
    final key = 'ex:${s.exercise.name}:${s.day}';
    byExercise[key] = (byExercise[key] ?? 0) + 1;
  }
  for (final e in byExercise.entries) {
    out[e.key] = e.value > exerciseSetsPerDay ? exerciseSetsPerDay : e.value;
  }

  final trained = byDay.keys.toList()..sort();
  final done = finished.where(byDay.containsKey).toList()..sort();
  final comebacks = [
    for (final key in ledger.keys)
      if (key.startsWith('back:')) key.substring(5),
  ];
  // Sets count even when the workout was left unfinished; the session bonus needs a finished one.
  for (final day in trained) {
    if (!done.contains(day)) out['sets:$day'] = setXp * (byDay[day]! > setsPerDay ? setsPerDay : byDay[day]!);
  }
  for (final day in done) {
    out['session:$day'] = sessionXp;
    out['sets:$day'] = setXp * (byDay[day]! > setsPerDay ? setsPerDay : byDay[day]!);
    final before = trained.where((d) => d.compareTo(day) < 0).lastOrNull;
    if (before != null &&
        daysBetween(before, day) >= comebackGapDays &&
        comebacks.every((c) => c == day || daysBetween(c, day).abs() >= comebackEveryDays)) {
      out['back:$day'] = comebackXp;
      comebacks.add(day);
    }
  }

  String week(String day) => weekStartKey(parseDay(day));
  final thisWeek = week(today);
  if (done.any((d) => week(d) == thisWeek) && trained.where((d) => week(d) == thisWeek).length >= weeklyGoal) {
    out['goal:$thisWeek'] = goalXp;
  }

  // Rest XP is added once a week has closed, and only for weeks with some training in them.
  final restsByWeek = <String, int>{};
  for (final day in rests) {
    if (week(day) != thisWeek && !byDay.containsKey(day)) restsByWeek[week(day)] = (restsByWeek[week(day)] ?? 0) + 1;
  }
  final trainedWeeks = {for (final d in done) week(d)};
  for (final e in restsByWeek.entries) {
    if (trainedWeeks.contains(e.key)) {
      out['rest:${e.key}'] = restXp * (e.value > restsPerWeek ? restsPerWeek : e.value);
    }
  }
  return out;
}

/// The entries that are new or have grown.
Map<String, int> raised(Map<String, int> ledger, Map<String, int> next) => {
  for (final e in next.entries)
    if (e.value > (ledger[e.key] ?? 0)) e.key: e.value,
};

int totalXp(Map<String, int> ledger) =>
    ledger.entries.where((e) => !e.key.startsWith('ex:')).fold(0, (sum, e) => sum + e.value);

int setsPractised(Map<String, int> ledger, Exercise exercise) =>
    ledger.entries.where((e) => e.key.startsWith('ex:${exercise.name}:')).fold(0, (sum, e) => sum + e.value);

/// Optional, one at a time, no reward and no expiry. None is about food, weight or training harder
/// than planned.
enum Quest {
  newExercise('Try one new exercise'),
  twoSessions('Two sessions this week'),
  logFeeling('Say how a workout felt');

  const Quest(this.label);
  final String label;

  bool done({
    required List<SetRecord> sets,
    required Iterable<(String, String?)> sessions,
    required String since,
    required String today,
  }) => switch (this) {
    newExercise => sets.any(
      (s) => s.day.compareTo(since) >= 0 && !sets.any((o) => o.exercise == s.exercise && o.day.compareTo(since) < 0),
    ),
    twoSessions => sessionsThisWeek(sets, parseDay(today)) >= 2,
    logFeeling => sessions.any((s) => s.$1.compareTo(since) >= 0 && s.$2 != null),
  };
}

/// Back after a week or more without training.
bool isAway(List<SetRecord> sets, String today) {
  if (sets.isEmpty) return false;
  final last = sets.map((s) => s.day).reduce((a, b) => a.compareTo(b) > 0 ? a : b);
  return daysBetween(last, today) >= comebackGapDays;
}

int daysAway(List<SetRecord> sets, String today) =>
    sets.isEmpty ? 0 : daysBetween(sets.map((s) => s.day).reduce((a, b) => a.compareTo(b) > 0 ? a : b), today);

/// The movement done most often, for the small first step back.
Exercise? mostDone(List<SetRecord> sets) {
  final count = <Exercise, int>{};
  for (final s in sets) {
    count[s.exercise] = (count[s.exercise] ?? 0) + 1;
  }
  Exercise? best;
  for (final e in count.entries) {
    if (best == null || e.value > count[best]!) best = e.key;
  }
  return best;
}
