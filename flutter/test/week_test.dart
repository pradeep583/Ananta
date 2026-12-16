// The This week screen: seven muscle rows, the Why this? sheet, a calm skip, and no overflow.
import 'package:akhada/data/app_data.dart';
import 'package:akhada/data/database.dart';
import 'package:akhada/main.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<AppData> openWeek(WidgetTester tester, {double textScale = 1, bool dark = false, bool reduced = false}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: reduced);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1'));
  final data = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
  addTearDown(() async {
    data.dispose();
    await db.close();
  });
  await tester.pumpWidget(AkhadaApp(data: data, intro: false));
  await settle(tester);
  tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/week');
  await settle(tester);
  return data;
}

/// Scrolls every vertical list, top layer first, until [f] has been built.
Future<void> reveal(WidgetTester tester, Finder f) async {
  if (f.evaluate().isNotEmpty) return;
  final lists = find.byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical);
  for (var i = lists.evaluate().length - 1; i >= 0 && f.evaluate().isEmpty; i--) {
    for (var k = 0; k < 30 && f.evaluate().isEmpty; k++) {
      await tester.drag(lists.at(i), const Offset(0, -240));
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Back to the top for the next list, so nothing is left scrolled away.
    if (f.evaluate().isEmpty) {
      for (var k = 0; k < 30; k++) {
        await tester.drag(lists.at(i), const Offset(0, 240));
      }
      await tester.pump();
    }
  }
}

Future<void> tap(WidgetTester tester, Finder f) async {
  await reveal(tester, f);
  await tester.ensureVisible(f.first);
  await settle(tester);
  await tester.tap(f.first);
  await settle(tester);
}

String allText(WidgetTester tester) => [
  for (final w in tester.widgetList<Text>(find.byType(Text, skipOffstage: false)))
    w.data ?? w.textSpan?.toPlainText() ?? '',
].join('\n');

final banned = RegExp(r'\b(missed|behind|lazy|fail|failed|penalty|should have)\b', caseSensitive: false);

void main() {
  testWidgets('shows seven muscle rows and the one-line privacy note', (tester) async {
    await openWeek(tester);
    expect(find.text('This week'), findsWidgets);
    for (final g in ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps', 'Legs', 'Core']) {
      expect(find.text(g, skipOffstage: false), findsWidgets, reason: g);
    }
    expect(find.textContaining(RegExp(r'^\d+ of \d+ sets$'), skipOffstage: false), findsNWidgets(7));
    expect(find.textContaining('Untrained', skipOffstage: false), findsNWidgets(7));
    expect(find.text('Start'), findsOneWidget);
    await reveal(tester, find.text('Suggestions use only the data on this phone.'));
    expect(find.text('Suggestions use only the data on this phone.', skipOffstage: false), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Why this? opens a sheet that names sources and marks app defaults', (tester) async {
    await openWeek(tester);
    await tap(tester, find.text('Why this?'));
    expect(find.textContaining('Schoenfeld'), findsWidgets);
    expect(find.textContaining('ACSM'), findsWidgets);
    expect(find.textContaining('2017'), findsWidgets);
    await reveal(tester, find.textContaining('App default, adjustable'));
    expect(find.textContaining('App default, adjustable', skipOffstage: false), findsWidgets);
    await reveal(tester, find.textContaining('not medical advice'));
    expect(find.textContaining('not medical advice', skipOffstage: false), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Skip this day moves the plan, with calm words', (tester) async {
    await openWeek(tester);
    await tap(tester, find.text('Skip this day'));
    await tester.drag(
      find.byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical).first,
      const Offset(0, 6000),
    );
    await settle(tester);
    expect(find.textContaining('Moved to'), findsWidgets);
    expect(banned.hasMatch(allText(tester)), isFalse, reason: allText(tester));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Adjust changes the plan settings', (tester) async {
    final data = await openWeek(tester);
    await tap(tester, find.text('Adjust'));
    await tap(tester, find.text('5'));
    expect(data.plannerDaysPerWeek, 5);
    await tap(tester, find.text('72 h'));
    expect(data.plannerRecoveryHours, 72);
  });

  for (final (name, scale, dark, reduced) in [
    ('200% text', 2.0, false, false),
    ('dark', 1.0, true, false),
    ('reduced motion', 1.0, false, true),
    ('dark, 200%, reduced', 2.0, true, true),
  ]) {
    testWidgets('no overflow: $name', (tester) async {
      await openWeek(tester, textScale: scale, dark: dark, reduced: reduced);
      await tap(tester, find.text('Why this?'));
      await tap(tester, find.text('Close'));
      await tap(tester, find.text('Adjust'));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('no "coach review" text on Today, This week, Why this? or an exercise', (tester) async {
    final data = await openWeek(tester);
    expect(allText(tester).toLowerCase().contains('coach'), isFalse);
    await tap(tester, find.text('Why this?'));
    expect(allText(tester).toLowerCase().contains('coach'), isFalse);
    tester.state<NavigatorState>(find.byType(Navigator)).popUntil((r) => r.isFirst);
    await settle(tester);
    expect(find.text('This week'), findsOneWidget);
    expect(find.textContaining('still to do'), findsOneWidget);
    expect(allText(tester).toLowerCase().contains('coach'), isFalse);
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/exercise/bench');
    await settle(tester);
    expect(allText(tester).toLowerCase().contains('coach'), isFalse);
    expect(find.text('General guidance.'), findsOneWidget);
    expect(data.loaded, isTrue);
  });
}
