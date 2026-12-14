// Flat controls built on the base widget layer, so no UI package is needed for the spike.
import 'package:flutter/widgets.dart';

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

class _TapState extends State<Tap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    selected: widget.selected,
    label: widget.label,
    excludeSemantics: widget.label != null,
    onTap: widget.onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 100),
        opacity: _down ? 0.6 : 1,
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
    final t = Tokens.of(context);
    return Container(
      margin: const EdgeInsets.only(top: Space.xl),
      padding: const EdgeInsets.only(top: Space.l),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.divider)),
      ),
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
