// Draws the start and stretched pose of every exercise added after the first 36, to check them by eye:
//   flutter test tool/figure_sheet.dart   (writes build/shots/$name.png)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ananta/domain/exercises.dart';
import 'package:ananta/figure/figure_painter.dart';
import 'package:ananta/figure/moves.dart';
import 'package:ananta/tokens.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final _key = GlobalKey();

// The twelve figures checked by eye in R4 and U1.
const _core = [
  Exercise.squat,
  Exercise.bench,
  Exercise.deadlift,
  Exercise.row,
  Exercise.pulldown,
  Exercise.curl,
  Exercise.pushdown,
  Exercise.pullUp,
  Exercise.lunge,
  Exercise.plank,
  Exercise.benchDip,
  Exercise.superman,
];

void main() {
  _sheet('u1-figures-light', _core, Tokens.light, '../docs/mockups/u1-figures-light.png');
  _sheet('u1-figures-dark', _core, Tokens.dark, '../docs/mockups/u1-figures-dark.png');
  _sheet(
    'figures',
    Exercise.values.where((e) => e.index > Exercise.legRaise.index && (e.drawing || moves.containsKey(e))).toList(),
    Tokens.light,
    'build/shots/figures.png',
  );
}

void _sheet(String name, List<Exercise> list, Tokens t, String out) {
  testWidgets('figure sheet $name', (tester) async {
    const wide = 5;
    final rows = (list.length / wide).ceil();
    tester.view.physicalSize = Size(wide * 2 * 150.0, rows * 150.0);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: RepaintBoundary(
            key: _key,
            child: ColoredBox(
              color: t.bg,
              child: Wrap(
                children: [
                  for (final e in list)
                    for (final depth in [0.0, 1.0])
                      SizedBox(
                        width: 150,
                        height: 150,
                        child: CustomPaint(
                          painter: FigurePainter(e, const AlwaysStoppedAnimation(0), t, fixedDepth: depth),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      final boundary = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File(out)
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
    debugPrint(list.map((e) => e.name).join(' '));
  });
}
