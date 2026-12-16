// The app's shared movement: one page transition, one tab change and one press. Only opacity,
// position and size move, nothing overshoots, and nothing lasts longer than about a third of a second. With the phone's
// animations turned off, pages and tabs fade briefly and nothing moves.
import 'dart:async';

import 'dart:ui' show FrameTiming, FramePhase;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'domain/exercises.dart';

const pageIn = Duration(milliseconds: 380);
const pageOut = Duration(milliseconds: 240);
const tabIn = Duration(milliseconds: 160);
const softFade = Duration(milliseconds: 120);

/// How long a press stays visible after the finger lifts, so a quick tap still shows.
const pressHold = Duration(milliseconds: 100);

/// Set from Settings: play the app's movement even when the phone says "remove animations".
abstract final class Motion {
  static bool always = false;
}

const _arrive = Cubic(0.22, 1, 0.36, 1);

/// Every pushed page slides in from the right over the one below, which does not move or dim.
/// Leaving is faster. Only position and opacity move.
Route<T> pageRoute<T>(WidgetBuilder builder, {RouteSettings? settings}) => _SlideRoute<T>(builder, settings: settings);

class _SlideRoute<T> extends PageRoute<T> {
  _SlideRoute(this.builder, {super.settings});

  final WidgetBuilder builder;

  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  bool get maintainState => true;
  @override
  Duration get transitionDuration => pageIn;
  @override
  Duration get reverseTransitionDuration => pageOut;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      builder(context);

  /// Not shortened to nothing by the phone's setting when the owner chose "Always".
  @override
  AnimationController createAnimationController() => AnimationController(
    duration: transitionDuration,
    reverseDuration: reverseTransitionDuration,
    debugLabel: 'akhada page',
    animationBehavior: Motion.always ? AnimationBehavior.preserve : AnimationBehavior.normal,
    vsync: navigator!,
  )..addStatusListener(TransitionWatch.status);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(parent: animation, curve: _arrive, reverseCurve: Curves.easeInCubic);
    // The new page slides in from the right and fades in; the page below stays where it is, so a
    // sheet or another page never moves it or dims it. Reduced motion: a fade only.
    if (MediaQuery.disableAnimationsOf(context)) return FadeTransition(opacity: curved, child: child);
    return SlideTransition(
      position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(curved),
      child: FadeTransition(opacity: curved, child: child),
    );
  }

  /// Nothing under a page moves when something is pushed on top of it (a sheet, a dialog or a page).
  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) => false;
}

/// Times the frames drawn while a page is moving, so "it feels rough" can become a number. It uses
/// the app's own frame timings; it has not been checked against another tool.
abstract final class TransitionWatch {
  static bool _listening = false;
  static int _begin = 0;
  static final List<(int, int)> _windows = [];
  static final List<({int frames, double worst, int slow})> moves = [];

  /// The frame budget used to call a frame slow, in ms.
  static double budget = 16.7;

  static void status(AnimationStatus status) {
    if (!_listening) {
      _listening = true;
      SchedulerBinding.instance.addTimingsCallback(_collect);
    }
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds;
    switch (status) {
      case AnimationStatus.forward || AnimationStatus.reverse:
        _begin = now;
      case AnimationStatus.completed || AnimationStatus.dismissed:
        if (_begin > 0) _windows.add((_begin, now + 20000));
        _begin = 0;
    }
  }

  static void _collect(List<FrameTiming> timings) {
    if (_windows.isEmpty) return;
    for (final window in List.of(_windows)) {
      var frames = 0, slow = 0;
      var worst = 0.0;
      var after = false;
      for (final f in timings) {
        final at = f.timestampInMicroseconds(FramePhase.vsyncStart);
        if (at > window.$2) after = true;
        if (at < window.$1 || at > window.$2) continue;
        final ms = (f.buildDuration + f.rasterDuration).inMicroseconds / 1000;
        frames++;
        if (ms > budget) slow++;
        if (ms > worst) worst = ms;
      }
      if (frames > 0) {
        moves.add((frames: frames, worst: worst, slow: slow));
        if (moves.length > 10) moves.removeAt(0);
        _windows.remove(window);
      } else if (after) {
        _windows.remove(window);
      }
    }
  }

  static String get summary {
    if (moves.isEmpty) return 'No page moves measured yet. Open a few pages, then come back.';
    final frames = moves.fold(0, (a, m) => a + m.frames);
    final slow = moves.fold(0, (a, m) => a + m.slow);
    final worst = moves.fold(0.0, (a, m) => m.worst > a ? m.worst : a);
    return 'Last ${moves.length} page moves: $slow of $frames frames slow, worst ${worst.toStringAsFixed(0)} ms '
        '(limit ${budget.toStringAsFixed(1)} ms).';
  }
}

/// Which page you came from, so the back link can say so.
class Trail extends NavigatorObserver {
  static final Map<Route<dynamic>, Route<dynamic>?> _from = {};

  /// The label of the tab that is showing, set by the shell.
  static String tab = 'Today';

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _from[route] = previousRoute;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _from.remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _from.remove(route);

  static String labelFor(BuildContext context) {
    final route = ModalRoute.of(context);
    final name = _from[route]?.settings.name;
    if (name == null) return 'Back';
    if (name == '/') return tab;
    if (name.startsWith('/exercise/')) {
      final key = name.substring('/exercise/'.length);
      for (final e in Exercise.values) {
        if (e.name == key) return e.label;
      }
      return 'Exercise';
    }
    return switch (name) {
      '/session' => 'Workout',
      '/exercises' => 'All exercises',
      '/routine' => 'Routine',
      '/focus' => 'Change',
      '/akhada' => 'Your akhada',
      _ => 'Back',
    };
  }
}

/// The arriving tab comes from the side it lives on. The one being left goes at once, so two lists
/// are never on top of each other.
class TabEnter extends StatefulWidget {
  const TabEnter({super.key, required this.from, required this.child});

  /// -1 for the left, 1 for the right, 0 for no movement (the first screen).
  final int from;
  final Widget child;

  @override
  State<TabEnter> createState() => _TabEnterState();
}

class _TabEnterState extends State<TabEnter> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, animationBehavior: AnimationBehavior.preserve);
  late final _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
  bool _started = false, _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _still = MediaQuery.disableAnimationsOf(context);
    _controller.duration = _still ? softFade : tabIn;
    widget.from == 0 ? _controller.value = 1 : _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: SlideTransition(
      position: Tween(begin: Offset(_still ? 0 : 0.05 * widget.from, 0), end: Offset.zero).animate(_curve),
      child: widget.child,
    ),
  );
}

/// The pressed state of a control: on the moment it is touched, and held briefly after.
mixin PressState<T extends StatefulWidget> on State<T> {
  bool down = false;
  Timer? _release;

  void press() {
    _release?.cancel();
    setState(() => down = true);
  }

  void release() {
    _release?.cancel();
    _release = Timer(pressHold, () {
      if (mounted) setState(() => down = false);
    });
  }

  /// The finger moved away: this was a scroll, not a press.
  void cancelPress() {
    _release?.cancel();
    setState(() => down = false);
  }

  @override
  void dispose() {
    _release?.cancel();
    super.dispose();
  }
}

const appearTime = Duration(milliseconds: 260);
const appearStep = Duration(milliseconds: 40);

/// Something that has just come into being (a new set, the rest bar, an undo bar) fades up into
/// place instead of popping. Leaving stays instant. It plays once: a list keeps it alive, so
/// scrolling never replays it, and nothing waits for it, taps included.
class Appear extends StatefulWidget {
  const Appear({super.key, required this.child, this.play = true, this.order = 0});

  final Widget child;

  /// Place in a group arriving together: each waits a little longer than the one before.
  final int order;

  /// False for what was already there.
  final bool play;

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final _controller = AnimationController(vsync: this, animationBehavior: AnimationBehavior.preserve);
  late final CurvedAnimation _curve;
  bool _started = false, _still = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _still = MediaQuery.disableAnimationsOf(context);
    final wait = _still ? Duration.zero : appearStep * widget.order;
    final total = (_still ? softFade : appearTime) + wait;
    _controller.duration = total;
    _curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(wait.inMicroseconds / total.inMicroseconds, 1, curve: Curves.easeOutCubic),
    );
    widget.play ? _controller.forward() : _controller.value = 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FadeTransition(
      opacity: _curve,
      child: AnimatedBuilder(
        animation: _curve,
        child: widget.child,
        builder: (context, child) =>
            Transform.translate(offset: Offset(0, _still ? 0 : 20 * (1 - _curve.value)), child: child),
      ),
    );
  }
}
