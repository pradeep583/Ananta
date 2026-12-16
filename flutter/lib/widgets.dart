// Flat controls built on the base widget layer, so no UI package is needed for the spike.
import 'package:flutter/widgets.dart';

import 'motion.dart';

import 'drawn_tick.dart';
import 'tokens.dart';

/// A tappable area of at least 48 dp with a pressed state and a screen-reader role.
class Tap extends StatefulWidget {
  const Tap({
    super.key,
    required this.child,
    required this.onTap,
    this.label,
    this.selected,
    this.background,
    this.border,
    this.minHeight = Sizes.target,
    this.minWidth = Sizes.target,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  final bool? selected;
  final Color? background;
  final Border? border;
  final double minHeight, minWidth;

  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> with PressState {
  @override
  Widget build(BuildContext context) => Semantics(
    // Its own node, so the screen reader outlines the control and not the row around it.
    container: true,
    button: true,
    enabled: widget.onTap != null,
    selected: widget.selected,
    label: widget.label,
    excludeSemantics: widget.label != null,
    onTap: widget.onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => press(),
      onTapCancel: cancelPress,
      onTapUp: (_) => release(),
      child: AnimatedScale(
        duration: pressHold,
        scale: down && !MediaQuery.disableAnimationsOf(context) ? 0.97 : 1,
        child: AnimatedOpacity(
          // At once on the way down, eased on the way back.
          duration: down ? Duration.zero : pressHold,
          opacity: down ? 0.6 : 1,
          child: Container(
            constraints: BoxConstraints(minHeight: widget.minHeight, minWidth: widget.minWidth),
            decoration: BoxDecoration(
              color: widget.background,
              border: widget.border,
              borderRadius: widget.border?.isUniform ?? true ? BorderRadius.circular(Sizes.radius) : null,
            ),
            child: Center(widthFactor: 1, heightFactor: 1, child: widget.child),
          ),
        ),
      ),
    ),
  );
}

class OutlineAction extends StatelessWidget {
  const OutlineAction({super.key, required this.label, required this.onTap, this.selected = false});

  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return Tap(
      onTap: onTap,
      selected: selected,
      background: selected ? t.ink : null,
      border: Border.all(color: selected ? t.ink : t.control),
      minWidth: 112,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
        child: Text(label, style: Type.label.copyWith(color: selected ? t.bg : t.ink)),
      ),
    );
  }
}

/// A row of choices; the current one is bold and underlined, so colour is not the only mark.
class Choices<T> extends StatelessWidget {
  const Choices({super.key, required this.values, required this.current, required this.nameOf, required this.onChoose});

  final List<T> values;
  final T current;
  final String Function(T) nameOf;
  final ValueChanged<T> onChoose;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return Row(
      children: [
        for (final value in values)
          Expanded(
            child: Tap(
              onTap: () => onChoose(value),
              selected: value == current,
              border: Border(
                bottom: BorderSide(color: value == current ? t.accent : t.divider, width: value == current ? 3 : 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(Space.s),
                child: Text(
                  nameOf(value),
                  textAlign: TextAlign.center,
                  style: Type.body.copyWith(
                    color: value == current ? t.ink : t.muted,
                    fontWeight: value == current ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class Section extends StatelessWidget {
  const Section({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // Space and the heading separate sections; a line here would double the last row's line.
    return Padding(
      padding: const EdgeInsets.only(top: Space.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: Type.heading)),
          const SizedBox(height: Space.s),
          ...children,
        ],
      ),
    );
  }
}

/// What just happened, with a way back.
class UndoBar extends StatelessWidget {
  const UndoBar({super.key, required this.text, required this.onUndo});

  final String text;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return Appear(
      child: Semantics(
        liveRegion: true,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: Space.s),
              child: ExcludeSemantics(child: DrawnTick(color: t.accentLine)),
            ),
            Expanded(child: Text(text, style: Type.body)),
            Tap(
              onTap: onUndo,
              child: Text(
                'Undo',
                style: Type.label.copyWith(color: t.ink, decoration: TextDecoration.underline),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A read or write problem: what happened, what is safe, and a way to try again.
class ProblemBanner extends StatelessWidget {
  const ProblemBanner({super.key, required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: Space.l),
        padding: const EdgeInsets.fromLTRB(Space.m, Space.s, Space.s, Space.s),
        decoration: BoxDecoration(
          color: t.surface,
          border: Border(left: BorderSide(color: t.ink, width: 4)),
        ),
        child: Row(
          children: [
            Expanded(child: Text(text, style: Type.body)),
            Tap(
              onTap: onRetry,
              child: Text('Try again', style: Type.label.copyWith(color: t.ink)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown while the database opens. A read problem has its own banner instead.
/// Grey blocks where the content will be, breathing gently, until the log has opened.
class LoadingLine extends StatefulWidget {
  const LoadingLine({super.key});

  @override
  State<LoadingLine> createState() => _LoadingLineState();
}

class _LoadingLineState extends State<LoadingLine> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Opacity only. With animations off the blocks stay still.
    if (!MediaQuery.disableAnimationsOf(context)) _pulse.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    Widget block(double height, {double? width, double radius = Space.m}) => Container(
      height: height,
      width: width,
      decoration: BoxDecoration(color: t.divider, borderRadius: BorderRadius.circular(radius)),
    );
    return Semantics(
      label: 'Opening your log',
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: Tween(begin: 0.45, end: 1.0).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                block(112, radius: Space.l),
                const SizedBox(height: Space.m),
                block(176, radius: Space.l),
                const SizedBox(height: Space.l),
                block(Space.xl, width: 200),
                const SizedBox(height: Space.s),
                block(Space.xl, width: 140),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A scrolling tab: title, then content, centred on wide screens.
class TabPage extends StatelessWidget {
  const TabPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.xxl),
        children: [
          Semantics(header: true, child: Text(title, style: Type.title)),
          const SizedBox(height: Space.s),
          ...children,
        ],
      ),
    ),
  );
}

/// A list row with a thin divider under it.
class Line extends StatelessWidget {
  const Line({super.key, required this.child, this.padding = const EdgeInsets.symmetric(vertical: Space.s)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: Sizes.primary),
    padding: padding,
    alignment: Alignment.centerLeft,
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: Tokens.of(context).divider)),
    ),
    child: SizedBox(width: double.infinity, child: child),
  );
}

/// A minus, a number and a plus.
class Counter extends StatelessWidget {
  const Counter({
    super.key,
    required this.value,
    required this.name,
    required this.onChange,
    this.min = 0,
    this.max = 30,
  });

  final int value, min, max;
  final String name;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    Widget button(int by, String symbol, String label) => Tap(
      label: label,
      border: Border.all(color: t.control),
      onTap: value + by < min || value + by > max ? null : () => onChange(by),
      child: Text(
        symbol,
        style: Type.numeric.copyWith(color: t.ink),
        textScaler: TextScaler.noScaling,
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(-1, '−', 'Take one off $name'),
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(40),
          child: Semantics(
            container: true,
            label: '$value $name',
            excludeSemantics: true,
            child: Text('$value', textAlign: TextAlign.center, style: Type.numeric),
          ),
        ),
        button(1, '+', 'Add one $name'),
      ],
    );
  }
}
