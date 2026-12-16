// Original body-part and equipment shapes, shared by every exercise. Pure Dart.
import 'dart:math' as math;

/// Which token a shape uses.
enum Tone { skin, ink, accent, floor, pad, ground }

class Layer {
  const Layer(this.d, {this.fill, this.stroke, this.width = 0, this.alpha = 1});
  final String d;
  final Tone? fill, stroke;
  final double width, alpha;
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

Layer skin(String d) => Layer(d, fill: Tone.skin);
// The body is one neutral tone, like the body art (D17): torso and shorts are skin too, parted from the
// limbs by a thin background-coloured line. Equipment keeps `ink`.
Layer cloth(String d) => Layer(d, fill: Tone.skin, stroke: Tone.ground, width: 1.2, alpha: 1);
Layer muscle(String d) => Layer(d, fill: Tone.accent);
Layer seam(String d) => Layer(d, stroke: Tone.ground, width: 1, alpha: 0.4);
Layer frame(String d, [double width = 5]) => Layer(d, stroke: Tone.floor, width: width);
Layer pad(String d) => Layer(d, fill: Tone.pad, stroke: Tone.floor, width: 1.5);

List<Layer> plate(double cx, double cy, [double radius = 17]) => [
  Layer(circle(cx, cy, radius), stroke: Tone.ink, width: 3.5),
  Layer(circle(cx, cy, 3), fill: Tone.ground, stroke: Tone.ink, width: 3),
];

// Legs run from the lower joint (0) towards the upper one (+x); +y is the front.
const shankShape =
    'M0 -4 C10 -4.5 18 -6 28 -9.5 C38 -11.5 46 -8 52 -7 A7 7 0 0 1 52 7 C40 7 26 5.5 14 4.5 C8 4 4 4 0 4 A4 4 0 0 1 0 -4 Z';
const thighShape =
    'M0 -7 C10 -6.5 20 -9 34 -10.5 C44 -11.5 50 -11 54 -11 A11 11 0 0 1 54 11 C44 12.5 34 13 22 11 C12 9 6 7.5 0 7 A7 7 0 0 1 0 -7 Z';
const shortsShape = 'M13 -8.6 C24 -10 40 -12.4 54 -12 A12 12 0 0 1 54 12 C44 13.5 28 14 14 10.4 Z';

// The torso runs from the hip (0) to the shoulder joint at (54, 1).
const torsoShape =
    'M0 -11 C5 -15 11 -12 18 -8.5 C28 -9 42 -14 52 -13 C62 -12 68 -6 67 0 C66 6 61 8 55 10 C47 14 39 13 30 9 C22 7.5 12 9 0 11 A11 11 0 0 1 0 -11 Z';
// Head in profile, facing +y, crown towards +x.
const headShape =
    'M72 1 C71 6 71 11 74 12.5 L77 13 L78.5 16.5 L81.5 14 C86 15 91 11 91 5 C91.5 -2 86 -6 80 -5.5 C75 -5 73 -2 72 1 Z';
const hairShape = 'M85 14 C91 12.5 93.5 6 91 0 C88 -6 80 -8.5 75.5 -4 C73.5 -1.5 75 0 78 -0.5 C83 0.5 85.5 6 85 14 Z';

/// A shoe around the ankle at (0, 0), sole 9 below it, toes towards +x.
const shoeShape = 'M-4 -5 C-8 0 -10 9 -5 9 L32 9 C36 5 29 3 22 1 C16 -1 11 -3 6 -7 Z';

// Highlights, in the coordinates of the part they sit on.
const onThighFront = 'M16 5 C26 13 42 13.5 53 8 C40 3 27 2 16 5 Z';
const onThighBack = 'M16 -4 C26 -11 42 -12.5 53 -8 C40 -3 27 -2 16 -4 Z';
const onGlutes = 'M-8 -5 C-9 -13 5 -15 13 -10 C10 -3 0 0 -8 -5 Z';
const onChest = 'M36 8 C44 14 55 12 60 6 C52 3 43 4 36 8 Z';
const onAbs = 'M13 6 C20 10 28 9 37 9 C29 1 20 0 13 6 Z';
const onLowerBack = 'M6 -10 C12 -12 20 -7 30 -9 C22 -1 12 -2 6 -10 Z';
const onLats = 'M22 -7 C32 -12 44 -13 53 -8 C44 1 30 1 22 -7 Z';
const onUpperBack = 'M42 -12 C54 -14 64 -9 66 -3 C57 -1 47 -5 42 -12 Z';
const onShoulder = 'M-7 -1 C-5 -10 8 -10 14 -5 C10 2 -1 4 -7 -1 Z';
const onBiceps = 'M12 -2 C19 -8 29 -7 35 -3 C27 -1 19 0 12 -2 Z';
const onTriceps = 'M13 3 C20 8 29 7 35 3 C28 2 20 2 13 3 Z';
