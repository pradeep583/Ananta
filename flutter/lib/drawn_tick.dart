// A tick that draws itself in a fifth of a second, for "saved" and "added".
import 'package:flutter/widgets.dart';

class DrawnTick extends StatelessWidget {
  const DrawnTick({super.key, required this.color, this.size = 18});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
    builder: (context, value, _) => CustomPaint(size: Size.square(size), painter: _Painter(value, color)),
  );
}

class _Painter extends CustomPainter {
  const _Painter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .08, size.height * .55)
      ..lineTo(size.width * .38, size.height * .84)
      ..lineTo(size.width * .94, size.height * .2);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = color
        ..strokeWidth = size.width * .16
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_Painter old) => old.progress != progress || old.color != color;
}
