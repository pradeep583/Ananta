// The animated opening, and the small loading loop. The full version plays on the first start of the
// day, a 0.4 s one after that. The app is built underneath, so opening the database costs no extra
// time. Tap to skip; "remove animations" skips it.
import 'dart:async';

import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'logo.dart';

class Intro extends StatefulWidget {
  const Intro({super.key, required this.claimFull, required this.child});

  /// Answers whether this start gets the full version, and remembers that it did. Null: no opening.
  final Future<bool?> Function() claimFull;
  final Widget child;

  @override
  State<Intro> createState() => _IntroState();
}

class _IntroState extends State<Intro> with TickerProviderStateMixin {
  late final AnimationController _play = AnimationController(vsync: this);
  late final AnimationController _leave = AnimationController(vsync: this, duration: shortIntroFade);
  bool _started = false, _done = false, _onScreen = false;
  bool? _full;
  Timer? _fallback;

  @override
  void initState() {
    super.initState();
    _play.addStatusListener((status) {
      if (status == AnimationStatus.completed) _leave.forward();
    });
    _leave.addStatusListener((status) {
      if (status == AnimationStatus.completed) setState(() => _done = true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _done = true;
    } else {
      // Start only once the first frame is on screen and it is known which version to play. Starting
      // at build time lets a slow cold start use up the animation before anyone sees it. The timer
      // covers an answer that never comes.
      _fallback = Timer(const Duration(seconds: 2), () {
        _onScreen = true;
        _full ??= false;
        _start();
      });
      widget.claimFull().then((full) {
        if (!mounted || _full != null) return;
        if (full == null) {
          _fallback?.cancel();
          setState(() => _done = true);
          return;
        }
        setState(() => _full = full);
        _start();
      });
      WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) {
        _onScreen = true;
        _start();
      });
    }
  }

  void _start() {
    final full = _full;
    // Not before both are ready, not twice, and not after a tap has started leaving.
    if (!mounted || !_onScreen || full == null) return;
    _fallback?.cancel();
    if (_done || _play.isAnimating || _play.value > 0 || _leave.isAnimating || _leave.value > 0) return;
    _leave.duration = full ? introFade : shortIntroFade;
    _play.duration = full ? introDuration : shortIntroDuration;
    _play.forward();
  }

  @override
  void dispose() {
    _fallback?.cancel();
    _play.dispose();
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The same tree shape before and after, so the app underneath keeps its state.
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(excluding: !_done, child: widget.child),
        if (!_done)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _leave.forward,
            child: Semantics(
              label: 'Akhada. Tap to skip.',
              button: true,
              child: FadeTransition(
                opacity: ReverseAnimation(_leave),
                child: IntroView(progress: _play, short: _full == false),
              ),
            ),
          ),
      ],
    );
  }
}

/// The intro picture at any point; also played by the measurement screen.
class IntroView extends StatelessWidget {
  const IntroView({super.key, required this.progress, this.short = false});

  final Animation<double> progress;

  /// The finished mark fading in, instead of the whole build-up.
  final bool short;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    double seconds() => (short ? 1 : progress.value) * introDuration.inMilliseconds / 1000;
    return ColoredBox(
      color: t.bg,
      child: FadeTransition(
        // Only the mark fades; the background stays solid over the app.
        opacity: short ? progress : kAlwaysCompleteAnimation,
        child: RepaintBoundary(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: LogoPainter(() => LogoFrame.at(seconds()), t, side: 220, repaint: progress),
                ),
              ),
              // The name rises into place under the floor line.
              AnimatedBuilder(
                animation: progress,
                child: ExcludeSemantics(
                  child: Text(
                    'AKHADA',
                    textScaler: TextScaler.noScaling,
                    style: Type.title.copyWith(color: t.ink, fontSize: 40, letterSpacing: 6),
                  ),
                ),
                builder: (context, child) {
                  final shown = LogoFrame.at(seconds()).name;
                  return Transform.translate(
                    offset: Offset(0, 100 + 12 * (1 - shown)),
                    child: Opacity(opacity: shown, child: child),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The mark doing reps, for waits. Still when animations are removed.
class LogoLoop extends StatefulWidget {
  const LogoLoop({super.key, this.size = 96});

  final double size;

  @override
  State<LogoLoop> createState() => _LogoLoopState();
}

class _LogoLoopState extends State<LogoLoop> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _controller.stop() : _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(widget.size),
      painter: LogoPainter(() => LogoFrame.rep(_controller.value), Tokens.of(context), repaint: _controller),
    ),
  );
}
