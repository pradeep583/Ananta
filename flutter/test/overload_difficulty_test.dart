import 'dart:math';

import 'package:akhada/domain/difficulty.dart';
import 'package:akhada/domain/exercises.dart';
import 'package:akhada/domain/overload.dart';
import 'package:akhada/domain/training.dart';
import 'package:flutter_test/flutter_test.dart';

var _id = 0;
SetRecord set({
  double kg = 40,
  int reps = 8,
  Difficulty? d,
  Exercise e = Exercise.bench,
  String day = '2026-12-01',
  bool warm = false,
}) => SetRecord(
  warmUp: warm,
  id: ++_id,
  exercise: e,
  day: day,
  at: DateTime.parse(day).add(Duration(seconds: _id)),
  kg: kg,
  reps: reps,
  difficulty: d,
);

void main() {
  const range = (8, 12);
  Target? next(List<SetRecord> last, [Exercise e = Exercise.bench]) => nextTargetFor(last, e, range: range);

  test('nothing before means no target', () => expect(next(const []), isNull));

  test('two Hard in a row hold the weight and the reps', () {
    final t = next([set(reps: 12), set(reps: 12, d: Difficulty.hard), set(reps: 11, d: Difficulty.hard)])!;
    expect((t.kg, t.reps, t.raised), (40, 11, false));
  });

  test('two Hard at the top of the range still never add load', () {
    final t = next([set(reps: 12, d: Difficulty.hard), set(reps: 12, d: Difficulty.hard)])!;
    expect((t.kg, t.reps, t.raised), (40, 12, false));
  });

  test('one Hard does not hold: the normal rule applies', () {
    final last = [set(reps: 12), set(reps: 12, d: Difficulty.hard)];
    final t = next(last)!;
    expect(t.raised, isTrue);
    expect((t.kg, t.reps), (nextTarget(last, Exercise.bench, range: range)!.kg, 8));
  });

  test('a Failed set repeats the weight with the fewest reps, not below the range', () {
    var t = next([set(reps: 10), set(reps: 5, d: Difficulty.failed)])!;
    expect((t.kg, t.reps, t.raised), (40, 8, false));
    t = next([set(reps: 11), set(reps: 9, d: Difficulty.failed)])!;
    expect((t.kg, t.reps), (40, 9));
  });

  test('warm-ups are ignored, even rated Easy at a light weight', () {
    final t = next([
      set(kg: 20, reps: 12, d: Difficulty.easy, warm: true),
      set(kg: 40, reps: 10),
      set(kg: 40, reps: 10),
    ])!;
    expect((t.kg, t.raised), (40, false));
    expect(next([set(kg: 20, reps: 12, d: Difficulty.easy, warm: true)]), isNull);
  });

  test('Failed beats every set at the top', () {
    final t = next([set(reps: 12), set(reps: 12), set(reps: 12, d: Difficulty.failed)])!;
    expect((t.kg, t.raised), (40, false));
  });

  test('Easy at the top of the range adds a step, even with one set at that weight', () {
    final t = next([set(kg: 35, reps: 12, d: Difficulty.easy), set(kg: 40, reps: 12, d: Difficulty.easy)])!;
    expect((t.kg, t.reps, t.raised), (42.5, 8, true));
  });

  test('Easy but below the top of the range does not add a step', () {
    final t = next([set(reps: 10, d: Difficulty.easy), set(reps: 10, d: Difficulty.easy)])!;
    expect((t.kg, t.reps, t.raised), (40, 11, false));
  });

  test('unrated sets behave exactly as before', () {
    final random = Random(1);
    for (var i = 0; i < 100; i++) {
      final last = [
        for (var j = 0; j < 1 + random.nextInt(4); j++)
          set(kg: 20.0 + 5 * random.nextInt(3), reps: 5 + random.nextInt(9)),
      ];
      final a = nextTarget(last, Exercise.bench, range: range)!, b = next(last)!;
      expect((b.kg, b.reps, b.raised), (a.kg, a.reps, a.raised));
    }
  });

  test('timed exercises are unchanged', () {
    final last = [
      SetRecord(
        id: ++_id,
        exercise: Exercise.plank,
        day: '2026-12-01',
        at: DateTime(2026, 12),
        seconds: 40,
        difficulty: Difficulty.failed,
      ),
    ];
    final a = nextTarget(last, Exercise.plank, range: (30, 60))!,
        b = nextTargetFor(last, Exercise.plank, range: (30, 60))!;
    expect((b.seconds, b.kg), (a.seconds, a.kg));
  });

  test('the target weight is never below the last top weight (200 random histories)', () {
    final random = Random(42);
    for (var i = 0; i < 200; i++) {
      final last = [
        for (var j = 0; j < 1 + random.nextInt(5); j++)
          set(
            kg: 10.0 + 2.5 * random.nextInt(12),
            reps: 1 + random.nextInt(15),
            d: random.nextInt(5) == 4 ? null : Difficulty.values[random.nextInt(4)],
          ),
      ];
      final top = last.map((s) => s.kg!).reduce(max);
      expect(next(last)!.kg, greaterThanOrEqualTo(top), reason: '$last');
    }
  });
}
