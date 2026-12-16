import 'package:akhada/data/app_data.dart';
import 'package:akhada/data/database.dart';
import 'package:akhada/design/body_map.dart';
import 'package:akhada/design/design.dart';
import 'package:akhada/domain/difficulty.dart';
import 'package:akhada/domain/exercises.dart';
import 'package:akhada/domain/muscle_groups.dart';
import 'package:akhada/domain/session.dart';
import 'package:akhada/screens/summary_screen.dart';
import 'package:akhada/tokens.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child, {bool still = false}) => MediaQuery(
  data: MediaQueryData(size: const Size(360, 740), disableAnimations: still),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: StyleScope(
      style: AppStyle.chalk,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 360, child: child),
      ),
    ),
  ),
);

Finder get painted => find.descendant(of: find.byType(AkLoader), matching: find.byType(CustomPaint));

void main() {
  test('every new micro motion is 300 ms or less; only the loader loops longer', () {
    // v21 (owner): the bar / XP fill is 400 ms, the one micro motion above 300 ms.
    expect(barFillTime, const Duration(milliseconds: 400));
    for (final d in [mapFillTime, pickTime, tickDrawTime, countUpTime, arriveTime, arriveStagger]) {
      expect(d <= const Duration(milliseconds: 300), isTrue, reason: '$d');
    }
    expect(loaderLoop, const Duration(milliseconds: 1200));
    expect(loaderDelay, const Duration(milliseconds: 200));
  });

  testWidgets('loader is absent before 200 ms, present after, and nothing runs after dispose', (tester) async {
    await tester.pumpWidget(host(const AkLoader()));
    expect(painted, findsNothing);
    await tester.pump(const Duration(milliseconds: 150));
    expect(painted, findsNothing);
    await tester.pump(const Duration(milliseconds: 60));
    expect(painted, findsOneWidget);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(SchedulerBinding.instance.transientCallbackCount, greaterThan(0));
    await tester.pumpWidget(const SizedBox());
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });

  testWidgets('loader unmounted before 200 ms leaves no timer or ticker', (tester) async {
    await tester.pumpWidget(host(const AkLoader()));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(const SizedBox());
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });

  testWidgets('reduced motion: loader is still, with no loop', (tester) async {
    await tester.pumpWidget(host(const AkLoader(), still: true));
    await tester.pump(const Duration(milliseconds: 250));
    expect(painted, findsOneWidget);
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });

  testWidgets('bar reaches its value after 400 ms, and is at once with reduced motion', (tester) async {
    double fraction() {
      final t = tester.widget<Transform>(find.descendant(of: find.byType(AkBar), matching: find.byType(Transform)));
      return t.transform.storage[0];
    }

    await tester.pumpWidget(host(const AkBar(value: 0.6)));
    expect(fraction(), 0);
    await tester.pump(const Duration(milliseconds: 200));
    expect(fraction(), allOf(greaterThan(0), lessThan(0.6)));
    await tester.pump(const Duration(milliseconds: 210));
    expect(fraction(), closeTo(0.6, 1e-9));
    await tester.pumpWidget(host(const AkBar(value: 0.9)));
    await tester.pump(const Duration(milliseconds: 410));
    expect(fraction(), closeTo(0.9, 1e-9));
    await tester.pumpWidget(host(const AkBar(value: 0.3), still: true));
    expect(fraction(), closeTo(0.3, 1e-9));
  });

  testWidgets('count-up ends on the exact value; reduced motion shows it at once', (tester) async {
    Widget count(int v, {bool still = false}) => host(
      CountUp(value: v, builder: (_, n) => Text('n=$n')),
      still: still,
    );
    await tester.pumpWidget(count(137));
    expect(find.text('n=0'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 150));
    final mid = int.parse(tester.widget<Text>(find.textContaining('n=')).data!.substring(2));
    expect(mid, inInclusiveRange(1, 136));
    await tester.pump(const Duration(milliseconds: 160));
    expect(find.text('n=137'), findsOneWidget);
    await tester.pumpWidget(count(42, still: true));
    expect(find.text('n=42'), findsOneWidget);
  });

  testWidgets('arrive plays once per id and never replays', (tester) async {
    Arrive.reset();
    Widget page() => host(const Arrive(id: 't', order: 2, child: Text('hi')));
    double opacity() => tester.widget<FadeTransition>(find.byType(FadeTransition).first).opacity.value;
    await tester.pumpWidget(page());
    expect(opacity(), 0);
    await tester.pump(const Duration(milliseconds: 400));
    expect(opacity(), 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(page());
    expect(opacity(), 1);
    Arrive.reset();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(const Arrive(id: 't', child: Text('hi')), still: true));
    expect(opacity(), 1);
  });

  testWidgets('body map fill eases between steps in 260 ms and leaves no ticker', (tester) async {
    Widget map(int step) => host(BodyMap(steps: {MuscleGroup7.values.first: step}, onTap: (_) {}));
    await tester.pumpWidget(map(1));
    await tester.pump(const Duration(milliseconds: 270));
    await tester.pumpWidget(map(3));
    await tester.pump(const Duration(milliseconds: 130));
    expect(SchedulerBinding.instance.transientCallbackCount, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 140));
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
    expect(shownStep(1, 3, 0.5), 2);
  });

  testWidgets('difficulty pick: chosen cell springs from 0.94 to 1.0 within 320 ms, no overshoot', (tester) async {
    Widget row(Difficulty? d) => host(DifficultyRow(selected: d, onSelect: (_) {}));
    await tester.pumpWidget(row(null));
    await tester.pumpWidget(row(Difficulty.good));
    await tester.pump(const Duration(milliseconds: 1));
    final scale = find.descendant(of: find.byType(DifficultyRow), matching: find.byType(Transform));
    expect(tester.widgetList<Transform>(scale).any((t) => t.transform.storage[0] < 0.96), isTrue);
    for (var ms = 0; ms < 320; ms += 20) {
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.widgetList<Transform>(scale).every((t) => t.transform.storage[0] <= 1.001), isTrue);
    }
    expect(tester.widgetList<Transform>(scale).every((t) => t.transform.storage[0] > 0.99), isTrue);
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.widgetList<Transform>(scale).every((t) => t.transform.storage[0] > 0.999), isTrue);
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });

  testWidgets('set tick draws in only when a set is saved', (tester) async {
    Widget tile(bool done) => host(SetTile(number: 1, kg: 40, reps: 8, done: done, onTick: () {}));
    await tester.pumpWidget(tile(true));
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
    await tester.pumpWidget(tile(false));
    await tester.pumpWidget(tile(true));
    await tester.pump(const Duration(milliseconds: 100));
    expect(SchedulerBinding.instance.transientCallbackCount, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 110));
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });

  testWidgets('summary counts up minutes, sets and XP over 300 ms', (tester) async {
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    final now = DateTime(2026, 12, 14, 18, 25);
    final data = AppData(db, clock: () => now);
    addTearDown(() async {
      data.dispose();
      await db.close();
    });
    for (var i = 0; i < 4; i++) {
      await data.addSet(Exercise.bench, kg: 40, reps: 8);
    }
    final workout = Workout(
      day: '2026-12-14',
      startedAt: DateTime(2026, 12, 14, 18, 0),
      title: 'Push',
      items: const [],
    );
    final id = await tester.runAsync(() => data.finishWorkout(workout));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pumpWidget(
      host(SummaryScreen(data: data, workout: workout, session: id!, xpBefore: 0, levelBefore: 1)),
    );
    expect(find.text('Push'), findsOneWidget);
    expect(find.text('+0 XP'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 320));
    expect(find.text('25'), findsOneWidget, reason: 'minutes');
    expect(find.text('4'), findsOneWidget, reason: 'sets');
    expect(find.text('+140 XP'), findsOneWidget);
  });
}
