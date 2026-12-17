import 'package:ananta/data/app_data.dart';
import 'package:ananta/data/database.dart';
import 'package:ananta/design/body_map.dart';
import 'package:ananta/design/design.dart';
import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/library.dart';
import 'package:ananta/domain/muscle_groups.dart';
import 'package:ananta/main.dart';
import 'package:ananta/muscle_map.dart' show muscleShapes;
import 'package:ananta/figure/svg_path.dart';
import 'package:ananta/screens/muscle_page.dart';
import 'package:ananta/tokens.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppData> open(
  WidgetTester tester, {
  double textScale = 1,
  bool dark = false,
  bool reduced = false,
  AppStyle style = AppStyle.chalk,
}) async {
  tester.view.physicalSize = const Size(1080, 6000);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: reduced);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1'));
  if (style == AppStyle.mitti) db.into(db.prefs).insert(PrefsCompanion.insert(key: 'style', value: 'mitti'));
  final data = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
  addTearDown(() async {
    data.dispose();
    await data.db.close();
  });
  await tester.pumpWidget(AnantaApp(data: data, intro: false));
  await settle(tester);
  await tester.tap(find.descendant(of: find.byType(AkTabBar), matching: find.bySemanticsLabel('Muscles')));
  await settle(tester);
  return data;
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  test('fill step: 0 with no sets, then 1, 2, 3, 3, 4 by level', () {
    expect(fillStep(level: 1, hasSets: false), 0);
    expect(fillStep(level: 7, hasSets: false), 0);
    expect([for (var l = 1; l <= 6; l++) fillStep(level: l, hasSets: true)], [1, 2, 3, 3, 4, 4]);
  });

  testWidgets('seven rows, a map, and a Semantics label on a region', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    expect(find.byType(BodyMap), findsOneWidget);
    expect(find.byType(MuscleCard), findsNWidgets(7));
    expect(find.bySemanticsLabel('Chest, level 1'), findsWidgets);
    expect(find.text('Your first sets fill the map.'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('tapping the Legs region opens its page; tapping a row too', (tester) async {
    final data = await open(tester);
    final box = tester.getTopLeft(
      find.byType(CustomPaint).evaluate().map((e) => find.byWidget(e.widget)).firstWhere((f) {
        final size = tester.getSize(f);
        return (size.height / size.width - 2.06).abs() < 0.01;
      }),
    );
    final map = find.byType(BodyMap);
    final size = tester.getSize(map);
    expect(size.width, greaterThan(0));
    final quad = parsePath(muscleShapes[Muscle.quadriceps]!).getBounds().center;
    final scale = 200 / 100;
    await tester.tapAt(box + Offset(quad.dx * scale, quad.dy * scale));
    await settle(tester);
    expect(find.byType(MusclePage), findsOneWidget);
    final legs = exercisesFor({MuscleGroup7.legs}, gear: data.profile.gear);
    expect(legs, isNotEmpty);
    for (final e in Exercise.values) {
      final inGroup = legs.contains(e);
      expect(find.text(e.label), inGroup ? findsOneWidget : findsNothing, reason: e.label);
      if (inGroup) expect(e.main.any(MuscleGroup7.legs.muscles.contains), isTrue, reason: e.label);
    }
    expect(find.text('Exercises'), findsOneWidget);
  });

  testWidgets('a row opens the muscle page and an exercise from it', (tester) async {
    await open(tester);
    await tester.tap(find.text('Triceps'));
    await settle(tester);
    expect(find.byType(MusclePage), findsOneWidget);
    expect(find.bySemanticsLabel('1, Level'), findsOneWidget);
    expect(find.text('Squat'), findsNothing);
  });

  testWidgets('game off: outline map, rows show names only', (tester) async {
    final data = await open(tester);
    await data.setGame(false);
    await settle(tester);
    final map = tester.widget<BodyMap>(find.byType(BodyMap));
    expect(map.flat, isTrue);
    expect(find.byType(MuscleCard), findsNothing);
    expect(find.textContaining('Level'), findsNothing);
    await tester.tap(find.text('Legs'));
    await settle(tester);
    expect(find.byType(MusclePage), findsOneWidget);
    expect(find.textContaining('Level'), findsNothing);
  });

  for (final c in [
    ('200% text', 2.0, false, false, AppStyle.chalk),
    ('dark', 1.0, true, false, AppStyle.chalk),
    ('reduced motion', 1.0, false, true, AppStyle.chalk),
    ('Mitti', 1.0, false, false, AppStyle.mitti),
    ('Mitti dark 200%', 2.0, true, true, AppStyle.mitti),
  ]) {
    testWidgets('builds without overflow: ${c.$1}', (tester) async {
      await open(tester, textScale: c.$2, dark: c.$3, reduced: c.$4, style: c.$5);
      expect(tester.takeException(), isNull);
      expect(find.byType(BodyMap), findsOneWidget);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
      await settle(tester);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
      await settle(tester);
      await tester.ensureVisible(find.text('Legs'));
      await tester.pump();
      await tester.tap(find.text('Legs'));
      await settle(tester);
      expect(find.byType(MusclePage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
