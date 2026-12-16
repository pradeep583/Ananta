// Pages one tap below the Growth tab: lifts, personal bests, how hard it felt, session calendar.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/design.dart';
import '../design/line_chart.dart';
import '../domain/days.dart';
import '../domain/difficulty.dart';
import '../domain/exercises.dart';
import '../domain/growth.dart';
import '../tokens.dart';
import 'growth_screen.dart';
import 'parts.dart';

/// Wraps a page body so it rebuilds with the data and the shared range.
class _Page extends StatelessWidget {
  const _Page({required this.data, required this.title, required this.body});

  final AppData data;
  final String title;
  final List<Widget> Function(BuildContext context, Tokens t, GrowthRange range) body;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([data, growthRange]),
    builder: (context, _) {
      final t = Ak.tokens(context);
      final range = growthRange.value;
      return SubPage(
        title: title,
        children: [
          RangeChips(value: range, onChanged: (r) => growthRange.value = r),
          const SizedBox(height: Space.m),
          if (data.problem != null)
            GrowthProblem(onRetry: data.retry)
          else if (!data.loaded)
            const Column(
              children: [
                Skeleton(height: 180),
                SizedBox(height: Space.m),
                Skeleton(height: Sizes.primary),
              ],
            )
          else
            ...body(context, t, range),
        ],
      );
    },
  );
}

Widget _empty(String text) => Padding(
  padding: const EdgeInsets.symmetric(vertical: Space.m),
  child: Text(text, style: Type.body),
);

// ---------------------------------------------------------------- Lifts

class GrowthLiftsPage extends StatefulWidget {
  const GrowthLiftsPage({super.key, required this.data});

  final AppData data;

  @override
  State<GrowthLiftsPage> createState() => _GrowthLiftsPageState();
}

class _GrowthLiftsPageState extends State<GrowthLiftsPage> {
  Exercise? _picked;

  @override
  Widget build(BuildContext context) => _Page(
    data: widget.data,
    title: 'Lifts',
    body: (context, t, range) {
      final data = widget.data;
      final now = data.now;
      final trained = trainedExercises(data.sets);
      if (trained.isEmpty) {
        return [
          _empty('Log a session to see growth'),
          const AkLineChart(
            values: [],
            empty: true,
            summary: 'Empty chart. No sets logged yet.',
            yMinLabel: '',
            yMaxLabel: '',
          ),
        ];
      }
      final exercise = trained.contains(_picked) ? _picked! : trained.first;
      final series = liftSeries(data.sets, exercise, range, now: now);
      final values = [for (final p in series) p.e1rm];
      String d(String day) => dayName(day, now);
      final summary = series.isEmpty
          ? '${exercise.label}: no data in this range'
          : series.length == 1
          ? '${exercise.label}: one session, ${kgText(values.first)} kg estimate'
          : '${exercise.label}: ${kgText(values.first)} to ${kgText(values.last)} kg estimate over ${series.length} sessions';
      return [
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            for (final e in trained)
              AkPill(label: e.label, selected: e == exercise, onTap: () => setState(() => _picked = e)),
          ],
        ),
        const SizedBox(height: Space.l),
        if (series.isEmpty)
          _empty('No sets of ${exercise.label.toLowerCase()} in this range.')
        else ...[
          AkPanel(
            child: AkLineChart(
              values: values,
              summary: summary,
              yMinLabel: '${kgText(values.reduce((a, b) => a < b ? a : b))} kg',
              yMaxLabel: '${kgText(values.reduce((a, b) => a > b ? a : b))} kg',
              xLabels: [
                d(series.first.day),
                if (series.length > 2) d(series[series.length ~/ 2].day),
                if (series.length > 1) d(series.last.day),
              ],
            ),
          ),
          const SizedBox(height: Space.m),
          Text(summary, style: Type.body),
          Text('Estimate, from sets of 1 to 10 reps', style: Type.caption.copyWith(color: t.muted)),
          const SizedBox(height: Space.l),
          Semantics(header: true, child: Text('The same numbers', style: Type.heading)),
          const SizedBox(height: Space.xs),
          AkPanel(
            padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final p in series.reversed)
                  MergeSemantics(
                    child: Container(
                      constraints: const BoxConstraints(minHeight: Sizes.target),
                      padding: const EdgeInsets.symmetric(vertical: Space.xs),
                      child: Wrap(
                        spacing: Space.m,
                        runSpacing: Space.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(d(p.day), style: Type.body),
                          Text('${kgText(p.e1rm)} kg', style: Type.label),
                          Text('${kgText(p.topKg)} kg x ${p.reps}', style: Type.caption.copyWith(color: t.muted)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ];
    },
  );
}

// ---------------------------------------------------------------- Personal bests

class GrowthBestsPage extends StatelessWidget {
  const GrowthBestsPage({super.key, required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: data,
    builder: (context, _) {
      final t = Ak.tokens(context);
      final bests = personalBests(data.sets);
      return SubPage(
        title: 'Personal bests',
        children: [
          if (data.problem != null)
            GrowthProblem(onRetry: data.retry)
          else if (!data.loaded)
            const Skeleton(height: Sizes.primary)
          else if (bests.isEmpty)
            _empty('Log a session to see growth')
          else
            AkPanel(
              padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final b in bests)
                    MergeSemantics(
                      child: Container(
                        constraints: const BoxConstraints(minHeight: Sizes.primary),
                        padding: const EdgeInsets.symmetric(vertical: Space.s),
                        child: Wrap(
                          spacing: Space.m,
                          runSpacing: Space.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: Text(b.exercise.label, style: Type.body),
                            ),
                            Text('${kgText(b.kg)} kg x ${b.reps}', style: Type.numeric),
                            Text(dayName(b.day, data.now), style: Type.caption.copyWith(color: t.muted)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

// ---------------------------------------------------------------- How hard it felt

const _hardIcons = {
  Difficulty.easy: AkIcon.easy,
  Difficulty.good: AkIcon.good,
  Difficulty.hard: AkIcon.hard,
  Difficulty.failed: AkIcon.failed,
};

class GrowthHardPage extends StatelessWidget {
  const GrowthHardPage({super.key, required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) => _Page(
    data: data,
    title: 'How hard it felt',
    body: (context, t, range) {
      final weeks = hardnessByWeek(data.sets, range, now: data.now);
      if (weeks.isEmpty) return [_empty('Log a session to see growth')];
      return [
        Wrap(
          spacing: Space.l,
          runSpacing: Space.s,
          children: [
            for (final dd in Difficulty.values)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Ico(_hardIcons[dd]!, size: 20, color: t.ink),
                  const SizedBox(width: Space.xs),
                  CustomPaint(size: const Size(24, 14), painter: _SegPainter(dd, t.ink, t.bg, 24)),
                  const SizedBox(width: Space.xs),
                  Text(dd.label, style: Type.label),
                ],
              ),
          ],
        ),
        const SizedBox(height: Space.l),
        AkPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final w in weeks.reversed)
                MergeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: Space.m),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Week of ${dayName(w.weekStart, data.now)}', style: Type.label),
                        const SizedBox(height: Space.xs),
                        _StackedBar(week: w),
                        const SizedBox(height: Space.xs),
                        Text(
                          countsLine(w) + (w.unrated > 0 ? ', not rated ${w.unrated}' : ''),
                          style: Type.caption.copyWith(color: t.muted),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ];
    },
  );
}

class _StackedBar extends StatelessWidget {
  const _StackedBar({required this.week});

  final HardnessWeek week;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final total = week.counts.values.fold(0, (a, b) => a + b);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) => SizedBox(
          height: 20,
          width: double.infinity,
          child: Row(
            children: [
              for (final d in Difficulty.values)
                if (week.counts[d]! > 0 && total > 0)
                  SizedBox(
                    width: box.maxWidth * week.counts[d]! / total,
                    height: 20,
                    child: CustomPaint(painter: _SegPainter(d, t.ink, t.bg, box.maxWidth * week.counts[d]! / total)),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Easy: outline. Good: dotted. Hard: diagonal lines. Failed: solid. Never colour alone.
class _SegPainter extends CustomPainter {
  _SegPainter(this.kind, this.ink, this.bg, this.w);

  final Difficulty kind;
  final Color ink, bg;
  final double w;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1);
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.save();
    canvas.clipRect(r);
    switch (kind) {
      case Difficulty.easy:
        break;
      case Difficulty.good:
        final dot = Paint()..color = ink;
        for (var x = 4.0; x < size.width; x += 8) {
          for (var y = 4.0; y < size.height; y += 8) {
            canvas.drawCircle(Offset(x, y), 1.5, dot);
          }
        }
      case Difficulty.hard:
        for (var x = -size.height; x < size.width; x += 6) {
          canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), line);
        }
      case Difficulty.failed:
        canvas.drawRect(r, Paint()..color = ink);
    }
    canvas.restore();
    canvas.drawRect(r, line);
  }

  @override
  bool shouldRepaint(_SegPainter old) => old.kind != kind || old.ink != ink || old.w != w;
}

// ---------------------------------------------------------------- Calendar

class GrowthCalendarPage extends StatefulWidget {
  const GrowthCalendarPage({super.key, required this.data});

  final AppData data;

  @override
  State<GrowthCalendarPage> createState() => _GrowthCalendarPageState();
}

class _GrowthCalendarPageState extends State<GrowthCalendarPage> {
  DateTime? _month;
  String? _day;

  static const _names = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.data,
    builder: (context, _) {
      final data = widget.data;
      final t = Ak.tokens(context);
      final now = data.now;
      final month = _month ?? DateTime(now.year, now.month);
      final entries = calendarEntries(growthSessions(data), data.sets);
      final monthKey = dayKey(month).substring(0, 7);
      final inMonth = [
        for (final e in entries)
          if (e.day.startsWith(monthKey)) e,
      ];
      final shown = _day == null
          ? inMonth
          : [
              for (final e in inMonth)
                if (e.day == _day) e,
            ];
      final daysIn = DateTime(month.year, month.month + 1, 0).day;
      final lead = DateTime(month.year, month.month, 1).weekday - 1;
      final withSession = {for (final e in inMonth) e.day};
      final cells = lead + daysIn;
      final rows = (cells / 7).ceil();
      return SubPage(
        title: 'Session calendar',
        children: [
          if (data.problem != null)
            GrowthProblem(onRetry: data.retry)
          else if (!data.loaded)
            const Skeleton(height: 280)
          else ...[
            if (MediaQuery.textScalerOf(context).scale(14) > 20) ...[
              Semantics(header: true, child: Text('${_names[month.month - 1]} ${month.year}', style: Type.heading)),
              Wrap(
                spacing: Space.s,
                runSpacing: Space.xs,
                children: [
                  AkTextAction(
                    'Earlier',
                    onTap: () => setState(() {
                      _month = DateTime(month.year, month.month - 1);
                      _day = null;
                    }),
                  ),
                  AkTextAction(
                    'Later',
                    onTap: () => setState(() {
                      _month = DateTime(month.year, month.month + 1);
                      _day = null;
                    }),
                  ),
                ],
              ),
            ] else
              Row(
                children: [
                  AkTextAction(
                    'Earlier',
                    onTap: () => setState(() {
                      _month = DateTime(month.year, month.month - 1);
                      _day = null;
                    }),
                  ),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        '${_names[month.month - 1]} ${month.year}',
                        textAlign: TextAlign.center,
                        style: Type.heading,
                      ),
                    ),
                  ),
                  AkTextAction(
                    'Later',
                    onTap: () => setState(() {
                      _month = DateTime(month.year, month.month + 1);
                      _day = null;
                    }),
                  ),
                ],
              ),
            Row(
              children: [
                for (final w in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                  Expanded(
                    child: Text(
                      w,
                      textAlign: TextAlign.center,
                      style: Type.caption.copyWith(color: t.muted),
                    ),
                  ),
              ],
            ),
            for (var r = 0; r < rows; r++)
              Row(
                children: [
                  for (var c = 0; c < 7; c++)
                    Expanded(
                      child: () {
                        final n = r * 7 + c - lead + 1;
                        if (n < 1 || n > daysIn) return const SizedBox(height: Sizes.target);
                        final key = dayKey(DateTime(month.year, month.month, n));
                        final has = withSession.contains(key);
                        final on = _day == key;
                        return AkPress(
                          onTap: has ? () => setState(() => _day = on ? null : key) : null,
                          label: has ? '${dayName(key, now)}, session' : dayName(key, now),
                          selected: has ? on : null,
                          radius: t.radiusButton,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: on ? t.ink : null,
                              borderRadius: BorderRadius.circular(t.radiusButton),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('$n', style: Type.label.copyWith(color: on ? t.bg : t.ink), maxLines: 1),
                                ),
                                const SizedBox(height: 2),
                                SizedBox(
                                  width: 8,
                                  height: 8,
                                  child: has
                                      ? DecoratedBox(
                                          decoration: BoxDecoration(shape: BoxShape.circle, color: on ? t.bg : t.ink),
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      }(),
                    ),
                ],
              ),
            const SizedBox(height: Space.l),
            if (shown.isEmpty) _empty(entries.isEmpty ? 'No sessions yet' : 'No sessions this month'),
            if (shown.isNotEmpty)
              AkPanel(
                padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final e in shown)
                      MergeSemantics(
                        child: Container(
                          constraints: const BoxConstraints(minHeight: Sizes.primary),
                          padding: const EdgeInsets.symmetric(vertical: Space.s),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.title ?? 'Session', style: Type.body),
                              Text(sessionLine(e, now), style: Type.caption.copyWith(color: t.muted)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      );
    },
  );
}
