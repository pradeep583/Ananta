import 'dart:math' as math;

import 'package:ananta/domain/days.dart';
import 'package:ananta/domain/food.dart';
import 'package:ananta/domain/log_rules.dart';
import 'package:ananta/domain/training.dart';
import 'package:ananta/figure/pose.dart';
import 'package:ananta/figure/rig.dart';
import 'package:ananta/figure/scene.dart';
import 'package:ananta/figure/svg_path.dart';
import 'package:ananta/logo/logo.dart';
import 'package:ananta/measure/stats.dart';
import 'package:flutter_test/flutter_test.dart';

double rad(double d) => d * math.pi / 180;

var _id = 0;
SetRecord set(String day, {Exercise exercise = Exercise.squat, double? kg = 40, int? reps = 8, int? seconds}) {
  _id++;
  return SetRecord(
    id: _id,
    exercise: exercise,
    day: day,
    at: DateTime.parse(day).add(Duration(minutes: _id)),
    kg: seconds == null ? kg : null,
    reps: seconds == null ? reps : null,
    seconds: seconds,
  );
}

/// The exercises with a figure. Some added later are text only, with "Drawing coming" on screen.
final _drawn = Exercise.values.where((e) => e.index <= Exercise.legRaise.index || e.drawing);

void main() {
  test('the logo ends complete, standing, and fits the icon circle', () {
    final end = LogoFrame.at(introDuration.inMilliseconds / 1000);
    expect([end.legs, end.bar, end.innerPlate, end.outerPlate, end.floor, end.name], everyElement(1));
    expect(end.squat, closeTo(0, 1e-9));
    expect(LogoFrame.at(0).legs, 0);
    final (x, width, height) = plates.last;
    for (final corner in [Offset(54 + x + width / 2, barY + height / 2), apex, leftFoot]) {
      expect((corner - const Offset(54, 54)).distance, lessThanOrEqualTo(33));
    }
  });

  test('only real weights, whole reps and whole seconds are accepted', () {
    expect(parseValue('42,5', Field.weight), 42.5);
    expect(parseValue('0', Field.weight), 0);
    for (final bad in ['', '-5', 'abc', '501', '1e3']) {
      expect(parseValue(bad, Field.weight), isNull, reason: bad);
    }
    for (final bad in ['0', '2.5', '101']) {
      expect(parseValue(bad, Field.reps), isNull, reason: bad);
    }
    expect(parseValue('45', Field.seconds), 45);
    expect(parseValue('601', Field.seconds), isNull);
    expect(stepValue('1', Field.weight, -1, 20), 0);
    expect(stepValue('oops', Field.weight, 1, 20), 22.5);
    expect(show(40), '40');
  });

  test('weeks start on Monday, and a new week starts clean', () {
    final monday = DateTime(2026, 12, 14);
    expect(weekStartKey(monday), '2026-12-14');
    expect(weekStartKey(DateTime(2026, 12, 20, 23, 59)), '2026-12-14');
    final sets = [set('2026-12-13'), set('2026-12-14'), set('2026-12-14'), set('2026-12-16')];
    expect(sessionsThisWeek(sets, DateTime(2026, 12, 17)), 2);
    expect(sessionsThisWeek(sets, DateTime(2026, 12, 21)), 0);
    expect(weekLine(1, 2), '1 of 2 sessions this week');
    expect(weekLine(3, 2), "That's your week. Anything more is optional.");
    expect(dayName('2026-12-11', monday), 'Fri 11 Dec');
  });

  test('last time, best lift and trend', () {
    final sets = [
      set('2026-12-01', kg: 30),
      set('2026-12-04', kg: 45, reps: 3),
      set('2026-12-04', kg: 45, reps: 5),
      set('2026-12-08', kg: 40),
      set('2026-12-14', kg: 20),
      set('2026-12-08', exercise: Exercise.bench, kg: 100),
    ];
    expect(lastTime(sets, Exercise.squat, '2026-12-14')!.day, '2026-12-08');
    expect(describeSet(bestSet(sets.where((s) => s.exercise == Exercise.squat))!), '45 kg × 5');
    expect(trend(sets, Exercise.squat).map(trendValue), [30, 45, 40, 20]);
    expect(trend(sets, Exercise.squat, count: 2).map(trendValue), [40, 20]);
    expect(describeSet(set('2026-12-14', kg: 0, reps: 12)), 'Bodyweight × 12');
    final holds = [
      set('2026-12-14', exercise: Exercise.plank, seconds: 30),
      set('2026-12-14', exercise: Exercise.plank, seconds: 50),
    ];
    expect(describeSet(bestSet(holds)!), '50 s');
  });

  test('portion counts stay in range', () {
    var day = const FoodDay();
    day = day.change(Portion.water, -1);
    expect(day.of(Portion.water), 0);
    for (var i = 0; i < 40; i++) {
      day = day.change(Portion.water, 1);
    }
    expect(day.of(Portion.water), maxPortions);
    expect(day.withStatus(FoodStatus.enough).of(Portion.water), maxPortions);
  });

  test('every exercise has cues, muscles and no overlap between main and helping', () {
    expect(Exercise.values.length, 36 + 27);
    for (final e in Exercise.values) {
      expect(e.cues.length, 3, reason: e.name);
      expect(e.main, isNotEmpty, reason: e.name);
      expect(e.main.intersection(e.helping), isEmpty, reason: e.name);
    }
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
      expect(p.forearm.y + BenchPose.foreLength * math.sin(rad(p.forearm.degrees)), closeTo(p.plate.y, 0.1));
      expect(p.plate.y, lessThanOrEqualTo(BenchPose.shoulderY - 17));
    }
  });

  test('posed exercises keep their bone lengths through the whole movement', () {
    for (final e in _drawn.where((e) => e != Exercise.squat && e != Exercise.bench)) {
      for (var i = 0; i <= 20; i++) {
        final j = jointsOf(e, i / 20);
        final at = '${e.name} at ${i / 20}';
        expect(distance(j.ankle, j.knee), closeTo(shankLength, 0.6), reason: 'shin, $at');
        expect(distance(j.knee, j.hip), closeTo(thighLength, 0.6), reason: 'thigh, $at');
        expect(distance(j.hip, j.shoulder), closeTo(torsoLength, 0.6), reason: 'torso, $at');
        expect(distance(j.shoulder, j.elbow), closeTo(upperLength, 0.6), reason: 'upper arm, $at');
        // A curled or racked arm can be tighter than the two bones allow by a little.
        expect(distance(j.elbow, j.hand), closeTo(foreLength, 1.5), reason: 'forearm, $at');
        if (j.backAnkle case final back?) {
          expect(distance(back, j.backKnee!), closeTo(shankLength, 0.6), reason: 'back shin, $at');
          expect(distance(j.backKnee!, j.hip), closeTo(thighLength, 0.6), reason: 'back thigh, $at');
        }
      }
    }
  });

  test('deadlift and lunge reach the floor without going through it', () {
    final floor = jointsOf(Exercise.deadlift, 1);
    expect(floor.hand.$2 + 17, closeTo(214, 4), reason: 'plate rests near the floor');
    final low = jointsOf(Exercise.lunge, 1);
    expect(low.backKnee!.$2, inInclusiveRange(190, 214));
    expect(low.knee.$1, greaterThan(low.hip.$1), reason: 'front knee points forward');
  });

  test('every figure stays inside the stage and every shape parses', () {
    for (final exercise in _drawn) {
      final parts = sceneOf(exercise);
      expect(parts, isNotEmpty);
      for (final part in parts) {
        for (final layer in part.layers) {
          final bounds = parsePath(layer.d).getBounds();
          expect(bounds.width + bounds.height, greaterThan(0), reason: '${exercise.name} ${part.name}');
        }
      }
      if (exercise == Exercise.squat || exercise == Exercise.bench) continue;
      for (var i = 0; i <= 10; i++) {
        final j = jointsOf(exercise, i / 10);
        for (final p in [j.ankle, j.knee, j.hip, j.shoulder, j.elbow, j.hand]) {
          final zoom = zoomOf(exercise);
          final x = zoomAnchorX + (p.$1 - zoomAnchorX) * zoom, y = zoomAnchorY + (p.$2 - zoomAnchorY) * zoom;
          expect(x, inInclusiveRange(10, stageWidth - 10), reason: exercise.name);
          expect(y, inInclusiveRange(8, stageHeight - 8), reason: exercise.name);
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
