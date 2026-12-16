// v24 screenshots with DEMO data. Run: flutter test tool/v21_shots.dart
// Writes ../docs/mockups/u-v24-<screen>.png at 360 x 800, dark theme.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:akhada/data/app_data.dart';
import 'package:akhada/data/database.dart';
import 'package:akhada/main.dart';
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

Future<void> _run(WidgetTester tester, {required bool light, double scale = 1, bool today = false}) async {
  debugDisableShadows = false;
  await tester.runAsync(_fonts);
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  tester.platformDispatcher.platformBrightnessTestValue = light ? Brightness.light : Brightness.dark;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  await tester.runAsync(() => _demo(db, true));
  final data = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
  addTearDown(() async {
    data.dispose();
    await db.close();
  });
  await tester.runAsync(() => data.setTheme(light ? ThemeChoice.light : ThemeChoice.dark));
  await tester.pumpWidget(
    RepaintBoundary(
      key: _key,
      child: AkhadaApp(data: data, intro: false),
    ),
  );
  await _settle(tester);
  final p = '${light ? 'l' : 'd'}${scale == 1 ? '' : '200'}';
  final nav = tester.state<NavigatorState>(find.byType(Navigator));
  if (today) {
    await _shot(tester, 'v24-$p-today');
    debugDisableShadows = true;
    return;
  }
  for (final r in ['lifts', 'bests', 'hard', 'calendar']) {
    nav.pushNamed('/growth/$r');
    await _settle(tester);
    await _shot(tester, 'v24-$p-g-$r');
    nav.popUntil((r) => r.isFirst);
    await _settle(tester);
  }
  nav.pushNamed('/muscle/back');
  await _settle(tester);
  await _shot(tester, 'v24-$p-muscle-back');
  nav.popUntil((r) => r.isFirst);
  await _settle(tester);
  Future<void> tapText(String text) async {
    final f = find.text(text);
    if (f.evaluate().isEmpty) await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(f.first);
    await _settle(tester);
    await tester.tap(f.first);
    await _settle(tester);
  }

  await tapText('Start workout');
  await _shot(tester, 'v24-$p-session');
  await tapText('Log set');
  await _shot(tester, 'v24-$p-session-logged');
  for (var i = 0; i < 30 && find.text('Finish').evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tapText('Finish');
  await _shot(tester, 'v24-$p-summary');
  debugDisableShadows = true;
}

void main() {
  testWidgets('dark today', (t) => _run(t, light: false, today: true));
  testWidgets('light today', (t) => _run(t, light: true, today: true));
  testWidgets('200 today', (t) => _run(t, light: false, scale: 2, today: true));
  testWidgets('dark', (t) => _run(t, light: false));
  testWidgets('light', (t) => _run(t, light: true));
}
