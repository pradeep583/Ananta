// The 52 Akhada icons (docs/icon-spec.md), drawn from path data on a 24 x 24 grid.
// Stroke is size / 12, round caps, mitred joins in Chalk and round joins in Mitti.
// Paths use only M L C A Z (see lib/figure/svg_path.dart). No fills except the growth dot and the
// seven muscle icons (D16): a small body from body_art.dart with the named region filled.
import 'package:flutter/widgets.dart';

import '../domain/muscle_groups.dart';
import '../figure/svg_path.dart';
import '../tokens.dart';
import 'body_art.dart';
import 'style_scope.dart';

enum AkIcon {
  // Tabs
  today('Today'),
  muscles('Muscles'),
  growth('Growth'),
  you('You'),
  // Muscle groups
  chest('Chest'),
  back('Back'),
  shoulders('Shoulders'),
  biceps('Biceps'),
  triceps('Triceps'),
  legs('Legs'),
  core('Core'),
  // Equipment
  machine('Machine'),
  dumbbell('Dumbbell'),
  barbell('Barbell'),
  cable('Cable'),
  bodyweight('Bodyweight'),
  // Set difficulty
  easy('Easy'),
  good('Good'),
  hard('Hard'),
  failed('Too heavy'),
  // Exercise level
  levelEasy('Easy exercise'),
  levelMedium('Medium exercise'),
  levelHard('Hard exercise'),
  // Fuel
  preWorkout('Before workout'),
  postWorkout('After workout'),
  meal('Meal'),
  skipMeal('Skip meal'),
  // Rank
  rankBronze('Bronze'),
  rankSilver('Silver'),
  rankGold('Gold'),
  rankPlatinum('Platinum'),
  rankDiamond('Diamond'),
  levelRing('Level'),
  // Actions
  goBack('Back'),
  goForward('Forward'),
  close('Close'),
  add('Add'),
  remove('Remove'),
  check('Done'),
  swap('Swap'),
  skip('Skip'),
  note('Note'),
  timer('Timer'),
  more('More'),
  filter('Filter'),
  search('Search'),
  info('Info'),
  // States
  restDay('Rest day'),
  offline('Offline'),
  error('Error'),
  empty('Empty'),
  // Settings (added in U1; wired by the screens agent)
  settings('Settings'),
  up('Up'),
  down('Down');

  const AkIcon(this.label);

  /// Plain name, usable as a screen-reader label.
  final String label;
}

class _Def {
  const _Def(this.paths, {this.circles = const [], this.dot, this.body});

  /// Drawn in the main colour.
  final List<String> paths;

  /// Circles (cx, cy, r) in the main colour, stroked.
  final List<(double, double, double)> circles;

  /// The single solid 3 dp dot (cx, cy).
  final (double, double)? dot;

  /// A muscle icon (D16): the body art cropped to the group, the group's regions solid.
  final MuscleGroup7? body;
}

const _torso = 'M6 4 L18 4 L21 7 L21 12 L18 12 L18 21 L6 21 L6 12 L3 12 L3 7 Z';
const _shield = 'M12 3 L19 6 L19 13 L12 21 L5 13 L5 6 Z';
const _bowl = 'M4 14 L20 14 A8 6 0 0 1 4 14 Z';

const Map<AkIcon, _Def> _defs = {
  // Tabs
  AkIcon.today: _Def(['M3 12 L21 12', 'M6 7 L6 17', 'M9 9 L9 15', 'M15 9 L15 15', 'M18 7 L18 17']),
  AkIcon.muscles: _Def([_torso, 'M12 4 L12 21', 'M6 10 L18 10']),
  AkIcon.growth: _Def(['M3 19 L9 13 L13 16 L19 7'], dot: (19, 7)),
  AkIcon.you: _Def(['M4 21 L6 17 L9 15 L15 15 L18 17 L20 21'], circles: [(12, 8, 4)]),
  // Muscle groups
  AkIcon.chest: _Def([], body: MuscleGroup7.chest),
  AkIcon.back: _Def([], body: MuscleGroup7.back),
  AkIcon.shoulders: _Def([], body: MuscleGroup7.shoulders),
  AkIcon.biceps: _Def([], body: MuscleGroup7.biceps),
  AkIcon.triceps: _Def([], body: MuscleGroup7.triceps),
  AkIcon.legs: _Def([], body: MuscleGroup7.legs),
  AkIcon.core: _Def([], body: MuscleGroup7.core),
  // Equipment
  AkIcon.machine: _Def(['M4 21 L20 21', 'M7 21 L7 4 L17 4 L17 21', 'M10 8 L14 8', 'M10 11 L14 11', 'M10 14 L14 14']),
  AkIcon.dumbbell: _Def(['M3 10 L3 14', 'M6 7 L6 17', 'M6 12 L18 12', 'M18 7 L18 17', 'M21 10 L21 14']),
  AkIcon.barbell: _Def(['M2 12 L22 12', 'M4 8 L4 16', 'M7 5 L7 19', 'M17 5 L17 19', 'M20 8 L20 16']),
  AkIcon.cable: _Def(['M12 2 L12 4', 'M12 10 L12 16', 'M8 17 L16 17'], circles: [(12, 7, 3)]),
  AkIcon.bodyweight: _Def(
    ['M12 8 L12 15', 'M6 11 L12 9 L18 11', 'M12 15 L8 21', 'M12 15 L16 21'],
    circles: [(12, 5, 2.5)],
  ),
  // Set difficulty (shape differs, colour is never the only signal)
  AkIcon.easy: _Def(['M12 19 L12 7', 'M4 21 L20 21']),
  AkIcon.good: _Def(['M9 19 L9 7', 'M15 19 L15 7', 'M4 21 L20 21']),
  AkIcon.hard: _Def(['M6 19 L6 7', 'M12 19 L12 7', 'M18 19 L18 7', 'M4 21 L20 21']),
  AkIcon.failed: _Def(['M5 19 L5 7', 'M10 19 L10 7', 'M14 8 L20 14', 'M20 8 L14 14', 'M4 21 L20 21']),
  // Exercise level
  AkIcon.levelEasy: _Def(['M6 15 L12 9 L18 15']),
  AkIcon.levelMedium: _Def(['M6 11 L12 6 L18 11', 'M6 17 L12 12 L18 17']),
  AkIcon.levelHard: _Def(['M6 9 L12 4 L18 9', 'M6 14 L12 9 L18 14', 'M6 19 L12 14 L18 19']),
  // Fuel
  AkIcon.preWorkout: _Def([_bowl, 'M12 3 L12 4.5', 'M7 8 L8.5 8', 'M15.5 8 L17 8'], circles: [(12, 8, 2.5)]),
  AkIcon.postWorkout: _Def([_bowl, 'M9 8 L11 10 L15 5']),
  AkIcon.meal: _Def([_bowl, 'M9 5 L9 9', 'M15 5 L15 9']),
  AkIcon.skipMeal: _Def([_bowl, 'M4 4 L20 20']),
  // Rank: one shield outline, 1 to 5 pips inside so the order reads without colour.
  AkIcon.rankBronze: _Def([_shield], circles: [(12, 11, 0.6)]),
  AkIcon.rankSilver: _Def([_shield], circles: [(9.5, 11, 0.6), (14.5, 11, 0.6)]),
  AkIcon.rankGold: _Def([_shield], circles: [(12, 8, 0.6), (9, 13, 0.6), (15, 13, 0.6)]),
  AkIcon.rankPlatinum: _Def(
    [_shield],
    circles: [(9.5, 8.5, 0.6), (14.5, 8.5, 0.6), (9.5, 13.5, 0.6), (14.5, 13.5, 0.6)],
  ),
  AkIcon.rankDiamond: _Def(
    [_shield],
    circles: [(12, 7.5, 0.6), (8.5, 11, 0.6), (15.5, 11, 0.6), (10, 15, 0.6), (14, 15, 0.6)],
  ),
  AkIcon.levelRing: _Def([], circles: [(12, 12, 9)]),
  // Actions
  AkIcon.goBack: _Def(['M15 5 L8 12 L15 19']),
  AkIcon.goForward: _Def(['M9 5 L16 12 L9 19']),
  AkIcon.close: _Def(['M6 6 L18 18', 'M18 6 L6 18']),
  AkIcon.add: _Def(['M12 5 L12 19', 'M5 12 L19 12']),
  AkIcon.remove: _Def(['M5 12 L19 12']),
  AkIcon.up: _Def(['M6 15 L12 9 L18 15']),
  AkIcon.down: _Def(['M6 9 L12 15 L18 9']),
  AkIcon.check: _Def(['M5 12 L10 17 L19 7']),
  AkIcon.swap: _Def(['M4 8 L19 8', 'M15 4 L19 8 L15 12', 'M20 16 L5 16', 'M9 12 L5 16 L9 20']),
  AkIcon.skip: _Def(['M5 5 L13 12 L5 19 Z', 'M18 5 L18 19']),
  AkIcon.note: _Def(['M6 3 L6 21 L18 21 L18 8 L13 3 Z', 'M9 13 L15 13', 'M9 17 L15 17']),
  AkIcon.timer: _Def(['M9 3 L15 3', 'M12 14 L12 10'], circles: [(12, 14, 7)]),
  AkIcon.more: _Def(['M5 12 L5.01 12', 'M12 12 L12.01 12', 'M19 12 L19.01 12']),
  AkIcon.filter: _Def(['M3 5 L21 5 L14 13 L14 20 L10 18 L10 13 Z']),
  AkIcon.search: _Def(['M15 15 L21 21'], circles: [(10, 10, 6)]),
  AkIcon.info: _Def(['M12 11 L12 17', 'M12 7.5 L12 7.51'], circles: [(12, 12, 9)]),
  // States
  AkIcon.restDay: _Def(['M12 3 A9 9 0 0 0 12 21 A5 9 0 0 1 12 3 Z']),
  AkIcon.offline: _Def(['M6 18 L18 18 C21 18 21 11 17 11 C17 7 9 7 8 11 C4 11 3 18 6 18 Z', 'M4 4 L20 20']),
  AkIcon.error: _Def(['M12 3 L22 20 L2 20 Z', 'M12 9 L12 14', 'M12 17 L12 17.01']),
  AkIcon.empty: _Def(['M4 11 L4 20 L20 20 L20 11', 'M4 11 L8 6', 'M20 11 L16 6', 'M9 11 L15 11']),
  // Settings: two sliders, a ring knob on each line.
  AkIcon.settings: _Def(
    ['M3 8 L12.5 8', 'M17.5 8 L21 8', 'M3 16 L6.5 16', 'M11.5 16 L21 16'],
    circles: [(15, 8, 2.5), (9, 16, 2.5)],
  ),
};

/// Geometry helpers, public so tests can check the live area.
abstract final class AkIconGeometry {
  static const grid = 24.0;
  static const liveMin = 2.0, liveMax = 22.0;

  /// Stroke width for an icon drawn at [size].
  static double stroke(double size) => size / 12;

  /// Bounds of the centre lines (and circles and the dot) on the 24 grid, curves sampled.
  static Rect bounds(AkIcon icon) {
    final def = _defs[icon]!;
    if (def.body != null) return const Rect.fromLTRB(liveMin, liveMin, liveMax, liveMax);
    Rect? box;
    void add(Offset p) {
      box = box == null ? Rect.fromLTWH(p.dx, p.dy, 0, 0) : box!.expandToInclude(Rect.fromLTWH(p.dx, p.dy, 0, 0));
    }

    for (final d in def.paths) {
      for (final m in parsePath(d).computeMetrics()) {
        for (var i = 0; i <= 40; i++) {
          add(m.getTangentForOffset(m.length * i / 40)!.position);
        }
      }
    }
    for (final (x, y, r) in def.circles) {
      add(Offset(x - r, y - r));
      add(Offset(x + r, y + r));
    }
    if (def.dot != null) add(Offset(def.dot!.$1, def.dot!.$2));
    return box!;
  }

  static int get count => _defs.length;
}

class Ico extends StatelessWidget {
  const Ico(this.icon, {super.key, this.size = 24, this.color, this.semanticLabel});

  final AkIcon icon;
  final double size;
  final Color? color;

  /// Screen-reader name. Null marks the icon decorative (hidden from the screen reader).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final painter = AkIconPainter(icon, color: color ?? t.ink, ghost: t.muted, round: t.style == AppStyle.mitti);
    final drawn = SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: painter, size: Size.square(size)),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: drawn);
    return Semantics(label: semanticLabel, image: true, excludeSemantics: true, child: drawn);
  }
}

class AkIconPainter extends CustomPainter {
  const AkIconPainter(this.icon, {required this.color, required this.ghost, required this.round});

  final AkIcon icon;
  final Color color, ghost;
  final bool round;

  /// The stroke this painter uses at [size].
  double strokeAt(double size) => AkIconGeometry.stroke(size);

  @override
  void paint(Canvas canvas, Size size) {
    final def = _defs[icon]!;
    final k = size.width / AkIconGeometry.grid;
    canvas.scale(k);
    if (def.body != null) {
      _paintBody(canvas, def.body!);
      return;
    }
    final w = AkIconGeometry.grid / 12; // size / 12 after scaling
    Paint stroke(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = round ? StrokeJoin.round : StrokeJoin.miter;
    final main = stroke(color);
    for (final d in def.paths) {
      canvas.drawPath(parsePath(d), main);
    }
    for (final (x, y, r) in def.circles) {
      canvas.drawCircle(Offset(x, y), r, main);
    }
    if (def.dot != null) {
      canvas.drawCircle(Offset(def.dot!.$1, def.dot!.$2), 1.5, Paint()..color = color);
    }
  }

  /// A body icon: the crop window is scaled into the 20 dp live area; the body is a light wash of the
  /// ghost colour and the named group's regions are solid in the icon colour.
  void _paintBody(Canvas canvas, MuscleGroup7 group) {
    final crop = bodyCrops[group]!;
    const live = Rect.fromLTRB(
      AkIconGeometry.liveMin,
      AkIconGeometry.liveMin,
      AkIconGeometry.liveMax,
      AkIconGeometry.liveMax,
    );
    canvas.clipRect(live);
    canvas.translate(live.left, live.top);
    canvas.scale(live.width / crop.rect.width);
    canvas.translate(-crop.rect.left, -crop.rect.top);
    canvas.drawPath(silhouette, Paint()..color = ghost.withValues(alpha: 0.3));
    final solid = Paint()..color = color;
    for (final path in (crop.front ? frontRegions : backRegions)[group] ?? const <Path>[]) {
      canvas.drawPath(path, solid);
    }
  }

  @override
  bool shouldRepaint(AkIconPainter old) =>
      old.icon != icon || old.color != color || old.ghost != ghost || old.round != round;
}
