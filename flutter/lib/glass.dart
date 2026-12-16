// Shared flat pieces: a surface, a press target, a switch, segments, a collapsing title and a confirm sheet.
// Flat since R3 (D2): no blur, no shadow, no gradient. Motion moves or fades only.
import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'tokens.dart';

/// The spring-like curve for everything that moves.
const spring = Cubic(0.22, 1, 0.36, 1);
const micro = Duration(milliseconds: 150), standard = Duration(milliseconds: 280);

abstract final class Radii {
  static const small = 8.0, medium = 12.0, card = 20.0, sheet = 28.0;
}

/// Error ink for the current style and brightness: read from the tokens, never from their identity.
Color dangerOf(Tokens t) => t.danger;

/// A flat surface: the style's surface colour, a one pixel rule, no blur, no shadow, no gradient (D2).
/// [blur] is accepted so older callers still compile; it does nothing.
class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, this.radius = Radii.card, this.blur = false});

  final Widget child;
  final double radius;
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: shape,
        border: Border.all(color: t.divider),
      ),
      child: ClipRRect(borderRadius: shape, child: child),
    );
  }
}

/// Anything tappable: shrinks to 0.97 when pressed, shows a ring for the keyboard, and
/// says what it is to the screen reader.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.label,
    this.selected,
    this.toggled,
    this.radius = Radii.medium,
    this.autofocus = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  final bool? selected, toggled;
  final double radius;
  final bool autofocus;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with PressState {
  bool _ring = false;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final enabled = widget.onTap != null;
    return Semantics(
      container: true,
      button: widget.toggled == null,
      toggled: widget.toggled,
      enabled: enabled,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: widget.label != null,
      onTap: widget.onTap,
      child: FocusableActionDetector(
        enabled: enabled,
        autofocus: widget.autofocus,
        onShowFocusHighlight: (shown) => setState(() => _ring = shown),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap?.call())},
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) {
            if (enabled) press();
          },
          onTapCancel: cancelPress,
          onTapUp: (_) => release(),
          child: AnimatedScale(
            scale: down && !still ? 0.97 : 1,
            duration: micro,
            curve: spring,
            child: AnimatedOpacity(
              opacity: down ? 0.7 : 1,
              duration: micro,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.radius),
                  border: _ring ? Border.all(color: t.accentLine, width: 2) : null,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: Sizes.target, minWidth: Sizes.target),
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

/// On or off. The knob springs across; the track's fill and the knob's side both tell the state.
class Toggle extends StatelessWidget {
  const Toggle({super.key, required this.value, required this.label, required this.onChange});

  final bool value;
  final String label;
  final ValueChanged<bool> onChange;

  static const _width = 52.0, _height = 32.0, _knob = 24.0, _gap = 4.0;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return Pressable(
      label: label,
      toggled: value,
      radius: _height,
      onTap: () {
        onChange(!value);
      },
      child: SizedBox(
        height: Sizes.target,
        child: Center(
          widthFactor: 1,
          child: Container(
            width: _width,
            height: _height,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: _gap - 1),
            decoration: BoxDecoration(
              color: value ? t.ink : null,
              border: Border.all(color: value ? t.ink : t.control),
              borderRadius: BorderRadius.circular(_height / 2),
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: value ? 1 : 0),
              duration: still ? Duration.zero : standard,
              curve: spring,
              builder: (context, at, child) =>
                  Transform.translate(offset: Offset(at * (_width - _knob - _gap * 2), 0), child: child),
              child: Container(
                width: _knob,
                height: _knob,
                decoration: BoxDecoration(shape: BoxShape.circle, color: value ? t.bg : t.control),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two to four choices with a pill that slides to the current one.
class Segments<T> extends StatelessWidget {
  const Segments({
    super.key,
    required this.values,
    required this.current,
    required this.nameOf,
    required this.onChoose,
  });

  final List<T> values;
  final T current;
  final String Function(T) nameOf;
  final ValueChanged<T> onChoose;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final index = values.indexOf(current);
    return Container(
      padding: const EdgeInsets.all(Space.xs),
      decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(Radii.medium)),
      child: Stack(
        children: [
          Positioned.fill(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 1 / values.length,
              // A slide of its own width per step: transform only.
              child: AnimatedSlide(
                offset: Offset(index.toDouble(), 0),
                duration: still ? Duration.zero : standard,
                curve: spring,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: t.ink, borderRadius: BorderRadius.circular(Radii.small)),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final value in values)
                Expanded(
                  child: Pressable(
                    label: nameOf(value),
                    selected: value == current,
                    radius: Radii.small,
                    onTap: () {
                      onChoose(value);
                    },
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: Space.s),
                        child: Text(
                          nameOf(value),
                          textAlign: TextAlign.center,
                          style: Type.label.copyWith(color: value == current ? t.bg : t.ink),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A title that starts large and settles into a small flat bar as the page scrolls under it.
class CollapsingTitle extends SliverPersistentHeaderDelegate {
  CollapsingTitle(this.title, this.textScale);

  final String title;

  /// How much the system enlarges text, so the bar grows with it.
  final double textScale;

  @override
  double get minExtent => 40 + 28 * textScale;
  @override
  double get maxExtent => 56 + 48 * textScale;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final t = Tokens.of(context);
    final closed = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    return Stack(
      fit: StackFit.expand,
      children: [
        // A flat bar with a rule, painted only once the page has scrolled under it.
        if (closed > 0)
          Opacity(
            opacity: closed,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.bg,
                border: Border(bottom: BorderSide(color: t.divider)),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.l, 0, Space.l, Space.m),
            child: Transform.scale(
              scale: 1 - 0.38 * closed,
              alignment: Alignment.bottomLeft,
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  style: Type.title.copyWith(fontSize: 36, height: 40 / 36, color: t.ink),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool shouldRebuild(CollapsingTitle old) => old.title != title || old.textScale != textScale;
}

/// Asks before something that cannot be undone. No filled button: neither answer is pushed.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final still = MediaQuery.disableAnimationsOf(context);
  final answer = await Navigator.of(context).push<bool>(
    PageRouteBuilder<bool>(
      opaque: false,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: const Color(0x66000000),
      transitionDuration: still ? micro : standard,
      reverseTransitionDuration: still ? micro : const Duration(milliseconds: 220),
      pageBuilder: (context, _, _) => _ConfirmSheet(title: title, message: message, action: action),
      transitionsBuilder: (context, animation, _, child) {
        final eased = CurvedAnimation(parent: animation, curve: spring, reverseCurve: Curves.easeIn);
        return still
            ? FadeTransition(opacity: eased, child: child)
            : SlideTransition(
                position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(eased),
                child: child,
              );
      },
    ),
  );
  return answer ?? false;
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({required this.title, required this.message, required this.action});

  final String title, message, action;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    Widget button(String label, Color color, bool value, {bool autofocus = false}) => Pressable(
      autofocus: autofocus,
      onTap: () => Navigator.of(context).pop(value),
      child: Container(
        constraints: const BoxConstraints(minHeight: Sizes.primary),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(Space.s),
        decoration: BoxDecoration(
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(Radii.medium),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Type.heading.copyWith(color: color),
        ),
      ),
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(Space.s),
              child: Glass(
                radius: Radii.sheet,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(Space.l),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, style: Type.title.copyWith(color: t.ink)),
                      const SizedBox(height: Space.s),
                      Text(message, style: Type.body.copyWith(color: t.ink)),
                      const SizedBox(height: Space.xl),
                      button(action, dangerOf(t), true),
                      const SizedBox(height: Space.l),
                      button('Cancel', t.ink, false, autofocus: true),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
