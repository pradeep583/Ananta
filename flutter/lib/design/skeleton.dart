// Skeleton: raised-tone blocks in the final layout. Only opacity pulses; still when motion is reduced.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'style_scope.dart';

class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.width, this.height = 16});

  /// Full width when null.
  final double? width;
  final double height;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _running = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still && _running) {
      _c.stop();
      _running = false;
    } else if (!still && !_running) {
      _c.repeat(reverse: true);
      _running = true;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final radius = math.min(widget.height / 2, t.radiusPanel);
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: Tween(begin: 0.7, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
        child: SizedBox(
          width: widget.width ?? double.infinity,
          height: widget.height,
          child: DecoratedBox(
            decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(radius)),
          ),
        ),
      ),
    );
  }
}
