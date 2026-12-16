// You and Settings: the rows, the game switches, the Chalk / Mitti switch, theme choice, and the delete guard.
import 'package:akhada/data/app_data.dart';
import 'package:akhada/data/database.dart';
import 'package:akhada/design/design.dart';
import 'package:akhada/domain/exercises.dart';
import 'package:akhada/main.dart';
import 'package:akhada/motion.dart';
import 'package:akhada/screens/you_screen.dart';
import 'package:akhada/tokens.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final _release = Expando<void Function()>();

AppDatabase memory() {
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1'));
  return db;
}

/// Opens the app and pushes You on top of it, so every route works as in the real app.
Future<AppData> openYou(
  WidgetTester tester, {
  AppDatabase? db,
  double textScale = 1,
  bool dark = false,
  bool reduced = false,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: reduced);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final owned = db == null;
  db ??= memory();
  final data = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
  var gone = false;
  addTearDown(() async {
    if (!gone) data.dispose();
    if (owned) await data.db.close();
  });
  _release[data] = () => gone = true;
  await tester.pumpWidget(AkhadaApp(data: data, intro: false));
  await settle(tester);
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  navigator.push(
    pageRoute<void>(
      (_) => ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: YouScreen(data: data),
      ),
    ),
  );
  await settle(tester);
  return data;
}

Future<void> back(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator)).pop();
  await settle(tester);
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).last);
  }
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  testWidgets('You shows its six rows', (tester) async {
    await openYou(tester);
    expect(find.text('You'), findsWidgets);
    for (final label in ['Rank', 'Quests', 'Routine', 'Training setup', 'Settings', 'About']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('Rank names are working names.'), findsNothing);
    expect(find.text('No cosmetic yet.'), findsOneWidget);
    expect(find.text('Take it'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('game off hides Rank and Quests', (tester) async {
    final data = await openYou(tester);
    await data.setGame(false);
    await settle(tester);
    expect(find.text('Rank'), findsNothing);
    expect(find.text('Quests'), findsNothing);
    expect(find.text('Routine'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('calm mode shows the rank name only', (tester) async {
    final data = await openYou(tester);
    await data.setCalm(true);
    await settle(tester);
    expect(find.text('Bronze'), findsOneWidget);
    expect(find.textContaining('XP to level'), findsNothing);
    expect(find.text('Quests'), findsNothing);
  });

  testWidgets('Settings shows one look: Style and Accent choices are hidden (D18)', (tester) async {
    final data = await openYou(tester);
    await tap(tester, find.text('Settings'));
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Style'), findsNothing);
    expect(find.text('Accent'), findsNothing);
    expect(find.bySemanticsLabel('Mitti'), findsNothing);
    expect(find.bySemanticsLabel('Teal'), findsNothing);
    // The default look stays Chalk with its own accent.
    expect(data.style, AppStyle.chalk);
    expect(data.accent, isNull);
    expect(Ak.tokens(tester.element(find.text('Theme'))).accent, Tokens.dark.accent);
  });

  testWidgets('the style and accent setters still persist (code kept for S2)', (tester) async {
    final db = memory();
    addTearDown(db.close);
    final data = await openYou(tester, db: db);
    await data.setStyle(AppStyle.mitti);
    await data.setAccent(AppAccent.teal);
    await tester.pumpWidget(const SizedBox());
    _release[data]!();
    data.dispose();
    final again = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
    addTearDown(again.dispose);
    await tester.pumpWidget(AkhadaApp(data: again, intro: false));
    await settle(tester);
    expect(again.style, AppStyle.mitti);
    expect(again.accent, AppAccent.teal);
  });

  testWidgets('Light, Dark and Follow phone persist', (tester) async {
    final db = memory();
    addTearDown(db.close);
    final data = await openYou(tester, db: db);
    await tap(tester, find.text('Settings'));
    await tap(tester, find.bySemanticsLabel('Dark'));
    expect(data.theme, ThemeChoice.dark);
    await tap(tester, find.bySemanticsLabel('Light'));
    expect(data.theme, ThemeChoice.light);
    await tap(tester, find.bySemanticsLabel('Follow phone').first);
    expect(data.theme, ThemeChoice.system);
    await tap(tester, find.bySemanticsLabel('Dark'));

    await tester.pumpWidget(const SizedBox());
    _release[data]!();
    data.dispose();
    final again = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
    addTearDown(again.dispose);
    await tester.pumpWidget(AkhadaApp(data: again, intro: false));
    await settle(tester);
    expect(again.theme, ThemeChoice.dark);
  });

  testWidgets('every Settings switch sets and is remembered', (tester) async {
    final db = memory();
    addTearDown(db.close);
    final data = await openYou(tester, db: db);
    await tap(tester, find.text('Settings'));
    final before = (data.gameOn, data.calm, data.haptics, data.dailyLineOn, data.motionMode);
    for (final label in ['Game', 'Calm mode', 'Vibration', 'Daily line']) {
      await tap(tester, find.bySemanticsLabel(label).first);
    }
    await tap(tester, find.bySemanticsLabel('Off').first);
    expect(data.gameOn, !before.$1);
    expect(data.calm, !before.$2);
    expect(data.haptics, !before.$3);
    expect(data.dailyLineOn, !before.$4);
    expect(data.motionMode, MotionMode.off);
    await tester.pumpWidget(const SizedBox());
    _release[data]!();
    data.dispose();
    final again = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
    addTearDown(again.dispose);
    await tester.pumpWidget(AkhadaApp(data: again, intro: false));
    await settle(tester);
    expect(again.gameOn, !before.$1);
    expect(again.calm, !before.$2);
    expect(again.haptics, !before.$3);
    expect(again.dailyLineOn, !before.$4);
    expect(again.motionMode, MotionMode.off);
  });

  testWidgets('Settings touch targets are at least 48 dp', (tester) async {
    await openYou(tester);
    await tap(tester, find.text('Settings'));
    for (final label in ['Light', 'Dark', 'Game', 'Calm mode', 'Vibration', 'Daily line']) {
      if (find.bySemanticsLabel(label).evaluate().isEmpty) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await settle(tester);
      }
      final f = find.bySemanticsLabel(label);
      final n = f.evaluate().length;
      expect(n, greaterThan(0), reason: 'found $label');
      final size = tester.getSize(f.first);
      expect(size.height, greaterThanOrEqualTo(48), reason: label);
    }
  });

  testWidgets('Delete everything still asks first', (tester) async {
    final data = await openYou(tester);
    await data.addSet(Exercise.squat, kg: 40, reps: 8);
    await tap(tester, find.text('Settings'));
    await tap(tester, find.text('Delete everything'));
    expect(find.text('Delete everything?'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(data.sets, hasLength(1));
    await tap(tester, find.text('Delete everything'));
    await tap(tester, find.text('Delete everything').last);
    expect(data.sets, isEmpty);
    expect(tester.takeException(), isNull);
  });

  for (final (name, scale, dark, reduced) in [
    ('200% text', 2.0, false, false),
    ('dark, reduced motion', 1.0, true, true),
    ('200% dark reduced', 2.0, true, true),
  ]) {
    for (final style in AppStyle.values) {
      testWidgets('You and Settings lay out without overflow: $name, ${style.name}', (tester) async {
        final data = await openYou(tester, textScale: scale, dark: dark, reduced: reduced);
        await data.setStyle(style);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'You');
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
        await settle(tester);
        await tap(tester, find.text('Settings'));
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -6000));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'Settings');
        await back(tester);
        await tap(tester, find.text('About'));
        expect(tester.takeException(), isNull, reason: 'About');
      });
    }
  }
}
