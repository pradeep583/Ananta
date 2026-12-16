// The button set, in one file: AkButton (primary 56 dp accent pill, or secondary 48 dp tonal pill),
// AkTextAction (text only, 48 dp), AkIconButton (48 dp, one drawn icon) and AkPill (choice chip).
// Press = scale 0.97 over 100 ms (AkPress); the primary button also gives a light haptic.
import 'package:flutter/widgets.dart';

import '../haptics.dart';
import '../tokens.dart';
import 'icons.dart';
import 'press.dart';
import 'style_scope.dart';

class AkButton extends StatelessWidget {
  const AkButton({super.key, required this.label, required this.onPressed, this.primary = true, this.icon});

  final String label;
  final VoidCallback? onPressed;

  /// False gives the secondary tonal pill.
  final bool primary;
  final AkIcon? icon;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final enabled = onPressed != null;
    final height = primary ? Sizes.primary : Sizes.target;
    final fill = primary ? t.accent : t.pressed;
    final on = primary ? t.onAccent : t.ink;
    final radius = t.radiusButton;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Ico(icon!, size: 20, color: on), const SizedBox(width: Space.s)],
        Flexible(
          child: Text(
            label,
            style: (primary ? Type.heading : Type.label).copyWith(color: on),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: AkPress(
        onTap: onPressed == null
            ? null
            : () {
                if (primary) Haptics.tick();
                onPressed!();
              },
        label: label,
        radius: radius,
        minHeight: height,
        child: DecoratedBox(
          decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(radius)),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
              child: Center(widthFactor: 1, child: content),
            ),
          ),
        ),
      ),
    );
  }
}

/// A text-only button (Skip, Hide, Not this): 48 dp high, label in the accent text colour.
class AkTextAction extends StatelessWidget {
  const AkTextAction(this.label, {super.key, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return AkPress(
      onTap: onTap,
      label: label,
      radius: t.radiusButton,
      child: Center(
        widthFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.m),
          child: Text(label, style: Type.label.copyWith(color: t.accentText)),
        ),
      ),
    );
  }
}

/// A round 48 dp button holding one drawn icon. [label] is its screen-reader name.
class AkIconButton extends StatelessWidget {
  const AkIconButton({super.key, required this.icon, required this.label, required this.onTap, this.filled = false});

  final AkIcon icon;
  final String label;
  final VoidCallback? onTap;

  /// True gives the raised tone behind the icon.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return AkPress(
      onTap: onTap,
      label: label,
      radius: Sizes.target / 2,
      child: SizedBox(
        width: Sizes.target,
        height: Sizes.target,
        child: DecoratedBox(
          decoration: BoxDecoration(color: filled ? t.pressed : null, shape: BoxShape.circle),
          child: Center(child: Ico(icon, size: 24, color: t.ink)),
        ),
      ),
    );
  }
}

/// A choice chip (48 dp, tappable) and AkPill.small (32 dp, display only).
/// Selected = accent fill with the on-accent text colour; unselected = raised tone.
class AkPill extends StatelessWidget {
  const AkPill({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.icon,
    this.dense = false,
    this.semanticLabel,
  }) : small = false;

  /// Display only: not tappable, 32 dp high.
  const AkPill.small({super.key, required this.label, this.selected = false, this.icon})
    : small = true,
      dense = false,
      semanticLabel = null,
      onTap = null;

  final String label;
  final VoidCallback? onTap;
  final bool selected, small;

  /// Tighter side padding, for crowded rows such as the rest bar.
  final bool dense;
  final AkIcon? icon;

  /// The screen-reader name when it differs from the visible [label] (e.g. '15 s' beside a minus icon).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final fg = selected ? t.onAccent : t.ink;
    final height = small ? 32.0 : Sizes.target;
    final body = DecoratedBox(
      decoration: BoxDecoration(
        color: selected ? t.accent : t.pressed,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: small || dense ? Space.m : Space.l, vertical: Space.xs),
          child: Center(
            widthFactor: 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Ico(icon!, size: 20, color: fg), const SizedBox(width: Space.xs)],
                Flexible(
                  child: Text(label, style: Type.label.copyWith(color: fg)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (small) {
      return Semantics(container: true, label: label, excludeSemantics: true, child: body);
    }
    return AkPress(onTap: onTap, label: semanticLabel ?? label, selected: selected, radius: height / 2, child: body);
  }
}
