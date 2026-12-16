// The Akhada mark: an "A" planted on the floor, its crossbar a loaded barbell. Original art.
// The same numbers make the app icon (res/drawable/ic_launcher_foreground.xml).
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens.dart';

/// The mark is drawn on a square this big, inside a circle of radius 33 at its centre.
const logoBox = 108.0;

const apex = Offset(54, 32), leftFoot = Offset(38, 77), rightFoot = Offset(70, 77);
const legWidth = 9.0, barY = 60.0, barHalf = 30.0, barWidth = 4.0, floorY = 81.0;

/// Plates from the middle outwards: centre x offset from 54, width and height.
const plates = [(22.0, 6.0, 24.0), (27.8, 4.5, 14.0)];

/// The full intro, once a day, and then the fade into the app.
const introDuration = Duration(milliseconds: 1900);
const introFade = Duration(milliseconds: 250);

/// Every other start: the finished mark fades in, then the app. 0.4 s together.
const shortIntroDuration = Duration(milliseconds: 200);
const shortIntroFade = Duration(milliseconds: 200);

double _span(double t, double from, double to, [Curve curve = Curves.easeOutCubic]) =>
    curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

/// Everything that moves, at a moment [seconds] into the intro. Pure, so it can be tested.
class LogoFrame {
  const LogoFrame({
    required this.legs,
    required this.bar,
    required this.innerPlate,
    required this.outerPlate,
    required this.squat,
    required this.floor,
    required this.name,
  });

  /// 0 to 1: how much of each part has arrived. [squat] is how deep the rep is.
  final double legs, bar, innerPlate, outerPlate, squat, floor, name;

  static LogoFrame at(double seconds) => LogoFrame(
    legs: _span(seconds, 0.05, 0.50, Curves.easeInOutCubic),
    bar: _span(seconds, 0.38, 0.65),
    innerPlate: _span(seconds, 0.55, 0.82),
    outerPlate: _span(seconds, 0.68, 0.95),
    // One rep once the bar is loaded: down, then up again. No bounce past standing.
    squat: math.sin(math.pi * _span(seconds, 0.98, 1.52, Curves.easeInOut)),
    floor: _span(seconds, 0.90, 1.25),
    name: _span(seconds, 1.18, 1.55),
  );

  static const done = LogoFrame(legs: 1, bar: 1, innerPlate: 1, outerPlate: 1, squat: 0, floor: 1, name: 1);

  /// The loading loop: the finished mark doing slow reps.
  static LogoFrame rep(double loop) => LogoFrame(
    legs: 1,
    bar: 1,
    innerPlate: 1,
    outerPlate: 1,
    squat: (1 - math.cos(2 * math.pi * loop)) / 2,
    floor: 1,
    name: 1,
  );
}

/// Draws the mark to fill a square of side [side] centred on [centre].
void paintLogo(
  Canvas canvas,
  Offset centre,
  double side,
  LogoFrame frame, {
  required Color ink,
  required Color accent,
}) {
  canvas.save();
  canvas.translate(centre.dx - side / 2, centre.dy - side / 2);
  canvas.scale(side / logoBox);

  final line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  if (frame.floor > 0) {
    canvas.drawLine(
      Offset(54 - 26 * frame.floor, floorY),
      Offset(54 + 26 * frame.floor, floorY),
      line
        ..color = ink.withValues(alpha: 0.35)
        ..strokeWidth = 2,
    );
  }

  // The rep: the body shortens towards the floor and the bar comes down with it.
  final lower = 1 - 0.16 * frame.squat;
  double y(double value) => floorY + (value - floorY) * lower;

  if (frame.legs > 0) {
    line
      ..color = ink
      ..strokeWidth = legWidth;
    for (final foot in [leftFoot, rightFoot]) {
      final from = Offset(foot.dx, y(foot.dy)), to = Offset(apex.dx, y(apex.dy));
      canvas.drawLine(from, Offset.lerp(from, to, frame.legs)!, line);
    }
  }

  final load = Paint()..color = accent;
  if (frame.bar > 0) {
    final half = barHalf * frame.bar;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(54, y(barY)), width: half * 2, height: barWidth),
        const Radius.circular(2),
      ),
      load,
    );
  }
  for (final (i, (offset, width, height)) in plates.indexed) {
    final arrived = i == 0 ? frame.innerPlate : frame.outerPlate;
    if (arrived == 0) continue;
    for (final side in [-1, 1]) {
      // Each plate slides in along the bar from further out, fading in.
      final x = 54 + side * (offset + 16 * (1 - arrived));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y(barY)), width: width, height: height),
          const Radius.circular(2),
        ),
        Paint()..color = accent.withValues(alpha: arrived),
      );
    }
  }
  canvas.restore();
}

class LogoPainter extends CustomPainter {
  LogoPainter(this.frame, this.tokens, {this.side, super.repaint});

  final LogoFrame Function() frame;
  final Tokens tokens;

  /// The drawn size of the whole 108 square; defaults to the shorter side of the canvas.
  final double? side;

  @override
  void paint(Canvas canvas, Size size) => paintLogo(
    canvas,
    size.center(Offset.zero),
    side ?? size.shortestSide,
    frame(),
    ink: tokens.ink,
    accent: tokens.accent,
  );

  @override
  bool shouldRepaint(LogoPainter old) => old.tokens != tokens || old.side != side;
}
