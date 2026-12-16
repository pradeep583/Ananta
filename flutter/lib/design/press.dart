// Anything tappable in the design set: 48 dp minimum, scale 0.97 over 100 ms (linear) and opacity
// while pressed, a critically damped spring back on release, a 2 px focus ring for the keyboard,
// and a screen-reader name, role and state. Reduced motion: no scale, state changes at once.
import 'package:flutter/widgets.dart';

import '../motion.dart';
import 'spring.dart';
import 'style_scope.dart';

class AkPress extends StatefulWidget {
  const AkPress({
    super.key,
    required this.child,
    required this.onTap,
    this.label,
    this.selected,
    this.radius = 0,
    this.minHeight = 48,
    this.minWidth = 48,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  final bool? selected;
  final double radius, minHeight, minWidth;

  @override
  State<AkPress> createState() => _AkPressState();
}

class _AkPressState extends State<AkPress> with PressState, SingleTickerProviderStateMixin {
  bool _ring = false;

  /// The scale itself: 1 at rest, 0.97 while down.
  late final AnimationController _scale = AnimationController(
    vsync: this,
    lowerBound: 0.9,
    upperBound: 1,
    value: 1,
    animationBehavior: AnimationBehavior.preserve,
  );
  TickerFuture? _downRun;

  void _squash() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _downRun = _scale.animateTo(0.97, duration: const Duration(milliseconds: 100), curve: Curves.linear);
  }

  void _letGo() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _scale.value = 1;
      return;
    }
    final run = _downRun;
    if (run == null) {
      springTo(_scale, 1);
    } else {
      // Let the 100 ms press finish, then spring back. A new press cancels this run, so it never fires.
      run.whenComplete(() => springTo(_scale, 1));
    }
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final enabled = widget.onTap != null;
    const press = Duration(milliseconds: 100);
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: widget.label != null,
      onTap: widget.onTap,
      child: FocusableActionDetector(
        enabled: enabled,
        onShowFocusHighlight: (shown) => setState(() => _ring = shown),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap?.call())},
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) {
            if (enabled) {
              this.press();
              _squash();
            }
          },
          onTapCancel: () {
            cancelPress();
            _letGo();
          },
          onTapUp: (_) {
            release();
            _letGo();
          },
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: widget.minHeight, minWidth: widget.minWidth),
            child: ScaleTransition(
              scale: _scale,
              child: AnimatedOpacity(
                opacity: down ? 0.7 : 1,
                duration: still ? Duration.zero : press,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.radius),
                    border: _ring ? Border.all(color: t.accentLine, width: 2) : null,
                  ),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
