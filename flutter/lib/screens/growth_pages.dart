// Pages one tap below the Growth tab: lifts, personal bests, how hard it felt, session calendar.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/design.dart';
import '../design/line_chart.dart';
import '../domain/days.dart';
import '../domain/difficulty.dart';
import '../domain/exercises.dart';
import '../domain/growth.dart';
import '../domain/picker.dart' show Group;
import '../domain/profile.dart';
import '../domain/routines.dart' show Day;
import '../domain/training.dart' show latestSet;
import '../glass.dart' show Radii;
import '../tokens.dart';
import 'growth_screen.dart';
import 'parts.dart';
import 'today_screen.dart' show SheetBox, pushSheet;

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

  DateTime _defaultMissedDay(DateTime now, Set<String> sessionDays, DateTime viewingMonth) {
    final todayDate = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (viewingMonth.year == now.year && viewingMonth.month == now.month) {
      return sessionDays.contains(dayKey(yesterday)) ? todayDate : yesterday;
    }
    final monthEnd = DateTime(viewingMonth.year, viewingMonth.month + 1, 0);
    if (!monthEnd.isAfter(todayDate)) return monthEnd;
    return sessionDays.contains(dayKey(yesterday)) ? todayDate : yesterday;
  }

  Future<void> _openMissedSheet(BuildContext context, AppData data, DateTime initialDay) => pushSheet(
    context,
    _MissedSessionSheet(
      data: data,
      initialDay: initialDay,
      onSaved: (savedDay) {
        if (!mounted) return;
        setState(() {
          _month = DateTime(savedDay.year, savedDay.month);
          _day = dayKey(savedDay);
        });
      },
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.data,
    builder: (context, _) {
      final data = widget.data;
      final t = Ak.tokens(context);
      final now = data.now;
      final todayDate = DateTime(now.year, now.month, now.day);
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
      final allSessionDays = {for (final e in entries) e.day};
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
                        final date = DateTime(month.year, month.month, n);
                        final key = dayKey(date);
                        final isPastOrToday = !date.isAfter(todayDate);
                        final has = withSession.contains(key);
                        final isRest = !has && data.restDays.contains(key);
                        final on = _day == key;
                        return AkPress(
                          onTap: isPastOrToday ? () => setState(() => _day = on ? null : key) : null,
                          label: has
                              ? '${dayName(key, now)}, session'
                              : isRest
                              ? '${dayName(key, now)}, rest day'
                              : dayName(key, now),
                          selected: isPastOrToday ? on : null,
                          radius: t.radiusButton,
                          child: Center(
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: on ? t.ink : null,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '$n',
                                      style: Type.label.copyWith(color: on ? t.bg : (isPastOrToday ? t.ink : t.muted)),
                                      maxLines: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  SizedBox(
                                    width: 6,
                                    height: 6,
                                    child: has
                                        ? DecoratedBox(
                                            decoration: BoxDecoration(shape: BoxShape.circle, color: on ? t.bg : t.ink),
                                          )
                                        : isRest
                                        ? DecoratedBox(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: on ? t.bg : t.ready, width: 1.5),
                                            ),
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }(),
                    ),
                ],
              ),
            const SizedBox(height: Space.s),
            Text(
              'Tap any past day to review or add a session. No penalties.',
              style: Type.caption.copyWith(color: t.muted),
            ),
            const SizedBox(height: Space.l),
            if (_day != null && shown.isEmpty)
              _emptyDayPanel(context, data, now, _day!)
            else ...[
              if (shown.isEmpty) ...[
                _empty(entries.isEmpty ? 'No sessions yet' : 'No sessions this month'),
                const SizedBox(height: Space.s),
              ] else ...[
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
                const SizedBox(height: Space.l),
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: AkButton(
                  primary: false,
                  icon: AkIcon.add,
                  label: 'Log earlier session',
                  onPressed: () => _openMissedSheet(
                    context,
                    data,
                    _day != null ? parseDay(_day!) : _defaultMissedDay(now, allSessionDays, month),
                  ),
                ),
              ),
            ],
          ],
        ],
      );
    },
  );

  Widget _emptyDayPanel(BuildContext context, AppData data, DateTime now, String selectedKey) {
    final selectedDate = parseDay(selectedKey);
    final isRest = data.restDays.contains(selectedKey);
    final setsOnDay = data.sets.where((s) => s.day == selectedKey).length;
    final message = isRest
        ? 'Rest day on ${dayName(selectedKey, now)}. Rest counts too.'
        : setsOnDay > 0
        ? '$setsOnDay ${setsOnDay == 1 ? 'set' : 'sets'} logged on ${dayName(selectedKey, now)}.'
        : 'Nothing logged for ${dayName(selectedKey, now)}.';
    return AkPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(message, style: Type.body),
          const SizedBox(height: Space.m),
          Wrap(
            spacing: Space.s,
            runSpacing: Space.s,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AkButton(
                primary: false,
                icon: AkIcon.add,
                label: 'Log earlier session',
                onPressed: () => _openMissedSheet(context, data, selectedDate),
              ),
              if (!isRest && setsOnDay == 0)
                AkButton(
                  primary: false,
                  label: 'Mark as rest day',
                  onPressed: () => data.setRestForDay(selectedDate, true),
                )
              else if (isRest)
                AkButton(
                  primary: false,
                  label: 'Remove rest mark',
                  onPressed: () => data.setRestForDay(selectedDate, false),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MissedEntry {
  _MissedEntry({
    required this.exercise,
    this.sets = 3,
    this.kg,
    this.reps,
    this.seconds,
  });

  final Exercise exercise;
  int sets;
  double? kg;
  int? reps;
  int? seconds;
}

/// Bottom sheet for logging an earlier workout with no guilt or penalties.
class _MissedSessionSheet extends StatefulWidget {
  const _MissedSessionSheet({required this.data, required this.initialDay, required this.onSaved});

  final AppData data;
  final DateTime initialDay;
  final ValueChanged<DateTime> onSaved;

  @override
  State<_MissedSessionSheet> createState() => _MissedSessionSheetState();
}

class _MissedSessionSheetState extends State<_MissedSessionSheet> {
  late DateTime _day;
  final TextEditingController _title = TextEditingController();
  final FocusNode _titleFocus = FocusNode();
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final List<_MissedEntry> _items = [];
  String? _selectedRoutine;
  Difficulty? _feel;
  bool _picking = false;
  bool _allGear = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final now = widget.data.now;
    final todayDate = DateTime(now.year, now.month, now.day);
    final chosen = DateTime(widget.initialDay.year, widget.initialDay.month, widget.initialDay.day);
    _day = chosen.isAfter(todayDate) ? todayDate : chosen;
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _titleFocus.dispose();
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  _MissedEntry _makeEntry(Exercise e) {
    final last = latestSet(widget.data.sets, e);
    if (e.timed) {
      return _MissedEntry(exercise: e, sets: 3, seconds: last?.seconds ?? e.reps.$1);
    }
    return _MissedEntry(
      exercise: e,
      sets: 3,
      kg: last?.kg ?? e.startKg,
      reps: last?.reps ?? e.reps.$1,
    );
  }

  void _applyRoutine(Day day) {
    setState(() {
      _selectedRoutine = day.name;
      _title.text = day.name;
      _items
        ..clear()
        ..addAll([for (final e in day.exercises) _makeEntry(e)]);
    });
  }

  String _groupLabel(Exercise e) {
    for (final g in Group.values) {
      if (e.main.any(g.muscles.contains)) return g.label;
    }
    return e.main.isEmpty ? '' : e.main.first.label;
  }

  List<Exercise> _filteredExercises() {
    final profile = _allGear ? const Profile() : widget.data.profile;
    final query = _search.text.trim().toLowerCase();
    return [
      for (final e in Exercise.values)
        if (profile.gear.contains(e.gear) &&
            (query.isEmpty || e.label.toLowerCase().contains(query) || e.equipment.toLowerCase().contains(query)))
          e,
    ];
  }

  Future<void> _save() async {
    if (_saving || _items.isEmpty) return;
    setState(() => _saving = true);
    final id = await widget.data.logPastSession(
      day: _day,
      title: _title.text,
      items: [
        for (final entry in _items)
          (
            exercise: entry.exercise,
            sets: entry.sets,
            kg: entry.exercise.timed ? null : entry.kg,
            reps: entry.exercise.timed ? null : (entry.reps ?? entry.exercise.reps.$1),
            seconds: entry.exercise.timed ? (entry.seconds ?? entry.exercise.reps.$1) : null,
            difficulty: _feel,
          ),
      ],
      feel: _feel,
    );
    if (!mounted) return;
    if (id == null) {
      setState(() => _saving = false);
      return;
    }
    widget.onSaved(_day);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: _picking ? 'Add exercise' : 'Log earlier session',
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: LayoutBuilder(
              builder: (context, constraints) => ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 480, maxHeight: constraints.maxHeight * 0.92),
                child: Padding(
                  padding: const EdgeInsets.all(Space.s),
                  child: SheetBox(
                    child: Padding(
                      padding: const EdgeInsets.all(Space.l),
                      child: _picking ? _buildPicker(context, t) : _buildForm(context, t),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, Tokens t) {
    final now = widget.data.now;
    final todayDate = DateTime(now.year, now.month, now.day);
    final key = dayKey(_day);
    final isToday = key == dayKey(todayDate);
    final yesterdayKey = dayKey(DateTime(now.year, now.month, now.day - 1));
    final dateText = isToday
        ? 'Today · ${dayName(key, now)}'
        : key == yesterdayKey
        ? 'Yesterday · ${dayName(key, now)}'
        : dayName(key, now);
    final hasSessionOnDay = widget.data.sessions.any((s) => s.day == key);
    final isRestOnDay = !hasSessionOnDay && widget.data.restDays.contains(key);
    final routineDays = widget.data.routineDays;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text('Log earlier session', style: Type.heading.copyWith(color: t.ink)),
              ),
            ),
            AkTextAction('Close', onTap: () => Navigator.of(context).pop()),
          ],
        ),
        Text('Add an earlier workout so your progress stays accurate.', style: Type.caption.copyWith(color: t.muted)),
        const SizedBox(height: Space.m),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AkIconButton(
                      icon: AkIcon.goBack,
                      label: 'Earlier day',
                      filled: true,
                      onTap: () => setState(() => _day = DateTime(_day.year, _day.month, _day.day - 1)),
                    ),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Space.s),
                          child: Text(
                            dateText,
                            textAlign: TextAlign.center,
                            style: Type.heading.copyWith(color: t.ink),
                          ),
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: isToday ? 0.35 : 1,
                      child: AkIconButton(
                        icon: AkIcon.goForward,
                        label: 'Later day',
                        filled: true,
                        onTap: isToday
                            ? null
                            : () => setState(() => _day = DateTime(_day.year, _day.month, _day.day + 1)),
                      ),
                    ),
                  ],
                ),
                if (hasSessionOnDay) ...[
                  const SizedBox(height: Space.xs),
                  Text(
                    'A session is already logged on this day. Saving adds another.',
                    style: Type.caption.copyWith(color: t.muted),
                  ),
                ] else if (isRestOnDay) ...[
                  const SizedBox(height: Space.xs),
                  Text(
                    'Marked as a rest day. Saving a workout changes it to a training day.',
                    style: Type.caption.copyWith(color: t.muted),
                  ),
                ],
                if (routineDays.isNotEmpty) ...[
                  const SizedBox(height: Space.l),
                  Text('Quick fill from routine', style: Type.label.copyWith(color: t.muted)),
                  const SizedBox(height: Space.s),
                  Wrap(
                    spacing: Space.s,
                    runSpacing: Space.s,
                    children: [
                      for (final d in routineDays)
                        AkPill(
                          label: d.name,
                          selected: _selectedRoutine == d.name,
                          onTap: () => _applyRoutine(d),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: Space.l),
                Text('Workout name', style: Type.label.copyWith(color: t.muted)),
                const SizedBox(height: Space.xs),
                Container(
                  constraints: const BoxConstraints(minHeight: Sizes.target),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: Space.m),
                  decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(Radii.medium)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            if (_title.text.isEmpty)
                              Text('e.g. Push day (optional)', style: Type.body.copyWith(color: t.muted)),
                            Semantics(
                              label: 'Workout name',
                              child: EditableText(
                                controller: _title,
                                focusNode: _titleFocus,
                                maxLines: 1,
                                style: Type.body.copyWith(color: t.ink),
                                cursorColor: t.ink,
                                backgroundCursorColor: t.muted,
                                selectionColor: t.pressed,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_title.text.isNotEmpty)
                        AkIconButton(
                          icon: AkIcon.close,
                          label: 'Clear workout name',
                          onTap: () {
                            _title.clear();
                            setState(() {});
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: Space.l),
                Text('Exercises', style: Type.heading.copyWith(color: t.ink)),
                const SizedBox(height: Space.s),
                if (_items.isEmpty)
                  Text(
                    'Add an exercise below${routineDays.isNotEmpty ? ', or pick a routine day above' : ''}.',
                    style: Type.body.copyWith(color: t.muted),
                  ),
                for (final (i, entry) in _items.indexed) ...[
                  _buildEntryCard(t, i, entry),
                  const SizedBox(height: Space.s),
                ],
                const SizedBox(height: Space.xs),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AkButton(
                    primary: false,
                    icon: AkIcon.add,
                    label: 'Add exercise',
                    onPressed: () => setState(() => _picking = true),
                  ),
                ),
                const SizedBox(height: Space.l),
                Text('How did it feel?', style: Type.label.copyWith(color: t.muted)),
                const SizedBox(height: Space.s),
                Wrap(
                  spacing: Space.s,
                  runSpacing: Space.s,
                  children: [
                    for (final d in Difficulty.values)
                      AkPill(
                        label: d.label,
                        icon: difficultyIcon(d),
                        selected: _feel == d,
                        onTap: () => setState(() => _feel = _feel == d ? null : d),
                      ),
                  ],
                ),
                const SizedBox(height: Space.s),
              ],
            ),
          ),
        ),
        if (widget.data.problem case final problem?) ...[
          const SizedBox(height: Space.s),
          Text(problem, style: Type.caption.copyWith(color: t.danger)),
        ],
        const SizedBox(height: Space.m),
        AkButton(
          label: _saving ? 'Saving...' : 'Save session',
          onPressed: (_items.isEmpty || _saving) ? null : _save,
        ),
      ],
    );
  }

  Widget _buildEntryCard(Tokens t, int index, _MissedEntry entry) {
    final e = entry.exercise;
    final step = widget.data.stepFor(e);
    final kg = entry.kg ?? 0;
    final reps = entry.reps ?? e.reps.$1;
    final sec = entry.seconds ?? e.reps.$1;
    final kgLabel = kg == 0 && e.bodyweightOnly ? 'Bodyweight' : '${formatKg(kg)} kg';

    return AkPanel(
      pressedTone: true,
      padding: const EdgeInsets.all(Space.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(e.label, style: Type.heading.copyWith(color: t.ink))),
              AkIconButton(
                icon: AkIcon.close,
                label: 'Remove ${e.label}',
                onTap: () => setState(() {
                  _items.removeAt(index);
                  _selectedRoutine = null;
                }),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          _StepperRow(
            label: 'Sets',
            valueText: '${entry.sets}',
            minusLabel: 'Fewer sets for ${e.label}',
            plusLabel: 'More sets for ${e.label}',
            onMinus: entry.sets > 1 ? () => setState(() => entry.sets--) : null,
            onPlus: entry.sets < 10 ? () => setState(() => entry.sets++) : null,
          ),
          const SizedBox(height: Space.xs),
          if (e.timed)
            _StepperRow(
              label: 'Hold',
              valueText: '$sec s',
              minusLabel: 'Shorter hold for ${e.label}',
              plusLabel: 'Longer hold for ${e.label}',
              onMinus: sec > 5 ? () => setState(() => entry.seconds = math.max(5, sec - 5)) : null,
              onPlus: sec < 600 ? () => setState(() => entry.seconds = math.min(600, sec + 5)) : null,
            )
          else ...[
            _StepperRow(
              label: 'Weight',
              valueText: kgLabel,
              minusLabel: 'Less weight for ${e.label}',
              plusLabel: 'More weight for ${e.label}',
              onMinus: kg > 0
                  ? () => setState(() => entry.kg = math.max(0.0, ((kg - step) * 100).round() / 100))
                  : null,
              onPlus: kg < 500
                  ? () => setState(() => entry.kg = math.min(500.0, ((kg + step) * 100).round() / 100))
                  : null,
            ),
            const SizedBox(height: Space.xs),
            _StepperRow(
              label: 'Reps',
              valueText: '$reps',
              minusLabel: 'Fewer reps for ${e.label}',
              plusLabel: 'More reps for ${e.label}',
              onMinus: reps > 1 ? () => setState(() => entry.reps = reps - 1) : null,
              onPlus: reps < 100 ? () => setState(() => entry.reps = reps + 1) : null,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPicker(BuildContext context, Tokens t) {
    final matches = _filteredExercises();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text('Add exercise', style: Type.heading.copyWith(color: t.ink)),
              ),
            ),
            AkTextAction('Done', onTap: () => setState(() => _picking = false)),
          ],
        ),
        const SizedBox(height: Space.m),
        Container(
          constraints: const BoxConstraints(minHeight: Sizes.target),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: Space.m),
          decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(Radii.medium)),
          child: Row(
            children: [
              Expanded(
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    if (_search.text.isEmpty) Text('Search exercises', style: Type.body.copyWith(color: t.muted)),
                    Semantics(
                      label: 'Search exercises',
                      child: EditableText(
                        controller: _search,
                        focusNode: _searchFocus,
                        maxLines: 1,
                        style: Type.body.copyWith(color: t.ink),
                        cursorColor: t.ink,
                        backgroundCursorColor: t.muted,
                        selectionColor: t.pressed,
                      ),
                    ),
                  ],
                ),
              ),
              if (_search.text.isNotEmpty)
                AkIconButton(
                  icon: AkIcon.close,
                  label: 'Clear search',
                  onTap: () {
                    _search.clear();
                    setState(() {});
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.s),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            AkPill(
              label: 'My equipment',
              selected: !_allGear,
              onTap: () => setState(() => _allGear = false),
            ),
            AkPill(
              label: 'All equipment',
              selected: _allGear,
              onTap: () => setState(() => _allGear = true),
            ),
          ],
        ),
        const SizedBox(height: Space.s),
        Expanded(
          child: matches.isEmpty
              ? Center(
                  child: Text('No matching exercises.', style: Type.body.copyWith(color: t.muted)),
                )
              : ListView.builder(
                  itemCount: matches.length,
                  itemBuilder: (context, index) {
                    final e = matches[index];
                    final added = _items.any((item) => item.exercise == e);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: Space.s),
                      child: AkPress(
                        label: '${e.label}, ${added ? 'added' : 'add'}',
                        selected: added,
                        radius: t.radiusPanel,
                        minHeight: Sizes.primary,
                        onTap: () => setState(() {
                          _selectedRoutine = null;
                          if (added) {
                            _items.removeWhere((item) => item.exercise == e);
                          } else {
                            _items.add(_makeEntry(e));
                          }
                        }),
                        child: AkPanel(
                          pressedTone: true,
                          minHeight: Sizes.primary,
                          padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(e.label, style: Type.heading.copyWith(color: t.ink)),
                                    Text(
                                      '${_groupLabel(e)} · ${e.gear.label}',
                                      style: Type.caption.copyWith(color: t.muted),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: Space.s),
                              Ico(
                                added ? AkIcon.check : AkIcon.add,
                                size: 20,
                                color: added ? t.accentText : t.muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        const SizedBox(height: Space.s),
        AkButton(
          label: _items.isEmpty ? 'Back' : 'Done (${_items.length})',
          onPressed: () => setState(() => _picking = false),
        ),
      ],
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.valueText,
    required this.minusLabel,
    required this.plusLabel,
    required this.onMinus,
    required this.onPlus,
  });

  final String label, valueText, minusLabel, plusLabel;
  final VoidCallback? onMinus, onPlus;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final big = MediaQuery.textScalerOf(context).scale(14) > 20;
    Widget stepBtn(AkIcon icon, String semantic, VoidCallback? onTap) => Opacity(
      opacity: onTap == null ? 0.35 : 1,
      child: AkPress(
        onTap: onTap,
        label: semantic,
        radius: Sizes.target / 2,
        child: SizedBox(
          width: Sizes.target,
          height: Sizes.target,
          child: DecoratedBox(
            decoration: BoxDecoration(color: t.surface, shape: BoxShape.circle),
            child: Center(child: Ico(icon, size: 20, color: t.ink)),
          ),
        ),
      ),
    );
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        stepBtn(AkIcon.remove, minusLabel, onMinus),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.xs),
            child: Text(
              valueText,
              textAlign: TextAlign.center,
              style: Type.label.copyWith(color: t.ink),
            ),
          ),
        ),
        stepBtn(AkIcon.add, plusLabel, onPlus),
      ],
    );
    if (big) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Type.label.copyWith(color: t.muted)),
          const SizedBox(height: Space.xs),
          controls,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: Text(label, style: Type.label.copyWith(color: t.muted))),
        controls,
      ],
    );
  }
}
