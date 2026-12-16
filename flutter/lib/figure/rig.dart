// Exercises posed by their joints. Depth 0 is where the working effort ends (standing, locked
// out, bar pulled in); depth 1 is the stretched position. Pure Dart.
import 'dart:math' as math;

import '../domain/exercises.dart';
import 'moves.dart';
import 'pose.dart';
import 'shapes.dart';

typedef Point = (double, double);

const thighLength = 54.0, shankLength = 52.0, torsoLength = 54.0, upperLength = 34.0, foreLength = 32.0;

class Joints {
  const Joints({
    required this.ankle,
    required this.knee,
    required this.hip,
    required this.shoulder,
    required this.elbow,
    required this.hand,
    this.backAnkle,
    this.backKnee,
  });

  final Point ankle, knee, hip, shoulder, elbow, hand;
  final Point? backAnkle, backKnee;
}

double _rad(double d) => d * math.pi / 180;
Point polar(Point from, double length, double degrees) =>
    (from.$1 + length * math.cos(_rad(degrees)), from.$2 + length * math.sin(_rad(degrees)));
double degreesTo(Point from, Point to) => math.atan2(to.$2 - from.$2, to.$1 - from.$1) * 180 / math.pi;
double distance(Point a, Point b) => math.sqrt(math.pow(a.$1 - b.$1, 2) + math.pow(a.$2 - b.$2, 2));
Point mix(Point a, Point b, double t) => (a.$1 + (b.$1 - a.$1) * t, a.$2 + (b.$2 - a.$2) * t);

/// The middle joint of a two-part limb from [a] to [b]. It bends clockwise on screen from a-to-b.
Point bend(Point a, Point b, double first, double second) {
  final reach = distance(a, b).clamp((first - second).abs() + 0.01, first + second - 0.01);
  final spread = math.acos((first * first + reach * reach - second * second) / (2 * first * reach));
  return polar(a, first, degreesTo(a, b) + spread * 180 / math.pi);
}

/// Where a lower body ends up for a given shin and thigh angle, with the foot planted.
(Point, Point, Point) _legs(double shankAngle, double thighAngle) {
  const ankle = (150.0, 204.0);
  final knee = polar(ankle, shankLength, shankAngle);
  return (ankle, knee, polar(knee, thighLength, thighAngle));
}

Joints _standing({required Point Function(Point shoulder) hand, Point Function(Point shoulder, Point hand)? elbow}) {
  final (ankle, knee, hip) = _legs(-89, -91);
  final shoulder = polar(hip, torsoLength, -87);
  final h = hand(shoulder);
  return Joints(
    ankle: ankle,
    knee: knee,
    hip: hip,
    shoulder: shoulder,
    elbow: elbow?.call(shoulder, h) ?? bend(shoulder, h, upperLength, foreLength),
    hand: h,
  );
}

Joints jointsOf(Exercise exercise, double d) {
  if (moves[exercise] case final move?) return jointsOfMove(move, d);
  switch (exercise) {
    case Exercise.deadlift:
      final (ankle, knee, hip) = _legs(-90 + 8 * d, -90 - 82 * d);
      final shoulder = polar(hip, torsoLength, -87 + 72 * d);
      final hand = (shoulder.$1, shoulder.$2 + 66);
      return Joints(
        ankle: ankle,
        knee: knee,
        hip: hip,
        shoulder: shoulder,
        elbow: mix(shoulder, hand, 34 / 66),
        hand: hand,
      );

    case Exercise.press:
      return _standing(hand: (s) => mix((s.$1 + 2, s.$2 - 64), (s.$1 + 15, s.$2 - 4), d));

    case Exercise.row:
      final (ankle, knee, hip) = _legs(-82, -120);
      final shoulder = polar(hip, torsoLength, -25);
      final hand = mix((shoulder.$1 - 24, shoulder.$2 + 30), (shoulder.$1 - 2, shoulder.$2 + 65), d);
      return Joints(
        ankle: ankle,
        knee: knee,
        hip: hip,
        shoulder: shoulder,
        elbow: bend(shoulder, hand, upperLength, foreLength),
        hand: hand,
      );

    case Exercise.pulldown:
      const hip = (130.0, 152.0), knee = (184.0, 152.0), ankle = (184.0, 204.0);
      final shoulder = polar(hip, torsoLength, -100);
      final hand = mix((shoulder.$1 + 20, shoulder.$2 + 4), (shoulder.$1 + 14, shoulder.$2 - 63), d);
      return Joints(
        ankle: ankle,
        knee: knee,
        hip: hip,
        shoulder: shoulder,
        elbow: bend(shoulder, hand, upperLength, foreLength),
        hand: hand,
      );

    case Exercise.curl:
      return _standing(
        hand: (s) => polar(polar(s, upperLength, 88), foreLength, -70 + 152 * d),
        elbow: (s, _) => polar(s, upperLength, 88),
      );

    case Exercise.lunge:
      const frontAnkle = (185.0, 204.0), backAnkle = (92.0, 186.0);
      final hip = mix((147.0, 106.0), (147.0, 150.0), d);
      final shoulder = polar(hip, torsoLength, -88);
      final hand = (shoulder.$1, shoulder.$2 + 66);
      return Joints(
        ankle: frontAnkle,
        knee: bend(frontAnkle, hip, shankLength, thighLength),
        hip: hip,
        shoulder: shoulder,
        elbow: mix(shoulder, hand, 34 / 66),
        hand: hand,
        backAnkle: backAnkle,
        backKnee: bend(backAnkle, hip, shankLength, thighLength),
      );

    case Exercise.plank:
      const ankle = (43.5, 198.0), shoulder = (202.0, 176.0);
      return Joints(
        ankle: ankle,
        knee: mix(ankle, shoulder, shankLength / 160),
        hip: mix(ankle, shoulder, (shankLength + thighLength) / 160),
        shoulder: shoulder,
        elbow: (202, 210),
        hand: (234, 210),
      );

    default:
      throw ArgumentError('${exercise.name} is posed in scene.dart or moves.dart');
  }
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

/// The two joints of a limb starting at [root], between its two keyframes.
(Point, Point) _limb(Point root, Limb a, Limb b, double d, double first, double second) {
  if ((a, b) case (final Angles a, final Angles b)) {
    final middle = polar(root, first, _lerp(a.first, b.first, d));
    return (middle, polar(middle, second, _lerp(a.second, b.second, d)));
  }
  final a1 = a as Reach, b1 = b as Reach;
  return ((0, 0), (_lerp(a1.x, b1.x, d), _lerp(a1.y, b1.y, d)));
}

Joints jointsOfMove(Move move, double d) {
  final a = move.top, b = move.bottom;
  final hip = mix(a.hip, b.hip, d);
  final shoulder = polar(hip, torsoLength, _lerp(a.torso, b.torso, d));

  var (elbow, hand) = _limb(shoulder, a.arm, b.arm, d, upperLength, foreLength);
  if (a.arm is Reach) elbow = bend(shoulder, hand, upperLength, foreLength);

  // Legs are described from the hip, but a planted foot works out the knee from the ankle.
  var (knee, ankle) = _limb(hip, a.leg, b.leg, d, thighLength, shankLength);
  if (a.leg is Reach) knee = bend(ankle, hip, shankLength, thighLength);

  Point? backAnkle, backKnee;
  if (move.backFoot case final feet?) {
    backAnkle = mix(feet.$1, feet.$2, d);
    backKnee = bend(backAnkle, hip, shankLength, thighLength);
  }
  return Joints(
    ankle: ankle,
    knee: knee,
    hip: hip,
    shoulder: shoulder,
    elbow: elbow,
    hand: hand,
    backAnkle: backAnkle,
    backKnee: backKnee,
  );
}

/// One moving piece of the figure.
class Part {
  const Part(this.name, this.layers, {this.at, this.line, this.effort = false, this.follows});
  final String name;
  final List<Layer> layers;

  /// Position for a depth from 0 to 1. Null for parts that never move.
  final Placed Function(double depth)? at;

  /// For a cable: the two ends at a depth. Drawn with the first layer's stroke.
  final (Point, Point) Function(double depth)? line;

  /// The opacity follows the effort curve (muscle highlight).
  final bool effort;

  /// A highlight rides on another part.
  final String? follows;
}

enum _Segment { thigh, torso, upperArm }

const _highlights = {
  Muscle.quadriceps: (_Segment.thigh, onThighFront),
  Muscle.hamstrings: (_Segment.thigh, onThighBack),
  Muscle.glutes: (_Segment.torso, onGlutes),
  Muscle.chest: (_Segment.torso, onChest),
  Muscle.abs: (_Segment.torso, onAbs),
  Muscle.lowerBack: (_Segment.torso, onLowerBack),
  Muscle.lats: (_Segment.torso, onLats),
  Muscle.upperBack: (_Segment.torso, onUpperBack),
  Muscle.frontShoulders: (_Segment.upperArm, onShoulder),
  Muscle.biceps: (_Segment.upperArm, onBiceps),
  Muscle.triceps: (_Segment.upperArm, onTriceps),
};

/// Back-to-front parts for an exercise posed by [jointsOf].
List<Part> rigParts(Exercise exercise) {
  Joints j(double d) => jointsOf(exercise, d);
  Placed from(Point a, Point b) => Placed(a.$1, a.$2, degreesTo(a, b));
  Placed shank(double d) => from(j(d).ankle, j(d).knee);
  Placed thigh(double d) => from(j(d).knee, j(d).hip);
  Placed torso(double d) => from(j(d).hip, j(d).shoulder);
  Placed upperArm(double d) => from(j(d).shoulder, j(d).elbow);
  Placed forearm(double d) => from(j(d).elbow, j(d).hand);
  Placed hand(double d) => Placed(j(d).hand.$1, j(d).hand.$2);
  final move = moves[exercise];
  // A foot in the air turns with the shin; a planted one stays flat.
  Placed foot(double d) => Placed(
    j(d).ankle.$1,
    j(d).ankle.$2,
    move?.footTurn != null
        ? move!.footTurn!
        : move?.top.leg is Angles
        ? degreesTo(j(d).knee, j(d).ankle) - 90
        : 0,
  );

  List<Part> highlights(_Segment segment, Placed Function(double) at, String follows) => [
    for (final m in exercise.main)
      if (_highlights[m] case (final s, final shape) when s == segment)
        Part('${m.name}Highlight', [muscle(shape)], at: at, effort: true, follows: follows),
  ];

  final weight = switch (exercise) {
    Exercise.deadlift || Exercise.press || Exercise.row => plate(0, 0),
    Exercise.curl => plate(0, 0, 11),
    Exercise.lunge => plate(0, 0, 9),
    Exercise.pulldown => [cloth(circle(0, 0, 6))],
    _ => const <Layer>[],
  };

  return [
    Part('setting', [..._setting(exercise), ...?move?.setting]),
    if (move?.cableFrom case final from_?)
      Part('lever', const [Layer('M0 0 L1 0', stroke: Tone.floor, width: 1.5)], line: (d) => (from_, j(d).hand)),
    if (exercise == Exercise.pulldown)
      Part('cable', [const Layer('M0 0 L0 -240', stroke: Tone.floor, width: 1.5)], at: hand),
    if (exercise == Exercise.lunge || move?.backFoot != null) ...[
      Part('backShank', [skin(shankShape)], at: (d) => from(j(d).backAnkle!, j(d).backKnee!)),
      Part('backFoot', [
        cloth(shoeShape),
      ], at: (d) => Placed(j(d).backAnkle!.$1, j(d).backAnkle!.$2, move?.backTurn ?? 45)),
      Part('backThigh', [skin(thighShape), cloth(shortsShape)], at: (d) => from(j(d).backKnee!, j(d).hip)),
    ],
    Part('shank', [skin(shankShape)], at: shank),
    if (exercise != Exercise.plank) Part('foot', [cloth(shoeShape)], at: foot),
    Part('thigh', [skin(thighShape), cloth(shortsShape)], at: thigh),
    ...highlights(_Segment.thigh, thigh, 'thigh'),
    Part('torso', [
      skin(limb(59, 0, 6.5, 76, 4, 5.5)),
      skin(headShape),
      cloth(hairShape),
      cloth(torsoShape),
      seam('M13 -10 L14 8.5'),
    ], at: torso),
    ...highlights(_Segment.torso, torso, 'torso'),
    Part('upperArm', [skin(limb(0, 0, 7.5, upperLength, 0, 5)), cloth(limb(0, 0, 8.2, 14, 0, 7))], at: upperArm),
    ...highlights(_Segment.upperArm, upperArm, 'upperArm'),
    Part('forearm', [
      skin(limb(0, 0, 5, foreLength, 0, 3.4)),
      seam('M7 -5.4 L28 -4.3 M7 5.4 L28 4.3'),
      skin(circle(foreLength, 0, 4.6)),
    ], at: forearm),
    if (weight.isNotEmpty) Part('weight', weight, at: hand),
    if (move != null) ..._load(move, j),
  ];
}

/// Whatever a data-posed exercise holds or pushes.
List<Part> _load(Move move, Joints Function(double) j) {
  Placed hand(double d) => Placed(j(d).hand.$1, j(d).hand.$2);
  return switch (move.load) {
    Load.none => const [],
    Load.barbell || Load.dumbbell => [Part('weight', plate(0, 0, move.radius), at: hand)],
    Load.handle => [
      Part('weight', [cloth(circle(0, 0, 5))], at: hand),
    ],
    Load.barAtHip => [Part('weight', plate(0, 0, 15), at: (d) => Placed(j(d).hip.$1, j(d).hip.$2 - 14))],
    Load.roller => [
      Part('weight', [pad(circle(0, 0, 8))], at: (d) => Placed(j(d).ankle.$1, j(d).ankle.$2)),
    ],
    Load.sled => [
      Part('weight', [frame('M12 -22 L12 20', 8)], at: (d) => Placed(j(d).ankle.$1, j(d).ankle.$2, -32)),
    ],
  };
}

/// Floor and fixed equipment.
List<Layer> _setting(Exercise exercise) => [
  const Layer('M20 214 L300 214', stroke: Tone.floor, width: 2),
  if (exercise == Exercise.pulldown) ...[
    frame('M208 214 L208 10 L132 10'),
    frame('M130 168 L130 214'),
    pad(box(108, 161, 56, 8)),
    pad(box(160, 130, 18, 9)),
    frame('M169 139 L208 139'),
  ],
  // Toes of the plank, tucked under.
  if (exercise == Exercise.plank) cloth('M39 196 C34 203 35 212 41 214 L53 214 C55 208 51 199 48 195 Z'),
];
