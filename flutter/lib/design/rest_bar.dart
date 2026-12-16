// AkRestBar: the docked rest card. A drawn ring countdown, "Rest", the time left, and 15 s less / 15 s more /
// Skip as pills. Top corners use the sheet radius.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'button.dart';
import 'icons.dart';
import 'style_scope.dart';

String _clock(Duration d) {
  final s = d.inSeconds < 0 ? 0 : d.inSeconds;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

class AkRestBar extends StatelessWidget {
  const AkRestBar({super.key, required this.left, required this.total, this.onMinus, this.onPlus, this.onSkip});

  final Duration left, total;
  final VoidCallback? onMinus, onPlus, onSkip;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final fraction = total.inMilliseconds <= 0 ? 0.0 : (left.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    final clock = _clock(left);
    final ring = SizedBox.square(
      dimension: 48,
      child: CustomPaint(painter: _RingPainter(fraction, t.accent, t.pressed)),
    );
    final time = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Rest', style: Type.caption.copyWith(color: t.muted)),
        Text(clock, style: Type.big.copyWith(color: t.ink)),
      ],
    );
    Widget minus() => AkIconButton(icon: AkIcon.remove, label: '15 seconds less', filled: true, onTap: onMinus);
    Widget plus() => AkIconButton(icon: AkIcon.add, label: '15 seconds more', filled: true, onTap: onPlus);
    Widget skip() => AkPill(label: 'Skip', onTap: onSkip, dense: true);
    final big = MediaQuery.textScalerOf(context).scale(14) > 16;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Semantics(
      container: true,
      label: 'Rest, $clock left',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(t.radiusSheet)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.l + bottom),
          child: big
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ring,
                        const SizedBox(width: Space.m),
                        Flexible(child: time),
                      ],
                    ),
                    const SizedBox(height: Space.m),
                    Wrap(spacing: Space.s, runSpacing: Space.s, children: [minus(), plus(), skip()]),
                  ],
                )
              : Row(
                  children: [
                    ring,
                    const SizedBox(width: Space.s),
                    Expanded(
                      child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: time),
                    ),
                    const SizedBox(width: Space.s),
                    minus(),
                    const SizedBox(width: Space.s),
                    plus(),
                    const SizedBox(width: Space.s),
                    skip(),
                  ],
                ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.fraction, this.fill, this.track);

  final double fraction;
  final Color fill, track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 7.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);
    if (fraction > 0) {
      canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * fraction, false, paint..color = fill);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction || old.fill != fill || old.track != track;
}
