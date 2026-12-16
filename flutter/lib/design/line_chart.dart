// AkLineChart: a flat line chart. Gridlines in `divider`, a 3.5 dp line in `accentLine`, one accent end dot.
// No gradient, no glow, no shadow. The line draws in over 300 ms unless motion is reduced.
import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'style_scope.dart';

class AkLineChart extends StatefulWidget {
  const AkLineChart({
    super.key,
    required this.values,
    required this.summary,
    this.xLabels = const [],
    this.yMinLabel,
    this.yMaxLabel,
    this.height = 180,
    this.empty = false,
  });

  /// One value per point, oldest first. Empty draws the axes only.
  final List<double> values;

  /// Read by screen readers instead of the drawing.
  final String summary;

  /// First, middle and last labels under the x axis.
  final List<String> xLabels;
  final String? yMinLabel, yMaxLabel;
  final double height;

  /// A drawn empty chart: axes and gridlines, no line.
  final bool empty;

  @override
  State<AkLineChart> createState() => _AkLineChartState();
}

class _AkLineChartState extends State<AkLineChart> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (!_started) {
      _c.forward();
    }
    _started = true;
  }

  @override
  void didUpdateWidget(AkLineChart old) {
    super.didUpdateWidget(old);
    if (old.values != widget.values && !MediaQuery.disableAnimationsOf(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final labelStyle = Type.caption.copyWith(color: t.muted);
    return Semantics(
      container: true,
      image: true,
      label: widget.summary,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: widget.height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(widget.yMaxLabel ?? '', style: labelStyle),
                    Text(widget.yMinLabel ?? '', style: labelStyle),
                  ],
                ),
                const SizedBox(width: Space.s),
                Expanded(
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) => CustomPaint(
                      painter: _ChartPainter(
                        values: widget.empty ? const [] : widget.values,
                        progress: _c.value,
                        grid: t.divider,
                        line: t.accentLine,
                        dot: t.accent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.xLabels.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Space.xs),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: Space.s,
                runSpacing: Space.xs,
                children: [for (final s in widget.xLabels) Text(s, style: labelStyle)],
              ),
            ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.values,
    required this.progress,
    required this.grid,
    required this.line,
    required this.dot,
  });

  final List<double> values;
  final double progress;
  final Color grid, line, dot;

  static const _pad = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final f in const [0.0, 0.5, 1.0]) {
      final y = _pad + (size.height - 2 * _pad) * f;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    canvas.drawLine(Offset(0, 0), Offset(0, size.height), gridPaint);
    if (values.isEmpty) return;
    var lo = values.reduce((a, b) => a < b ? a : b);
    var hi = values.reduce((a, b) => a > b ? a : b);
    if (hi == lo) {
      lo -= 1;
      hi += 1;
    }
    final points = <Offset>[
      for (var i = 0; i < values.length; i++)
        Offset(
          values.length == 1 ? size.width / 2 : _pad + (size.width - 2 * _pad) * i / (values.length - 1),
          _pad + (size.height - 2 * _pad) * (1 - (values[i] - lo) / (hi - lo)),
        ),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (points.length > 1) {
      for (final PathMetric m in path.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * progress), stroke);
      }
    }
    // One accent dot at the newest point, once the line has reached it.
    if (progress >= 1 || points.length == 1) canvas.drawCircle(points.last, 6, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.values != values || old.progress != progress || old.grid != grid || old.line != line || old.dot != dot;
}
