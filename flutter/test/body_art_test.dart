import 'package:ananta/design/body_art.dart';
import 'package:ananta/domain/muscle_groups.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const frontGroups = [
    MuscleGroup7.chest,
    MuscleGroup7.shoulders,
    MuscleGroup7.biceps,
    MuscleGroup7.core,
    MuscleGroup7.legs,
  ];
  const backGroups = [MuscleGroup7.back, MuscleGroup7.shoulders, MuscleGroup7.triceps, MuscleGroup7.legs];

  test('every group has regions in the views where it appears', () {
    for (final g in frontGroups) {
      expect(frontRegions[g], isNotEmpty, reason: 'front ${g.name}');
    }
    for (final g in backGroups) {
      expect(backRegions[g], isNotEmpty, reason: 'back ${g.name}');
    }
  });

  test('left and right pieces come in pairs', () {
    for (final m in [frontRegions, backRegions]) {
      for (final e in m.entries) {
        expect(e.value.length.isEven, isTrue, reason: e.key.name);
      }
    }
  });

  for (final (name, regions) in [('front', frontRegions), ('back', backRegions)]) {
    test('$name regions do not overlap', () {
      final all = [for (final e in regions.entries) ...e.value];
      for (var y = 0.0; y < bodyCanvas.height; y += 0.5) {
        for (var x = 0.0; x < bodyCanvas.width; x += 0.5) {
          final p = Offset(x, y);
          final n = all.where((r) => r.contains(p)).length;
          expect(n, lessThanOrEqualTo(1), reason: '$p');
        }
      }
    });

    test('$name regions lie inside the silhouette', () {
      final box = silhouette.getBounds();
      for (final e in regions.entries) {
        for (final r in e.value) {
          final b = r.getBounds();
          expect(box.contains(b.topLeft) && box.contains(b.bottomRight), isTrue, reason: '${e.key.name} $b');
          // Sample the region's own interior: every sampled point is inside the outline too.
          for (var y = b.top; y < b.bottom; y += 1) {
            for (var x = b.left; x < b.right; x += 1) {
              if (r.contains(Offset(x, y))) expect(silhouette.contains(Offset(x, y)), isTrue, reason: '$x,$y');
            }
          }
        }
      }
    });
  }

  test('proportions', () {
    final b = silhouette.getBounds();
    final ratio = b.height / b.width;
    expect(ratio, inInclusiveRange(2.0, 2.6));
    expect(legShare, greaterThanOrEqualTo(0.45));
    expect(b.left, greaterThanOrEqualTo(0));
    expect(b.right, lessThanOrEqualTo(bodyCanvas.width));
    expect(b.bottom, lessThanOrEqualTo(bodyCanvas.height));
  });

  test('silhouette is one piece and symmetric', () {
    expect(silhouette.computeMetrics().length, 1);
    for (final p in [const Offset(30, 60), const Offset(40, 150), const Offset(20, 90), const Offset(45, 20)]) {
      expect(silhouette.contains(p), silhouette.contains(Offset(100 - p.dx, p.dy)), reason: '$p');
    }
  });

  test('regions are separated by a gap', () {
    // Two points either side of the chest centre line are in different regions with none between.
    final chest = frontRegions[MuscleGroup7.chest]!;
    expect(chest.any((r) => r.contains(const Offset(46, 58))), isTrue);
    expect(chest.any((r) => r.contains(const Offset(50, 58))), isFalse);
  });

  test('biceps and triceps icon crops are square and symmetrically framed', () {
    final biceps = bodyCrops[MuscleGroup7.biceps]!.rect;
    final triceps = bodyCrops[MuscleGroup7.triceps]!.rect;
    expect(biceps.width, biceps.height);
    expect(triceps.width, triceps.height);
    expect(biceps.left + triceps.right, closeTo(bodyCanvas.width, 1e-6));
    expect(biceps.right + triceps.left, closeTo(bodyCanvas.width, 1e-6));
    expect(biceps.top, triceps.top);
    expect(biceps.bottom, triceps.bottom);
    final bicepsBox = frontRegions[MuscleGroup7.biceps]!.first.getBounds();
    expect(biceps.contains(bicepsBox.center), isTrue);
  });
}
