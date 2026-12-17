// Renders screens with the app's own fonts into build/shots/, to check them by eye without a phone:
//   flutter test tool/screen_shots.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ananta/data/app_data.dart';
import 'package:ananta/data/database.dart';
import 'package:ananta/domain/exercises.dart';
import 'package:ananta/main.dart';
import 'package:ananta/screens/ananta_screen.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final _key = GlobalKey();

Future<void> _fonts() async {
  final pubspec = File('pubspec.yaml').readAsLinesSync();
  final families = <String, List<String>>{};
  String? family;
  for (final line in pubspec) {
    final f = RegExp(r'family:\s*(.+)').firstMatch(line);
    if (f != null) family = f.group(1)!.trim();
    final a = RegExp(r'asset:\s*(.+\.[ot]tf)').firstMatch(line);
    if (a != null && family != null) families.putIfAbsent(family, () => []).add(a.group(1)!.trim());
  }
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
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
    File('build/shots/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

/// A few weeks of logging, so summaries have something to show.
Future<void> _history(AppDatabase db, [int weeks = 7]) async {
  await db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1'));
  var day = DateTime(2026, 11, 2, 18);
  for (var week = 0; week < weeks; week++) {
    for (final (e, kg) in [(Exercise.bench, 30.0 + week * 2.5), (Exercise.squat, 40.0), (Exercise.pulldown, 30.0)]) {
      for (var set = 0; set < 3; set++) {
        final at = day.add(Duration(minutes: set * 3));
        await db
            .into(db.loggedSets)
            .insert(
              LoggedSetsCompanion.insert(
                exercise: e.name,
                day: '${at.year}-${'${at.month}'.padLeft(2, '0')}-${'${at.day}'.padLeft(2, '0')}',
                at: at,
                kg: Value(kg),
                reps: const Value(9),
              ),
            );
      }
    }
    day = day.add(const Duration(days: 7));
  }
}

void main() {
  for (final (mode, dark, scale) in [('light', false, 1.0), ('dark', true, 1.0), ('large', false, 2.0)]) {
    testWidgets('shots $mode', (tester) async {
      debugDisableShadows = false;
      await tester.runAsync(_fonts);
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
      _history(db);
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

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await _settle(tester);
        await tester.tap(finder);
        await _settle(tester);
      }

      Future<void> find_(Finder finder) async {
        await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
        await _settle(tester);
      }

      await _shot(tester, '$mode-1-today');
      await find_(find.text('Start workout'));
      await tap(find.text('Start workout'));
      await _shot(tester, '$mode-2-session');
      await find_(find.text('Done, set 1'));
      await tap(find.text('Done, set 1'));
      await _shot(tester, '$mode-3-resting');
      await find_(find.text('Finish workout'));
      await tap(find.text('Finish workout'));
      await _shot(tester, '$mode-4-summary');
      tester.state<NavigatorState>(find.byType(Navigator)).popUntil((r) => r.isFirst);
      await _settle(tester);
      await tap(find.bySemanticsLabel('Eat tab'));
      await _shot(tester, '$mode-9-eat');
      await find_(find.text('Show others'));
      await _shot(tester, '$mode-9-eat-ideas');
      await tap(find.bySemanticsLabel('Progress tab'));
      await _shot(tester, '$mode-5-progress');
      tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/ananta');
      await _shot(tester, '$mode-5-ananta');
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await _settle(tester);
      await tap(find.bySemanticsLabel('Settings tab'));
      await _shot(tester, '$mode-6-settings');
      await find_(find.text('Delete everything'));
      await _shot(tester, '$mode-7-settings-end');
      await tap(find.text('Delete everything'));
      await _shot(tester, '$mode-8-delete-sheet');
      debugDisableShadows = true;
    });
  }

  testWidgets('shots game', (tester) async {
    debugDisableShadows = false;
    await tester.runAsync(_fonts);
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    _history(db, 5);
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
    await _shot(tester, 'game-welcome');
    await tester.pumpWidget(
      RepaintBoundary(
        key: _key,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: ColoredBox(
            color: Color(0xFFF4F1EB),
            child: Center(child: AnantaGround(level: 50)),
          ),
        ),
      ),
    );
    await _shot(tester, 'game-ground');
    debugDisableShadows = true;
  });
}
