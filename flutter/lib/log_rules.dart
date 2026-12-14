// Set logger rules. Pure Dart. The spike keeps sets in memory; storage arrives in Phase 2.
import 'dart:math' as math;

class SetEntry {
  const SetEntry(this.id, this.kg, this.reps);
  final int id;
  final double kg;
  final int reps;
}

enum Field {
  weight(0, 500, 2.5),
  reps(1, 100, 1);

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
  if (field == Field.reps) return n == n.roundToDouble() ? n : null;
  return (n * 100).round() / 100;
}

double stepValue(String text, Field field, int direction, double fallback) {
  final current = parseValue(text, field) ?? fallback;
  final next = ((current + direction * field.step) * 100).round() / 100;
  return math.min(field.max, math.max(field.min, next));
}

/// "40" rather than "40.0".
String show(double value) => value == value.roundToDouble() ? value.toInt().toString() : value.toString();
