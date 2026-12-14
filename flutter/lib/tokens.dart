// Every design token lives here. Source: docs/design-taste.md and docs/ui-principles.md.
import 'package:flutter/widgets.dart';

class Tokens {
  const Tokens._({
    required this.bg,
    required this.surface,
    required this.pressed,
    required this.ink,
    required this.muted,
    required this.control,
    required this.divider,
    required this.accentLine,
  });

  final Color bg, surface, pressed, ink, muted, control, divider, accentLine;

  /// Accent fill and the text on it are the same in both themes.
  Color get accent => const Color(0xFFE8541E);
  Color get onAccent => const Color(0xFF161513);

  /// Figure skin: a neutral between ink and background.
  Color get skin => Color.lerp(bg, ink, 0.52)!;

  static const light = Tokens._(
    bg: Color(0xFFF4F1EA),
    surface: Color(0xFFFBF9F4),
    pressed: Color(0xFFEAE5DA),
    ink: Color(0xFF161513),
    muted: Color(0xFF5C574F),
    control: Color(0xFF7E776C),
    divider: Color(0xFFD9D3C7),
    accentLine: Color(0xFFC94314),
  );

  static const dark = Tokens._(
    bg: Color(0xFF151412),
    surface: Color(0xFF1E1C19),
    pressed: Color(0xFF2A2723),
    ink: Color(0xFFF4F1EA),
    muted: Color(0xFFB3ADA2),
    control: Color(0xFF7D766B),
    divider: Color(0xFF35312B),
    accentLine: Color(0xFFE8541E),
  );

  static Tokens of(BuildContext context) => MediaQuery.platformBrightnessOf(context) == Brightness.dark ? dark : light;
}

/// Spacing scale: nothing outside it.
abstract final class Space {
  static const xs = 4.0, s = 8.0, m = 12.0, l = 16.0, xl = 24.0, xxl = 32.0, xxxl = 48.0;
}

abstract final class Sizes {
  static const target = 48.0;
  static const primary = 56.0;
  static const radius = 6.0;
}

/// Barlow has no Rupee glyph, so missing glyphs fall back to Android's own fonts.
const _fallback = ['Roboto', 'sans-serif'];
const _tabular = [FontFeature.tabularFigures()];

abstract final class Type {
  static const _body = TextStyle(
    fontFamily: 'Barlow',
    fontFamilyFallback: _fallback,
    fontFeatures: _tabular,
    fontWeight: FontWeight.w400,
  );
  static const _condensed = TextStyle(
    fontFamily: 'BarlowCondensed',
    fontFamilyFallback: _fallback,
    fontFeatures: _tabular,
    fontWeight: FontWeight.w600,
  );

  static final title = _condensed.copyWith(fontSize: 28, height: 32 / 28);
  static final heading = _body.copyWith(fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w600);
  static final body = _body.copyWith(fontSize: 16, height: 24 / 16);
  static final numeric = _condensed.copyWith(fontSize: 24, height: 28 / 24);
  static final label = _body.copyWith(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600);
  static final caption = _body.copyWith(fontSize: 13, height: 18 / 13);
}
