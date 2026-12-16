import 'package:akhada/content/muscle_guides.dart';
import 'package:akhada/domain/exercises.dart';
import 'package:akhada/domain/muscle_groups.dart';
import 'package:flutter_test/flutter_test.dart';

int words(String t) => t.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

void main() {
  final banned = RegExp(
    r'\bcure|\bheal|disease|diabet|cholesterol|guarantee|weight loss|lose weight|calorie|kcal|\bfat\b|\bslim|\blean\b|'
    r'toned?\b|shred|belly|six.pack|no pain|excuse|lazy|cheat|burn fat|ripped|\bbulk|skinny|injur|doctor|diagnos|\bguilt',
    caseSensitive: false,
  );

  test('seven muscle guides, short, plain, unique', () {
    final texts = <String>[];
    for (final g in MuscleGroup7.values) {
      final guide = guideFor(g);
      expect(guide, isNotNull, reason: g.name);
      for (final t in [guide!.howToTrain, guide.mistake, guide.feelIt]) {
        expect(words(t), inInclusiveRange(1, 12), reason: t);
        expect(t.contains('  '), isFalse, reason: t);
        expect(banned.hasMatch(t), isFalse, reason: t);
        texts.add(t);
      }
    }
    expect(texts.toSet().length, texts.length);
    final stops = texts.where((t) => t.endsWith('.')).length;
    expect(stops == 0 || stops == texts.length, isTrue, reason: 'full stops must be consistent');
  });

  test('exercise cues are 8 words or fewer, movements 14 or fewer', () {
    expect(Exercise.values.length, greaterThanOrEqualTo(25));
    for (final e in Exercise.values) {
      expect(e.main, isNotEmpty, reason: e.label);
      expect(e.cues, isNotEmpty, reason: e.label);
      for (final c in e.cues) {
        expect(words(c), inInclusiveRange(1, 8), reason: '${e.label}: $c');
        expect(banned.hasMatch(c), isFalse, reason: c);
      }
      expect(words(e.movement), inInclusiveRange(1, 14), reason: '${e.label}: ${e.movement}');
      expect(Gear.values, contains(e.gear));
      expect(Level.values, contains(e.level));
    }
  });
}
