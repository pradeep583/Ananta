// SetTile: set number, "40 kg x 8" in big tabular numbers, the difficulty icon, and a 36 dp round
// tick (accent-filled when done) inside a 48 dp tap area.
import 'package:flutter/widgets.dart';

import '../domain/difficulty.dart';
import '../domain/log_rules.dart' show formatKg;
import '../tokens.dart';
import 'icons.dart';
import 'loader.dart' show tickDrawTime;
import 'panel.dart';
import 'press.dart';
import 'style_scope.dart';

export '../domain/log_rules.dart' show formatKg;

AkIcon difficultyIcon(Difficulty d) => switch (d) {
  Difficulty.easy => AkIcon.easy,
  Difficulty.good => AkIcon.good,
  Difficulty.hard => AkIcon.hard,
  Difficulty.failed => AkIcon.failed,
};

class SetTile extends StatelessWidget {
  const SetTile({
    super.key,
    required this.number,
    required this.kg,
    required this.reps,
    this.difficulty,
    this.done = false,
    this.onTick,
  });

  final int number, reps;
  final double kg;
  final Difficulty? difficulty;
  final bool done;
  final VoidCallback? onTick;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final text = '${formatKg(kg)} kg x $reps';
    return AkPanel(
      pressedTone: true,
      minHeight: 64,
      radius: t.radiusPanel,
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.xs),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              container: true,
              label: 'Set $number, $text${difficulty == null ? '' : ', ${difficulty!.label}'}',
              excludeSemantics: true,
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text('$number', style: t.numeric.copyWith(color: t.muted, fontSize: 20)),
                  ),
                  const SizedBox(width: Space.s),
                  Flexible(
                    child: Text(text, style: t.numeric.copyWith(color: t.ink, fontSize: 26)),
                  ),
                  if (difficulty != null) ...[
                    const SizedBox(width: Space.m),
                    Ico(difficultyIcon(difficulty!), size: 24, color: t.ink),
                  ],
                  const Spacer(),
                ],
              ),
            ),
          ),
          _Tick(done: done, onTap: onTick),
        ],
      ),
    );
  }
}

class _Tick extends StatefulWidget {
  const _Tick({required this.done, required this.onTap});

  final bool done;
  final VoidCallback? onTap;

  @override
  State<_Tick> createState() => _TickState();
}

class _TickState extends State<_Tick> with SingleTickerProviderStateMixin {
  // Already done when it first shows: no drawing. Saved just now: the mark draws in over 200 ms.
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: tickDrawTime,
    value: widget.done ? 1 : 0,
  );

  late final _curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void didUpdateWidget(_Tick old) {
    super.didUpdateWidget(old);
    if (widget.done && !old.done) {
      MediaQuery.disableAnimationsOf(context) ? _c.value = 1 : _c.forward(from: 0);
    } else if (!widget.done) {
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final done = widget.done;
    return AkPress(
      onTap: widget.onTap,
      label: done ? 'Done' : 'Mark done',
      selected: done,
      radius: 24,
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? t.accent : null,
              border: done ? null : Border.all(color: t.control, width: 2),
            ),
            child: SizedBox.square(
              dimension: 36,
              child: done
                  ? Center(
                      child: CustomPaint(size: const Size.square(20), painter: _CheckPainter(_curve, t.onAccent)),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// The check mark, drawn along its path as [progress] goes 0 to 1.
class _CheckPainter extends CustomPainter {
  _CheckPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .08, size.height * .55)
      ..lineTo(size.width * .38, size.height * .84)
      ..lineTo(size.width * .94, size.height * .2);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress.value),
      Paint()
        ..color = color
        ..strokeWidth = size.width * .14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.color != color;
}
