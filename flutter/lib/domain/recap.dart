// "Last time": a short look back at the latest earlier training day. Pure Dart.
// Takes plain values for sessions (not the Drift row) so the domain stays Drift-free.
import 'difficulty.dart';
import 'training.dart';

/// A finished or started workout, as plain values.
typedef SessionInfo = ({String day, String? title, DateTime startedAt, DateTime? finishedAt});

class Recap {
  const Recap({
    required this.day,
    required this.title,
    required this.sets,
    required this.counts,
    required this.unrated,
    required this.minutes,
  });

  final String day;
  final String? title;

  /// Working sets that day.
  final int sets;

  /// How the rated sets felt.
  final Map<Difficulty, int> counts;
  final int unrated;
  final int? minutes;
}

/// The latest day strictly before [before] that has working sets. Warm-ups are left out.
/// [title] and [minutes] come from that day's session when it has a finished one, else null.
Recap? lastRecap(Iterable<SetRecord> sets, {required String before, Iterable<SessionInfo>? sessions}) {
  String? latest;
  for (final s in sets) {
    if (s.warmUp || s.day.compareTo(before) >= 0) continue;
    if (latest == null || s.day.compareTo(latest) > 0) latest = s.day;
  }
  if (latest == null) return null;
  final day = latest;
  final counts = {for (final d in Difficulty.values) d: 0};
  var total = 0, unrated = 0;
  for (final s in sets) {
    if (s.warmUp || s.day != day) continue;
    total++;
    final d = s.difficulty;
    if (d == null) {
      unrated++;
    } else {
      counts[d] = counts[d]! + 1;
    }
  }
  SessionInfo? match;
  for (final s in sessions ?? const <SessionInfo>[]) {
    if (s.day != day || s.finishedAt == null) continue;
    if (match == null || s.finishedAt!.isAfter(match.finishedAt!)) match = s;
  }
  int? minutes;
  if (match != null) {
    final m = match.finishedAt!.difference(match.startedAt).inMinutes;
    if (m >= 0) minutes = m;
  }
  return Recap(day: day, title: match?.title, sets: total, counts: counts, unrated: unrated, minutes: minutes);
}
