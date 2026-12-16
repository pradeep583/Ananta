// Body at 400 wide, dark. Run: flutter test tool/v24_body.dart  -> ../docs/mockups/u-v24-body-<tag>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:akhada/design/body_art.dart';
import 'package:akhada/design/body_map.dart';
import 'package:akhada/domain/muscle_groups.dart';
import 'package:akhada/tokens.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final _key = GlobalKey();

void main() {
  testWidgets('body', (tester) async {
    final tag = Platform.environment['TAG'] ?? 'a';
    final t = Tokens.dark;
    tester.view.physicalSize = const Size(820, 840);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget body(bool front) => SizedBox(
      width: 400,
      height: 400 * bodyCanvas.height / bodyCanvas.width,
      child: CustomPaint(
        painter: BodyArtPainter(
          front: front,
          tokens: t,
          steps: const {MuscleGroup7.chest: 3, MuscleGroup7.legs: 2},
          outline: true,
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
              child: Row(children: [body(true), body(false)]),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      final b = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 1);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('../docs/mockups/u-v24-body-$tag.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
