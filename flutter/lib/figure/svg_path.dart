// Reads the small subset of SVG path syntax the figure art uses.
import 'dart:ui';

final _tokens = RegExp(r'[MLCAZ]|-?(?:\d+\.?\d*|\.\d+)');

Path parsePath(String d) {
  final t = _tokens.allMatches(d).map((m) => m.group(0)!).toList();
  final path = Path();
  var i = 0;
  var command = '';
  double next() => double.parse(t[i++]);
  Offset point() => Offset(next(), next());
  while (i < t.length) {
    if ('MLCAZ'.contains(t[i])) command = t[i++];
    switch (command) {
      case 'M':
        final p = point();
        path.moveTo(p.dx, p.dy);
      case 'L':
        final p = point();
        path.lineTo(p.dx, p.dy);
      case 'C':
        final a = point(), b = point(), c = point();
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, c.dx, c.dy);
      case 'A':
        final radius = Radius.elliptical(next(), next());
        final rotation = next();
        final large = next() == 1, sweep = next() == 1;
        path.arcToPoint(point(), radius: radius, rotation: rotation, largeArc: large, clockwise: sweep);
      case 'Z':
        path.close();
        command = '';
      default:
        throw FormatException('Unsupported path data', d);
    }
  }
  return path;
}
