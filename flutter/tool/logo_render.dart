// Renders the logo from the same code the app uses:
//   flutter test tool/logo_render.dart
// Writes the old-Android launcher PNGs, and the intro frame by frame into build/intro_frames/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ananta/logo/logo.dart';
import 'package:ananta/tokens.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> save(String path, int width, int height, void Function(Canvas canvas) draw) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final image = await recorder.endRecording().toImage(width, height);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  testWidgets('logo pictures', (tester) async {
    await tester.runAsync(() async {
      final font = FontLoader('BarlowCondensed')
        ..addFont(File('assets/fonts/BarlowCondensed-SemiBold.ttf').readAsBytes().then((b) => ByteData.sublistView(b)));
      await font.load();
      final t = Tokens.light;

      for (final (folder, px) in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]) {
        await save('android/app/src/main/res/mipmap-$folder/ic_launcher.png', px, px, (canvas) {
          final size = px.toDouble();
          canvas.drawRRect(
            RRect.fromRectAndRadius(Offset.zero & Size.square(size), Radius.circular(size * 0.18)),
            Paint()..color = t.bg,
          );
          paintLogo(canvas, Offset(size / 2, size / 2), size * 1.3, LogoFrame.done, ink: t.ink, accent: t.accent);
        });
      }

      const size = 600;
      final frames = introDuration.inMilliseconds * 60 ~/ 1000;
      for (var i = 0; i <= frames + 30; i++) {
        final frame = LogoFrame.at(i / 60);
        await save('build/intro_frames/${i.toString().padLeft(4, '0')}.png', size, size, (canvas) {
          canvas.drawRect(const Rect.fromLTWH(0, 0, 600, 600), Paint()..color = t.bg);
          paintLogo(canvas, const Offset(300, 260), 440, frame, ink: t.ink, accent: t.accent);
          if (frame.name > 0) {
            final text = TextPainter(
              text: TextSpan(
                text: 'ANANTA',
                style: Type.title.copyWith(color: t.ink.withValues(alpha: frame.name), fontSize: 80, letterSpacing: 12),
              ),
              textDirection: TextDirection.ltr,
            )..layout();
            text.paint(canvas, Offset(300 - text.width / 2, 420 + 24 * (1 - frame.name)));
          }
        });
      }
    });
  });
}
