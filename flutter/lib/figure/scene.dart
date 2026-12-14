// The original figure art as data, in SVG path syntax (absolute M, L, C, A, Z only). Pure Dart, so
// the painter, the tests and the Rive generator all draw exactly the same figure.
import 'dart:math' as math;

import 'pose.dart';

enum Exercise { squat, bench }

/// Which token a shape uses.
enum Tone { skin, ink, accent, floor, pad, ground }

class Layer {
  const Layer(this.d, {this.fill, this.stroke, this.width = 0, this.alpha = 1});
  final String d;
  final Tone? fill, stroke;
  final double width, alpha;
}

class Part {
  const Part(this.name, this.layers, {this.at, this.effort = false, this.follows});
  final String name;
  final List<Layer> layers;

  /// Position for a depth from 0 to 1. Null for parts that never move.
  final Placed Function(double depth)? at;

  /// The opacity follows the effort curve (muscle highlight).
  final bool effort;

  /// A highlight rides on another part.
  final String? follows;
}

String _n(double v) => ((v * 100).roundToDouble() / 100).toString();

/// A limb that narrows from one round joint to the next, so bent joints stay one smooth shape.
String limb(double x1, double y1, double r1, double x2, double y2, double r2) {
  final towards = math.atan2(y2 - y1, x2 - x1);
  final spread = math.acos((r1 - r2) / math.sqrt(math.pow(x2 - x1, 2) + math.pow(y2 - y1, 2)));
  String at(double x, double y, double r, double a) => '${_n(x + r * math.cos(a))} ${_n(y + r * math.sin(a))}';
  final wide = spread > math.pi / 2;
  return 'M${at(x1, y1, r1, towards + spread)} L${at(x2, y2, r2, towards + spread)} '
      'A$r2 $r2 0 ${wide ? 1 : 0} 0 ${at(x2, y2, r2, towards - spread)} '
      'L${at(x1, y1, r1, towards - spread)} A$r1 $r1 0 ${wide ? 0 : 1} 0 ${at(x1, y1, r1, towards + spread)} Z';
}

String circle(double cx, double cy, double r) =>
    'M${_n(cx - r)} $cy A$r $r 0 1 0 ${_n(cx + r)} $cy A$r $r 0 1 0 ${_n(cx - r)} $cy Z';

String box(double x, double y, double w, double h) =>
    'M$x $y L${_n(x + w)} $y L${_n(x + w)} ${_n(y + h)} L$x ${_n(y + h)} Z';

Layer _skin(String d) => Layer(d, fill: Tone.skin);
Layer _cloth(String d) => Layer(d, fill: Tone.ink);
Layer _muscle(String d) => Layer(d, fill: Tone.accent);
Layer _seam(String d) => Layer(d, stroke: Tone.ground, width: 1, alpha: 0.4);

List<Layer> _plate(double cx, double cy) => [
  Layer(circle(cx, cy, 17), stroke: Tone.ink, width: 3.5),
  Layer(circle(cx, cy, 3), fill: Tone.ground, stroke: Tone.ink, width: 3),
];

const _shank =
    'M0 -4 C10 -4.5 18 -6 28 -9.5 C38 -11.5 46 -8 52 -7 A7 7 0 0 1 52 7 C40 7 26 5.5 14 4.5 C8 4 4 4 0 4 A4 4 0 0 1 0 -4 Z';
const _thigh =
    'M0 -7 C10 -6.5 20 -9 34 -10.5 C44 -11.5 50 -11 54 -11 A11 11 0 0 1 54 11 C44 12.5 34 13 22 11 C12 9 6 7.5 0 7 A7 7 0 0 1 0 -7 Z';
const _shortsLeg = 'M13 -8.6 C24 -10 40 -12.4 54 -12 A12 12 0 0 1 54 12 C44 13.5 28 14 14 10.4 Z';
const _torso =
    'M0 -11 C5 -15 11 -12 18 -8.5 C28 -9 42 -14 52 -13 C62 -12 68 -6 67 0 C66 6 61 8 55 10 C47 14 39 13 30 9 C22 7.5 12 9 0 11 A11 11 0 0 1 0 -11 Z';
// Head in profile, facing +y, crown towards +x.
const _head =
    'M72 1 C71 6 71 11 74 12.5 L77 13 L78.5 16.5 L81.5 14 C86 15 91 11 91 5 C91.5 -2 86 -6 80 -5.5 C75 -5 73 -2 72 1 Z';
const _hair = 'M85 14 C91 12.5 93.5 6 91 0 C88 -6 80 -8.5 75.5 -4 C73.5 -1.5 75 0 78 -0.5 C83 0.5 85.5 6 85 14 Z';

final List<Part> _squat = () {
  const up = SquatPose.barAlong, back = SquatPose.barBack;
  Placed torso(double d) => SquatPose.at(d).torso;
  return [
    Part('floor', [
      const Layer('M60 214 L260 214', stroke: Tone.floor, width: 2),
      _cloth('M146 199 C142 204 140 212 145 213 L182 213 C186 209 180 207 172 205 C166 203 161 201 156 197 Z'),
    ]),
    Part('shank', [_skin(_shank)], at: (d) => SquatPose.at(d).shank),
    Part('thigh', [_skin(_thigh), _cloth(_shortsLeg)], at: (d) => SquatPose.at(d).thigh),
    Part(
      'quads',
      [_muscle('M16 5 C26 13 42 13.5 53 8 C40 3 27 2 16 5 Z')],
      at: (d) => SquatPose.at(d).thigh,
      effort: true,
      follows: 'thigh',
    ),
    Part('torso', [
      _skin(limb(59, 0, 6.5, 76, 4, 5.5)),
      _skin(_head),
      _cloth(_hair),
      _cloth(_torso),
      _seam('M13 -10 L14 8.5'),
    ], at: torso),
    Part(
      'glutes',
      [_muscle('M-8 -5 C-9 -13 5 -15 13 -10 C10 -3 0 0 -8 -5 Z')],
      at: torso,
      effort: true,
      follows: 'torso',
    ),
    Part(
      'arm',
      [
        _skin(limb(54, 1, 7, 41, -12, 4.8)),
        _cloth(limb(54, 1, 7.6, 48, -5, 6.4)),
        Layer(limb(41, -12, 4.8, up - 1, -back - 1, 3.4), fill: Tone.skin, stroke: Tone.ground, width: 2),
        _skin(limb(41, -12, 4.8, up - 1, -back - 1, 3.4)),
        _skin(circle(up - 1, -back - 1, 4.6)),
        ..._plate(up, -back),
      ],
      at: torso,
      follows: 'torso',
    ),
  ];
}();

final List<Part> _bench = [
  Part('set', [
    const Layer('M56 214 L264 214', stroke: Tone.floor, width: 2),
    const Layer('M86 171 L86 213 M170 171 L170 213', stroke: Tone.floor, width: 5),
    Layer(box(72, 163, 112, 8), fill: Tone.pad, stroke: Tone.floor, width: 1.5),
    _skin(limb(178, 151, 10, 216, 135, 7)),
    _skin(limb(216, 135, 7, 224, 204, 4.5)),
    _cloth(limb(176, 151, 11.5, 201, 141, 9.5)),
    _cloth('M219 200 C217 207 218 213 222 213 L248 213 C251 208 242 207 236 204 C232 201 229 198 227 198 Z'),
    _skin(limb(111, 150, 6.5, 95, 149, 5.5)),
    _skin(
      'M97 153 C98 146 97 142 93.5 140.5 L91.5 136.5 L88.5 139.5 C83 138 77 142 77 150 C77 158 84 161 90 160 C95 159 97 157 97 153 Z',
    ),
    _cloth(
      'M84 139.5 C78 141 74.5 147 76.5 154 C78.5 160 86 163 92 159 C88 158 86 155 86 151 C86 146 86 142.5 84 139.5 Z',
    ),
    _cloth(
      'M104 151 C104 141 113 136 125 135 C135 135 142 141 151 144 C159 146 167 141 176 141 C185 141 189 148 188 153 C187 159 182 162 175 162 L116 162 C108 162 104 157 104 151 Z',
    ),
    _seam('M167 143 L166 160'),
  ]),
  Part('chest', [_muscle('M113 142 C121 134 137 135 146 143 C136 148 122 149 113 142 Z')], effort: true),
  Part('upperArm', [
    _skin(limb(0, 0, 7.5, 36, 0, 5)),
    _cloth(limb(0, 0, 8.2, 14, 0, 7)),
  ], at: (d) => BenchPose.at(d).upperArm),
  Part(
    'triceps',
    [_muscle('M13 3 C20 8 29 7 35 3 C28 2 20 2 13 3 Z')],
    at: (d) => BenchPose.at(d).upperArm,
    effort: true,
    follows: 'upperArm',
  ),
  Part('forearm', [
    _skin(limb(0, 0, 5, 34, 0, 3.4)),
    _seam('M7 -5.4 L30 -4.3 M7 5.4 L30 4.3'),
    _skin(circle(34, 0, 4.6)),
  ], at: (d) => BenchPose.at(d).forearm),
  Part('plate', _plate(0, 0), at: (d) => BenchPose.at(d).plate),
];

/// Parts in drawing order, back to front.
List<Part> sceneOf(Exercise exercise) => exercise == Exercise.squat ? _squat : _bench;

/// The bench scene is low and wide, so it is drawn larger, anchored near the floor.
double zoomOf(Exercise exercise) => exercise == Exercise.bench ? 1.3 : 1;
const zoomAnchorX = 160.0, zoomAnchorY = 214.0;
