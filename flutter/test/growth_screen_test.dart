import 'package:ananta/data/app_data.dart';
import 'package:ananta/data/database.dart';
import 'package:ananta/design/design.dart';
import 'package:ananta/design/line_chart.dart';
import 'package:ananta/main.dart';
import 'package:ananta/screens/growth_screen.dart';
import 'package:ananta/domain/growth.dart';
import 'package:ananta/tokens.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppData> open(
  WidgetTester tester, {
  bool seed = true,
  double textScale = 1,
  bool dark = false,
  bool reduced = false,
  AppStyle style = AppStyle.chalk,
}) async {
  growthRange.value = GrowthRange.weeks12;
  tester.view.physicalSize = const Size(1080, 8000);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: reduced);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  await db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1'));
  if (style == AppStyle.mitti) await db.into(db.prefs).insert(PrefsCompanion.insert(key: 'style', value: 'mitti'));
  if (seed) {
    Future<void> set(String ex, String day, double kg, int reps, String? d) => db
        .into(db.loggedSets)
        .insert(
          LoggedSetsCompanion.insert(
            exercise: ex,
            day: day,
            at: DateTime.parse('${day}T18:00:00'),
            kg: Value(kg),
            reps: Value(reps),
            difficulty: Value(d),
          ),
        );
    await set('bench', '2026-09-01', 30, 8, 'easy');
    await set('bench', '2026-11-05', 40, 8, 'good');
    await set('bench', '2026-11-20', 45, 8, 'hard');
    await set('bench', '2026-12-10', 50, 8, 'hard');
    await set('row', '2026-12-10', 40, 8, 'failed');
    await set('row', '2026-12-12', 45, 8, null);
    await db
        .into(db.sessions)
        .insert(
          SessionsCompanion.insert(
            day: '2026-12-10',
            startedAt: DateTime(2026, 12, 10, 7, 30),
            finishedAt: Value(DateTime(2026, 12, 10, 8, 18)),
            title: const Value('Push day'),
          ),
        );
  }
  final data = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
  addTearDown(() async {
    data.dispose();
    await data.db.close();
  });
  await tester.pumpWidget(AnantaApp(data: data, intro: false));
  await settle(tester);
  await tester.tap(find.descendant(of: find.byType(AkTabBar), matching: find.bySemanticsLabel('Growth')));
  await settle(tester);
  return data;
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openRow(WidgetTester tester, String title) async {
  await tester.tap(find.text(title).first);
  await settle(tester);
}

List<String> hardTexts(WidgetTester tester) => [
  for (final w in tester.widgetList<Text>(find.textContaining('hard set'))) w.data!,
];

void main() {
  testWidgets('empty: a prompt and one drawn empty chart', (tester) async {
    await open(tester, seed: false);
    expect(find.text('Growth'), findsWidgets);
    expect(find.text('Strength and training volume'), findsOneWidget);
    expect(find.text('Log a session to see growth'), findsOneWidget);
    expect(find.byType(AkLineChart), findsOneWidget);
    expect(find.textContaining('XP'), findsNothing);
    expect(find.textContaining('Level'), findsNothing);
  });

  testWidgets('with sets: seven muscle rows, and a range switch changes the numbers', (tester) async {
    await open(tester);
    for (final g in ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps', 'Legs', 'Core']) {
      expect(find.text(g), findsWidgets, reason: g);
    }
    expect(find.text('no data yet'), findsWidgets);
    final twelve = hardTexts(tester);
    expect(twelve, hasLength(7));
    await tester.tap(find.text('4 weeks'));
    await settle(tester);
    final four = hardTexts(tester);
    expect(four, isNot(twelve));
    await tester.tap(find.text('All time'));
    await settle(tester);
    expect(hardTexts(tester), isNot(four));
    // Each row shows its latest number.
    expect(find.textContaining('kg estimate'), findsOneWidget);
    expect(find.textContaining('Evening'), findsNothing);
    expect(find.textContaining('Morning, 48 min'), findsOneWidget);
  });

  testWidgets('lifts page: chart with axis labels, text summary and the table', (tester) async {
    await open(tester);
    await openRow(tester, 'Lifts');
    expect(find.byType(AkLineChart), findsOneWidget);
    expect(find.textContaining(' kg'), findsWidgets);
    final chart = tester.widget<AkLineChart>(find.byType(AkLineChart));
    expect(chart.yMinLabel, isNotEmpty);
    expect(chart.yMaxLabel, isNotEmpty);
    expect(chart.xLabels.length, greaterThanOrEqualTo(2));
    expect(find.text('The same numbers'), findsOneWidget);
    expect(find.textContaining('estimate over'), findsOneWidget);
  });

  testWidgets('personal bests are plain lines', (tester) async {
    await open(tester);
    await openRow(tester, 'Personal bests');
    expect(find.text('50 kg x 8'), findsOneWidget);
    expect(find.textContaining('XP'), findsNothing);
  });

  testWidgets('hard felt: legend has icons and counts are text', (tester) async {
    await open(tester);
    await openRow(tester, 'How hard it felt');
    for (final l in ['Easy', 'Good', 'Hard', 'Too heavy']) {
      expect(find.text(l), findsWidgets, reason: l);
    }
    expect(find.byType(Ico), findsAtLeastNWidgets(4));
    expect(find.textContaining('Hard 1'), findsWidgets);
  });

  testWidgets('calendar shows time of day, minutes and title', (tester) async {
    await open(tester);
    await openRow(tester, 'Session calendar');
    expect(find.text('Push day'), findsOneWidget);
    expect(find.textContaining('Morning'), findsOneWidget);
    expect(find.textContaining('48 min'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('Thu 10 Dec, session')));
    await settle(tester);
    expect(find.text('Push day'), findsOneWidget);
  });

  testWidgets('calendar allows gentle rest marking and logging a missed session', (tester) async {
    final data = await open(tester);
    await openRow(tester, 'Session calendar');
    // Tapping an empty past day opens gentle actions without guilt.
    await tester.tap(find.bySemanticsLabel('Wed 9 Dec'));
    await settle(tester);
    expect(find.text('Nothing logged for Wed 9 Dec.'), findsOneWidget);

    await tester.tap(find.text('Mark as rest day'));
    await settle(tester);
    expect(data.restDays, contains('2026-12-09'));
    expect(find.text('Rest day on Wed 9 Dec. Rest counts too.'), findsOneWidget);

    await tester.tap(find.text('Log earlier session'));
    await settle(tester);
    expect(find.text('Add an earlier workout so your progress stays accurate.'), findsOneWidget);
    await tester.tap(find.text('Full body A'));
    await settle(tester);
    await tester.tap(find.text('Save session'));
    await settle(tester);

    expect(data.restDays, isNot(contains('2026-12-09')));
    expect(data.sessions.any((s) => s.day == '2026-12-09' && s.title == 'Full body A'), isTrue);
    expect(find.text('Full body A'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final c in [
    (name: '200% text', scale: 2.0, dark: false, reduced: false, style: AppStyle.chalk),
    (name: 'dark', scale: 1.0, dark: true, reduced: false, style: AppStyle.chalk),
    (name: 'reduced motion', scale: 1.0, dark: false, reduced: true, style: AppStyle.chalk),
    (name: 'Mitti', scale: 1.0, dark: false, reduced: false, style: AppStyle.mitti),
    (name: 'Mitti dark 200%', scale: 2.0, dark: true, reduced: true, style: AppStyle.mitti),
  ]) {
    testWidgets('builds without overflow: ${c.name}', (tester) async {
      await open(tester, textScale: c.scale, dark: c.dark, reduced: c.reduced, style: c.style);
      expect(tester.takeException(), isNull);
      for (final row in ['Lifts', 'Personal bests', 'How hard it felt', 'Session calendar']) {
        await tester.scrollUntilVisible(
          find.text(row),
          300,
          scrollable: find.descendant(of: find.byType(GrowthScreen), matching: find.byType(Scrollable)).first,
        );
        await openRow(tester, row);
        expect(tester.takeException(), isNull, reason: row);
        await tester.tap(find.bySemanticsLabel("Back").first);
        await settle(tester);
      }
    });
  }
}
