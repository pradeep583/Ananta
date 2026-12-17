import 'package:ananta/data/app_data.dart';
import 'package:ananta/data/database.dart';
import 'package:ananta/design/design.dart';
import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/muscle_groups.dart';
import 'package:ananta/domain/session.dart';
import 'package:ananta/main.dart';
import 'package:ananta/screens/today_screen.dart' show tabRequests;
import 'package:ananta/tokens.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppData> open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1'));
  final data = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
  addTearDown(() async {
    data.dispose();
    await data.db.close();
  });
  await tester.pumpWidget(AnantaApp(data: data, intro: false));
  await settle(tester);
  return data;
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('a tab request from Today or Summary switches the tab', (tester) async {
    await open(tester);
    tabRequests.open(2);
    await settle(tester);
    expect(find.text('Growth'), findsWidgets);
    expect(find.text('Strength and training volume'), findsOneWidget);
  });

  testWidgets('four tabs, each shows its screen, Eat is gone, Muscles lists seven groups', (tester) async {
    await open(tester);
    for (final name in ['Today', 'Muscles', 'Growth', 'You']) {
      expect(find.bySemanticsLabel(name), findsWidgets, reason: name);
    }
    expect(find.bySemanticsLabel('Eat'), findsNothing);
    expect(find.bySemanticsLabel('Eat tab'), findsNothing);

    tester.view.physicalSize = const Size(1080, 6000); // the body map pushes the list down
    await tester.tap(find.bySemanticsLabel('Muscles').first);
    await settle(tester);
    expect(find.text('Tap a muscle to open it'), findsOneWidget);
    expect(find.byType(MuscleCard), findsNWidgets(7));
    for (final g in ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps', 'Legs', 'Core']) {
      expect(find.text(g), g == 'Back' ? findsNWidgets(2) : findsOneWidget, reason: g); // Back is also the map switch
    }
    expect(find.descendant(of: find.byType(MuscleCard), matching: find.text('Lv 1')), findsNWidgets(7));

    await tester.tap(find.bySemanticsLabel('Growth').first);
    await settle(tester);
    expect(find.text('Growth'), findsWidgets);
    expect(find.text('Strength and training volume'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('You').first);
    await settle(tester);
    expect(find.byType(AkTabBar), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Today').first);
    await settle(tester);
    expect(find.byType(AkTabBar), findsOneWidget);
  });

  testWidgets('Muscles shows names only when calm', (tester) async {
    final data = await open(tester);
    await data.setCalm(true);
    await tester.tap(find.bySemanticsLabel('Muscles').first);
    await settle(tester);
    expect(find.byType(MuscleCard), findsNothing);
    expect(find.text('Chest'), findsOneWidget);
    expect(find.textContaining('Level'), findsNothing);
  });

  testWidgets('switching style changes Tokens.of accent live', (tester) async {
    final data = await open(tester);
    late Color before;
    late Color after;
    Color read() {
      late Color c;
      c = Tokens.of(tester.element(find.byType(AkTabBar))).accent;
      return c;
    }

    before = read();
    expect(before, Tokens.dark.accent);
    await data.setStyle(AppStyle.mitti);
    await settle(tester);
    after = read();
    expect(after, Tokens.mittiDark.accent);
    expect(after, isNot(before));
    expect(data.style, AppStyle.mitti);
  });

  testWidgets('finishWorkout links sets and title; muscle levels never drop', (tester) async {
    final data = await open(tester);
    for (var i = 0; i < 7; i++) {
      await data.addSet(Exercise.bench, kg: 40, reps: 8);
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    final w = Workout(day: data.today, startedAt: DateTime(2026, 12, 14, 17), title: 'Push', items: const []);
    final id = await tester.runAsync(() => data.finishWorkout(w));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    expect(data.sessions.single.title, 'Push');
    expect(data.allSets.every((s) => s.session == id), isTrue);
    expect(data.muscleLevels.length, 7);
    final chest = data.muscleLevels[MuscleGroup7.chest]!.level;
    expect(chest, greaterThan(1));
    for (final set in [...data.allSets]) {
      await tester.runAsync(() => data.deleteSet(set));
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    expect(data.sets, isEmpty);
    expect(data.muscleLevels[MuscleGroup7.chest]!.level, chest);
  });
}
