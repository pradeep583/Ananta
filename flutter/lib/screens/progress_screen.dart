// What has been done. No streaks, no targets per day, nothing to lose.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../domain/days.dart';
import '../domain/exercises.dart';
import '../domain/log_rules.dart';
import '../domain/overload.dart';
import '../domain/training.dart';
import '../tokens.dart';
import '../muscle_map.dart';
import '../widgets.dart';
import 'parts.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final sessions = sessionsThisWeek(data.sets, data.now);
    final rests = data.restDays.where((d) => inSameWeek(d, data.now)).length;
    final done = [
      for (final e in Exercise.values)
        if (data.sets.any((s) => s.exercise == e)) e,
    ];
    return TabPage(
      title: 'Progress',
      children: [
        if (data.problem case final problem?) ProblemBanner(text: problem, onRetry: data.retry),
        if (!data.loaded && data.problem == null) const LoadingLine(),
        if (data.loaded) ...[
          Text(weekLine(sessions, data.weeklyGoal), style: Type.body),
          const SizedBox(height: Space.s),
          // Filled boxes are sessions done; the line above says the same in words.
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < data.weeklyGoal; i++) ...[
                  if (i > 0) const SizedBox(width: Space.xs),
                  Expanded(
                    child: Container(
                      height: Space.m,
                      decoration: BoxDecoration(
                        color: i < sessions ? t.ink : null,
                        border: Border.all(color: t.control),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (rests > 0)
            Padding(
              padding: const EdgeInsets.only(top: Space.s),
              child: Text(
                rests == 1 ? '1 rest day this week.' : '$rests rest days this week.',
                style: Type.caption.copyWith(color: t.muted),
              ),
            ),
          if (data.showXp)
            LinkRow(
              title: 'Your ground',
              detail: '${data.rank.label} · level ${data.level}',
              onTap: () => Navigator.of(context).pushNamed('/akhada'),
            ),
          if (data.sets.any((s) => inSameWeek(s.day, data.now))) _Muscles(data: data),
          for (final e in done)
            if (data.offerEasier(e)) _Easier(data: data, exercise: e),
          Section(
            title: 'Best lifts',
            children: [
              if (done.isEmpty) Text('Your best lifts appear here after you log a set.', style: Type.body),
              for (final exercise in done)
                if (bestSet(data.sets.where((s) => s.exercise == exercise)) case final best?)
                  Line(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(exercise.label, style: Type.body),
                              if (gain(data.sets, exercise) case (final kg, final weeks))
                                Text(
                                  '${formatKgDelta(kg)} kg in $weeks ${weeks == 1 ? 'week' : 'weeks'}',
                                  style: Type.caption.copyWith(color: t.muted),
                                ),
                            ],
                          ),
                        ),
                        Text(describeSet(best), style: Type.numeric),
                      ],
                    ),
                  ),
            ],
          ),
          if (done.isNotEmpty)
            Section(
              title: 'Recent sessions',
              children: [for (final exercise in done) _Trend(name: exercise.label, points: trend(data.sets, exercise))],
            ),
        ],
      ],
    );
  }
}

/// One exercise over its last sessions: a sentence, and small bars that show the same numbers.
class _Trend extends StatelessWidget {
  const _Trend({required this.name, required this.points});

  final String name;
  final List<SetRecord> points;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final unit = trendUnit(points.last);
    // Only compare like with like: weighted sessions with weighted ones.
    final same = points.where((p) => trendUnit(p) == unit).toList();
    final values = same.map(trendValue).toList();
    final top = values.reduce((a, b) => a > b ? a : b);
    final summary = values.length == 1
        ? 'One session: ${show(values.first)} $unit'
        : '${show(values.first)} to ${show(values.last)} $unit over ${values.length} sessions';
    return Line(
      padding: const EdgeInsets.symmetric(vertical: Space.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Type.body),
                Text(summary, style: Type.caption.copyWith(color: t.muted)),
              ],
            ),
          ),
          ExcludeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final v in values)
                  Container(
                    width: Space.s,
                    height: top == 0 ? Space.xs : Space.xs + Space.xxl * (v / top),
                    margin: const EdgeInsets.only(left: Space.xs),
                    color: t.ink,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// This week's sets per muscle, as a map and as a list that says the same.
class _Muscles extends StatelessWidget {
  const _Muscles({required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final volume = weeklyVolume(data.sets, data.now);
    final list = volume.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Section(
      title: 'Muscles this week',
      children: [
        HeatMap(heat: {for (final e in list) e.key: heatStep(e.value)}),
        const SizedBox(height: Space.s),
        Wrap(
          spacing: Space.l,
          runSpacing: Space.s,
          children: [
            for (final (step, words) in const [(1, 'Under 5 sets'), (2, '5 to 9'), (3, '10 or more')])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: Space.m, height: Space.m, color: heatColor(t, step)),
                  const SizedBox(width: Space.xs),
                  Text(words, style: Type.caption.copyWith(color: t.muted)),
                ],
              ),
          ],
        ),
        const SizedBox(height: Space.s),
        for (final e in list)
          MergeSemantics(
            child: Line(
              child: Row(
                children: [
                  Expanded(child: Text(e.key.label, style: Type.body)),
                  Text('${show(e.value)} sets', style: Type.numeric),
                ],
              ),
            ),
          ),
        const SizedBox(height: Space.xs),
        Text('A helping muscle counts as half a set.', style: Type.caption.copyWith(color: t.muted)),
      ],
    );
  }
}

/// A stall is worded as information, with an easier week offered and never applied by itself.
class _Easier extends StatelessWidget {
  const _Easier({required this.data, required this.exercise});

  final AppData data;
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return Section(
      title: exercise.label,
      children: [
        Text(
          'This lift has held steady for a few weeks. That is normal. '
          'An easier week, with one set fewer, can help.',
          style: Type.body,
        ),
        const SizedBox(height: Space.s),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            OutlineAction(label: 'Make next week easier', onTap: () => data.answerEasier(exercise, true)),
            OutlineAction(label: 'Keep as is', onTap: () => data.answerEasier(exercise, false)),
          ],
        ),
      ],
    );
  }
}
