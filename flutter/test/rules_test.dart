import 'dart:math' as math;

import 'package:akhada/figure/pose.dart';
import 'package:akhada/figure/scene.dart';
import 'package:akhada/figure/svg_path.dart';
import 'package:akhada/log_rules.dart';
import 'package:akhada/measure/stats.dart';
import 'package:flutter_test/flutter_test.dart';

double rad(double d) => d * math.pi / 180;

void main() {
  test('only real weights and whole reps are accepted', () {
    expect(parseValue('42,5', Field.weight), 42.5);
    expect(parseValue('0', Field.weight), 0);
    for (final bad in ['', '-5', 'abc', '501', '1e3']) {
      expect(parseValue(bad, Field.weight), isNull, reason: bad);
    }
    for (final bad in ['0', '2.5', '101']) {
      expect(parseValue(bad, Field.reps), isNull, reason: bad);
    }
    expect(stepValue('1', Field.weight, -1, 20), 0);
    expect(stepValue('oops', Field.weight, 1, 20), 22.5);
    expect(show(40), '40');
    expect(show(22.5), '22.5');
  });

  test('the loop starts and ends in the same pose', () {
    expect(depthAt(0), 0);
    expect(depthAt(1), 0);
    expect(depthAt(0.47), 1);
    expect(effortAt(0), closeTo(effortAt(1), 1e-9));
  });

  test('squat: the bar travels straight up and down and the hips pass the knees', () {
    for (var i = 0; i <= 20; i++) {
      final torso = SquatPose.at(i / 20).torso;
      final bar =
          torso.x +
          SquatPose.barAlong * math.cos(rad(torso.degrees)) +
          SquatPose.barBack * math.sin(rad(torso.degrees));
      expect(bar, closeTo(SquatPose.barX, 0.01));
    }
    final bottom = SquatPose.at(1);
    expect(bottom.torso.y, greaterThan(bottom.thigh.y));
  });

  test('bench: arm segments stay joined and the bar stops above the chest', () {
    for (var i = 0; i <= 20; i++) {
      final p = BenchPose.at(i / 20);
      expect(p.upperArm.x + BenchPose.upperLength * math.cos(rad(p.upperArm.degrees)), closeTo(p.forearm.x, 0.01));
      expect(p.forearm.x + BenchPose.foreLength * math.cos(rad(p.forearm.degrees)), closeTo(p.plate.x, 0.1));
      expect(p.forearm.y + BenchPose.foreLength * math.sin(rad(p.forearm.degrees)), closeTo(p.plate.y, 0.1));
      expect(p.plate.y, lessThanOrEqualTo(BenchPose.shoulderY - 17));
    }
  });

  test('every shape in the art parses', () {
    for (final exercise in Exercise.values) {
      for (final part in sceneOf(exercise)) {
        for (final layer in part.layers) {
          expect(
            parsePath(layer.d).getBounds().isEmpty && layer.fill != null,
            isFalse,
            reason: '${part.name}: ${layer.d}',
          );
        }
      }
    }
  });

  test('frame summary', () {
    final frames = [for (var i = 0; i < 61; i++) Frame(i * 16667, 2, i == 3 ? 30 : 4)];
    final line = summarise('x', frames, 16.7);
    expect(line, contains('60.0 fps'));
    expect(line, contains('over budget 1.6%'));
  });
}
