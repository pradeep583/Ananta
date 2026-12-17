// Contrast of all four palettes, same maths as docs/specs/contrast.py (WCAG relative luminance).
import 'dart:math' as math;

import 'package:ananta/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

double _lum(Color c) {
  double f(double v) => v <= 0.03928 ? v / 12.92 : _pow((v + 0.055) / 1.055, 2.4);
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double _pow(double b, double e) => b <= 0 ? 0 : math.pow(b, e).toDouble();

double ratio(Color a, Color b) {
  final la = _lum(a), lb = _lum(b);
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final lowest = <AppAccent, double>{};
  for (final accent in AppAccent.values) {
    for (final style in AppStyle.values) {
      for (final b in Brightness.values) {
        final t = Tokens.resolve(style, b, accent: accent);
        final pairs = <String, (Color, Color, double)>{
          'onAccent on accent': (t.onAccent, t.accent, 4.5),
          'accentText on bg': (t.accentText, t.bg, 4.5),
          'accentText on surface': (t.accentText, t.surface, 4.5),
          'accentText on pressed': (t.accentText, t.pressed, 4.5),
          'accentLine on bg': (t.accentLine, t.bg, 3.0),
          'accentLine on surface': (t.accentLine, t.surface, 3.0),
          'control on bg': (t.control, t.bg, 3.0),
          'control on surface': (t.control, t.surface, 3.0),
        };
        for (final p in pairs.entries) {
          test('${accent.name} ${style.name} ${b.name}: ${p.key} >= ${p.value.$3}', () {
            final r = ratio(p.value.$1, p.value.$2);
            lowest[accent] = math.min(lowest[accent] ?? 99, r);
            expect(r, greaterThanOrEqualTo(p.value.$3), reason: '${p.key} = ${r.toStringAsFixed(2)}');
          });
        }
      }
    }
  }
  test('lowest ratio per accent', () {
    // ignore: avoid_print
    print(lowest.map((k, v) => MapEntry(k.name, v.toStringAsFixed(2))));
  });

  test('null accent keeps each style default', () {
    expect(Tokens.resolve(AppStyle.chalk, Brightness.light).accent, Tokens.light.accent);
    for (final style in AppStyle.values) {
      for (final b in Brightness.values) {
        final own = style == AppStyle.chalk ? AppAccent.orange : AppAccent.saffron;
        final a = Tokens.resolve(style, b), c = Tokens.resolve(style, b, accent: own);
        expect([c.accent, c.onAccent, c.accentText, c.accentLine], [a.accent, a.onAccent, a.accentText, a.accentLine]);
      }
    }
  });

  final palettes = {
    'chalk light': Tokens.resolve(AppStyle.chalk, Brightness.light),
    'chalk dark': Tokens.resolve(AppStyle.chalk, Brightness.dark),
    'mitti light': Tokens.resolve(AppStyle.mitti, Brightness.light),
    'mitti dark': Tokens.resolve(AppStyle.mitti, Brightness.dark),
  };

  for (final e in palettes.entries) {
    final t = e.value;
    final text = <String, (Color, Color)>{
      'ink on bg': (t.ink, t.bg),
      'ink on surface': (t.ink, t.surface),
      'ink on pressed': (t.ink, t.pressed),
      'muted on bg': (t.muted, t.bg),
      'muted on surface': (t.muted, t.surface),
      'muted on pressed': (t.muted, t.pressed),
      'accentText on bg': (t.accentText, t.bg),
      'accentText on surface': (t.accentText, t.surface),
      'accentText on pressed': (t.accentText, t.pressed),
      'onAccent on accent': (t.onAccent, t.accent),
      'bg on ink': (t.bg, t.ink),
      'danger on bg': (t.danger, t.bg),
      'danger on surface': (t.danger, t.surface),
    };
    final lines = <String, (Color, Color)>{
      'accentLine on bg': (t.accentLine, t.bg),
      'accentLine on surface': (t.accentLine, t.surface),
      'control on bg': (t.control, t.bg),
      'control on surface': (t.control, t.surface),
      'accentLine on pressed': (t.accentLine, t.pressed),
    };
    test('${e.key}: tone steps are visibly different', () {
      // v21: the owner's dark tones (#121110, #1C1A18, #26231F) step by about 1.09:1, so Chalk dark
      // is held to 1.06; every other palette keeps 1.12.
      final min = e.key == 'chalk dark' ? 1.06 : 1.12;
      expect(ratio(t.bg, t.surface), greaterThanOrEqualTo(min));
      expect(ratio(t.surface, t.pressed), greaterThanOrEqualTo(min));
    });
    for (final p in text.entries) {
      test('${e.key}: ${p.key} >= 4.5', () {
        final r = ratio(p.value.$1, p.value.$2);
        expect(r, greaterThanOrEqualTo(4.5), reason: '${e.key} ${p.key} = ${r.toStringAsFixed(2)}');
      });
    }
    for (final p in lines.entries) {
      test('${e.key}: ${p.key} >= 3.0', () {
        final r = ratio(p.value.$1, p.value.$2);
        expect(r, greaterThanOrEqualTo(3.0), reason: '${e.key} ${p.key} = ${r.toStringAsFixed(2)}');
      });
    }
  }
}
