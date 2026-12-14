// What the measurement run plays.
import 'package:flutter/widgets.dart';
import 'package:rive/rive.dart' as rive;

import '../figure/pose.dart';
import '../figure/scene.dart';
import '../rive_figure.dart';

class Segment {
  const Segment(this.name, {this.exercise, this.build});
  final String name;
  final Exercise? exercise;

  /// Set when the segment is not the painted loop.
  final Widget Function()? build;
}

Widget _rive(Exercise exercise, rive.Factory factory) => AspectRatio(
  aspectRatio: stageWidth / stageHeight,
  child: RiveFigure(exercise: exercise, factory: factory),
);

final segments = <Segment>[
  Segment('idle (nothing moving)', build: () => const SizedBox(height: 200)),
  const Segment('CustomPainter squat', exercise: Exercise.squat),
  const Segment('CustomPainter bench', exercise: Exercise.bench),
  Segment('Rive renderer squat', build: () => _rive(Exercise.squat, rive.Factory.rive)),
  Segment('Rive renderer bench', build: () => _rive(Exercise.bench, rive.Factory.rive)),
  Segment('Rive via Flutter renderer squat', build: () => _rive(Exercise.squat, rive.Factory.flutter)),
  Segment('Rive via Flutter renderer bench', build: () => _rive(Exercise.bench, rive.Factory.flutter)),
];
