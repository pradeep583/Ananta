// One clean body, front and back, on a fixed 100 x 206 canvas (D17). Pure geometry: the silhouette is
// one closed outline of cubic curves (left half written out, right half mirrored), and the muscle
// regions are cut from loose zones. A zone is clipped to the silhouette and to the regions drawn
// before it, then pulled in from every edge by the same distance, so neighbours are separated by one
// even gap and never overlap. Built once, on first use. No Flutter widgets in here.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../domain/muscle_groups.dart';
import '../figure/svg_path.dart';

/// The canvas the art is drawn on. 206 high keeps the 100 : 206 box the old map used.
const Size bodyCanvas = Size(100, 206);

/// Gap between two neighbouring regions, in canvas units. A region sits half of it inside the outline.
const double regionGap = 1.8;

/// Radius of the rounded corners of a region.
const double cornerRadius = 1.3;

/// Where the legs part, as a fraction of the height. Used by the tests.
const double crotchY = 108.7;

// Left half, top to bottom, as cubic segments (c1x c1y c2x c2y x y) from (50, 4). Head, neck, trapezius
// slope, deltoid, outer arm, hand, inner arm, torso side, leg, foot, inner leg up to the crotch.
const List<List<double>> _leftHalf = [
  [44.5, 4, 40.2, 8.5, 40.2, 17],
  [40.2, 24, 41.8, 28.5, 45, 31.2],
  [45.5, 33.5, 44.9, 37, 44.4, 40.2],
  [38.5, 41.5, 33.5, 42.5, 30.5, 44.8],
  [27.6, 46.2, 23.5, 50, 23.5, 55.5],
  [21, 64, 18, 73, 14.5, 83.5],
  [12.4, 91.9, 11.8, 99, 11, 111],
  [10.4, 114, 8.6, 117.5, 8.5, 122],
  [8.4, 126.2, 9.8, 129.6, 12.6, 129.6],
  [15.4, 129.6, 17.4, 126, 17.7, 121.5],
  [17.9, 117.5, 18.2, 114, 18.3, 111],
  [20, 103, 22.3, 92, 25, 83.5],
  [27, 75, 29.5, 66, 33.5, 59],
  [34, 68, 36.2, 80, 36.8, 92],
  [37, 98, 34.8, 101, 33.8, 107],
  [32.5, 118, 32.2, 132, 36.8, 152],
  [36, 157, 34.6, 162, 35, 169],
  [35.4, 177, 38.6, 184, 39.6, 193],
  [39.2, 195.5, 36.8, 197.5, 36.2, 200],
  [35.9, 202.2, 37.5, 203.4, 40, 203.4],
  [43, 203.4, 46.6, 203.2, 47.8, 201.6],
  [48.6, 200, 47.6, 198, 47, 196.6],
  [46.6, 195.4, 46.4, 194.2, 46.6, 193],
  [46.8, 184, 48, 176, 47.6, 168],
  [47.4, 162, 46.2, 158, 46.2, 152],
  [46.4, 140, 47.8, 130, 49.2, 120],
  [49.6, 116, 50, 112, 50, 108.7],
];

Path _buildSilhouette() {
  final p = Path()..moveTo(50, 4);
  var x = 50.0, y = 4.0;
  final starts = <Offset>[];
  for (final s in _leftHalf) {
    starts.add(Offset(x, y));
    p.cubicTo(s[0], s[1], s[2], s[3], s[4], s[5]);
    x = s[4];
    y = s[5];
  }
  // Right half: the same segments backwards, mirrored about x = 50.
  for (var i = _leftHalf.length - 1; i >= 0; i--) {
    final s = _leftHalf[i];
    p.cubicTo(100 - s[2], s[3], 100 - s[0], s[1], 100 - starts[i].dx, starts[i].dy);
  }
  return p..close();
}

final Path silhouette = _buildSilhouette();

Path _mirror(Path p) => p.transform(Float64List.fromList([-1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 100, 0, 0, 1]));

/// One zone, written for the left half only. Zones are listed in priority order: an earlier zone keeps
/// what it covers and later zones are cut around it, so zones may overshoot their neighbours.
class _Zone {
  const _Zone(this.group, this.d);
  final MuscleGroup7 group;
  final String d;
}

const List<_Zone> _frontZones = [
  _Zone(MuscleGroup7.chest, 'M50 45.5 C44 45 39 46 36.5 48.5 C35.8 52 35.5 56 36.5 61 C38 67 43 71.5 50 70 Z'),
  _Zone(
    MuscleGroup7.shoulders,
    'M31 43 L14 43 L14 71 C24 66 29 63 34 59.5 C35 56 36 52 36.5 48.5 C35 47 33 45 31 43 Z',
  ),
  _Zone(MuscleGroup7.biceps, 'M13 60 L33 58 L32 79.5 C26 81.5 20 81.5 14 79.5 Z'),
  _Zone(MuscleGroup7.core, 'M50 66 L40.5 66 L40.5 79.25 L50 79.25 Z'),
  _Zone(MuscleGroup7.core, 'M50 79.25 L41 79.25 L41 87.5 L50 87.5 Z'),
  _Zone(MuscleGroup7.core, 'M50 87.5 L42 87.5 C42.5 94 45.5 99 50 101.5 Z'),
  _Zone(MuscleGroup7.legs, 'M50 113 C44 110 37 110 31 113 L31 150 C38 152.5 44 152.5 50 150 Z'),
  _Zone(MuscleGroup7.legs, 'M31 158 C38 160 44 160 50 158 L50 187 L31 187 Z'),
];

const List<_Zone> _backZones = [
  _Zone(MuscleGroup7.shoulders, 'M31 43 L14 43 L14 71 C24 66 29 63 34 59.5 C33 52 32 47 31 43 Z'),
  _Zone(MuscleGroup7.back, 'M50 37 L44.5 37 C39 39.5 34 42 30 45 L38 52 C41 58 45 70 50 80 Z'),
  _Zone(MuscleGroup7.back, 'M50 78 L46 80.5 C44.5 87 44.5 95 46 100.5 L50 102 Z'),
  _Zone(MuscleGroup7.back, 'M33 55 C34 70 36.5 82 37 96 L47 96 L50 80 L44 62 Z'),
  _Zone(MuscleGroup7.triceps, 'M13 60 L33 58 L32 79.5 C26 81.5 20 81.5 14 79.5 Z'),
  _Zone(MuscleGroup7.legs, 'M50 99 C44 98 37 99 31 103 L31 123 C38 126 44 125 50 122 Z'),
  _Zone(MuscleGroup7.legs, 'M31 117 L50 117 L50 150 L31 150 Z'),
  _Zone(MuscleGroup7.legs, 'M31 158 C38 160 44 160 50 158 L50 187 L31 187 Z'),
];

/// Dots of radius [r] along every contour of [shape], [step] apart. Subtracting them from a region pulls
/// it in by exactly [r] (the scallops are under a tenth of a unit); adding them back after a deeper cut
/// rounds its convex corners.
Path _dots(Path shape, double r, double step) {
  final out = Path();
  for (final m in shape.computeMetrics()) {
    if (m.length < 1) continue;
    final n = math.max(4, (m.length / step).ceil());
    for (var i = 0; i < n; i++) {
      out.addOval(Rect.fromCircle(center: m.getTangentForOffset(m.length * i / n)!.position, radius: r));
    }
  }
  return out;
}

/// [shape] with a ring of width [r] removed from the inside of its edge. The path engine sometimes gives
/// up on a degenerate cut, so a few slightly different spacings are tried.
Path _pull(Path shape, double r) {
  for (final step in const [0.8, 0.77, 0.73, 0.9]) {
    try {
      final cut = Path.combine(PathOperation.difference, shape, _dots(shape, r, step));
      // Empty from a region wider than the ring is the engine's failure, not the answer.
      if (cut.getBounds().isEmpty && shape.getBounds().shortestSide > 4 * r) continue;
      return cut;
    } on StateError {
      continue;
    }
  }
  return Path();
}

/// [region] pulled in by [d] with convex corners rounded to radius [round].
Path _inset(Path region, double d, double round) {
  final exact = _pull(region, d);
  final deep = _pull(region, d + round);
  if (deep.getBounds().isEmpty) return exact;
  try {
    final grown = Path.combine(PathOperation.union, deep, _dots(deep, round, 0.8));
    final rounded = Path.combine(PathOperation.intersect, grown, exact);
    return rounded.getBounds().isEmpty ? exact : rounded;
  } on StateError {
    return exact;
  }
}

Map<MuscleGroup7, List<Path>> _build(List<_Zone> zones) {
  final result = <MuscleGroup7, List<Path>>{};
  var claimed = Path();
  for (final z in zones) {
    var region = Path.combine(PathOperation.intersect, parsePath(z.d), silhouette);
    region = Path.combine(PathOperation.difference, region, claimed);
    claimed = Path.combine(PathOperation.union, claimed, region);
    final inner = _inset(region, regionGap / 2, cornerRadius);
    if (inner.getBounds().isEmpty) continue;
    result.putIfAbsent(z.group, () => []).addAll([inner, _mirror(inner)]);
  }
  return result;
}

/// Regions per group, front view. Each group has its left and right pieces as separate paths.
final Map<MuscleGroup7, List<Path>> frontRegions = _build(_frontZones);

/// Regions per group, back view. Core is front-only: the lower back belongs to the back group.
final Map<MuscleGroup7, List<Path>> backRegions = _build(_backZones);

/// A window onto the art for small icons: which view, and the rectangle (canvas units) to show.
class BodyCrop {
  const BodyCrop(this.front, this.rect);
  final bool front;
  final Rect rect;
}

/// Crops used by the seven muscle icons, chosen so the named region fills a good share of the icon.
final Map<MuscleGroup7, BodyCrop> bodyCrops = {
  MuscleGroup7.chest: BodyCrop(true, Rect.fromLTRB(20, 34, 80, 94)),
  MuscleGroup7.back: BodyCrop(false, Rect.fromLTRB(20, 32, 80, 92)),
  MuscleGroup7.shoulders: BodyCrop(true, Rect.fromLTRB(12, 32, 88, 108)),
  MuscleGroup7.biceps: BodyCrop(true, Rect.fromLTRB(0, 46, 48, 94)),
  MuscleGroup7.triceps: BodyCrop(false, Rect.fromLTRB(52, 46, 100, 94)),
  MuscleGroup7.legs: BodyCrop(true, Rect.fromLTRB(4, 110, 96, 202)),
  MuscleGroup7.core: BodyCrop(true, Rect.fromLTRB(26, 58, 74, 106)),
};

/// Used only by the tests: height of the silhouette below the crotch as a share of the whole.
double get legShare {
  final b = silhouette.getBounds();
  return (b.bottom - crotchY) / b.height;
}
