// Which visual direction the design components use. Default is Chalk when no scope is above.
import 'package:flutter/widgets.dart';

import '../tokens.dart';

class StyleScope extends InheritedWidget {
  const StyleScope({super.key, required this.style, this.accent, required super.child});

  final AppStyle style;

  /// Null means the style's own accent.
  final AppAccent? accent;

  static AppStyle of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StyleScope>()?.style ?? AppStyle.chalk;

  static AppAccent? accentOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<StyleScope>()?.accent;

  @override
  bool updateShouldNotify(StyleScope oldWidget) => style != oldWidget.style || accent != oldWidget.accent;
}

abstract final class Ak {
  /// The tokens every design component reads: style from [StyleScope], brightness from the phone.
  static Tokens tokens(BuildContext context) => Tokens.resolve(
    StyleScope.of(context),
    MediaQuery.platformBrightnessOf(context),
    accent: StyleScope.accentOf(context),
  );
}
