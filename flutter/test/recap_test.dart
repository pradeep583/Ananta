import 'package:ananta/domain/difficulty.dart';
import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/recap.dart';
import 'package:ananta/domain/training.dart';
import 'package:flutter_test/flutter_test.dart';

var _id = 0;
SetRecord s(String day, {Difficulty? d, bool warm = false}) => SetRecord(
  id: ++_id,
  exercise: Exercise.bench,
  day: day,
  at: DateTime.parse(day),
  kg: 40,
  reps: 8,
  difficulty: d,
  warmUp: warm,
);

void main() {
  const today = '2026-12-15';

  test('no sets gives null', () {
    expect(lastRecap(const [], before: today), isNull);
  });

  test('unrated sets only', () {
    final r = lastRecap([s('2026-12-13'), s('2026-12-13')], before: today)!;
    expect(r.day, '2026-12-13');
    expect(r.sets, 2);
    expect(r.unrated, 2);
    expect(r.counts.values.every((v) => v == 0), isTrue);
    expect(r.title, isNull);
    expect(r.minutes, isNull);
  });

  test('mixed counts', () {
    final r = lastRecap([
      s('2026-12-13', d: Difficulty.easy),
      s('2026-12-13', d: Difficulty.good),
      s('2026-12-13', d: Difficulty.good),
      s('2026-12-13', d: Difficulty.hard),
      s('2026-12-13'),
    ], before: today)!;
    expect(r.sets, 5);
    expect(r.counts[Difficulty.easy], 1);
    expect(r.counts[Difficulty.good], 2);
    expect(r.counts[Difficulty.hard], 1);
    expect(r.counts[Difficulty.failed], 0);
    expect(r.unrated, 1);
  });

  test('ignores warm-ups', () {
    expect(lastRecap([s('2026-12-13', warm: true)], before: today), isNull);
    final r = lastRecap([s('2026-12-13', warm: true), s('2026-12-12')], before: today)!;
    expect(r.day, '2026-12-12');
    expect(r.sets, 1);
  });

  test('picks the latest day', () {
    final r = lastRecap([s('2026-12-10'), s('2026-12-13'), s('2026-12-11')], before: today)!;
    expect(r.day, '2026-12-13');
  });

  test('ignores today and later', () {
    expect(lastRecap([s(today), s('2026-12-16')], before: today), isNull);
    expect(lastRecap([s(today), s('2026-12-14')], before: today)!.day, '2026-12-14');
  });

  test('title and minutes come from the matching finished session', () {
    final r = lastRecap(
      [s('2026-12-13')],
      before: today,
      sessions: [
        (
          day: '2026-12-12',
          title: 'Other',
          startedAt: DateTime(2026, 12, 12, 9),
          finishedAt: DateTime(2026, 12, 12, 10),
        ),
        (
          day: '2026-12-13',
          title: 'Push day',
          startedAt: DateTime(2026, 12, 13, 9),
          finishedAt: DateTime(2026, 12, 13, 9, 47),
        ),
      ],
    )!;
    expect(r.title, 'Push day');
    expect(r.minutes, 47);
  });
}
