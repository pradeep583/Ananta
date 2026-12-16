// The week plan generator. Pure Dart, deterministic, no randomness.
//
// Every group with sets left gets ceil(remaining) sets. Each set is either placed on a day or moved
// to carryToNextWeek, so for every group: planned sets + carry == ceil(remaining).
import '../days.dart';
import '../exercises.dart';
import '../muscle_groups.dart';
import 'constants.dart';
import 'learning.dart';
import 'recovery.dart';
import 'targets.dart';

class PlanItem {
  const PlanItem(this.exercise, this.sets, this.primary);
  final Exercise exercise;
  final int sets;
  final MuscleGroup7 primary;
}

class DayPlan {
  const DayPlan({required this.day, required this.items, required this.reason, required this.minutes});
  final DateTime day;
  final List<PlanItem> items;

  /// One line built from facts, at most 12 words. Never negative.
  final String reason;

  /// Estimated minutes: each set costs its work plus its rest (constants.dart).
  final int minutes;
}

class WeekPlan {
  const WeekPlan({required this.days, required this.carryToNextWeek, required this.reason});
  final List<DayPlan> days;
  final Map<MuscleGroup7, double> carryToNextWeek;
  final String reason;
}

/// A short plain title for a planned day: its one or two main muscles, or "Full body".
String dayTitle(DayPlan d) {
  final groups = <MuscleGroup7>[];
  for (final i in d.items) {
    if (!groups.contains(i.primary)) groups.add(i.primary);
  }
  if (groups.isEmpty) return 'Training';
  if (groups.length >= 4) return 'Full body';
  if (groups.length == 1) return groups.first.label;
  return '${groups[0].label} and ${groups[1].label.toLowerCase()}${groups.length > 2 ? ' and more' : ''}';
}

int _setsNeeded(double remaining) => remaining <= 1e-9 ? 0 : (remaining - 1e-9).ceil();

/// Exercises that close [remainingSets] of [g]: 2 to 4 sets each (2 to 3 for strength), ones done
/// before first, then compound before isolation. Nothing for a group with nothing left.
List<PlanItem> closeTheGap(MuscleGroup7 g, double remainingSets, PlannerInput input) {
  final n = _setsNeeded(remainingSets);
  if (n == 0) return const [];
  final pool = rankedExercises(input, g, exclude: learn(input).dropped);
  if (pool.isEmpty) return const [];
  final per = input.goal == Goal.strength ? maxSetsPerExerciseStrength : maxSetsPerExercise;
  var k = (n / per).ceil();
  if (n >= minSetsPerExercise) k = k.clamp(1, n ~/ minSetsPerExercise);
  if (k > pool.length) k = pool.length;
  final base = n ~/ k, extra = n % k;
  return [for (var i = 0; i < k; i++) PlanItem(pool[i], base + (i < extra ? 1 : 0), g)];
}

class _Day {
  _Day(this.date);
  final DateTime date;
  final items = <PlanItem>[];
  double seconds = 0;
  bool overCap = false;
}

class _Chunk {
  _Chunk(this.group, this.items, this.part);
  final MuscleGroup7 group;
  final List<PlanItem> items;
  final int part;
  DateTime? day;
}

const _short = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
String shortDay(DateTime d) => _short[d.weekday - 1];

final _planMemo = Expando<WeekPlan>('planWeek');

WeekPlan planWeek(PlannerInput input) => _planMemo[input] ??= planWith(input, const {});

/// The planner with some days taken out (used by replan).
WeekPlan planWith(PlannerInput input, Set<DateTime> skipped) {
  final sug = learn(input);
  final cap = sug.suggestedCapMinutes == null
      ? input.sessionCapMinutes
      : (sug.suggestedCapMinutes! < input.sessionCapMinutes ? sug.suggestedCapMinutes! : input.sessionCapMinutes);
  final capSeconds = cap * 60.0;
  final gap = clampGap(input.recoveryGap);
  final status = weekStatus(input);

  final today0 = dateOnly(input.today);
  final start = weekStartOf(input.today);
  final end = DateTime(start.year, start.month, start.day + 6);
  final skippedDays = {for (final s in skipped) dateOnly(s)};
  final skippedInWeek = skippedDays.where((d) => !d.isBefore(start) && !d.isAfter(end)).length;
  final trainedKeys = {
    for (final s in input.workingSets)
      if (inSameWeek(s.day, input.today)) s.day,
  };

  final candidates = <DateTime>[
    for (var d = today0; !d.isAfter(end); d = DateTime(d.year, d.month, d.day + 1))
      if (!skippedDays.contains(d) && !(d == today0 && trainedKeys.contains(dayKey(d)))) d,
  ];
  final count = (input.daysPerWeek - trainedKeys.length - skippedInWeek).clamp(0, candidates.length);
  final chosen = <DateTime>[
    for (var i = 0; i < count; i++) candidates[count == 1 ? 0 : (i * (candidates.length - 1) / (count - 1)).round()],
  ];
  // Rule a: a usual training weekday is used when it is open and keeps the days 2 apart.
  final pref = sug.preferredWeekday;
  final prefDate = pref == null ? null : candidates.where((d) => d.weekday == pref).firstOrNull;
  if (prefDate != null && !chosen.contains(prefDate) && chosen.isNotEmpty) {
    final byNear = [...chosen]
      ..sort((a, b) => a.difference(prefDate).inHours.abs().compareTo(b.difference(prefDate).inHours.abs()));
    final swap = byNear.first;
    final rest = chosen.where((d) => d != swap);
    if (rest.every((d) => d.difference(prefDate).inDays.abs() >= 2)) {
      chosen[chosen.indexOf(swap)] = prefDate;
    }
  }
  final days = [for (final d in chosen) _Day(d)];

  // Groups with sets left, boosted ones first, then the most left, then the usual order.
  final needed = <MuscleGroup7, int>{
    for (final g in MuscleGroup7.values)
      if (_setsNeeded(status.muscles[g]!.remaining) > 0) g: _setsNeeded(status.muscles[g]!.remaining),
  };
  final order = needed.keys.toList()
    ..sort((a, b) {
      final boost = (sug.boosted.contains(b) ? 1 : 0) - (sug.boosted.contains(a) ? 1 : 0);
      if (boost != 0) return boost;
      final left = status.muscles[b]!.remaining.compareTo(status.muscles[a]!.remaining);
      return left != 0 ? left : a.index.compareTo(b.index);
    });

  final chunks = <_Chunk>[];
  final unplaceable = <MuscleGroup7, int>{};
  for (final g in order) {
    final n = needed[g]!;
    final twice = preferredSessionsPerMuscle >= 2 && n >= 4 && days.length >= 2;
    final parts = twice ? [(n + 1) ~/ 2, n ~/ 2] : [n];
    for (var p = 0; p < parts.length; p++) {
      final items = closeTheGap(g, parts[p].toDouble(), input);
      if (items.isEmpty) {
        unplaceable[g] = (unplaceable[g] ?? 0) + parts[p];
      } else {
        chunks.add(_Chunk(g, items, p));
      }
    }
  }
  chunks.sort((a, b) => a.part.compareTo(b.part)); // stable: all first parts, then second parts

  final placed = <MuscleGroup7, int>{};
  var first = true;
  for (final chunk in chunks) {
    final last = status.muscles[chunk.group]!.lastHard;
    final hintWeekday = first ? sug.preferredWeekday : null;
    first = false;
    for (final item in chunk.items) {
      final perSet = setMinutes(item.exercise, input.goal) * 60;
      bool restOk(_Day d) {
        final noon = DateTime(d.date.year, d.date.month, d.date.day, 12);
        if (last != null && noon.difference(last) < gap) return false;
        for (final other in chunks) {
          if (other != chunk && other.group == chunk.group && other.day != null) {
            if (d.date.difference(other.day!).inHours.abs() < gap.inHours) return false;
          }
        }
        return true;
      }

      bool fits(_Day d, int sets) => d.seconds + sets * perSet <= capSeconds + 1e-6;
      final usable = days.where((d) => fits(d, item.sets)).toList();
      final sibling = chunks.where((c) => c != chunk && c.group == chunk.group && c.day != null).firstOrNull?.day;
      final otherDay = usable.where((d) => d.date != sibling);
      final pool = chunk.part == 1 && otherDay.isNotEmpty ? otherDay.toList() : usable;
      final good = pool.where(restOk).toList();
      var pick = _choose(good.isNotEmpty ? good : pool, chunk.day, hintWeekday);

      var sets = item.sets;
      if (pick == null && days.isNotEmpty) {
        // Nothing holds the whole exercise: use the day with most room for as many sets as fit.
        final byRoom = [...days]..sort((a, b) => a.seconds.compareTo(b.seconds));
        final room = byRoom.first;
        final canFit = ((capSeconds - room.seconds) / perSet + 1e-6).floor();
        if (canFit >= 1) {
          sets = canFit;
          pick = room;
        } else if (room.items.isEmpty) {
          pick = room; // one exercise alone exceeds the cap: still listed
          room.overCap = true;
        }
      }
      if (pick == null) continue;
      final i = pick.items.indexWhere((x) => x.exercise == item.exercise);
      if (i >= 0) {
        pick.items[i] = PlanItem(item.exercise, pick.items[i].sets + sets, item.primary);
      } else {
        pick.items.add(PlanItem(item.exercise, sets, item.primary));
      }
      pick.seconds += sets * perSet;
      chunk.day ??= pick.date;
      placed[item.primary] = (placed[item.primary] ?? 0) + sets;
    }
  }

  final dayPlans = <DayPlan>[];
  for (final d in days..sort((a, b) => a.date.compareTo(b.date))) {
    if (d.items.isEmpty) continue;
    final items = [...d.items]..sort((a, b) => (isCompound(b.exercise) ? 1 : 0) - (isCompound(a.exercise) ? 1 : 0));
    dayPlans.add(
      DayPlan(day: d.date, items: items, reason: _reason(d, items, status), minutes: (d.seconds / 60).ceil()),
    );
  }

  final carry = <MuscleGroup7, double>{
    for (final g in needed.keys)
      if (needed[g]! - (placed[g] ?? 0) > 0) g: (needed[g]! - (placed[g] ?? 0)).toDouble(),
  };
  final total = placed.values.fold(0, (a, b) => a + b);
  return WeekPlan(
    days: dayPlans,
    carryToNextWeek: carry,
    reason: dayPlans.isEmpty
        ? 'Nothing more to plan this week.'
        : '$total sets over ${dayPlans.length} ${dayPlans.length == 1 ? 'day' : 'days'}, by recovery.',
  );
}

_Day? _choose(List<_Day> pool, DateTime? chunkDay, int? hintWeekday) {
  if (pool.isEmpty) return null;
  for (final d in pool) {
    if (d.date == chunkDay) return d;
  }
  if (hintWeekday != null) {
    for (final d in pool) {
      if (d.date.weekday == hintWeekday) return d;
    }
  }
  final sorted = [...pool]
    ..sort((a, b) {
      final s = a.seconds.compareTo(b.seconds);
      return s != 0 ? s : a.date.compareTo(b.date);
    });
  return sorted.first;
}

String _reason(_Day d, List<PlanItem> items, WeekStatus status) {
  final byGroup = <MuscleGroup7, int>{};
  for (final i in items) {
    byGroup[i.primary] = (byGroup[i.primary] ?? 0) + i.sets;
  }
  final groups = byGroup.keys.toList()
    ..sort((a, b) {
      final s = byGroup[b]!.compareTo(byGroup[a]!);
      return s != 0 ? s : a.index.compareTo(b.index);
    });
  final g = groups.first;
  final last = status.muscles[g]!.lastHard;
  final noon = DateTime(d.date.year, d.date.month, d.date.day, 12);
  final String lead;
  if (last == null) {
    lead = '${g.label} not trained yet';
  } else {
    final n = noon.difference(last).inHours ~/ 24;
    lead = n > 7
        ? '${g.label} last trained $n days ago'
        : n >= 1
        ? '${g.label} rested $n ${n == 1 ? 'day' : 'days'}'
        : '${g.label} trained recently';
  }
  if (d.overCap) return '$lead, one exercise exceeds your cap.';
  return groups.length > 1 ? '$lead, ${groups[1].label.toLowerCase()} due.' : '$lead.';
}

// Planned days are saved as text in the settings: "yyyy-mm-dd:squat,bench;yyyy-mm-dd:...".
String encodePlanned(List<PlannedDay> days) => [
  for (final d in days) '${dayKey(d.day)}:${[for (final e in d.exercises) e.name].join(',')}',
].join(';');

List<PlannedDay> decodePlanned(String? text) => [
  for (final part in (text ?? '').split(';'))
    if (part.contains(':') && DateTime.tryParse(part.split(':').first) != null)
      PlannedDay(parseDay(part.split(':').first), [for (final id in part.split(':')[1].split(',')) ?Exercise.byId(id)]),
];
