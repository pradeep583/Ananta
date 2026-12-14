import 'package:akhada/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> open(WidgetTester tester, {double textScale = 1, bool dark = false, bool reduced = false}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: reduced);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(const AkhadaApp());
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  testWidgets('add, delete and undo a set', (tester) async {
    await open(tester);
    await tap(tester, find.text('Add set · 20 kg × 8'));
    await tap(tester, find.bySemanticsLabel('Add 2.5 kilograms'));
    await tap(tester, find.text('Add set · 22.5 kg × 8'));
    expect(find.text('Set 2 added'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(find.text('Set 2 added'), findsNothing);
  });

  testWidgets('each exercise starts from its own last set', (tester) async {
    await open(tester);
    await tap(tester, find.bySemanticsLabel('Add 2.5 kilograms'));
    await tap(tester, find.text('Add set · 22.5 kg × 8'));
    await tap(tester, find.text('Bench press'));
    expect(find.text('Add set · 20 kg × 8'), findsOneWidget);
    await tap(tester, find.text('Squat'));
    expect(find.text('Add set · 22.5 kg × 8'), findsOneWidget);
  });

  for (final (name, scale, dark, reduced) in [
    ('large text', 2.0, false, false),
    ('dark', 1.0, true, false),
    ('reduced motion', 1.0, false, true),
  ]) {
    testWidgets('lays out without overflow: $name', (tester) async {
      await open(tester, textScale: scale, dark: dark, reduced: reduced);
      await tester.drag(find.text('Barbell and rack'), const Offset(0, -4000));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }
}
