// What the measurement run plays.
import 'package:flutter/widgets.dart';

import '../figure/scene.dart';
import '../logo/intro.dart';
import '../logo/logo.dart';

/// The opening animation played over and over, so it can be measured.
class _IntroLoop extends StatefulWidget {
  const _IntroLoop();

  @override
  State<_IntroLoop> createState() => _IntroLoopState();
}

class _IntroLoopState extends State<_IntroLoop> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: introDuration,
    animationBehavior: AnimationBehavior.preserve,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(height: 320, child: IntroView(progress: _controller));
}

class Segment {
  const Segment(this.name, {this.exercise, this.build});
  final String name;
  final Exercise? exercise;

  /// Set when the segment is not the painted loop.
  final Widget Function()? build;
}

final segments = <Segment>[
  Segment('idle (nothing moving)', build: () => const SizedBox(height: 200)),
  Segment('logo intro', build: () => const _IntroLoop()),
  const Segment('CustomPainter squat', exercise: Exercise.squat),
  const Segment('CustomPainter bench', exercise: Exercise.bench),
];
