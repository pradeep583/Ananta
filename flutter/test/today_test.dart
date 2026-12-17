import 'package:ananta/data/app_data.dart';
import 'package:ananta/data/database.dart';
import 'package:ananta/design/design.dart';
import 'package:ananta/domain/planner/planner.dart' as pl;
import 'package:ananta/main.dart';
import 'package:ananta/tokens.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<AppData> boot(WidgetTester tester, {double textScale = 1, bool dark = false, bool rotation = true}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1'));
  if (rotation) db.into(db.prefs).insert(PrefsCompanion.insert(key: 'dayIndex', value: '2026-12-14:0'));
  final data = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
  addTearDown(() async {
    data.dispose();
    await data.db.close();
  });
  await tester.pumpWidget(AnantaApp(data: data, intro: false));
  await settle(tester);
  return data;
}

/// A set on an earlier day, so Today has a recap and the strength panel has something to show.
Future<void> earlier(AppData data, String day, String exercise, String? difficulty, {double kg = 40}) async {
  await data.db
      .into(data.db.loggedSets)
      .insert(
        LoggedSetsCompanion.insert(
          exercise: exercise,
          day: day,
          at: DateTime.parse('${day}T10:00:00'),
          kg: Value(kg),
          reps: const Value(8),
          difficulty: Value(difficulty),
        ),
      );
}

void main() {
  testWidgets('Today shows the plan title and Start, and a short subtitle', (tester) async {
    await boot(tester);
    expect(find.text('Good evening'), findsOneWidget);
    expect(find.text('Monday'), findsOneWidget);
    expect(find.text('Start workout'), findsOneWidget);
    expect(find.textContaining(' exercises, about '), findsOneWidget);
    expect(find.text('Change day'), findsOneWidget);
    expect(find.text('Make today a rest day'), findsNothing, reason: 'it lives in the Change day sheet');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the recap shows how the last session felt', (tester) async {
    final data = await boot(tester);
    for (final d in ['good', 'good', 'hard', 'easy']) {
      await earlier(data, '2026-12-11', 'squat', d);
    }
    await settle(tester);
    expect(find.text('Last time: Training'), findsOneWidget);
    expect(find.text('3 days ago'), findsOneWidget);
    expect(find.text('Good 2'), findsOneWidget);
    expect(find.text('Good 2').evaluate().length, 1);
    expect(find.text('Hard 1'), findsOneWidget);
    expect(find.text('Easy 1'), findsOneWidget);
    expect(find.text('Too heavy 0'), findsNothing);
    expect(find.text('Strength, 4 weeks'), findsOneWidget);
    expect(find.byType(RankBadge), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the first day has no recap and no strength panel', (tester) async {
    await boot(tester);
    expect(find.text('Your first session starts the fills.'), findsOneWidget);
    expect(find.text('Strength, 4 weeks'), findsNothing);
    expect(find.text('Start workout'), findsOneWidget);
  });

  testWidgets('a rest day reads Rest day and offers Train anyway', (tester) async {
    final data = await boot(tester);
    await data.setRest(true);
    await settle(tester);
    expect(find.text('Rest day'), findsOneWidget);
    expect(find.text('Start workout'), findsNothing);
    await tester.tap(find.text('Train anyway'));
    await settle(tester);
    expect(data.restToday, isFalse);
    expect(data.workout, isNotNull);
  });

  testWidgets('with the game off the rank chip and strength panel are hidden', (tester) async {
    final data = await boot(tester);
    await earlier(data, '2026-12-11', 'squat', 'good');
    await settle(tester);
    expect(find.byType(RankBadge), findsOneWidget);
    await data.setGame(false);
    await settle(tester);
    expect(find.byType(RankBadge), findsNothing);
    expect(find.text('Strength, 4 weeks'), findsNothing);
    expect(find.text('Last time: Training'), findsOneWidget, reason: 'recap and plan stay');
    expect(find.text('Start workout'), findsOneWidget);
    await data.setGame(true);
    await data.setCalm(true);
    await settle(tester);
    expect(find.byType(RankBadge), findsNothing);
    expect(find.text('Strength, 4 weeks'), findsNothing);
  });

  testWidgets('Mitti builds, light and dark, at large text', (tester) async {
    final data = await boot(tester, textScale: 2, dark: true);
    await data.setStyle(AppStyle.mitti);
    await earlier(data, '2026-12-11', 'squat', 'hard');
    await settle(tester);
    expect(find.text('Start workout'), findsOneWidget);
    expect(find.text('Hard 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Change day opens a sheet that switches the routine day', (tester) async {
    final data = await boot(tester);
    final before = data.plan!.dayIndex;
    final days = data.routineDays;
    await tester.tap(find.text('Change day'));
    await settle(tester);
    expect(find.text('Choose muscles'), findsOneWidget);
    expect(find.text('See exercises'), findsOneWidget);
    expect(find.text('Add an exercise'), findsOneWidget, reason: 'v25: one tap fewer to add');
    expect(find.text('Make today a rest day'), findsOneWidget);
    final other = (before! + 1) % days.length;
    await tester.tap(find.text(days[other].name).last);
    await settle(tester);
    expect(data.plan!.dayIndex, other);
    expect(find.text('Choose muscles'), findsNothing, reason: 'the sheet closed');
  });

  testWidgets('the Change day sheet can make today a rest day', (tester) async {
    final data = await boot(tester);
    await tester.tap(find.text('Change day'));
    await settle(tester);
    await tester.tap(find.text('Make today a rest day'));
    await settle(tester);
    expect(data.restToday, isTrue);
    expect(find.text('Rest day'), findsOneWidget);
  });

  testWidgets('a bar shows only for a group with progress; an empty bar is not drawn', (tester) async {
    final data = await boot(tester);
    await earlier(data, '2026-12-11', 'squat', 'good');
    await settle(tester);
    final rows = data.muscleLevels.values.toList()
      ..sort((a, b) {
        final byLevel = b.level.compareTo(a.level);
        return byLevel != 0 ? byLevel : (b.setsIntoLevel / b.setsForNext).compareTo(a.setsIntoLevel / a.setsForNext);
      });
    expect(find.textContaining('Lv '), findsNWidgets(3));
    final withProgress = rows.take(3).where((m) => m.setsIntoLevel > 0).length;
    // v21: plus the one XP bar under the greeting (game on, calm off).
    expect(find.byType(AkBar), findsNWidgets(withProgress + 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today offers the week planner\'s day, the same exercises This week starts', (tester) async {
    final data = await boot(tester, rotation: false);
    final plan = data.plan!;
    final first = pl.planWeek(data.plannerInputs()).days.firstWhere((d) => d.items.isNotEmpty);
    expect(plan.date, first.day);
    expect([for (final i in plan.items) i.exercise], [for (final i in first.items) i.exercise]);
    expect(plan.minutes, first.minutes, reason: 'one length figure on Today and This week');
    expect(plan.dayIndex, isNull);
    expect(find.text(plan.title), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('choosing a routine day by hand still gives the routine, not the planner', (tester) async {
    final data = await boot(tester);
    expect(data.plan!.dayIndex, 0);
    expect(data.plan!.date, isNull);
  });

  testWidgets('Today separates This week from recap and avoids a duplicate Resume bar', (tester) async {
    await boot(tester);
    final weekBox = tester.getRect(find.text('This week'));
    final recapBox = tester.getRect(find.text('Your first session starts the fills.'));
    expect(recapBox.top - weekBox.bottom, greaterThan(Space.l));

    await tester.tap(find.text('Start workout'));
    await settle(tester);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);
    expect(find.textContaining('Resume '), findsOneWidget, reason: 'only the Hero Resume button on Today');
    await tester.tap(find.descendant(of: find.byType(AkTabBar), matching: find.bySemanticsLabel('Muscles')));
    await settle(tester);
    expect(find.text('Resume'), findsOneWidget, reason: 'pinned Resume bar shows on other tabs');
  });
}
