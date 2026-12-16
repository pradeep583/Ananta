import 'package:akhada/domain/difficulty.dart';
import 'package:akhada/domain/exercises.dart';
import 'package:akhada/domain/growth.dart';
import 'package:akhada/domain/muscle_groups.dart';
import 'package:akhada/domain/recap.dart';
import 'package:akhada/domain/training.dart';
import 'package:flutter_test/flutter_test.dart';

var _id = 0;
SetRecord s(Exercise e, String day, {double kg = 40, int reps = 8, Difficulty? d, bool warm = false, int hour = 9}) {
  final t = DateTime.parse(day);
  return SetRecord(
    id: ++_id,
    exercise: e,
    day: day,
    at: DateTime(t.year, t.month, t.day, hour),
    kg: kg,
    reps: reps,
    difficulty: d,
    warmUp: warm,
  );
}

void main() {
  final now = DateTime(2026, 12, 15); // a Tuesday

  test('empty input for every function', () {
    expect(muscleGrowth(const [], GrowthRange.all, now: now), hasLength(7));
    for (final g in muscleGrowth(const [], GrowthRange.weeks4, now: now)) {
      expect(g.before, isNull);
      expect(g.after, isNull);
      expect(g.hardSets, 0);
      expect(g.volumeKg, 0);
    }
    expect(liftSeries(const [], Exercise.bench, GrowthRange.all, now: now), isEmpty);
    expect(trainedExercises(const []), isEmpty);
    expect(personalBests(const []), isEmpty);
    expect(hardnessByWeek(const [], GrowthRange.all, now: now), isEmpty);
    expect(calendarEntries(const [], const []), isEmpty);
  });

  test('muscleGrowth has all 7 groups in fixed order', () {
    expect(muscleGrowth(const [], GrowthRange.all, now: now).map((g) => g.group), MuscleGroup7.values);
  });

  test('windows are 28 days, 84 days and all', () {
    expect(GrowthRange.weeks4.window, const Duration(days: 28));
    expect(GrowthRange.weeks12.window, const Duration(days: 84));
    expect(GrowthRange.all.window, isNull);
    final sets = [s(Exercise.bench, '2026-12-10'), s(Exercise.bench, '2026-10-20'), s(Exercise.bench, '2026-01-05')];
    int n(GrowthRange r) => liftSeries(sets, Exercise.bench, r, now: now).length;
    expect(n(GrowthRange.weeks4), 1);
    expect(n(GrowthRange.weeks12), 2);
    expect(n(GrowthRange.all), 3);
  });

  test('before/after is null when one half has no data, set otherwise', () {
    Iterable<SetRecord> only(String day) => [s(Exercise.bench, day)];
    final one = muscleGrowth(only('2026-12-14'), GrowthRange.weeks4, now: now).first;
    expect(one.group, MuscleGroup7.chest);
    expect(one.before, isNull);
    expect(one.after, isNull);
    final two = muscleGrowth(
      [s(Exercise.bench, '2026-11-20', kg: 40), s(Exercise.bench, '2026-12-14', kg: 50)],
      GrowthRange.weeks4,
      now: now,
    ).first;
    expect(two.before, isNotNull);
    expect(two.after! > two.before!, isTrue);
  });

  test('hard sets exclude Easy and warm-ups; weekly averages', () {
    final sets = [
      s(Exercise.bench, '2026-12-14', d: Difficulty.easy),
      s(Exercise.bench, '2026-12-14', d: Difficulty.hard),
      s(Exercise.bench, '2026-12-14'), // unrated counts
      s(Exercise.bench, '2026-12-14', warm: true),
      s(Exercise.bench, '2026-12-14', d: Difficulty.good),
      s(Exercise.bench, '2026-12-14', d: Difficulty.failed),
    ];
    final chest = muscleGrowth(sets, GrowthRange.weeks4, now: now).first;
    expect(chest.hardSets, closeTo(4 / 4, 1e-9)); // 4 hard sets over 4 weeks
    expect(chest.volumeKg, closeTo(5 * 40 * 8 / 4, 1e-9)); // warm-up excluded
  });

  test('time of day buckets', () {
    String at(int h, int m) => calendarEntries([
          (day: '2026-12-14', title: null, startedAt: DateTime(2026, 12, 14, h, m), finishedAt: null),
        ], const []).single.timeOfDay;
    expect(at(4, 59), 'Night');
    expect(at(5, 0), 'Morning');
    expect(at(11, 59), 'Morning');
    expect(at(12, 0), 'Afternoon');
    expect(at(16, 59), 'Afternoon');
    expect(at(17, 0), 'Evening');
    expect(at(20, 59), 'Evening');
    expect(at(21, 0), 'Night');
  });

  test('calendar: minutes, null when unfinished, working sets, newest first', () {
    final SessionInfo a = (
      day: '2026-12-10',
      title: 'Push',
      startedAt: DateTime(2026, 12, 10, 18),
      finishedAt: DateTime(2026, 12, 10, 18, 52),
    );
    final SessionInfo b = (day: '2026-12-14', title: null, startedAt: DateTime(2026, 12, 14, 7), finishedAt: null);
    final out = calendarEntries([a, b], [
      s(Exercise.bench, '2026-12-10'),
      s(Exercise.bench, '2026-12-10'),
      s(Exercise.bench, '2026-12-10', warm: true),
    ]);
    expect(out.map((e) => e.day), ['2026-12-14', '2026-12-10']);
    expect(out[0].minutes, isNull);
    expect(out[0].sets, 0);
    expect(out[1].minutes, 52);
    expect(out[1].sets, 2);
    expect(out[1].title, 'Push');
  });

  test('personal best picks best e1RM, ignores warm-ups and sets over 10 reps', () {
    final sets = [
      s(Exercise.bench, '2026-12-01', kg: 60, reps: 5), // 70
      s(Exercise.bench, '2026-12-08', kg: 70, reps: 5), // 81.67
      s(Exercise.bench, '2026-12-09', kg: 100, reps: 3, warm: true),
      s(Exercise.bench, '2026-12-10', kg: 80, reps: 15),
      s(Exercise.squat, '2026-12-12', kg: 100, reps: 1),
      s(Exercise.row, '2026-12-13', kg: 50, reps: 20), // no valid e1RM
    ];
    final pbs = personalBests(sets);
    expect(pbs.map((p) => p.exercise), [Exercise.squat, Exercise.bench]);
    expect(pbs[1].day, '2026-12-08');
    expect(pbs[1].kg, 70);
    expect(pbs[1].reps, 5);
    expect(pbs[1].e1rm, closeTo(70 * (1 + 5 / 30), 1e-9));
  });

  test('trainedExercises: most recent first, warm-ups ignored', () {
    final sets = [
      s(Exercise.bench, '2026-12-01'),
      s(Exercise.squat, '2026-12-05'),
      s(Exercise.row, '2026-12-09', warm: true),
      s(Exercise.bench, '2026-12-10'),
    ];
    expect(trainedExercises(sets), [Exercise.bench, Exercise.squat]);
  });

  test('liftSeries: oldest first, one point a day, best e1RM, 1 to 10 reps only', () {
    final sets = [
      s(Exercise.bench, '2026-12-12', kg: 60, reps: 5),
      s(Exercise.bench, '2026-12-05', kg: 50, reps: 5),
      s(Exercise.bench, '2026-12-05', kg: 55, reps: 3),
      s(Exercise.bench, '2026-12-05', kg: 90, reps: 12),
      s(Exercise.bench, '2026-12-05', kg: 90, reps: 1, warm: true),
      s(Exercise.squat, '2026-12-06'),
    ];
    final out = liftSeries(sets, Exercise.bench, GrowthRange.weeks4, now: now);
    expect(out.map((p) => p.day), ['2026-12-05', '2026-12-12']);
    expect(out[0].topKg, 55);
    expect(out[0].reps, 3);
    expect(out[0].e1rm, closeTo(55 * (1 + 3 / 30), 1e-9));
  });

  test('hardnessByWeek groups by Monday week start, oldest first', () {
    final sets = [
      s(Exercise.bench, '2026-12-14', d: Difficulty.hard), // Mon 14
      s(Exercise.bench, '2026-12-15'),
      s(Exercise.bench, '2026-12-08', d: Difficulty.easy), // Tue, week of 7th
      s(Exercise.bench, '2026-12-07', d: Difficulty.easy),
      s(Exercise.bench, '2026-11-30', warm: true), // week with only a warm-up: absent
    ];
    final out = hardnessByWeek(sets, GrowthRange.weeks4, now: now);
    expect(out.map((w) => w.weekStart), ['2026-12-07', '2026-12-14']);
    expect(out[0].counts[Difficulty.easy], 2);
    expect(out[0].unrated, 0);
    expect(out[1].counts[Difficulty.hard], 1);
    expect(out[1].unrated, 1);
  });

  test('summary never says gain for a fall', () {
    const rise = MuscleGrowth(group: MuscleGroup7.back, before: 52, after: 62, hardSets: 9, volumeKg: 0);
    expect(strengthSummary(rise), 'Back: strength index 52 to 62 kg, 9 hard sets a week.');
    const fall = MuscleGrowth(group: MuscleGroup7.back, before: 62, after: 52, hardSets: 1, volumeKg: 0);
    final t = strengthSummary(fall);
    expect(t.toLowerCase(), isNot(contains('gain')));
    expect(t, contains('lighter period'));
    expect(t, contains('1 hard set a week'));
    const none = MuscleGrowth(group: MuscleGroup7.legs, before: null, after: null, hardSets: 0, volumeKg: 0);
    expect(strengthSummary(none), contains('no data yet'));
  });
}
