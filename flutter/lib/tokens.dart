// Every design token lives here. Source: docs/design-taste.md and docs/ui-principles.md.
import 'package:flutter/widgets.dart';

import 'design/style_scope.dart';

/// The two visual directions (docs/design-system-v2.md). Chalk is the default and the only one the
/// current screens use; Mitti is selected through StyleScope (lib/design/style_scope.dart).
enum AppStyle { chalk, mitti }

/// The accent colour the player may pick (docs/decisions.md D13). Null means the style's own: Chalk
/// is orange, Mitti is saffron.
enum AppAccent {
  orange('Orange'),
  saffron('Saffron'),
  teal('Teal'),
  blue('Blue'),
  green('Green');

  const AppAccent(this.label);
  final String label;
}

/// Both styles use tonal panels now (docs/decisions.md D2, D15); `ruled` stays defined but unused.
enum PanelKind { ruled, tonal }

class Tokens {
  const Tokens._({
    required this.style,
    required this.bg,
    required this.surface,
    required this.pressed,
    required this.ink,
    required this.muted,
    required this.control,
    required this.divider,
    required this.accentLine,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.danger,
    required this.ready,
  });

  final AppStyle style;
  final Color bg, surface, pressed, ink, muted, control, divider, accentLine;

  /// Accent fill, the text on it, and accent used as text (4.5:1 on bg and surface).
  final Color accent, onAccent, accentText;

  /// Error ink. Never used for lifting results.
  final Color danger;

  /// Rested / ready (a muscle that has recovered): teal, never the accent.
  final Color ready;

  /// Figure skin: a neutral between ink and background.
  Color get skin => Color.lerp(bg, ink, 0.52)!;

  bool get _chalk => style == AppStyle.chalk;

  // Shape tokens (design-system-v2 section 1).
  double get radiusRow => _chalk ? 0 : 20;
  double get radiusButton => 28;
  double get radiusSheet => _chalk ? 28 : 32;
  double get radiusPanel => _chalk ? 24 : 28;
  double get radiusHero => _chalk ? 28 : 32;
  PanelKind get panelKind => PanelKind.tonal;

  // Type per style (design-system-v2 section 4).
  TextStyle get hero => _chalk ? Type.hero : Type.heroB;
  TextStyle get display => _chalk ? Type.display : Type.displayB;
  TextStyle get title => _chalk ? Type.title : Type.titleB;
  TextStyle get numeric => _chalk ? Type.numeric : Type.numericB;
  TextStyle get body => _chalk ? Type.body : Type.bodyB;

  /// Muscle fill ramp: accent at 0, 20, 40, 65 and 100 percent over [pressed]. [step] is 0 to 4.
  Color fill(int step) => Color.lerp(pressed, accent, const [0.0, 0.2, 0.4, 0.65, 1.0][step.clamp(0, 4)])!;

  static const light = Tokens._(
    style: AppStyle.chalk,
    bg: Color(0xFFEDE9DF),
    surface: Color(0xFFFBF9F4),
    pressed: Color(0xFFE4DFD2),
    ink: Color(0xFF161513),
    muted: Color(0xFF5C574F),
    control: Color(0xFF7E776C),
    divider: Color(0xFFD9D3C7),
    accentLine: Color(0xFFC94314),
    accent: Color(0xFFE8541E),
    onAccent: Color(0xFF161513),
    accentText: Color(0xFF9F360D),
    danger: Color(0xFF9E1B32),
    ready: Color(0xFF1F7A72),
  );

  static const dark = Tokens._(
    style: AppStyle.chalk,
    bg: Color(0xFF121110),
    surface: Color(0xFF1C1A18),
    pressed: Color(0xFF26231F),
    ink: Color(0xFFF2EDE4),
    muted: Color(0xFFA39B8F),
    control: Color(0xFF7D766B),
    divider: Color(0xFF332F2A),
    accentLine: Color(0xFFFF6B2C),
    accent: Color(0xFFFF6B2C),
    onAccent: Color(0xFF14110F),
    accentText: Color(0xFFFF7A45),
    danger: Color(0xFFFF8FA0),
    ready: Color(0xFF4FB3A9),
  );

  // Mitti. `divider` is not in design-system-v2 section 3; these two values are derived (a step
  // between pressed and control) and are [unverified] for contrast.
  static const mittiLight = Tokens._(
    style: AppStyle.mitti,
    bg: Color(0xFFECE3D3),
    surface: Color(0xFFFAF5EB),
    pressed: Color(0xFFE0D5C1),
    ink: Color(0xFF1E1712),
    muted: Color(0xFF5E5245),
    control: Color(0xFF837564),
    divider: Color(0xFFD6CAB5),
    accentLine: Color(0xFFA66A00),
    accent: Color(0xFFE9A21B),
    onAccent: Color(0xFF1E1712),
    accentText: Color(0xFF7A4E00),
    danger: Color(0xFF9A2330),
    ready: Color(0xFF1F7A72),
  );

  static const mittiDark = Tokens._(
    style: AppStyle.mitti,
    bg: Color(0xFF120E0B),
    surface: Color(0xFF241C16),
    pressed: Color(0xFF33291F),
    ink: Color(0xFFF3EBDD),
    muted: Color(0xFFBDB1A0),
    control: Color(0xFF8C7F6E),
    divider: Color(0xFF3C3228),
    accentLine: Color(0xFFF2B134),
    accent: Color(0xFFF2B134),
    onAccent: Color(0xFF17120E),
    accentText: Color(0xFFF2B134),
    danger: Color(0xFFFF8E8E),
    ready: Color(0xFF4FB3A9),
  );

  // Accent sets: fill, text on the fill, accent as text, accent as a line. Orange and saffron are the
  // original values; teal, blue and green are proven in test/design_contrast_test.dart.
  static const _orangeLight = (Color(0xFFE8541E), Color(0xFF161513), Color(0xFF9F360D), Color(0xFFC94314));
  static const _orangeDark = (Color(0xFFFF6B2C), Color(0xFF14110F), Color(0xFFFF7A45), Color(0xFFFF6B2C));
  static const _saffronLight = (Color(0xFFE9A21B), Color(0xFF1E1712), Color(0xFF7A4E00), Color(0xFFA66A00));
  static const _saffronDark = (Color(0xFFF2B134), Color(0xFF17120E), Color(0xFFF2B134), Color(0xFFF2B134));
  static const _tealLight = (Color(0xFF20B2AA), Color(0xFF161513), Color(0xFF096259), Color(0xFF0F8A85));
  static const _tealDark = (Color(0xFF26BDB5), Color(0xFF161513), Color(0xFF3FD6CE), Color(0xFF26BDB5));
  static const _blueLight = (Color(0xFF4A90E2), Color(0xFF161513), Color(0xFF1C5A9E), Color(0xFF2F73C4));
  static const _blueDark = (Color(0xFF5BA0F0), Color(0xFF161513), Color(0xFF7DB8FF), Color(0xFF5BA0F0));
  static const _greenLight = (Color(0xFF68B02E), Color(0xFF161513), Color(0xFF366311), Color(0xFF4F8A1C));
  static const _greenDark = (Color(0xFF7AC142), Color(0xFF161513), Color(0xFF98D95F), Color(0xFF7AC142));

  static (Color, Color, Color, Color) _accentSet(AppAccent accent, bool isDark) => switch (accent) {
    AppAccent.orange => isDark ? _orangeDark : _orangeLight,
    AppAccent.saffron => isDark ? _saffronDark : _saffronLight,
    AppAccent.teal => isDark ? _tealDark : _tealLight,
    AppAccent.blue => isDark ? _blueDark : _blueLight,
    AppAccent.green => isDark ? _greenDark : _greenLight,
  };

  /// [accent] null keeps the style's own accent.
  static Tokens resolve(AppStyle style, Brightness brightness, {AppAccent? accent}) {
    final isDark = brightness == Brightness.dark;
    final base = switch (style) {
      AppStyle.chalk => isDark ? dark : light,
      AppStyle.mitti => isDark ? mittiDark : mittiLight,
    };
    if (accent == null) return base;
    final (fill, on, text, line) = _accentSet(accent, isDark);
    return Tokens._(
      style: base.style,
      bg: base.bg,
      surface: base.surface,
      pressed: base.pressed,
      ink: base.ink,
      muted: base.muted,
      control: base.control,
      divider: base.divider,
      accentLine: line,
      accent: fill,
      onAccent: on,
      accentText: text,
      danger: base.danger,
      ready: base.ready,
    );
  }

  static Tokens of(BuildContext context) => resolve(
    StyleScope.of(context),
    MediaQuery.platformBrightnessOf(context),
    accent: StyleScope.accentOf(context),
  );
}

/// Spacing scale: nothing outside it.
abstract final class Space {
  static const xs = 4.0, s = 8.0, m = 12.0, l = 16.0, xl = 24.0, xxl = 32.0, xxxl = 48.0;
}

abstract final class Sizes {
  static const target = 48.0;
  static const primary = 56.0;
  static const radius = 14.0;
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

  static final hero = _condensed.copyWith(fontSize: 52, height: 54 / 52);
  static final big = _condensed.copyWith(fontSize: 40, height: 44 / 40);
  static final display = _condensed.copyWith(fontSize: 48, height: 52 / 48);
  static final title = _condensed.copyWith(fontSize: 28, height: 32 / 28);
  static final heading = _body.copyWith(fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w600);
  static final body = _body.copyWith(fontSize: 16, height: 24 / 16);
  static final numeric = _condensed.copyWith(fontSize: 24, height: 28 / 24);
  static final label = _body.copyWith(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600);
  // Mitti: Barlow 600 where Chalk uses Barlow Condensed.
  static final displayB = _body.copyWith(fontSize: 44, height: 48 / 44, fontWeight: FontWeight.w600);
  static final heroB = _body.copyWith(fontSize: 48, height: 52 / 48, fontWeight: FontWeight.w600);
  static final titleB = _body.copyWith(fontSize: 26, height: 32 / 26, fontWeight: FontWeight.w600);
  static final numericB = _body.copyWith(fontSize: 24, height: 28 / 24, fontWeight: FontWeight.w600);
  static final bodyB = _body.copyWith(fontSize: 17, height: 26 / 17);
  static final caption = _body.copyWith(fontSize: 13, height: 18 / 13);
}
