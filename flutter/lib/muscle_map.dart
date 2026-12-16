// Original front and back views. Main muscles are solid, helping ones striped.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'domain/exercises.dart';
import 'figure/svg_path.dart';
import 'tokens.dart';

// Left half on a 100 x 206 canvas; the right half is mirrored.
/// Region paths of the left half on a 100 x 206 canvas (public for the body map).
const muscleShapes = {
  Muscle.chest: 'M49 42 C40 39 33 43 33 50 C35 58 43 61 49 57 Z',
  Muscle.frontShoulders: 'M33 37 C27 38 24 44 24 51 C28 51 33 46 36 40 Z',
  Muscle.biceps: 'M30 49 C26 54 23 64 23 72 C28 69 32 60 33 52 Z',
  Muscle.abs: 'M42 62 L49 62 L49 98 L43 93 Z',
  Muscle.quadriceps: 'M37 108 C33 124 35 144 39 154 C44 152 46 134 45 112 Z',
  Muscle.innerThighs: 'M46.5 112 L49.5 112 C49 124 48 134 46 140 Z',
  Muscle.upperBack: 'M49 34 L36 39 C40 47 45 53 49 58 Z',
  Muscle.lats: 'M34 47 C35 60 39 74 46 82 L49 63 C45 57 40 50 34 47 Z',
  Muscle.triceps: 'M26 48 C21 56 19 68 20 76 C25 72 29 62 30 50 Z',
  Muscle.lowerBack: 'M49 72 C44 74 42 84 43 94 L49 96 Z',
  Muscle.glutes: 'M49 99 C41 97 35 102 36 111 C38 118 45 119 49 115 Z',
  Muscle.hamstrings: 'M37 121 C35 134 37 148 40 156 C45 152 47 136 47 121 Z',
};

/// The trunk outline on the same canvas.
const bodyTrunk = 'M45 26 L55 26 L55 34 L70 38 C73 50 66 66 62 84 L65 108 L35 108 L38 84 C34 66 27 50 30 38 L45 34 Z';

class _BodyPainter extends CustomPainter {
  const _BodyPainter(this.front, this.main, this.helping, this.tokens, [this.heat = const {}]);

  final bool front;
  final Set<Muscle> main, helping;

  /// Steps 1 to 3, used instead of main and helping.
  final Map<Muscle, int> heat;
  final Tokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final body = Paint()..color = tokens.divider;
    canvas.drawCircle(const Offset(50, 17), 11, body);
    canvas.drawPath(parsePath(bodyTrunk), body);
    final limbs = Paint()
      ..color = tokens.divider
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final half in [false, true]) {
      canvas.save();
      if (half) {
        canvas.translate(100, 0);
        canvas.scale(-1, 1);
      }
      canvas.drawPath(parsePath('M30 43 L23 76 L17 112'), limbs..strokeWidth = 10);
      canvas.drawPath(parsePath('M42 108 L42 156 L41 198'), limbs..strokeWidth = 14);
      for (final entry in muscleShapes.entries.where((e) => e.key.front == front)) {
        final path = parsePath(entry.value);
        final step = heat[entry.key] ?? 0;
        if (step > 0) {
          canvas.drawPath(path, Paint()..color = heatColor(tokens, step));
        } else if (main.contains(entry.key)) {
          canvas.drawPath(path, Paint()..color = tokens.accent);
        } else if (helping.contains(entry.key)) {
          _stripe(canvas, path);
        }
      }
      canvas.restore();
    }
    if (!front) {
      canvas.drawPath(
        parsePath('M50 34 L50 96'),
        Paint()
          ..color = tokens.bg
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke,
      );
    }
  }

  void _stripe(Canvas canvas, Path path) {
    final line = Paint()
      ..color = tokens.accentLine
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    canvas.save();
    canvas.clipPath(path);
    final box = path.getBounds();
    for (var x = box.left - box.height; x < box.right; x += 3.4) {
      canvas.drawLine(Offset(x, box.bottom), Offset(x + box.height, box.top), line);
    }
    canvas.restore();
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(_BodyPainter old) =>
      old.main != main || old.helping != helping || old.tokens != tokens || !mapEquals(old.heat, heat);
}

/// One hue, stronger with more sets. The list under the map carries the numbers.
Color heatColor(Tokens t, int step) => Color.lerp(t.divider, t.accentLine, step / 3)!;

class HeatMap extends StatelessWidget {
  const HeatMap({super.key, required this.heat});

  final Map<Muscle, int> heat;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final front in [true, false])
            Expanded(
              child: Column(
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 128),
                    child: AspectRatio(
                      aspectRatio: 100 / 206,
                      child: CustomPaint(painter: _BodyPainter(front, const {}, const {}, t, heat)),
                    ),
                  ),
                  Text(front ? 'Front' : 'Back', style: Type.caption.copyWith(color: t.muted)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class MuscleMap extends StatelessWidget {
  const MuscleMap({super.key, required this.main, required this.helping});

  final Set<Muscle> main, helping;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    String names(Set<Muscle> set) => set.map((m) => m.label).join(', ');
    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final front in [true, false])
                Expanded(
                  child: Column(
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 144),
                        child: AspectRatio(
                          aspectRatio: 100 / 206,
                          child: CustomPaint(painter: _BodyPainter(front, main, helping, t)),
                        ),
                      ),
                      Text(front ? 'Front' : 'Back', style: Type.caption.copyWith(color: t.muted)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        for (final (title, set, solid) in [('Main', main, true), ('Helping', helping, false)])
          if (set.isNotEmpty)
            MergeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: Space.s),
                decoration: BoxDecoration(
                  // Only between the two rows; the section below draws its own line.
                  border: title == 'Main' && helping.isNotEmpty ? Border(bottom: BorderSide(color: t.divider)) : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: Space.xs, right: Space.s),
                      width: Space.l,
                      height: Space.l,
                      decoration: BoxDecoration(
                        color: solid ? t.accent : null,
                        border: Border.all(color: t.accentLine),
                      ),
                      child: solid ? null : CustomPaint(painter: _SwatchStripes(t.accentLine)),
                    ),
                    SizedBox(
                      width: MediaQuery.textScalerOf(context).scale(72),
                      child: Text(title, style: Type.body.copyWith(fontWeight: FontWeight.w600)),
                    ),
                    Expanded(child: Text(names(set), style: Type.body)),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _SwatchStripes extends CustomPainter {
  const _SwatchStripes(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final line = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (var x = -size.height; x < size.width; x += 5) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), line);
    }
  }

  @override
  bool shouldRepaint(_SwatchStripes old) => old.color != color;
}
