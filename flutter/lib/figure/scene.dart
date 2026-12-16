// The figure art as data, in SVG path syntax (absolute M, L, C, A, Z only). Pure Dart, so the
// painter, the tests and the Rive generator all draw exactly the same figure.
import '../domain/exercises.dart';
import 'moves.dart';
import 'pose.dart';
import 'rig.dart';
import 'shapes.dart';

export '../domain/exercises.dart' show Exercise;
export 'rig.dart' show Part;
export 'shapes.dart' show Layer, Tone;

// Squat and bench press are hand-posed: a back squat's arms are foreshortened, and lying down
// needs its own torso and head.
final List<Part> _squat = () {
  const up = SquatPose.barAlong, back = SquatPose.barBack;
  Placed torso(double d) => SquatPose.at(d).torso;
  return [
    Part('floor', [
      const Layer('M60 214 L260 214', stroke: Tone.floor, width: 2),
      cloth('M146 199 C142 204 140 212 145 213 L182 213 C186 209 180 207 172 205 C166 203 161 201 156 197 Z'),
    ]),
    Part('shank', [skin(shankShape)], at: (d) => SquatPose.at(d).shank),
    Part('thigh', [skin(thighShape), cloth(shortsShape)], at: (d) => SquatPose.at(d).thigh),
    Part('quads', [muscle(onThighFront)], at: (d) => SquatPose.at(d).thigh, effort: true, follows: 'thigh'),
    Part('torso', [
      skin(limb(59, 0, 6.5, 76, 4, 5.5)),
      skin(headShape),
      cloth(hairShape),
      cloth(torsoShape),
      seam('M13 -10 L14 8.5'),
    ], at: torso),
    Part('glutes', [muscle(onGlutes)], at: torso, effort: true, follows: 'torso'),
    Part(
      'arm',
      [
        skin(limb(54, 1, 7, 41, -12, 4.8)),
        cloth(limb(54, 1, 7.6, 48, -5, 6.4)),
        Layer(limb(41, -12, 4.8, up - 1, -back - 1, 3.4), fill: Tone.skin, stroke: Tone.ground, width: 2),
        skin(limb(41, -12, 4.8, up - 1, -back - 1, 3.4)),
        skin(circle(up - 1, -back - 1, 4.6)),
        ...plate(up, -back),
      ],
      at: torso,
      follows: 'torso',
    ),
  ];
}();

final List<Part> _bench = [
  Part('set', [
    const Layer('M56 214 L264 214', stroke: Tone.floor, width: 2),
    frame('M86 171 L86 213 M170 171 L170 213'),
    pad(box(72, 163, 112, 8)),
    skin(limb(178, 151, 10, 216, 135, 7)),
    skin(limb(216, 135, 7, 224, 204, 4.5)),
    cloth(limb(176, 151, 11.5, 201, 141, 9.5)),
    cloth('M219 200 C217 207 218 213 222 213 L248 213 C251 208 242 207 236 204 C232 201 229 198 227 198 Z'),
    skin(limb(111, 150, 6.5, 95, 149, 5.5)),
    skin(
      'M97 153 C98 146 97 142 93.5 140.5 L91.5 136.5 L88.5 139.5 C83 138 77 142 77 150 C77 158 84 161 90 160 C95 159 97 157 97 153 Z',
    ),
    cloth(
      'M84 139.5 C78 141 74.5 147 76.5 154 C78.5 160 86 163 92 159 C88 158 86 155 86 151 C86 146 86 142.5 84 139.5 Z',
    ),
    cloth(
      'M104 151 C104 141 113 136 125 135 C135 135 142 141 151 144 C159 146 167 141 176 141 C185 141 189 148 188 153 C187 159 182 162 175 162 L116 162 C108 162 104 157 104 151 Z',
    ),
    seam('M167 143 L166 160'),
  ]),
  Part('chest', [muscle('M113 142 C121 134 137 135 146 143 C136 148 122 149 113 142 Z')], effort: true),
  Part('upperArm', [
    skin(limb(0, 0, 7.5, 36, 0, 5)),
    cloth(limb(0, 0, 8.2, 14, 0, 7)),
  ], at: (d) => BenchPose.at(d).upperArm),
  Part('triceps', [muscle(onTriceps)], at: (d) => BenchPose.at(d).upperArm, effort: true, follows: 'upperArm'),
  Part('forearm', [
    skin(limb(0, 0, 5, 34, 0, 3.4)),
    seam('M7 -5.4 L30 -4.3 M7 5.4 L30 4.3'),
    skin(circle(34, 0, 4.6)),
  ], at: (d) => BenchPose.at(d).forearm),
  Part('plate', plate(0, 0), at: (d) => BenchPose.at(d).plate),
];

final Map<Exercise, List<Part>> _scenes = {Exercise.squat: _squat, Exercise.bench: _bench};

/// Parts in drawing order, back to front.
List<Part> sceneOf(Exercise exercise) => _scenes.putIfAbsent(exercise, () => rigParts(exercise));

/// Low or tall scenes are drawn larger or smaller, anchored near the floor.
double zoomOf(Exercise exercise) => switch (exercise) {
  Exercise.bench => 1.3,
  Exercise.plank => 1.15,
  Exercise.press => 0.8,
  _ => moves[exercise]?.zoom ?? 1,
};
const zoomAnchorX = 160.0, zoomAnchorY = 214.0;
