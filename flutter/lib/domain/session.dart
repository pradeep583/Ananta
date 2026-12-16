// The workout in progress: what is planned, what was skipped, and how far along it is. Pure Dart.
// It is saved as text after every change, so closing the app loses nothing.
import 'dart:convert';

import 'exercises.dart';
import 'training.dart';

class SessionItem {
  const SessionItem(this.exercise, this.sets, {this.skipped = false});
  final Exercise exercise;
  final int sets;
  final bool skipped;
}

class Workout {
  const Workout({required this.day, required this.startedAt, required this.title, required this.items, this.restEnds});

  final String day;
  final DateTime startedAt;
  final String title;
  final List<SessionItem> items;

  /// When the current rest is over, so a reopened app shows the true time left.
  final DateTime? restEnds;

  Workout copyWith({List<SessionItem>? items, DateTime? restEnds, bool clearRest = false}) => Workout(
    day: day,
    startedAt: startedAt,
    title: title,
    items: items ?? this.items,
    restEnds: clearRest ? null : restEnds ?? this.restEnds,
  );

  int doneOf(SessionItem item, Iterable<SetRecord> sets) =>
      sets.where((s) => s.day == day && s.exercise == item.exercise).length;

  /// Planned sets, sets done towards the plan, and sets beyond it. Skipped exercises leave the plan.
  ({int planned, int done, int extra}) progress(Iterable<SetRecord> sets) {
    var planned = 0, done = 0, extra = 0;
    for (final item in items.where((i) => !i.skipped)) {
      final n = doneOf(item, sets);
      planned += item.sets;
      done += n < item.sets ? n : item.sets;
      extra += n < item.sets ? 0 : n - item.sets;
    }
    return (planned: planned, done: done, extra: extra);
  }

  /// The first exercise with sets still to do.
  int? nextIndex(Iterable<SetRecord> sets) {
    for (final (i, item) in items.indexed) {
      if (!item.skipped && doneOf(item, sets) < item.sets) return i;
    }
    return null;
  }

  Workout replace(int index, SessionItem item) => copyWith(items: [...items]..[index] = item);

  Workout move(int index, int by) {
    final to = index + by;
    if (to < 0 || to >= items.length) return this;
    final next = [...items];
    next.insert(to, next.removeAt(index));
    return copyWith(items: next);
  }

  String encode() => jsonEncode({
    'day': day,
    'started': startedAt.millisecondsSinceEpoch,
    'title': title,
    'rest': restEnds?.millisecondsSinceEpoch,
    'items': [
      for (final i in items) {'e': i.exercise.name, 'sets': i.sets, 'skipped': i.skipped},
    ],
  });

  /// Null for text that cannot be read.
  static Workout? decode(String? text) {
    if (text == null || text.isEmpty) return null;
    try {
      final map = jsonDecode(text) as Map<String, Object?>;
      final rest = map['rest'] as int?;
      return Workout(
        day: map['day']! as String,
        startedAt: DateTime.fromMillisecondsSinceEpoch(map['started']! as int),
        title: map['title']! as String,
        restEnds: rest == null ? null : DateTime.fromMillisecondsSinceEpoch(rest),
        items: [
          for (final i in (map['items']! as List).cast<Map<String, Object?>>())
            if (Exercise.byId(i['e']! as String) case final e?)
              SessionItem(e, i['sets']! as int, skipped: i['skipped']! as bool),
        ],
      );
    } catch (_) {
      return null;
    }
  }
}
