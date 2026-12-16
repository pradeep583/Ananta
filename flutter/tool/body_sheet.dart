// Draws the new body, front and back, at 240, 150 and 28 dp in light and dark, to check it by eye:
//   flutter test tool/body_sheet.dart   (writes ../docs/mockups/u1-body-light.png and -dark.png)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:akhada/design/body_art.dart';
import 'package:akhada/design/body_map.dart';
import 'package:akhada/design/icons.dart';
import 'package:akhada/design/style_scope.dart';
import 'package:akhada/domain/muscle_groups.dart';
import 'package:akhada/tokens.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final _key = GlobalKey();

const _steps = {
  MuscleGroup7.chest: 4,
  MuscleGroup7.back: 3,
  MuscleGroup7.shoulders: 2,
  MuscleGroup7.biceps: 1,
  MuscleGroup7.triceps: 2,
  MuscleGroup7.legs: 3,
  MuscleGroup7.core: 4,
};

void main() {
  _sheet('light', Tokens.light);
  _sheet('dark', Tokens.dark);
  _sheet('light-empty', Tokens.light, empty: true);
  _icons();
}

// The seven muscle icons at 20, 24 and 32 dp in Chalk and Mitti, light and dark.
void _icons() {
  testWidgets('muscle icon sheet', (tester) async {
    tester.view.physicalSize = const Size(1300, 520);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const names = [
      AkIcon.chest,
      AkIcon.back,
      AkIcon.shoulders,
      AkIcon.biceps,
      AkIcon.triceps,
      AkIcon.legs,
      AkIcon.core,
      AkIcon.settings,
    ];
    Widget row(AppStyle style, Brightness b) => ColoredBox(
      color: Tokens.resolve(style, b).bg,
      child: StyleScope(
        style: style,
        child: MediaQuery(
          data: MediaQueryData(platformBrightness: b),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                for (final size in [20.0, 24.0, 32.0, 56.0])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        for (final n in names)
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Ico(n, size: size),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: _key,
          child: Row(
            children: [
              for (final c in [(AppStyle.chalk, Brightness.light), (AppStyle.chalk, Brightness.dark)])
                Expanded(child: row(c.$1, c.$2)),
            ],
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      final boundary = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('../docs/mockups/u1-body-icons.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}

void _sheet(String name, Tokens t, {bool empty = false}) {
  testWidgets('body sheet $name', (tester) async {
    tester.view.physicalSize = const Size(940, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget body(double w, bool front) => Padding(
      padding: const EdgeInsets.all(8),
      child: SizedBox(
        width: w,
        height: w * bodyCanvas.height / bodyCanvas.width,
        child: CustomPaint(
          painter: BodyArtPainter(front: front, tokens: t, steps: empty ? const {} : _steps, outline: true),
        ),
      ),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: RepaintBoundary(
            key: _key,
            child: ColoredBox(
              color: t.surface,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final w in [240.0, 150.0, 28.0]) ...[body(w, true), body(w, false)],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      final boundary = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('../docs/mockups/u1-body-$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
