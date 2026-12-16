// Set logger input rules. Pure Dart.
import 'dart:math' as math;

enum Field {
  weight(0, 500, 2.5),
  reps(1, 100, 1),
  seconds(1, 600, 5);

  const Field(this.min, this.max, this.step);
  final double min, max, step;
}

final _number = RegExp(r'^(\d+(\.\d+)?|\.\d+)$');

/// The typed text as a usable value, or null if it is not one.
double? parseValue(String text, Field field) {
  final clean = text.trim().replaceAll(',', '.');
  if (!_number.hasMatch(clean)) return null;
  final n = double.parse(clean);
  if (n < field.min || n > field.max) return null;
  if (field != Field.weight) return n == n.roundToDouble() ? n : null;
  return (n * 100).round() / 100;
}

double stepValue(String text, Field field, int direction, double fallback, [double? step]) {
  final current = parseValue(text, field) ?? fallback;
  final next = ((current + direction * (step ?? field.step)) * 100).round() / 100;
  return math.min(field.max, math.max(field.min, next));
}

/// "40" rather than "40.0".
/// Display a kg value or change: rounded to the nearest 0.5, no trailing '.0'.
String formatKg(double kg) {
  final r = (kg * 2).round() / 2;
  return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
}

/// Same as [formatKg] with a '+' for gains.
String formatKgDelta(double kg) => kg > 0 ? '+${formatKg(kg)}' : formatKg(kg);

String show(double value) => value == value.roundToDouble() ? value.toInt().toString() : value.toString();
