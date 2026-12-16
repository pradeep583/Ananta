import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'pose.dart';
import 'scene.dart';
import 'svg_path.dart';

// Paths are parsed once and reused every frame.
final Map<Exercise, List<(Part, List<(Layer, Path)>)>> _cache = {};

List<(Part, List<(Layer, Path)>)> _partsOf(Exercise exercise) => _cache.putIfAbsent(
  exercise,
  () => [
    for (final p in sceneOf(exercise)) (p, [for (final l in p.layers) (l, parsePath(l.d))]),
  ],
);

/// Repaints from the animation alone; no widget is rebuilt while it loops.
class FigurePainter extends CustomPainter {
  FigurePainter(this.exercise, this.progress, this.tokens, {this.fixedDepth}) : super(repaint: progress);

  final Exercise exercise;
  final Animation<double> progress;
  final Tokens tokens;

  /// Set for the still "start" and "bottom" pictures.
  final double? fixedDepth;

  Color _color(Tone tone) => switch (tone) {
    Tone.skin => tokens.skin,
    Tone.ink => tokens.ink,
    Tone.accent => tokens.accent,
    Tone.floor => tokens.control,
    Tone.pad => tokens.pressed,
    Tone.ground => tokens.bg,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final depth = fixedDepth ?? depthAt(progress.value);
    final effort = fixedDepth == null ? effortAt(progress.value) : (depth > 0.5 ? 1.0 : 0.75);
    final zoom = zoomOf(exercise);
    canvas.scale(size.width / stageWidth);
    canvas.translate(zoomAnchorX, zoomAnchorY);
    canvas.scale(zoom);
    canvas.translate(-zoomAnchorX, -zoomAnchorY);

    final paint = Paint()..strokeCap = StrokeCap.round;
    for (final (part, layers) in _partsOf(exercise)) {
      if (part.line?.call(depth) case (final from, final to)) {
        final layer = layers.first.$1;
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = layer.width
          ..color = _color(layer.stroke!);
        canvas.drawLine(Offset(from.$1, from.$2), Offset(to.$1, to.$2), paint);
        continue;
      }
      final at = part.at?.call(depth) ?? Placed.none;
      canvas.save();
      canvas.translate(at.x, at.y);
      canvas.rotate(at.degrees * 3.141592653589793 / 180);
      for (final (layer, path) in layers) {
        final alpha = layer.alpha * (part.effort ? effort : 1);
        if (layer.fill != null) {
          paint
            ..style = PaintingStyle.fill
            ..color = _color(layer.fill!).withValues(alpha: alpha);
          canvas.drawPath(path, paint);
        }
        if (layer.stroke != null) {
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = layer.width
            ..color = _color(layer.stroke!).withValues(alpha: alpha);
          canvas.drawPath(path, paint);
        }
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(FigurePainter old) =>
      old.exercise != exercise || old.tokens != tokens || old.fixedDepth != fixedDepth;
}
