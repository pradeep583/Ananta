import 'package:ananta/domain/food.dart';
import 'package:ananta/domain/health_lines.dart';
import 'package:ananta/domain/ideas.dart';
import 'package:ananta/domain/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a year of different lines, in all four kinds, short and free of banned words', () {
    expect(healthLines.length, greaterThanOrEqualTo(365));
    expect(healthLines.map((l) => l.$2).toSet().length, healthLines.length);
    expect(healthLines.map((l) => l.$1).toSet(), LineKind.values.toSet());
    final banned = RegExp(
      r'\bcure|heal[s ]|disease|diabet|cholesterol|guarantee|weight loss|lose weight|calorie|kcal|\bfat\b|\bslim|\blean\b|'
      r'toned?\b|shred|belly|six.pack|no pain|excuse|lazy|cheat|earn your|burn off|detox|\bguilt',
      caseSensitive: false,
    );
    for (final (_, text) in healthLines) {
      expect(banned.hasMatch(text), isFalse, reason: text);
      expect(text.length, lessThanOrEqualTo(90), reason: text);
    }
  });

  test('one line a day, the same all day, none repeated within the count', () {
    final days = [for (var i = 0; i < healthLines.length; i++) DateTime(2026, 1, 1 + i)];
    final seen = {for (final d in days) lineFor(d.toIso8601String().substring(0, 10)).$2};
    expect(seen.length, healthLines.length);
    expect(lineFor('2026-12-14'), lineFor('2026-12-14'));
    expect(lineFor('2025-12-31'), isNotNull);
  });

  test('ideas respect the diet and there are three for every meal', () {
    for (final meal in Meal.values) {
      for (final diet in Diet.values) {
        final shown = ideasFor(meal, diet);
        expect(shown, hasLength(3), reason: '${meal.name} ${diet.name}');
        expect(shown.every((i) => i.meals.contains(meal) && i.suits(diet)), isTrue);
      }
    }
    expect(ideasFor(Meal.dinner, Diet.veg, page: 1), isNot(ideasFor(Meal.dinner, Diet.veg)));
    expect([Meal.at(8), Meal.at(13), Meal.at(17), Meal.at(21)], Meal.values);
  });

  test('adding an idea adds its portions', () {
    final idea = ideas.firstWhere((i) => i.name.startsWith('Chole'));
    final day = addIdea(const FoodDay(), idea);
    expect(
      (day.of(Portion.protein), day.of(Portion.vegFruit), day.of(Portion.carbs), day.of(Portion.water)),
      (1, 1, 2, 0),
    );
  });
}
