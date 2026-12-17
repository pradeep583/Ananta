// R3 verifier screenshots, with DEMO data (seven made-up weeks of sets). Run:
//   flutter test tool/r4_shots.dart
// Writes ../docs/mockups/r4-<style>-<mode>-<screen>.png at 360 x 800.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ananta/data/app_data.dart';
import 'package:ananta/data/database.dart';
import 'package:ananta/design/body_map.dart';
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
    File('../docs/mockups/r4-$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> _demo(AppDatabase db, bool demo) async {
  await db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1'));
  if (!demo) return;
  var day = DateTime(2026, 11, 5, 18);
  for (var week = 0; week < 6; week++) {
    for (final (e, kg, n) in [
      ('bench', 30.0 + week * 2.5, 3),
      ('squat', 40.0, 3),
      ('pulldown', 30.0 + week * 2.5, 3),
      ('pushdown', 15.0 + week * 2.5, week < 3 ? 3 : 6),
      ('curl', 10.0, week == 0 ? 3 : 0),
    ]) {
      for (var set = 0; set < n; set++) {
        final at = day.add(Duration(minutes: set * 3));
        await db
            .into(db.loggedSets)
            .insert(
              LoggedSetsCompanion.insert(
                exercise: e,
                day: '${at.year}-${'${at.month}'.padLeft(2, '0')}-${'${at.day}'.padLeft(2, '0')}',
                at: at,
                kg: Value(kg),
                reps: const Value(9),
                difficulty: const Value('good'),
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
  bool demo = true,
  bool gameOff = false,
  bool musclesOnly = false,
}) async {
  debugDisableShadows = false;
  await tester.runAsync(_fonts);
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  await tester.runAsync(() => _demo(db, demo));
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
  if (gameOff) await data.setGame(false);
  await _settle(tester);
  await tester.tap(find.bySemanticsLabel('Muscles').first);
  await _settle(tester);
  await _shot(tester, '$tag-muscles');
  await tester.tap(find.descendant(of: find.byType(BodyMap), matching: find.text('Back')));
  await _settle(tester);
  await _shot(tester, '$tag-muscles-backview');
  await tester.tap(find.descendant(of: find.byType(BodyMap), matching: find.text('Front')));
  await _settle(tester);
  if (musclesOnly) {
    debugDisableShadows = true;
    return;
  }
  final nav = tester.state<NavigatorState>(find.byType(Navigator));
  for (final g in ['triceps', 'back']) {
    nav.pushNamed('/muscle/$g');
    await _settle(tester);
    await _shot(tester, '$tag-page-$g');
    nav.pop();
    await _settle(tester);
  }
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
    testWidgets('r4 shots $tag', (tester) => _run(tester, tag, dark: dark, style: style));
  }
  testWidgets(
    'r4 empty',
    (tester) => _run(tester, 'chalk-light-empty', dark: false, style: AppStyle.chalk, demo: false, musclesOnly: true),
  );
  testWidgets(
    'r4 200pct',
    (tester) => _run(tester, 'chalk-light-200pct', dark: false, style: AppStyle.chalk, scale: 2),
  );
  testWidgets(
    'r4 game off',
    (tester) => _run(tester, 'chalk-light-gameoff', dark: false, style: AppStyle.chalk, gameOff: true),
  );
}
