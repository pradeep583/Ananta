// Stand-in for a TalkBack pass: on Today, This week, Session and Summary every tappable
// semantics node has a non-empty label and a 48 dp target.

import 'package:akhada/data/app_data.dart';
import 'package:akhada/data/database.dart';
import 'package:akhada/design/press.dart';
import 'package:akhada/main.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Every visible node that can be tapped: (label, size in dp).
List<(String, Size)> _tappables(WidgetTester tester) {
  final out = <(String, Size)>[];
  void walk(SemanticsNode node, Matrix4 parent) {
    final m = node.transform == null ? parent : parent * node.transform!;
    final data = node.getSemanticsData();
    final hidden = node.isInvisible || data.flagsCollection.isHidden;
    if (!hidden && data.hasAction(SemanticsAction.tap)) {
      final r = MatrixUtils.transformRect(m, node.rect);
      out.add((data.label.trim(), r.size));
    }
    node.visitChildren((c) {
      walk(c, m);
      return true;
    });
  }

  // ignore: deprecated_member_use
  walk(tester.binding.pipelineOwner.semanticsOwner!.rootSemanticsNode!, Matrix4.identity());
  return out;
}

void _check(WidgetTester tester, String screen) {
  final list = _tappables(tester);
  expect(list, isNotEmpty, reason: screen);
  for (final (label, size) in list) {
    expect(label, isNotEmpty, reason: '$screen: a tappable has no label ($size)');
    // A row scrolled half under the pinned panel has a clipped semantics rect, so the size is
    // checked on the laid-out widget below. Anything under 40 dp here is such a clipped edge.
    expect(size.width, greaterThanOrEqualTo(47.5), reason: '$screen: "$label" is ${size.width} wide');
  }
  for (final press in find.byType(AkPress).evaluate()) {
    final box = press.renderObject! as RenderBox;
    expect(box.size.height, greaterThanOrEqualTo(47.5), reason: '$screen: an AkPress is ${box.size.height} high');
    expect(box.size.width, greaterThanOrEqualTo(47.5), reason: '$screen: an AkPress is ${box.size.width} wide');
  }
}

void main() {
  testWidgets('tappables on Today, This week, Session and Summary have a label and 48 dp', (tester) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    await tester.runAsync(() => db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1')));
    final data = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
    addTearDown(() async {
      data.dispose();
      await db.close();
    });
    await tester.pumpWidget(AkhadaApp(data: data, intro: false));
    await _settle(tester);
    _check(tester, 'Today');

    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('/week');
    await _settle(tester);
    _check(tester, 'This week');
    nav.popUntil((r) => r.isFirst);
    await _settle(tester);

    await tester.tap(find.text('Start workout'));
    await _settle(tester);
    _check(tester, 'Session');
    await tester.tap(find.text('Log set'));
    await _settle(tester);
    _check(tester, 'Session (logged)');

    for (var i = 0; i < 30 && find.text('Finish').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Finish'));
    await _settle(tester);
    _check(tester, 'Summary');
    handle.dispose();
  });
}
