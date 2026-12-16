// Loader and small movements (R5, D14): the loading drawing, a count-up and a once-only arrival.
// Micro motion is 300 ms or less and moves only position and opacity; the one loop is the loader,
// and only while something is loading. With animations off everything is still and final.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'style_scope.dart';

/// Every micro motion added in R5. One place, so a test can hold them all to 300 ms.
const barFillTime = Duration(milliseconds: 400);
const mapFillTime = Duration(milliseconds: 260);
const pickTime = Duration(milliseconds: 150);
const tickDrawTime = Duration(milliseconds: 200);
const countUpTime = Duration(milliseconds: 300);
const arriveTime = Duration(milliseconds: 220);
const arriveStagger = Duration(milliseconds: 40);

/// The loader is allowed to loop: one lift every 1.2 s. It waits 200 ms before it shows at all.
const loaderLoop = Duration(milliseconds: 1200);
const loaderDelay = Duration(milliseconds: 200);

/// A barbell lifted up and down, about 48 dp, ink and accent line only.
class AkLoader extends StatefulWidget {
  const AkLoader({super.key, this.delay = loaderDelay});

  /// Nothing shows until this has passed, so a quick load never flashes it.
  final Duration delay;

  @override
  State<AkLoader> createState() => _AkLoaderState();
}

class _AkLoaderState extends State<AkLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: loaderLoop);
  Timer? _wait;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _shown = true;
    } else {
      _wait = Timer(widget.delay, () {
        if (!mounted) return;
        setState(() => _shown = true);
        _sync();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  /// Loops only once shown and only with animations on.
  void _sync() {
    final run = _shown && !MediaQuery.disableAnimationsOf(context);
    if (!run) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return Semantics(
      label: 'Loading',
      liveRegion: true,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 48,
        child: _shown ? RepaintBoundary(child: CustomPaint(painter: _LoaderPainter(_c, t.ink, t.accentLine))) : null,
      ),
    );
  }
}

class _LoaderPainter extends CustomPainter {
  _LoaderPainter(this.progress, this.plate, this.bar) : super(repaint: progress);

  final Animation<double> progress;
  final Color plate, bar;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 48;
    final dy = 7 * k * math.cos(progress.value * 2 * math.pi);
    final mid = size.height / 2 + dy;
    canvas.drawLine(
      Offset(3 * k, mid),
      Offset(45 * k, mid),
      Paint()
        ..color = bar
        ..strokeWidth = 3 * k
        ..strokeCap = StrokeCap.round,
    );
    final fill = Paint()..color = plate;
    for (final left in [true, false]) {
      for (final (i, h) in [(0, 28.0), (1, 18.0)]) {
        final x = left ? (7 + i * 7) * k : (41 - i * 7 - 5) * k;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x + 2.5 * k, mid), width: 5 * k, height: h * k),
            Radius.circular(1.5 * k),
          ),
          fill,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_LoaderPainter old) => old.plate != plate || old.bar != bar;
}

/// A whole number that counts up from 0 once, over 300 ms, and ends on exactly [value].
class CountUp extends StatelessWidget {
  const CountUp({super.key, required this.value, required this.builder});

  final int value;
  final Widget Function(BuildContext context, int shown) builder;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? value.toDouble() : 0, end: value.toDouble()),
      duration: still ? Duration.zero : countUpTime,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => builder(context, v.round()),
    );
  }
}

/// A panel that fades in and rises 12 px the first time it appears in this app run, a little after
/// the one before it ([order]). [id] names it: once played, it never plays again (tab switches).
class Arrive extends StatefulWidget {
  const Arrive({super.key, required this.id, required this.child, this.order = 0});

  final String id;
  final int order;
  final Widget child;

  static final Set<String> _played = {};

  /// Forget what has played, for tests.
  static void reset() => _played.clear();

  @override
  State<Arrive> createState() => _ArriveState();
}

class _ArriveState extends State<Arrive> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  late final CurvedAnimation _curve;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final wait = arriveStagger * widget.order;
    final total = arriveTime + wait;
    _c.duration = total;
    _curve = CurvedAnimation(
      parent: _c,
      curve: Interval(wait.inMicroseconds / total.inMicroseconds, 1, curve: Curves.easeOutCubic),
    );
    final first = Arrive._played.add(widget.id);
    if (first && !MediaQuery.disableAnimationsOf(context)) {
      _c.forward();
    } else {
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) => Transform.translate(offset: Offset(0, 12 * (1 - _curve.value)), child: child),
    ),
  );
}
