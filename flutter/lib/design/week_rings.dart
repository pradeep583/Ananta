// WeekRings: the week as seven rings, one per muscle. A ring fills as sets are done (accent), turns
// teal when the week's target is met, and shows a small teal dot when the muscle is rested and still
// has sets left. A muscle that is recovering is dimmed (advice only, never a lock). The fill takes
// 400 ms; reduced motion draws it at once. Nothing glows or casts a shadow.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'icons.dart';
import 'loader.dart' show barFillTime;
import 'style_scope.dart';

class RingItem {
  const RingItem({
    required this.icon,
    required this.label,
    required this.fraction,
    this.recovering = false,
    this.ready = false,
  });

  final AkIcon icon;

  /// Screen-reader text, e.g. "Chest, 6 of 10 sets".
  final String label;

  /// Done over target, 0 to 1.
  final double fraction;
  final bool recovering;

  /// Rested and still has sets to do this week.
  final bool ready;
}

class WeekRings extends StatelessWidget {
  const WeekRings({super.key, required this.items});

  final List<RingItem> items;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      runSpacing: Space.s,
      spacing: Space.xs,
      children: [for (final i in items) _Ring(item: i, still: still)],
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.item, required this.still});

  final RingItem item;
  final bool still;

  static const double size = 38;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final full = item.fraction >= 1;
    return Semantics(
      container: true,
      label: item.label,
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: item.fraction.clamp(0.0, 1.0)),
          duration: still ? Duration.zero : barFillTime,
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => CustomPaint(
            painter: _RingPainter(track: t.pressed, arc: full ? t.ready : t.accent, value: value),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Ico(item.icon, size: 20, color: item.recovering ? t.muted : t.ink),
                if (item.ready)
                  Positioned(
                    top: 1,
                    right: 1,
                    child: SizedBox(
                      width: 9,
                      height: 9,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: t.ready, shape: BoxShape.circle),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.track, required this.arc, required this.value});

  final Color track, arc;
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 4.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    if (value <= 0) return;
    final fill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = arc;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, fill);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.track != track || old.arc != arc;
}
