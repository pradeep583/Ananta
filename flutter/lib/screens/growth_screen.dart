// Growth tab: strength and training volume. One idea per block, each a tap deeper, each row showing
// its latest number. Display only: no XP, no level, no streak. Numbers stay in calm mode.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/design.dart';
import '../design/line_chart.dart';
import '../domain/days.dart';
import '../domain/exercises.dart' show Exercise;
import '../domain/growth.dart';
import '../domain/recap.dart' show SessionInfo;
import '../tokens.dart';
import '../widgets.dart';

/// The range chosen on the Growth tab, shared with its pages so they agree.
final ValueNotifier<GrowthRange> growthRange = ValueNotifier(GrowthRange.weeks12);

String rangeLabel(GrowthRange r) => switch (r) {
  GrowthRange.weeks4 => '4 weeks',
  GrowthRange.weeks12 => '12 weeks',
  GrowthRange.all => 'All time',
};

String kgText(double v) => formatKg(v);

/// "9 hard sets a week".
String hardSetsText(double v) {
  final n = v.round();
  return '$n hard ${n == 1 ? 'set' : 'sets'} a week';
}

class GrowthScreen extends StatelessWidget {
  const GrowthScreen({super.key, required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([data, growthRange]),
    builder: (context, _) {
      final t = Ak.tokens(context);
      final range = growthRange.value;
      return TabPage(
        title: 'Growth',
        children: [
          Text('Strength and training volume', style: Type.body.copyWith(color: t.muted)),
          const SizedBox(height: Space.m),
          RangeChips(value: range, onChanged: (r) => growthRange.value = r),
          const SizedBox(height: Space.m),
          if (data.problem != null)
            GrowthProblem(onRetry: data.retry)
          else if (!data.loaded)
            const Column(
              children: [
                Skeleton(height: Sizes.primary),
                SizedBox(height: Space.s),
                Skeleton(height: Sizes.primary),
                SizedBox(height: Space.s),
                Skeleton(height: Sizes.primary),
                SizedBox(height: Space.s),
                Skeleton(height: Sizes.primary),
              ],
            )
          else
            ..._body(context, t, range),
        ],
      );
    },
  );

  List<Widget> _body(BuildContext context, Tokens t, GrowthRange range) {
    final now = data.now;
    final working = data.sets.where((s) => !s.warmUp);
    if (working.isEmpty) {
      return [
        AkPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Log a session to see growth', style: Type.heading.copyWith(color: t.ink)),
              const SizedBox(height: Space.m),
              const AkLineChart(
                values: [],
                empty: true,
                summary: 'Empty chart. No sets logged yet.',
                yMinLabel: '',
                yMaxLabel: '',
              ),
            ],
          ),
        ),
      ];
    }
    final growth = muscleGrowth(data.sets, range, now: now);
    final exercises = trainedExercises(data.sets);
    final bests = personalBests(data.sets);
    final weeks = hardnessByWeek(data.sets, range, now: now);
    final entries = calendarEntries(growthSessions(data), data.sets);
    final latestLift = exercises.isEmpty ? null : liftSeries(data.sets, exercises.first, range, now: now).lastOrNull;
    return [
      _Hero(data: data, range: range, exercises: exercises),
      const SizedBox(height: Space.l),
      Semantics(
        header: true,
        child: Text('Muscles', style: Type.heading.copyWith(color: t.ink)),
      ),
      Text('Strength index is an estimate', style: Type.caption.copyWith(color: t.muted)),
      const SizedBox(height: Space.s),
      AkPanel(
        padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final g in growth) _MuscleRow(growth: g)],
        ),
      ),
      const SizedBox(height: Space.m),
      AkPanel(
        padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GrowthLink(
              icon: AkIcon.growth,
              title: 'Lifts',
              detail: latestLift == null
                  ? 'no data yet'
                  : '${exercises.first.label}, ${kgText(latestLift.e1rm)} kg estimate',
              route: '/growth/lifts',
            ),
            GrowthLink(
              icon: AkIcon.check,
              title: 'Personal bests',
              detail: bests.isEmpty ? 'no data yet' : '${bests.length} ${bests.length == 1 ? 'lift' : 'lifts'}',
              route: '/growth/bests',
            ),
            GrowthLink(
              icon: AkIcon.hard,
              title: 'How hard it felt',
              detail: weeks.isEmpty ? 'no data yet' : countsLine(weeks.last),
              route: '/growth/hard',
            ),
            GrowthLink(
              icon: AkIcon.timer,
              title: 'Session calendar',
              detail: entries.isEmpty ? 'no sessions yet' : sessionLine(entries.first, now),
              route: '/growth/calendar',
            ),
          ],
        ),
      ),
    ];
  }
}

/// The hero: the lift that rose most in the range, its big change, from and to, and the line.
class _Hero extends StatelessWidget {
  const _Hero({required this.data, required this.range, required this.exercises});

  final AppData data;
  final GrowthRange range;
  final List<Exercise> exercises;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final now = data.now;
    Exercise? best;
    List<LiftPoint> bestSeries = const [];
    double bestRise = double.negativeInfinity;
    for (final e in exercises) {
      final series = liftSeries(data.sets, e, range, now: now);
      if (series.isEmpty) continue;
      final rise = series.length < 2 ? -1.0 : series.last.e1rm.roundToDouble() - series.first.e1rm.roundToDouble();
      if (best == null || rise > bestRise) {
        best = e;
        bestSeries = series;
        bestRise = rise;
      }
    }
    if (best == null) {
      return AkPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Log a session to see growth', style: Type.heading.copyWith(color: t.ink)),
            const SizedBox(height: Space.m),
            const AkLineChart(
              values: [],
              empty: true,
              summary: 'Empty chart. No sets in this range.',
              yMinLabel: '',
              yMaxLabel: '',
            ),
          ],
        ),
      );
    }
    final values = [for (final p in bestSeries) p.e1rm];
    final first = values.first.roundToDouble(), last = values.last.roundToDouble();
    final rising = bestSeries.length > 1 && bestRise > 0;
    String d(String day) => dayName(day, now);
    final lo = values.reduce((a, b) => a < b ? a : b), hi = values.reduce((a, b) => a > b ? a : b);
    return AkPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${best.label}, best set', style: Type.body.copyWith(color: t.muted)),
          const SizedBox(height: Space.xs),
          Wrap(
            spacing: Space.m,
            runSpacing: Space.s,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              AkStat(
                big: rising ? '+${kgText(bestRise)} kg' : '${kgText(last)} kg',
                caption: rising ? 'in ${rangeLabel(range).toLowerCase()}' : 'latest',
                accent: true,
              ),
              if (bestSeries.length > 1) AkPill.small(label: '${kgText(first)} to ${kgText(last)} kg'),
            ],
          ),
          const SizedBox(height: Space.m),
          AkLineChart(
            values: values,
            summary: bestSeries.length == 1
                ? '${best.label}: one session, ${kgText(last)} kg'
                : '${best.label}: ${kgText(first)} to ${kgText(last)} kg over ${bestSeries.length} sessions',
            height: 160,
            yMinLabel: '${kgText(lo.roundToDouble())} kg',
            yMaxLabel: '${kgText(hi.roundToDouble())} kg',
            xLabels: [
              d(bestSeries.first.day),
              if (bestSeries.length > 2) d(bestSeries[bestSeries.length ~/ 2].day),
              if (bestSeries.length > 1) d(bestSeries.last.day),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Easy 2, Good 5, Hard 3, Too heavy 1".
String countsLine(HardnessWeek w) => [for (final e in w.counts.entries) '${e.key.label} ${e.value}'].join(', ');

/// "Mon 14 Dec, Evening, 48 min".
String sessionLine(CalendarEntry e, DateTime now) =>
    '${dayName(e.day, now)}, ${e.timeOfDay}${e.minutes == null ? '' : ', ${e.minutes} min'}';

/// Sessions as plain values, built as recap does.
List<SessionInfo> growthSessions(AppData data) => [
  for (final s in data.sessions) (day: s.day, title: s.title, startedAt: s.startedAt, finishedAt: s.finishedAt),
];

class RangeChips extends StatelessWidget {
  const RangeChips({super.key, required this.value, required this.onChanged});

  final GrowthRange value;
  final ValueChanged<GrowthRange> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Space.s,
    runSpacing: Space.s,
    children: [
      for (final r in GrowthRange.values) AkPill(label: rangeLabel(r), selected: r == value, onTap: () => onChanged(r)),
    ],
  );
}

class _MuscleRow extends StatelessWidget {
  const _MuscleRow({required this.growth});

  final MuscleGrowth growth;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final g = growth.group;
    final b = growth.before, a = growth.after;
    final g0 = growth.hardSets.round();
    final chip = (b == null || a == null)
        ? Text(g0 > 0 ? 'Too early' : 'no data yet', style: Type.label.copyWith(color: t.muted))
        : DeltaChip(kg: a.roundToDouble() - b.roundToDouble());
    final big = MediaQuery.textScalerOf(context).scale(16) > 24;
    return AkPress(
      onTap: () => Navigator.of(context).pushNamed('/muscle/${g.name}'),
      label: strengthSummary(growth),
      minHeight: Sizes.primary,
      radius: t.radiusPanel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Sizes.primary),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.s),
          child: Row(
            children: [
              Ico(AkIcon.values.asNameMap()[g.name]!, size: 32, color: t.ink),
              const SizedBox(width: Space.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(g.label, style: Type.heading.copyWith(color: t.ink)),
                    Text(hardSetsText(growth.hardSets), style: Type.caption.copyWith(color: t.muted)),
                    if (big) ...[const SizedBox(height: Space.xs), chip],
                  ],
                ),
              ),
              if (!big) ...[const SizedBox(width: Space.s), chip],
            ],
          ),
        ),
      ),
    );
  }
}

/// A row that opens a Growth page, with its latest number.
class GrowthLink extends StatelessWidget {
  const GrowthLink({super.key, required this.icon, required this.title, required this.detail, required this.route});

  final AkIcon icon;
  final String title, detail, route;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return AkPress(
      onTap: () => Navigator.of(context).pushNamed(route),
      label: '$title, $detail',
      minHeight: Sizes.primary,
      radius: t.radiusPanel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Sizes.primary),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.s),
          child: Row(
            children: [
              Ico(icon, size: 24, color: t.ink),
              const SizedBox(width: Space.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Type.heading.copyWith(color: t.ink)),
                    Text(detail, style: Type.caption.copyWith(color: t.muted)),
                  ],
                ),
              ),
              Ico(AkIcon.goForward, size: 20, color: t.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// A block-level error with nothing lost.
class GrowthProblem extends StatelessWidget {
  const GrowthProblem({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return AkPanel(
      child: Row(
        children: [
          Ico(AkIcon.error, size: 24, color: t.ink),
          const SizedBox(width: Space.m),
          Expanded(child: Text('Could not load. Your sets are safe.', style: Type.body)),
          AkTextAction('Retry', onTap: onRetry),
        ],
      ),
    );
  }
}
