import 'package:akhada/domain/difficulty.dart';
import 'package:akhada/domain/exercises.dart';
import 'package:akhada/domain/library.dart';
import 'package:akhada/domain/muscle_groups.dart';
import 'package:akhada/domain/planner/planner.dart' as pl;
import 'package:akhada/domain/training.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planner_helpers.dart';

List<SetRecord> sessionOn(DateTime day, {Exercise e = Exercise.squat, int n = 3, int minutes = 20, Difficulty? d}) => [
  for (var i = 0; i < n; i++)
    logSet(e, day.add(Duration(minutes: n == 1 ? 0 : (minutes - 2) * i ~/ (n - 1))), difficulty: d),
];

void main() {
  group('gate', () {
    test('under 5 sessions: empty and silent', () {
      final sets = [
        for (final d in [1, 2, 3, 4]) ...sessionOn(DateTime(2026, 12, d, 18)),
      ];
      final s = pl.learn(input(sets: sets));
      expect(s.isEmpty, isTrue);
      expect(s.notes, isEmpty);
    });
    test('no data at all', () => expect(pl.learn(input()).isEmpty, isTrue));
  });

  group('rule a: preferred weekday', () {
    test('same weekday in 3 of the last 4 weeks', () {
      // Tuesdays 15 Dec, 8 Dec, 1 Dec, plus two other days.
      final sets = [
        for (final d in [
          DateTime(2026, 12, 15, 18),
          DateTime(2026, 12, 8, 18),
          DateTime(2026, 12, 1, 18),
          DateTime(2026, 12, 10, 18),
          DateTime(2026, 11, 28, 18),
        ])
          ...sessionOn(d),
      ];
      final s = pl.learn(input(sets: sets));
      expect(s.preferredWeekday, DateTime.tuesday);
      expect(s.notes.any((n) => n.contains('Tuesday')), isTrue);
    });
    test('only 2 of the last 4 weeks: nothing', () {
      final sets = [
        for (final d in [
          DateTime(2026, 12, 15, 18),
          DateTime(2026, 12, 8, 18),
          DateTime(2026, 12, 10, 18),
          DateTime(2026, 12, 4, 18),
          DateTime(2026, 11, 28, 18),
        ])
          ...sessionOn(d),
      ];
      expect(pl.learn(input(sets: sets)).preferredWeekday, isNull);
    });
    test('the planner uses that weekday for its first group when it is open', () {
      final sets = [
        for (final d in [
          DateTime(2026, 12, 8, 18),
          DateTime(2026, 12, 1, 18),
          DateTime(2026, 11, 24, 18),
          DateTime(2026, 12, 10, 18),
          DateTime(2026, 11, 28, 18),
        ])
          ...sessionOn(d),
      ];
      final i = input(today: DateTime(2026, 12, 14, 8), sets: sets, days: 3);
      expect(pl.learn(i).preferredWeekday, DateTime.tuesday);
      final tuesday = pl.planWeek(i).days.where((d) => d.day.weekday == DateTime.tuesday).single;
      expect(tuesday.items.any((x) => x.primary == MuscleGroup7.chest), isTrue);
    });
  });

  group('rule b: typical session length', () {
    List<SetRecord> sessions(int minutes) => [
      for (final d in [4, 6, 8, 10, 12]) ...sessionOn(DateTime(2026, 12, d, 18), minutes: minutes),
    ];
    test('median 30 min under a 60 min cap suggests a smaller cap and the plan uses it', () {
      final i = input(sets: sessions(28), cap: 60);
      final s = pl.learn(i);
      expect(s.suggestedCapMinutes, 35);
      for (final d in pl.planWeek(i).days) {
        expect(d.minutes, lessThanOrEqualTo(35));
      }
    });
    test(
      'median 50 min under a 60 min cap: no suggestion',
      () => expect(pl.learn(input(sets: sessions(48))).suggestedCapMinutes, isNull),
    );
    test('saved workout lengths are used when given', () {
      final s = pl.learn(input(sets: sessions(48), sessionMinutes: [25, 30, 28, 32, 26]));
      expect(s.suggestedCapMinutes, 35);
    });
    test('exactly 25% under the cap counts', () {
      final s = pl.learn(input(sets: sessions(28), sessionMinutes: [45, 45, 45, 45, 45], cap: 60));
      expect(s.suggestedCapMinutes, 50);
    });
  });

  group('rule c: skipped exercise', () {
    final trainedDays = [
      for (final d in [1, 3, 5, 8, 10]) DateTime(2026, 12, d, 18),
    ];
    final sets = [for (final d in trainedDays) ...sessionOn(d)]; // squat only
    List<pl.PlannedDay> planned(List<int> days) => [
      for (final d in days) pl.PlannedDay(DateTime(2026, 12, d), [Exercise.squat, Exercise.bench]),
    ];

    test('planned and not logged 3 trained sessions in a row: dropped and replaced', () {
      final s = pl.learn(input(sets: sets, planned: planned([3, 5, 8, 10])));
      expect(s.dropped, {Exercise.bench});
      final r = s.replacements[Exercise.bench]!;
      expect(r, isNot(Exercise.bench));
      expect(groupsOf(r), contains(MuscleGroup7.chest));
      expect(
        pl
            .closeTheGap(MuscleGroup7.chest, 6, input(sets: sets, planned: planned([3, 5, 8, 10])))
            .any((i) => i.exercise == Exercise.bench),
        isFalse,
      );
    });
    test('only 2 times: kept', () => expect(pl.learn(input(sets: sets, planned: planned([5, 8]))).dropped, isEmpty));
    test('logged in between breaks the run', () {
      final withBench = [...sets, logSet(Exercise.bench, DateTime(2026, 12, 8, 19))];
      expect(pl.learn(input(sets: withBench, planned: planned([3, 5, 8, 10]))).dropped, isEmpty);
    });
    test('days nobody trained do not count', () {
      expect(pl.learn(input(sets: sets, planned: planned([2, 4, 6, 7, 9]))).dropped, isEmpty);
    });
  });

  group('rule d: repeated difficulty', () {
    List<SetRecord> run(Difficulty d, int sessions) => [
      for (var i = 0; i < sessions; i++) ...sessionOn(DateTime(2026, 12, 2 + 2 * i, 18), e: Exercise.bench, d: d),
      ...[
        for (final day in [1, 3]) ...sessionOn(DateTime(2026, 11, day, 18)),
      ],
    ];
    test('easy 3 times: heavier note', () {
      final s = pl.learn(input(sets: run(Difficulty.easy, 3)));
      expect(s.heavier, {Exercise.bench});
      expect(s.hold, isEmpty);
    });
    test('hard 3 times: hold', () {
      final s = pl.learn(input(sets: run(Difficulty.hard, 3)));
      expect(s.hold, {Exercise.bench});
      expect(pl.learn(input(sets: run(Difficulty.failed, 3))).hold, {Exercise.bench});
    });
    test('only 2 easy sessions: nothing', () {
      final s = pl.learn(input(sets: run(Difficulty.easy, 2)));
      expect(s.heavier, isEmpty);
    });
    test('a good session in the run breaks it', () {
      final sets = [
        ...sessionOn(DateTime(2026, 12, 2, 18), e: Exercise.bench, d: Difficulty.easy),
        ...sessionOn(DateTime(2026, 12, 4, 18), e: Exercise.bench, d: Difficulty.good),
        ...sessionOn(DateTime(2026, 12, 6, 18), e: Exercise.bench, d: Difficulty.easy),
        ...sessionOn(DateTime(2026, 12, 8, 18)),
        ...sessionOn(DateTime(2026, 12, 10, 18)),
      ];
      expect(pl.learn(input(sets: sets)).heavier, isEmpty);
    });
  });

  group('rule e: lagging muscle', () {
    // Weeks of 30 Nov and 7 Dec: two sessions each, legs only.
    List<SetRecord> weeks({int perWeek = 3}) => [
      for (final w in [DateTime(2026, 11, 30), DateTime(2026, 12, 7)])
        for (var k = 0; k < perWeek; k++)
          ...sessionOn(DateTime(w.year, w.month, w.day + 2 * k, 18), e: Exercise.squat, n: 6),
    ];
    test('under 60% of target in 2 weeks in a row: boosted', () {
      final s = pl.learn(input(sets: weeks()));
      expect(s.boosted, contains(MuscleGroup7.chest));
      expect(s.boosted, isNot(contains(MuscleGroup7.legs))); // 12 of 12
      expect(s.notes.any((n) => n.contains('Chest')), isTrue);
    });
    test('a quiet week (under 2 sessions) is rest, not a lag', () {
      final quiet = [
        ...sessionOn(DateTime(2026, 11, 30, 18), n: 6),
        ...sessionOn(DateTime(2026, 12, 7, 18), n: 6),
        for (final d in [11, 12, 13]) ...sessionOn(DateTime(2026, 12, d, 8), n: 6),
        ...sessionOn(DateTime(2026, 12, 14, 8), n: 6),
      ];
      final s = pl.learn(input(sets: quiet));
      expect(s.boosted, isEmpty);
    });
    test('only one weak week: nothing', () {
      final sets = [
        ...sessionOn(DateTime(2026, 11, 30, 18), e: Exercise.bench, n: 12),
        ...sessionOn(DateTime(2026, 12, 2, 18), e: Exercise.bench, n: 12),
        ...sessionOn(DateTime(2026, 12, 7, 18), n: 6),
        ...sessionOn(DateTime(2026, 12, 9, 18), n: 6),
        ...sessionOn(DateTime(2026, 12, 11, 18), n: 6),
      ];
      expect(pl.learn(input(sets: sets)).boosted, isNot(contains(MuscleGroup7.chest)));
    });
    test('the planner puts a boosted group first when the cap is tight', () {
      final i = input(sets: weeks(), cap: 15, days: 1, today: DateTime(2026, 12, 14, 8));
      final plan = pl.planWeek(i);
      expect(plan.days.single.items.first.primary, isNot(MuscleGroup7.legs));
    });
  });

  test('notes are calm', () {
    final sets = [
      for (final d in [1, 3, 5, 8, 10]) ...sessionOn(DateTime(2026, 12, d, 18), e: Exercise.bench, d: Difficulty.hard),
    ];
    final s = pl.learn(input(sets: sets));
    expect(s.notes, isNotEmpty);
    for (final n in s.notes) {
      for (final w in pl.bannedWords) {
        expect(n.toLowerCase(), isNot(contains(w)));
      }
    }
  });
}
