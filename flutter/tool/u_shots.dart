// U verifier screenshots, with DEMO data. Run:
//   flutter test tool/u_shots.dart
// Writes ../docs/mockups/r5-<tag>-<screen>.png at 360 x 800.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ananta/data/app_data.dart';
import 'package:ananta/data/database.dart';
import 'package:ananta/main.dart';
import 'package:ananta/tokens.dart' show AppStyle;
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final _key = GlobalKey();

Future<void> _fonts() async {
  final lines = File('pubspec.yaml').readAsLinesSync();
  final families = <String, List<String>>{};
  String? family;
  for (final line in lines) {
    final f = RegExp(r'family:\s*(.+)').firstMatch(line);
    if (f != null) family = f.group(1)!.trim();
    final a = RegExp(r'asset:\s*(.+\.[ot]tf)').firstMatch(line);
    if (a != null && family != null) families.putIfAbsent(family, () => []).add(a.group(1)!.trim());
  }
  for (final e in families.entries) {
    final loader = FontLoader(e.key);
    for (final p in e.value) {
      loader.addFont(Future.value(ByteData.sublistView(File(p).readAsBytesSync())));
    }
    await loader.load();
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  await _settle(tester);
  await tester.runAsync(() async {
    final boundary = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('../docs/mockups/u-$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> _demo(AppDatabase db, bool demo) async {
  await db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1'));
  if (!demo) return;
  const diffs = ['easy', 'good', 'hard', 'failed'];
  var day = DateTime(2026, 11, 5, 7, 30);
  for (var week = 0; week < 6; week++) {
    final dayStr = '${day.year}-${'${day.month}'.padLeft(2, '0')}-${'${day.day}'.padLeft(2, '0')}';
    await db
        .into(db.sessions)
        .insert(
          SessionsCompanion.insert(
            day: dayStr,
            startedAt: day,
            finishedAt: Value(day.add(const Duration(minutes: 48))),
            title: Value(week.isEven ? 'Push day' : 'Pull & legs'),
          ),
        );
    for (final (e, kg, n) in [
      ('bench', 35.0 + week * 2.5, 3),
      ('squat', 50.0 + week * 2.5, 3),
      ('pulldown', 30.0 + week * 2.5, 3),
      ('pushdown', 15.0 + week * 2.5, 3),
    ]) {
      for (var set = 0; set < n; set++) {
        final at = day.add(Duration(minutes: set * 3));
        await db
            .into(db.loggedSets)
            .insert(
              LoggedSetsCompanion.insert(
                exercise: e,
                day: dayStr,
                at: at,
                kg: Value(kg),
                reps: const Value(8),
                difficulty: Value(diffs[(week + set) % diffs.length]),
              ),
            );
      }
    }
    day = day.add(const Duration(days: 7));
  }
}

Future<void> _run(
  WidgetTester tester,
  String tag, {
  required bool dark,
  required AppStyle style,
  double scale = 1,
  bool reduced = false,
  bool only = false,
}) async {
  debugDisableShadows = false;
  await tester.runAsync(_fonts);
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: reduced);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  await tester.runAsync(() => _demo(db, true));
  final data = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
  addTearDown(() async {
    data.dispose();
    await db.close();
  });
  await tester.pumpWidget(
    RepaintBoundary(
      key: _key,
      child: AnantaApp(data: data, intro: false),
    ),
  );
  await _settle(tester);
  await data.setStyle(style);
  await _settle(tester);
  Future<void> tap(Finder f) async {
    if (f.evaluate().isEmpty) {
      await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
    }
    await tester.ensureVisible(f);
    await _settle(tester);
    await tester.tap(f.first);
    await _settle(tester);
  }

  final nav = tester.state<NavigatorState>(find.byType(Navigator));
  await _shot(tester, '$tag-today');
  await tap(find.text('Start workout'));
  await _shot(tester, '$tag-session-entry');
  if (only) {
    debugDisableShadows = true;
    return;
  }
  await tap(find.text('Log set'));
  await _shot(tester, '$tag-session-logged');
  await tap(find.text('Finish'));
  await _shot(tester, '$tag-summary');
  nav.popUntil((r) => r.isFirst);
  await _settle(tester);
  await tap(find.bySemanticsLabel('Muscles').first);
  await _shot(tester, '$tag-muscles');
  nav.pushNamed('/muscle/back');
  await _settle(tester);
  await _shot(tester, '$tag-musclepage');
  nav.pop();
  await _settle(tester);
  await tap(find.bySemanticsLabel('Growth').first);
  await _shot(tester, '$tag-growth');
  await tap(find.bySemanticsLabel('You').first);
  await _shot(tester, '$tag-you');
  await tap(find.text('Settings'));
  await _shot(tester, '$tag-settings');
  debugDisableShadows = true;
}

void main() {
  for (final (style, dark) in [
    (AppStyle.chalk, false),
    (AppStyle.chalk, true),
    (AppStyle.mitti, false),
    (AppStyle.mitti, true),
  ]) {
    final tag = '${style.name}-${dark ? 'dark' : 'light'}';
    testWidgets('u shots $tag', (tester) => _run(tester, tag, dark: dark, style: style));
  }
  testWidgets(
    'u 200pct',
    (tester) => _run(tester, 'chalk-light-200pct', dark: false, style: AppStyle.chalk, scale: 2, only: true),
  );
  testWidgets(
    'u reduced',
    (tester) => _run(tester, 'chalk-light-reduced', dark: false, style: AppStyle.chalk, reduced: true, only: true),
  );
}
