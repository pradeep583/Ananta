import 'package:ananta/domain/difficulty.dart';
import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/overload.dart';
import 'package:ananta/domain/session.dart';
import 'package:ananta/domain/training.dart';
import 'package:flutter_test/flutter_test.dart';

var _id = 0;
SetRecord on(String day, {Exercise e = Exercise.bench, double? kg = 40, int? reps = 8, int? seconds}) => SetRecord(
  id: ++_id,
  exercise: e,
  day: day,
  at: DateTime.parse(day).add(Duration(seconds: _id)),
  kg: kg,
  reps: reps,
  seconds: seconds,
);

void main() {
  heavierRecentlyTests();
  group('next target', () {
    const range = (8, 12);
    Target? next(List<SetRecord> last, [Exercise e = Exercise.bench]) => nextTarget(last, e, range: range);

    test('nothing before means no target', () => expect(next(const []), isNull));

    test('every set at the top adds one step and restarts the reps', () {
      final t = next([on('2026-12-01', reps: 12), on('2026-12-01', reps: 12), on('2026-12-01', reps: 13)])!;
      expect((t.kg, t.reps, t.raised), (42.5, 8, true));
    });

    test('short of the top keeps the weight and asks one more rep', () {
      final t = next([on('2026-12-01', reps: 12), on('2026-12-01', reps: 9)])!;
      expect((t.kg, t.reps, t.raised), (40, 10, false));
    });

    test('one good set is not enough, and a bad day never lowers the weight', () {
      expect(next([on('2026-12-01', reps: 12)])!.kg, 40);
      final bad = next([on('2026-12-01', reps: 4), on('2026-12-01', reps: 3)])!;
      expect((bad.kg, bad.reps), (40, 4));
    });

    test('only the sets at the top weight decide', () {
      final sets = [on('2026-12-01', kg: 30, reps: 5), on('2026-12-01', reps: 12), on('2026-12-01', reps: 12)];
      expect(next(sets)!.kg, 42.5);
    });

    test('leg press steps by 5; pull-ups add weight after the reps; lunges do not', () {
      List<SetRecord> two(Exercise e, double kg) => [
        on('2026-12-01', e: e, kg: kg, reps: 12),
        on('2026-12-01', e: e, kg: kg, reps: 12),
      ];
      expect(next(two(Exercise.legPress, 80), Exercise.legPress)!.kg, 85);
      expect(next(two(Exercise.pullUp, 0), Exercise.pullUp)!.kg, 2.5);
      expect(next(two(Exercise.lunge, 0), Exercise.lunge)!.kg, 0);
    });

    test('holds grow five seconds up to the top of the range', () {
      Target hold(int s) => nextTarget(
        [on('2026-12-01', e: Exercise.plank, kg: null, reps: null, seconds: s)],
        Exercise.plank,
        range: (30, 45),
      )!;
      expect(hold(30).seconds, 35);
      expect(hold(43).seconds, 45);
      expect(hold(60).seconds, 60);
    });
  });

  test('estimated max only for one to ten reps', () {
    expect(estimatedMax(on('2026-12-01', kg: 100, reps: 1)), 100);
    expect(estimatedMax(on('2026-12-01', kg: 90, reps: 10)), 120);
    expect(estimatedMax(on('2026-12-01', reps: 11)), isNull);
    expect(estimatedMax(on('2026-12-01', kg: 0, reps: 5)), isNull);
  });

  test('a best needs an earlier day to beat, and is announced once', () {
    final first = on('2026-12-01');
    expect(isBest(first, [first]), isFalse);
    final heavier = on('2026-12-08', kg: 42.5, reps: 5);
    final same = on('2026-12-08', kg: 42.5, reps: 5);
    final more = on('2026-12-08', kg: 42.5, reps: 6);
    final all = [first, heavier, same, more];
    expect(isBest(heavier, all), isTrue);
    // The stored copy carries an earlier time than the one the screen judges.
    final judged = SetRecord(
      id: heavier.id,
      exercise: heavier.exercise,
      day: heavier.day,
      at: heavier.at.add(const Duration(seconds: 5)),
      kg: heavier.kg,
      reps: heavier.reps,
    );
    expect(isBest(judged, all), isTrue);
    expect(isBest(same, all), isFalse);
    expect(isBest(more, all), isTrue);
    expect(isBest(on('2026-12-09', kg: 30, reps: 20), all), isFalse, reason: 'a lighter weight never done before');
  });

  test('volume counts main muscles whole and helping ones half, this week only', () {
    final sets = [on('2026-12-14'), on('2026-12-15'), on('2026-12-06')];
    final volume = weeklyVolume(sets, DateTime(2026, 12, 16));
    expect(volume[Muscle.chest], 2);
    expect(volume[Muscle.triceps], 1);
    expect(volume[Muscle.lats], isNull);
    expect([heatStep(0), heatStep(0.5), heatStep(5), heatStep(10)], [0, 1, 2, 3]);
  });

  test('held steady: six sessions with no rise in the last four', () {
    List<SetRecord> weeks(List<double> kg) => [for (final (i, k) in kg.indexed) on('2026-11-${10 + i}', kg: k)];
    expect(hasHeldSteady(weeks([40, 40, 40, 40, 40]), Exercise.bench), isFalse);
    expect(hasHeldSteady(weeks([40, 42.5, 42.5, 40, 42.5, 42.5]), Exercise.bench), isTrue);
    expect(hasHeldSteady(weeks([40, 42.5, 42.5, 40, 42.5, 45]), Exercise.bench), isFalse);
  });

  test('gain is said only when the weight went up over a week or more', () {
    expect(gain([on('2026-11-01'), on('2026-12-13', kg: 45)], Exercise.bench), (5.0, 6));
    expect(gain([on('2026-11-01'), on('2026-12-13', kg: 35)], Exercise.bench), isNull);
    expect(gain([on('2026-12-10'), on('2026-12-13', kg: 45)], Exercise.bench), isNull);
    expect(gain([on('2026-12-13')], Exercise.bench), isNull);
  });

  test('plates for one side', () {
    void side(double total, List<double> plates, double short) {
      final (got, left) = platesFor(total, 20);
      expect(got, plates, reason: '$total');
      expect(left, closeTo(short, 1e-9), reason: '$total');
    }

    side(60, [20], 0);
    side(102.5, [25, 15, 1.25], 0);
    side(20, [], 0);
    side(61, [20], 0.5);
  });

  group('workout', () {
    final workout = Workout(
      day: '2026-12-14',
      startedAt: DateTime(2026, 12, 14, 18),
      title: 'Push day',
      items: const [SessionItem(Exercise.bench, 3), SessionItem(Exercise.press, 3)],
    );

    test('planned against done, with extras apart and skips out of the plan', () {
      final sets = [for (var i = 0; i < 4; i++) on('2026-12-14')];
      expect(workout.progress(sets), (planned: 6, done: 3, extra: 1));
      expect(workout.nextIndex(sets), 1);
      final skipped = workout.replace(1, const SessionItem(Exercise.press, 3, skipped: true));
      expect(skipped.progress(sets), (planned: 3, done: 3, extra: 1));
      expect(skipped.nextIndex(sets), isNull);
    });

    test('reorder, and read back what was saved', () {
      final moved = workout.move(1, -1).copyWith(restEnds: DateTime(2026, 12, 14, 18, 2));
      final back = Workout.decode(moved.encode())!;
      expect(back.items.map((i) => i.exercise), [Exercise.press, Exercise.bench]);
      expect(back.restEnds, moved.restEnds);
      expect(back.day, '2026-12-14');
      expect(workout.move(0, -1).items.first.exercise, Exercise.bench);
      expect(Workout.decode('not a workout'), isNull);
    });
  });
}

void heavierRecentlyTests() {
  group('heavierRecently', () {
    SetRecord s(int id, String day, double kg, {bool warm = false, Difficulty? d}) => SetRecord(
      id: id,
      exercise: Exercise.bench,
      day: day,
      at: DateTime.parse(day),
      kg: kg,
      reps: 8,
      difficulty: d,
      warmUp: warm,
    );
    test('offers the heavier weight after a lighter week', () {
      final all = [s(1, '2026-11-20', 30), s(2, '2026-12-08', 22.5)];
      expect(heavierRecently(all, Exercise.bench, today: '2026-12-14', aimKg: 22.5, step: 2.5), 30);
    });
    test('nothing when the aim is already as heavy', () {
      final all = [s(1, '2026-11-20', 30), s(2, '2026-12-08', 30)];
      expect(heavierRecently(all, Exercise.bench, today: '2026-12-14', aimKg: 30, step: 2.5), isNull);
    });
    test('ignores warm-ups, Failed sets and anything older than 8 weeks', () {
      final all = [
        s(1, '2026-12-01', 60, warm: true),
        s(2, '2026-12-02', 50, d: Difficulty.failed),
        s(3, '2026-09-01', 40),
        s(4, '2026-12-08', 22.5),
      ];
      expect(heavierRecently(all, Exercise.bench, today: '2026-12-14', aimKg: 22.5, step: 2.5), isNull);
    });
    test('needs at least one step more, and never looks at today', () {
      final all = [s(1, '2026-12-08', 23), s(2, '2026-12-14', 80)];
      expect(heavierRecently(all, Exercise.bench, today: '2026-12-14', aimKg: 22.5, step: 2.5), isNull);
    });
  });
}
