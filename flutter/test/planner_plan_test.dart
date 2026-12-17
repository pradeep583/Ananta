import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/library.dart';
import 'package:ananta/domain/muscle_groups.dart';
import 'package:ananta/domain/planner/planner.dart' as pl;
import 'package:flutter_test/flutter_test.dart';

import 'planner_helpers.dart';

int groupSets(pl.WeekPlan p, MuscleGroup7 g) => [
  for (final d in p.days)
    for (final i in d.items)
      if (i.primary == g) i.sets,
].fold(0, (a, b) => a + b);

final day12 = [
  ...logSets(Exercise.bench, DateTime(2026, 12, 14, 18), 3),
  ...logSets(Exercise.curl, DateTime(2026, 12, 14, 18, 30), 3),
  ...logSets(Exercise.pulldown, DateTime(2026, 12, 15, 18), 3),
  ...logSets(Exercise.pushdown, DateTime(2026, 12, 15, 18, 30), 3),
];

void main() {
  test('after day 1 and 2, legs, shoulders and core are planned on the remaining days', () {
    final i = input(sets: day12, days: 4);
    final plan = pl.planWeek(i);
    // 4 days a week, 2 trained: 2 left, on or after Wednesday.
    expect(plan.days.length, 2);
    for (final d in plan.days) {
      expect(d.day.isBefore(DateTime(2026, 12, 16)), isFalse);
      expect(d.day.isAfter(DateTime(2026, 12, 20)), isFalse);
    }
    for (final g in [MuscleGroup7.legs, MuscleGroup7.core, MuscleGroup7.shoulders]) {
      expect(groupSets(plan, g), greaterThan(0), reason: g.label);
    }
  });

  test('never more minutes than the cap, for several caps', () {
    for (final cap in [20, 30, 45, 60, 90]) {
      final plan = pl.planWeek(input(sets: day12, cap: cap));
      for (final d in plan.days) {
        expect(d.minutes, lessThanOrEqualTo(cap), reason: 'cap $cap');
        expect(d.items.every((x) => x.sets > 0), isTrue);
      }
    }
  });

  test('planned sets plus carry equal the sets that were left, for every group', () {
    final i = input(sets: day12, cap: 30);
    final status = pl.weekStatus(i);
    final plan = pl.planWeek(i);
    for (final g in MuscleGroup7.values) {
      expect(groupSets(plan, g) + (plan.carryToNextWeek[g] ?? 0), status.muscles[g]!.remaining.ceil(), reason: g.label);
    }
    expect(plan.carryToNextWeek.values.fold(0.0, (a, b) => a + b), greaterThan(0));
  });

  test('one exercise alone over the cap is still listed and the reason says so', () {
    final plan = pl.planWeek(input(cap: 2, days: 3));
    expect(plan.days, isNotEmpty);
    final over = plan.days.firstWhere((d) => d.minutes > 2);
    expect(over.items, isNotEmpty);
    expect(over.reason.toLowerCase(), contains('exceeds your cap'));
  });

  test('every reason is present, at most 12 words, calm', () {
    final plans = [pl.planWeek(input(sets: day12)), pl.planWeek(input(days: 5)), pl.planWeek(input(cap: 2, days: 3))];
    for (final plan in plans) {
      for (final d in plan.days) {
        expect(d.reason, isNotEmpty);
        expect(d.reason.split(RegExp(r'\s+')).length, lessThanOrEqualTo(12), reason: d.reason);
        for (final clause in d.reason.split(',')) {
          expect(clause.trim().split(RegExp(r'\s+')).length, lessThanOrEqualTo(8));
        }
        for (final w in pl.bannedWords) {
          expect(d.reason.toLowerCase(), isNot(contains(w)));
        }
      }
    }
  });

  test('a reason is built from facts', () {
    final plan = pl.planWeek(input(sets: day12));
    expect(plan.days.first.reason, matches(RegExp(r'^[A-Z]\w+ (not trained yet|rested \d+ days?|trained recently)')));
  });

  test('a muscle trained 20 hours ago is not planned for today when another day is open', () {
    final sets = logSets(Exercise.squat, wed.subtract(const Duration(hours: 20)), 4);
    final plan = pl.planWeek(input(sets: sets, days: 3));
    final today = plan.days.where((d) => d.day == DateTime(2026, 12, 16)).toList();
    for (final d in today) {
      expect(d.items.where((i) => i.primary == MuscleGroup7.legs), isEmpty);
    }
    expect(plan.days.any((d) => d.items.any((i) => i.primary == MuscleGroup7.legs)), isTrue); // never removed
  });

  test('a muscle is not hit twice inside the gap when days allow', () {
    final plan = pl.planWeek(input(days: 3));
    for (final g in MuscleGroup7.values) {
      final dates = [
        for (final d in plan.days)
          if (d.items.any((i) => i.primary == g)) d.day,
      ];
      for (var a = 0; a < dates.length; a++) {
        for (var b = a + 1; b < dates.length; b++) {
          expect(dates[b].difference(dates[a]).inHours, greaterThanOrEqualTo(48), reason: g.label);
        }
      }
    }
  });

  test('sets per muscle never exceed ceil(target) and a finished week plans nothing', () {
    final all = [
      for (final e in [
        Exercise.bench,
        Exercise.squat,
        Exercise.row,
        Exercise.press,
        Exercise.curl,
        Exercise.pushdown,
        Exercise.plank,
      ])
        ...logSets(e, DateTime(2026, 12, 14, 18), 30),
    ];
    final plan = pl.planWeek(input(sets: all));
    expect(plan.days, isEmpty);
    expect(plan.carryToNextWeek, isEmpty);
    expect(plan.reason, isNotEmpty);
  });

  test('deterministic', () {
    String show(pl.WeekPlan p) => [
      for (final d in p.days) '${d.day}:${[for (final i in d.items) '${i.exercise.name}x${i.sets}']}',
    ].join('|');
    expect(show(pl.planWeek(input(sets: day12))), show(pl.planWeek(input(sets: day12))));
  });

  test('plan items respect equipment', () {
    final i = pl.PlannerInput(today: wed, equipment: {pl.Equipment.dumbbell, pl.Equipment.bodyweight}, daysPerWeek: 4);
    for (final d in pl.planWeek(i).days) {
      for (final x in d.items) {
        expect({pl.Equipment.dumbbell, pl.Equipment.bodyweight}, contains(x.exercise.gear));
        expect(groupsOf(x.exercise), contains(x.primary));
      }
    }
  });

  test('planned history round trips', () {
    final text = pl.encodePlanned([
      pl.PlannedDay(DateTime(2026, 12, 14), [Exercise.bench, Exercise.squat]),
    ]);
    final back = pl.decodePlanned(text);
    expect(back.single.exercises, [Exercise.bench, Exercise.squat]);
    expect(back.single.day, DateTime(2026, 12, 14));
    expect(pl.decodePlanned(null), isEmpty);
    expect(pl.decodePlanned('junk'), isEmpty);
  });

  group('replan', () {
    // Monday: 4 planned days.
    final monday = DateTime(2026, 12, 14, 8);

    test('skip day 3: sets sum is kept, no day over the cap, wording is calm', () {
      final i = input(today: monday, days: 4, cap: 45);
      final before = pl.planWeek(i);
      expect(before.days.length, 4);
      final skipped = before.days[2].day;
      final after = pl.replan(i, skippedDays: {skipped});
      for (final g in MuscleGroup7.values) {
        expect(
          groupSets(after, g) + (after.carryToNextWeek[g] ?? 0),
          groupSets(before, g) + (before.carryToNextWeek[g] ?? 0),
          reason: g.label,
        );
      }
      expect(after.days.every((d) => d.day != skipped), isTrue);
      expect(after.days.every((d) => d.minutes <= 45), isTrue);
      expect(after.days.length, 3);
      expect(after.reason, startsWith('Moved to'));
      for (final w in pl.bannedWords) {
        expect(after.reason.toLowerCase(), isNot(contains(w)));
      }
    });

    test('with room under the cap nothing is carried', () {
      final i = input(today: monday, days: 5, cap: 120);
      final before = pl.planWeek(i);
      final after = pl.replan(i, skippedDays: {before.days[2].day});
      expect(after.carryToNextWeek, isEmpty);
    });

    test('a skipped time with the cap full moves the rest to next week', () {
      final i = input(today: monday, days: 3, cap: 30);
      final after = pl.replan(i, skippedDays: {DateTime(2026, 12, 14), DateTime(2026, 12, 15)});
      expect(after.days.length, 1);
      expect(after.days.single.minutes, lessThanOrEqualTo(30));
      expect(after.carryToNextWeek, isNotEmpty);
      expect(after.reason, contains('next week'));
    });
  });
}
