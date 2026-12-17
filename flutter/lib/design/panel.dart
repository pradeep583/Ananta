// The shared surfaces: AkPanel (tonal card), AkHero (accent card) and AkStat (a big number).
// Tone first; optional flat hairline border, no shadow, no gradient.
import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'style_scope.dart';

class AkPanel extends StatelessWidget {
  const AkPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.l),
    this.pressedTone = false,
    this.minHeight = 0,
    this.radius,
    this.border,
    this.borderWidth = 1,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Fill uses the raised tone `pressed` instead of `surface`.
  final bool pressedTone;
  final double minHeight;

  /// Overrides the style's panel radius.
  final double? radius;

  /// Optional flat border colour; null means tone-only with no border.
  final Color? border;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pressedTone ? t.pressed : t.surface,
        borderRadius: BorderRadius.circular(radius ?? t.radiusPanel),
        border: border == null ? null : Border.all(color: border!, width: borderWidth),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// The one accent card on a screen. Text inside defaults to `onAccent`.
class AkHero extends StatelessWidget {
  const AkHero({super.key, this.child, this.padding = const EdgeInsets.all(20), this.minHeight = 0});

  final Widget? child;
  final EdgeInsetsGeometry padding;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(t.radiusHero)),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight, minWidth: double.infinity),
        child: Padding(
          padding: padding,
          child: DefaultTextStyle.merge(
            style: TextStyle(color: t.ink),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

/// A big tabular number over a 13 px caption. [accent] sets the number in the accent text colour.
class AkStat extends StatelessWidget {
  const AkStat({super.key, required this.big, required this.caption, this.accent = false});

  final String big, caption;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return Semantics(
      container: true,
      label: '$big, $caption',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(big, style: Type.big.copyWith(color: accent ? t.accentText : t.ink)),
          Text(caption, style: Type.caption.copyWith(color: t.muted)),
        ],
      ),
    );
  }
}

/// Caps the text scale for a pinned bar or the tab bar, so large text never lets them take over the
/// screen. The page above still scrolls at the full scale.
class CapTextScale extends StatelessWidget {
  const CapTextScale({super.key, required this.child, this.max = 1.3});

  final Widget child;
  final double max;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(textScaler: media.textScaler.clamp(maxScaleFactor: max)),
      child: child,
    );
  }
}
