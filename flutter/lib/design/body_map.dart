// BodyMap: the clean front and back body (body_art.dart), regions in 7 groups (D8, D17). Each group is
// filled by its level. Flat: no gradient, glow or shadow. Taps use Path.contains, with a 48 dp slop.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../domain/exercises.dart';
import '../domain/muscle_groups.dart';
import '../domain/training.dart';
import '../tokens.dart';
import 'body_art.dart';
import 'loader.dart' show mapFillTime;
import 'button.dart';
import 'style_scope.dart';

/// The fill step (0 to 4) for a group: 0 when it has no sets ever, 1 at level 1, 2 at level 2,
/// 3 at levels 3 and 4, 4 at level 5 and above. Pure.
int fillStep({required int level, required bool hasSets}) {
  if (!hasSets) return 0;
  if (level >= 5) return 4;
  if (level >= 3) return 3;
  return level <= 1 ? 1 : 2;
}

/// The step on screen part-way through a change: [from] to [to] at [t] (0 to 1). Pure.
double shownStep(double from, double to, double t) => from + (to - from) * t;

/// True when any set (warm-ups excluded) works a muscle of [group], as main or helping.
bool groupHasSets(Iterable<SetRecord> sets, MuscleGroup7 group) => sets.any(
  (s) => !s.warmUp && (s.exercise.main.any(group.muscles.contains) || s.exercise.helping.any(group.muscles.contains)),
);

MuscleGroup7 groupOfMuscle(Muscle m) => MuscleGroup7.values.firstWhere((g) => g.muscles.contains(m));

/// Fill ramp for the body: step 0 is the silhouette tone, then four steps towards the accent. The first
/// step is lifted so it stays 3:1 against the card in dark mode (see docs/icon-spec.md, U1 notes).
Color bodyFill(Tokens t, int step) => bodyFillAt(t, step.toDouble());

/// [bodyFill] between steps: fades in from nothing below step 1, a blend above.
Color bodyFillAt(Tokens t, double step) {
  final dark = t.bg.computeLuminance() < 0.5;
  final mix = dark ? const [0.0, 0.5, 0.72, 0.9, 1.0] : const [0.0, 0.32, 0.52, 0.76, 1.0];
  Color at(int s) {
    final m = mix[s.clamp(0, 4)];
    // Dark: the top step is a lighter tint of the accent so Lv 5+ reads apart from Lv 3 to 4.
    if (dark && s >= 4) return Color.lerp(t.accent, t.ink, 0.38)!;
    return Color.lerp(t.pressed, t.accent, m)!;
  }

  if (step <= 0) return t.pressed;
  if (step < 1) return Color.lerp(t.pressed, at(1), step)!;
  final lo = step.floor().clamp(1, 4), hi = step.ceil().clamp(1, 4);
  return Color.lerp(at(lo), at(hi), step - lo)!;
}

/// Paints the body on a 100 x 206 canvas scaled to [size]. [steps] are 0 to 4 per group (fractions
/// allowed, for the fill animation). [outline] draws a thin `control` line round regions with no fill.
void paintBodyArt(
  Canvas canvas,
  Size size, {
  required bool front,
  required Tokens tokens,
  Map<MuscleGroup7, double> steps = const {},
  bool outline = true,
}) {
  final k = size.width / bodyCanvas.width;
  canvas.save();
  canvas.scale(k);
  canvas.drawPath(silhouette, Paint()..color = tokens.pressed);
  final line = Paint()
    ..color = tokens.control.withValues(alpha: 0.7)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1 / k;
  for (final e in (front ? frontRegions : backRegions).entries) {
    final step = steps[e.key] ?? 0;
    for (final path in e.value) {
      if (step > 0) {
        canvas.drawPath(path, Paint()..color = bodyFillAt(tokens, step));
      } else if (outline) {
        canvas.drawPath(path, line);
      }
    }
  }
  canvas.restore();
}

/// The body as a plain painter, for sheets and previews. [BodyMap] is the tappable widget.
class BodyArtPainter extends CustomPainter {
  const BodyArtPainter({required this.front, required this.tokens, this.steps = const {}, this.outline = true});

  final bool front, outline;
  final Tokens tokens;
  final Map<MuscleGroup7, int> steps;

  @override
  void paint(Canvas canvas, Size size) => paintBodyArt(
    canvas,
    size,
    front: front,
    tokens: tokens,
    steps: {for (final e in steps.entries) e.key: e.value.toDouble()},
    outline: outline,
  );

  @override
  bool shouldRepaint(BodyArtPainter old) =>
      old.front != front || old.tokens != tokens || old.outline != outline || !mapEquals(old.steps, steps);
}

class BodyMap extends StatefulWidget {
  const BodyMap({
    super.key,
    required this.steps,
    required this.onTap,
    this.flat = false,
    this.levels,
    this.legend = false,
  });

  /// 0 to 4 per group; a missing group counts as 0.
  final Map<MuscleGroup7, int> steps;
  final ValueChanged<MuscleGroup7> onTap;

  /// Outlines only (game off or calm). Regions stay tappable.
  final bool flat;

  /// Levels for the screen-reader labels ("Chest, level 3"). Null: the label is the name only.
  final Map<MuscleGroup7, int>? levels;

  /// Four swatches under the map: Lv 1, 2, 3-4, 5+.
  final bool legend;

  @override
  State<BodyMap> createState() => _BodyMapState();
}

class _BodyMapState extends State<BodyMap> with SingleTickerProviderStateMixin {
  bool _front = true;

  // Fills ease from the steps shown before to the new ones over 260 ms. First time: from empty.
  late final AnimationController _c = AnimationController(vsync: this, duration: mapFillTime);
  late final CurvedAnimation _curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  Map<MuscleGroup7, double> _from = const {};
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    MediaQuery.disableAnimationsOf(context) ? _c.value = 1 : _c.forward();
  }

  @override
  void didUpdateWidget(BodyMap old) {
    super.didUpdateWidget(old);
    if (mapEquals(old.steps, widget.steps)) return;
    // Start from what is on screen now, so a change mid-way does not jump.
    _from = {
      for (final g in MuscleGroup7.values) g: shownStep(_from[g] ?? 0, (old.steps[g] ?? 0).toDouble(), _curve.value),
    };
    MediaQuery.disableAnimationsOf(context) ? _c.value = 1 : _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final big = MediaQuery.textScalerOf(context).scale(16) > 24;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AkPill(label: 'Front', selected: _front, onTap: () => setState(() => _front = true)),
            const SizedBox(width: Space.s),
            AkPill(label: 'Back', selected: !_front, onTap: () => setState(() => _front = false)),
          ],
        ),
        const SizedBox(height: Space.m),
        LayoutBuilder(
          builder: (context, box) {
            final width = math.min(box.maxWidth.isFinite ? box.maxWidth : 200.0, big ? 150.0 : 200.0);
            final size = Size(width, width * bodyCanvas.height / bodyCanvas.width);
            final painter = _MapPainter(
              front: _front,
              steps: widget.steps,
              from: _from,
              progress: _curve,
              levels: widget.levels,
              flat: widget.flat,
              tokens: t,
              onTapGroup: widget.onTap,
              direction: Directionality.of(context),
            );
            return SizedBox(
              width: size.width,
              height: size.height,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) {
                  final hit = painter.hit(d.localPosition, size);
                  if (hit != null) widget.onTap(hit);
                },
                child: CustomPaint(size: size, painter: painter),
              ),
            );
          },
        ),
        if (widget.legend) ...[const SizedBox(height: Space.m), _Legend(tokens: t)],
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.tokens});

  final Tokens tokens;

  @override
  Widget build(BuildContext context) {
    const labels = ['Lv 1', '2', '3-4', '5+'];
    return Semantics(
      label: 'Fuller means a higher level: Lv 1, 2, 3 to 4, 5 and above',
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: Space.m,
        runSpacing: Space.xs,
        children: [
          for (var i = 0; i < 4; i++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 16, height: 16, color: bodyFill(tokens, i + 1)),
                const SizedBox(width: Space.xs),
                Text(labels[i], style: Type.caption.copyWith(color: tokens.muted)),
              ],
            ),
        ],
      ),
    );
  }
}

class _Hit {
  _Hit(this.group, this.paths) : bounds = paths.map((p) => p.getBounds()).reduce((a, b) => a.expandToInclude(b));
  final MuscleGroup7 group;
  final List<Path> paths;
  final Rect bounds;
}

final Map<bool, List<_Hit>> _hits = {
  for (final front in [true, false])
    front: [
      for (final g in MuscleGroup7.values)
        if ((front ? frontRegions : backRegions)[g] case final paths?) _Hit(g, paths),
    ],
};

class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.front,
    required this.steps,
    required this.from,
    required this.progress,
    required this.levels,
    required this.flat,
    required this.tokens,
    required this.onTapGroup,
    required this.direction,
  }) : super(repaint: progress);

  final bool front, flat;
  final Map<MuscleGroup7, int> steps;
  final Map<MuscleGroup7, double> from;
  final Animation<double> progress;
  final Map<MuscleGroup7, int>? levels;
  final Tokens tokens;
  final ValueChanged<MuscleGroup7> onTapGroup;
  final TextDirection direction;

  static const _minTarget = 48.0;

  Iterable<MuscleGroup7> get _groups => _hits[front]!.map((h) => h.group);

  /// The group's anchor for the screen reader: the bounds of all its regions.
  Rect _anchor(MuscleGroup7 g) => _hits[front]!.firstWhere((h) => h.group == g).bounds;

  /// The group tapped at [p] (widget pixels), or null. A direct hit wins; otherwise the nearest
  /// region centre within 24 dp counts, so thin regions stay easy to tap.
  MuscleGroup7? hit(Offset p, Size size) {
    final k = size.width / bodyCanvas.width;
    final u = Offset(p.dx / k, p.dy / k);
    for (final h in _hits[front]!) {
      if (h.paths.any((path) => path.contains(u))) return h.group;
    }
    MuscleGroup7? best;
    var bestD = double.infinity;
    for (final h in _hits[front]!) {
      for (final path in h.paths) {
        final d = (path.getBounds().center - u).distance * k;
        if (d <= _minTarget / 2 && d < bestD) {
          bestD = d;
          best = h.group;
        }
      }
    }
    return best;
  }

  @override
  void paint(Canvas canvas, Size size) {
    paintBodyArt(
      canvas,
      size,
      front: front,
      tokens: tokens,
      steps: {
        for (final g in MuscleGroup7.values)
          g: flat ? 0.0 : shownStep(from[g] ?? 0, (steps[g] ?? 0).toDouble(), progress.value),
      },
    );
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
    final k = size.width / bodyCanvas.width;
    return [
      for (final g in _groups)
        () {
          final b = _anchor(g);
          final w = math.max(b.width * k, _minTarget);
          final h = math.max(b.height * k, _minTarget);
          final level = levels?[g];
          return CustomPainterSemantics(
            key: ValueKey('${front ? 'f' : 'b'}-${g.name}'),
            rect: Rect.fromCenter(center: b.center * k, width: w, height: h),
            properties: SemanticsProperties(
              textDirection: direction,
              label: level == null ? g.label : '${g.label}, level $level',
              button: true,
              onTap: () => onTapGroup(g),
            ),
          );
        }(),
    ];
  };

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.front != front ||
      old.flat != flat ||
      old.tokens != tokens ||
      !mapEquals(old.steps, steps) ||
      !mapEquals(old.from, from);

  @override
  bool shouldRebuildSemantics(_MapPainter old) => old.front != front || !mapEquals(old.levels, levels);
}
