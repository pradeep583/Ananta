// This week: what is done and what is left for each of the seven muscle groups, the days the planner
// suggests, and why. Suggestions only; nothing here blocks a set. Wording is calm: a skipped day is "moved".
// Everything is computed on this phone (D20).
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/design.dart';
import '../domain/days.dart';
import '../domain/muscle_groups.dart';
import '../domain/planner/planner.dart' as pl;
import '../domain/session.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'today_screen.dart' show SheetBox, pushSheet;
import 'why_sheet.dart';
import 'you_screen.dart' show YouPage;

/// One line for the Today entry row, e.g. "Legs and core still to do".
String weekSummary(AppData data) {
  if (!data.loaded) return 'Your plan for the week';
  final status = pl.weekStatus(data.plannerInputs());
  final left = [
    for (final g in MuscleGroup7.values)
      if (status.muscles[g]!.remaining > 0) g.label.toLowerCase(),
  ];
  if (left.isEmpty) return 'Every muscle has its sets this week';
  final shown = left.length <= 2 ? left : left.sublist(0, 2);
  final names = shown.length == 2 ? '${shown[0]} and ${shown[1]}' : shown[0];
  final more = left.length > 2 ? ' and ${left.length - 2} more' : '';
  final text = '$names$more still to do';
  return text[0].toUpperCase() + text.substring(1);
}

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

String _sets(double v) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key, required this.data});

  final AppData data;

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  AppData get data => widget.data;

  /// Days skipped on this screen. The plan is moved; nothing is lost.
  final _skipped = <DateTime>{};

  /// What was last handed to savePlanned, so a rebuild does not save the same plan again.

  pl.WeekPlan _plan(pl.PlannerInput input) =>
      _skipped.isEmpty ? pl.planWeek(input) : pl.replan(input, skippedDays: _skipped);

  Future<void> _start(pl.DayPlan day) async {
    final navigator = Navigator.of(context);
    if (data.restToday) await data.setRest(false);
    if (data.workout == null && day.items.isNotEmpty) {
      await data.savePlannedStarted(data.now, [for (final i in day.items) i.exercise]);
      await data.saveWorkout(
        Workout(
          day: data.today,
          startedAt: data.now,
          title: 'Week plan',
          items: [for (final i in day.items) SessionItem(i.exercise, i.sets)],
        ),
      );
    }
    navigator.pushNamed('/session');
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: data, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final t = Ak.tokens(context);
    if (!data.loaded) {
      return const YouPage(
        title: 'This week',
        children: [Skeleton(height: Sizes.primary)],
      );
    }
    final input = data.plannerInputs();
    final status = pl.weekStatus(input);
    final plan = _plan(input);
    final notes = pl.learn(input).notes.take(2).toList();
    final big = MediaQuery.textScalerOf(context).scale(16) > 20;
    final first = plan.days.isEmpty ? null : plan.days.first;
    final trained = {
      for (final s in data.sets)
        if (!s.warmUp && inSameWeek(s.day, data.now)) parseDay(s.day).weekday,
    };
    final planned = {for (final d in plan.days) d.day.weekday};

    return YouPage(
      title: 'This week',
      children: [
        AkHero(
          padding: const EdgeInsets.all(Space.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(plan.reason, style: Type.big.copyWith(color: t.ink)),
              if (first != null) ...[
                const SizedBox(height: Space.l),
                AkButton(label: 'Start', onPressed: () => _start(first)),
                const SizedBox(height: Space.xs),
                Text(
                  _day(first.day) == _day(data.now)
                      ? 'Opens the exercises planned for today.'
                      : 'Opens the exercises planned for ${pl.weekdayName(first.day.weekday)}, now.',
                  style: Type.caption.copyWith(color: t.muted),
                ),
              ],
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            children: [
              AkTextAction('Why this?', onTap: () => showWhy(context, notes: notes)),
              AkTextAction('Adjust', onTap: () => pushSheet(context, _AdjustSheet(data: data))),
            ],
          ),
        ),
        const SizedBox(height: Space.s),
        _strip(t, big, trained, planned),
        if (trained.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.s),
            child: Text('Nothing logged yet. One set fills a muscle.', style: Type.body.copyWith(color: t.muted)),
          ),
        Section(
          title: 'Muscles',
          children: [for (final g in MuscleGroup7.values) _muscleRow(t, g, status.muscles[g]!)],
        ),
        if (plan.days.isNotEmpty) Section(title: 'Planned days', children: [for (final d in plan.days) _dayRow(t, d)]),
        const SizedBox(height: Space.l),
        Text('Suggestions use only the data on this phone.', style: Type.caption.copyWith(color: t.muted)),
        for (final n in notes)
          Padding(
            padding: const EdgeInsets.only(top: Space.s),
            child: Text(n, style: Type.body.copyWith(color: t.ink)),
          ),
        const SizedBox(height: Space.s),
        Text('General guidance for healthy adults, not medical advice.', style: Type.caption.copyWith(color: t.muted)),
      ],
    );
  }

  /// Monday to Sunday as shapes: a ticked disc is trained, a ring is planned, a short dash is rest.
  Widget _strip(Tokens t, bool big, Set<int> trained, Set<int> planned) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    Widget shape(int weekday) {
      if (trained.contains(weekday)) {
        return Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: t.ink, shape: BoxShape.circle),
          child: Ico(AkIcon.check, size: 16, color: t.bg),
        );
      }
      if (planned.contains(weekday)) {
        return Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: t.ink, width: 2),
          ),
        );
      }
      return SizedBox(
        width: 28,
        height: 28,
        child: Center(
          child: Container(
            width: 14,
            height: 4,
            decoration: BoxDecoration(color: t.control, borderRadius: BorderRadius.circular(2)),
          ),
        ),
      );
    }

    String word(int weekday) => trained.contains(weekday)
        ? 'trained'
        : planned.contains(weekday)
        ? 'planned'
        : 'rest';
    Widget cell(int i) => Semantics(
      container: true,
      label: '${pl.weekdayName(i + 1)}, ${word(i + 1)}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          shape(i + 1),
          const SizedBox(height: Space.xs),
          Text(names[i], style: Type.caption.copyWith(color: t.ink)),
        ],
      ),
    );
    Widget key(Widget s, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        s,
        const SizedBox(width: Space.xs),
        Text(label, style: Type.caption.copyWith(color: t.muted)),
      ],
    );
    return AkPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          big
              ? Wrap(spacing: Space.m, runSpacing: Space.s, children: [for (var i = 0; i < 7; i++) cell(i)])
              : Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [for (var i = 0; i < 7; i++) cell(i)]),
          const SizedBox(height: Space.m),
          Wrap(
            spacing: Space.l,
            runSpacing: Space.xs,
            children: [
              key(
                Container(
                  width: 16,
                  height: 16,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.ink, shape: BoxShape.circle),
                  child: Ico(AkIcon.check, size: 10, color: t.bg),
                ),
                'Trained',
              ),
              key(
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: t.ink, width: 2),
                  ),
                ),
                'Planned',
              ),
              key(
                Container(
                  width: 12,
                  height: 4,
                  decoration: BoxDecoration(color: t.control, borderRadius: BorderRadius.circular(2)),
                ),
                'Rest',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _muscleRow(Tokens t, MuscleGroup7 g, pl.MuscleWeek w) {
    final recovery = switch (w.recovery) {
      pl.Recovery.rested => 'Rested',
      pl.Recovery.recovering => 'Recovering',
      pl.Recovery.untrained => 'Untrained',
    };
    final count = '${_sets(w.done)} of ${w.target.round()} sets';
    final next = w.nextExercise == null ? '' : ' · Next: ${w.nextExercise}';
    return Line(
      padding: const EdgeInsets.symmetric(vertical: Space.m),
      child: Semantics(
        container: true,
        label: '${g.label}, $count, $recovery${w.nextExercise == null ? '' : ', next ${w.nextExercise}'}',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(g.label, style: Type.heading.copyWith(color: t.ink)),
            Text('$recovery$next', style: Type.caption.copyWith(color: t.muted)),
            const SizedBox(height: Space.s),
            if (w.done > 0)
              AkBar(value: w.target <= 0 ? 0 : w.done / w.target, count: count)
            else
              Text(count, style: Type.caption.copyWith(color: t.muted)),
          ],
        ),
      ),
    );
  }

  Widget _dayRow(Tokens t, pl.DayPlan d) {
    final items = d.items.map((i) => '${i.exercise.label} ${i.sets}').join(', ');
    return Line(
      padding: const EdgeInsets.symmetric(vertical: Space.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${pl.weekdayName(d.day.weekday)}, about ${d.minutes} min', style: Type.heading.copyWith(color: t.ink)),
          Text(d.reason, style: Type.caption.copyWith(color: t.muted)),
          if (items.isNotEmpty) Text(items, style: Type.body.copyWith(color: t.ink)),
          Align(
            alignment: Alignment.centerLeft,
            child: AkTextAction('Skip this day', onTap: () => setState(() => _skipped.add(_day(d.day)))),
          ),
        ],
      ),
    );
  }
}

/// Goal, experience, days a week, session length and recovery time. Changes save at once.
class _AdjustSheet extends StatelessWidget {
  const _AdjustSheet({required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    Widget block(String label, List<Widget> pills, {String? note}) => Padding(
      padding: const EdgeInsets.only(top: Space.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: Type.heading.copyWith(color: t.ink)),
          const SizedBox(height: Space.s),
          Wrap(spacing: Space.s, runSpacing: Space.s, children: pills),
          if (note != null) Text(note, style: Type.caption.copyWith(color: t.muted)),
        ],
      ),
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: 'Adjust the plan',
      child: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(Space.s),
              child: SheetBox(
                child: Padding(
                  padding: const EdgeInsets.all(Space.l),
                  child: ListenableBuilder(
                    listenable: data,
                    builder: (context, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text('Adjust', style: t.title.copyWith(color: t.ink)),
                        ),
                        Text(
                          '${data.plannerDaysPerWeek} days, ${data.plannerSessionCap} min, ${data.plannerRecoveryHours} h rest',
                          style: Type.body.copyWith(color: t.muted),
                        ),
                        Flexible(
                          child: ListView(
                            shrinkWrap: true,
                            children: [
                              block('Goal', [
                                for (final (g, name) in [
                                  (pl.Goal.strength, 'Strength'),
                                  (pl.Goal.size, 'Size'),
                                  (pl.Goal.general, 'General'),
                                ])
                                  AkPill(
                                    label: name,
                                    selected: data.plannerGoal == g,
                                    onTap: () => data.setPlannerGoal(g),
                                  ),
                              ]),
                              block('Experience', [
                                for (final (e, name) in [
                                  (pl.Experience.beginner, 'Beginner'),
                                  (pl.Experience.intermediate, 'Intermediate'),
                                  (pl.Experience.advanced, 'Advanced'),
                                ])
                                  AkPill(
                                    label: name,
                                    selected: data.plannerExperience == e,
                                    onTap: () => data.setPlannerExperience(e),
                                  ),
                              ]),
                              block('Days per week', [
                                for (var d = 2; d <= 6; d++)
                                  AkPill(
                                    label: '$d',
                                    selected: data.plannerDaysPerWeek == d,
                                    onTap: () => data.setPlannerDaysPerWeek(d),
                                  ),
                              ]),
                              block('Longest session', [
                                for (final m in const [30, 45, 60, 75, 90])
                                  AkPill(
                                    label: '$m min',
                                    selected: data.plannerSessionCap == m,
                                    onTap: () => data.setPlannerSessionCap(m),
                                  ),
                              ]),
                              block('Rest per muscle', [
                                for (final h in const [24, 48, 72, 96])
                                  AkPill(
                                    label: '$h h',
                                    selected: data.plannerRecoveryHours == h,
                                    onTap: () => data.setPlannerRecoveryHours(h),
                                  ),
                              ], note: 'App default, adjustable.'),
                            ],
                          ),
                        ),
                        const SizedBox(height: Space.m),
                        AkButton(label: 'Done', onPressed: () => Navigator.of(context).pop()),
                      ],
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
}
