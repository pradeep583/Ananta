// v24 simulation screenshots. Run: flutter test tool/sim_shots.dart   (from flutter/)
// Runs the three personas with the simulation engine (test/simulation_core_test.dart) and writes at most 9 images,
// ../docs/mockups/sim-<persona>-<moment>-<page>.png, 360 x 800, dark.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:akhada/main.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/simulation_core_test.dart';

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

Future<void> _shot(WidgetTester tester, String name) async {
  await settleUi(tester, 8);
  await tester.runAsync(() async {
    final boundary = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('../docs/mockups/sim-$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> _mount(WidgetTester tester, Sim sim) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: _key,
      child: AkhadaApp(key: UniqueKey(), data: sim.data, intro: false),
    ),
  );
  await settleUi(tester, 8);
}

Future<void> _tab(WidgetTester tester, String name) async {
  await tester.tap(find.bySemanticsLabel(name).first);
  await settleUi(tester, 8);
}

void main() {
  testWidgets('P1 day 1 and day 7', (tester) async {
    await tester.runAsync(_fonts);
    setView(tester);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final sim = Sim(p1, tester);
    addTearDown(sim.dispose);
    await sim.setUp();
    sim.clock = simStart.add(const Duration(hours: 18));
    await _mount(tester, sim);
    await _shot(tester, 'p1-day1-today');
    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 7; i++) {
      await sim.day(i);
    }
    await _mount(tester, sim);
    await _shot(tester, 'p1-day7-today');
    tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed('/week');
    await _shot(tester, 'p1-day7-thisweek');
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('P2 week 4', (tester) async {
    await tester.runAsync(_fonts);
    setView(tester);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final sim = Sim(p2, tester);
    sim.snapshotWeek = (w) => false;
    addTearDown(sim.dispose);
    await sim.setUp();
    for (var i = 0; i < 28; i++) {
      await sim.day(i);
    }
    await _mount(tester, sim);
    await _shot(tester, 'p2-week4-today');
    await _tab(tester, 'Muscles');
    await _shot(tester, 'p2-week4-muscles');
    await _tab(tester, 'Growth');
    await _shot(tester, 'p2-week4-growth');
  }, timeout: const Timeout(Duration(minutes: 8)));

  testWidgets('P3 week 4, calm and game off', (tester) async {
    await tester.runAsync(_fonts);
    setView(tester);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final sim = Sim(p3, tester);
    sim.snapshotWeek = (w) => false;
    addTearDown(sim.dispose);
    await sim.setUp();
    for (var i = 0; i < 28; i++) {
      await sim.day(i);
    }
    await _mount(tester, sim);
    await _shot(tester, 'p3-week4-today-calm');
    await _tab(tester, 'You');
    await _shot(tester, 'p3-week4-you');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
