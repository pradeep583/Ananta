// What to do today: the plan, one Start button, how the last session felt, and where strength stands.
// Everything here is a suggestion; any exercise can be opened and logged.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/design.dart';
import '../domain/days.dart';
import '../domain/difficulty.dart';
import '../domain/exercises.dart';
import '../domain/game.dart';
import '../domain/log_rules.dart' show formatKgDelta;
import '../domain/muscle_groups.dart';
import '../domain/planner/planner.dart' as pl;
import '../domain/profile.dart';
import '../domain/routines.dart';
import '../domain/session.dart';
import '../domain/today.dart';
import '../domain/training.dart';
import '../motion.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'parts.dart';
import 'week_screen.dart' show weekSummary;

/// Asks the shell to show another tab. The shell listens to this and clears it; until it does, the
/// request is only recorded. Tabs: 0 Today, 1 Muscles, 2 Growth, 3 You.
class TabRequests extends ChangeNotifier {
  int? tab;

  void open(int index) {
    tab = index;
    notifyListeners();
  }
}

final tabRequests = TabRequests();

/// "Good 6", "Hard 3": the rated sets as icon and number, in the order Good, Hard, Easy, Failed.
/// Zero counts are left out. Plain icon and text, so it never relies on colour.
class DifficultyCounts extends StatelessWidget {
  const DifficultyCounts({super.key, required this.counts});

  final Map<Difficulty, int> counts;

  static const order = [Difficulty.good, Difficulty.hard, Difficulty.easy, Difficulty.failed];

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final shown = [
      for (final d in order)
        if ((counts[d] ?? 0) > 0) d,
    ];
    if (shown.isEmpty) return Text('No ratings yet.', style: Type.body.copyWith(color: t.muted));
    return Wrap(
      spacing: Space.l,
      runSpacing: Space.xs,
      children: [
        for (final d in shown)
          Semantics(
            container: true,
            label: '${d.label} ${counts[d]}',
            excludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Ico(difficultyIcon(d), size: 20, color: t.ink),
                const SizedBox(width: Space.xs),
                Text('${d.label} ${counts[d]}', style: Type.label.copyWith(color: t.ink)),
              ],
            ),
          ),
      ],
    );
  }
}

/// A 10 dp bar split into one segment per rating, by count. Tone and position only; the counts
/// beside it carry the meaning.
class _SplitBar extends StatelessWidget {
  const _SplitBar({required this.counts});

  final Map<Difficulty, int> counts;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final colors = {
      Difficulty.good: t.accentLine,
      Difficulty.hard: t.ink,
      Difficulty.easy: t.muted,
      Difficulty.failed: t.control,
    };
    final parts = [
      for (final d in DifficultyCounts.order)
        if ((counts[d] ?? 0) > 0) d,
    ];
    if (parts.isEmpty) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: SizedBox(
        height: 10,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, d) in parts.indexed) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                flex: counts[d]!,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: colors[d], borderRadius: BorderRadius.circular(5)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.data});

  final AppData data;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  AppData get data => widget.data;

  /// The exercise list is folded away until asked for.
  bool _open = false;

  /// Most recently removed one-off exercise, offered for quick undo.
  Exercise? _lastRemoved;

  String _detail(Planned item) {
    final exercise = item.exercise;
    final done = setsOn(data.sets, data.today, exercise).length;
    if (done > 0) return '$done of ${item.sets} sets today';
    final (low, high) = data.profile.repsFor(exercise);
    final plan = '${item.sets} × $low–$high${exercise.timed ? ' s' : ''}';
    final last = lastTime(data.sets, exercise, data.today);
    final extra = item.extra ? ' · optional' : '';
    if (last == null) return '$plan$extra';
    return '$plan$extra · Last: ${describeSet(last)}, ${dayName(last.day, data.now)}';
  }

  /// A rough length: each set takes about 45 s plus its rest. Null when there is nothing planned.
  int? _minutes(Plan plan) {
    var seconds = 0;
    for (final i in plan.items) {
      seconds += i.sets * (data.restFor(i.exercise) + 45);
    }
    if (seconds == 0) return null;
    return ((seconds / 60 / 5).round() * 5).clamp(5, 240);
  }

  /// One set of the movement done most: the way back in after a break.
  Future<void> _smallStart(BuildContext context) async {
    final navigator = Navigator.of(context);
    final exercise = mostDone(data.sets);
    if (exercise == null) return;
    await data.saveWorkout(
      Workout(day: data.today, startedAt: data.now, title: 'A small start', items: [SessionItem(exercise, 1)]),
    );
    await data.closeWelcome();
    navigator.pushNamed('/session');
  }

  /// Starts the plan as a workout, or goes back into the one in progress.
  Future<void> _train(BuildContext context, Plan? plan) async {
    final navigator = Navigator.of(context);
    if (data.restToday) await data.setRest(false);
    if (data.workout == null && plan != null) {
      await data.saveWorkout(
        Workout(
          day: data.today,
          startedAt: data.now,
          title: plan.title,
          items: [
            // An accepted easier week takes one set off.
            for (final i in plan.items)
              SessionItem(i.exercise, data.easierNow(i.exercise) && i.sets > 1 ? i.sets - 1 : i.sets),
          ],
        ),
      );
    }
    navigator.pushNamed('/session');
  }

  Future<void> _changeDay(BuildContext context, Plan? plan) async {
    setState(() => _lastRemoved = null);
    await pushSheet(
      context,
      _ChangeSheet(
        days: data.routineDays,
        currentIndex: plan?.dayIndex,
        showList: _open,
        canList: (plan?.items ?? const []).isNotEmpty && !data.restToday,
        canRest: !data.restToday && !data.sets.any((s) => s.day == data.today),
        onRest: () => data.setRest(true),
        onPick: (index) {
          setState(() => _lastRemoved = null);
          data.setTodayDay(index);
        },
        onMuscles: () => Navigator.of(context).pushNamed('/focus'),
        onToggleList: () => setState(() => _open = !_open),
        onAdd: plan == null || data.restToday ? null : () => _openAddExercise(context, plan),
      ),
    );
  }

  Future<void> _openAddExercise(BuildContext context, Plan? plan) async {
    final current = {for (final item in plan?.items ?? const <Planned>[]) item.exercise};
    await pushSheet(
      context,
      _AddExerciseSheet(
        profile: data.profile,
        current: current,
        onPick: (exercise) {
          if (_lastRemoved == exercise) setState(() => _lastRemoved = null);
          data.addTodayExercise(exercise);
        },
      ),
    );
  }

  Widget _energyCheckIn(Tokens t) => Wrap(
    spacing: Space.xs,
    runSpacing: 0,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text('Energy?', style: Type.label.copyWith(color: t.muted)),
      for (final energy in Energy.values) AkPill(label: energy.label, dense: true, onTap: () => data.setEnergy(energy)),
    ],
  );

  String _ago(String day) {
    final n = parseDay(data.today).difference(parseDay(day)).inDays;
    return n <= 1 ? 'yesterday' : '$n days ago';
  }

  /// "Today", or "Next planned · Thu" when the week plan puts these exercises on another day.
  String _heroLabel(Plan? plan) {
    final d = plan?.date;
    if (d == null || data.restToday) return 'Today';
    final same = d.year == data.now.year && d.month == data.now.month && d.day == data.now.day;
    return same ? 'Today' : 'Next planned · ${pl.shortDay(d)}';
  }

  /// The planner's one-line reason for the first planned day, or null when nothing is planned.
  String? _planReason() {
    if (!data.loaded) return null;
    final days = pl.planWeek(data.plannerInputs()).days;
    return days.isEmpty ? null : days.first.reason;
  }

  /// Level progress as a bar and one plain line. Only while the game is on and calm mode is off.
  Widget _xpStrip(Tokens t) {
    final p = levelFor(data.xp);
    return Semantics(
      container: true,
      label: 'Level ${p.level}, ${p.into} of ${p.step} XP',
      child: ExcludeSemantics(
        child: Row(
          children: [
            Expanded(child: AkBar(value: p.step == 0 ? 0 : p.into / p.step)),
            const SizedBox(width: Space.m),
            Text('${p.into} / ${p.step} XP', style: Type.caption.copyWith(color: t.muted)),
          ],
        ),
      ),
    );
  }

  /// "12 of 56 sets. Teal dot: rested." so a beginner sees the week move, not only the names left.
  String _ringsCaption(pl.WeekStatus? status) {
    if (status == null) return 'Teal dot: rested and ready.';
    var done = 0.0, target = 0.0;
    for (final m in status.muscles.values) {
      done += m.done > m.target ? m.target : m.done;
      target += m.target;
    }
    return '${done.round()} of ${target.round()} sets. Teal dot: rested.';
  }

  /// The week as seven rings (one per muscle) with the status line; tapping opens This week.
  Widget _weekPanel(Tokens t, VoidCallback onOpen) {
    final status = data.loaded ? pl.weekStatus(data.plannerInputs()) : null;
    final items = <RingItem>[
      for (final g in MuscleGroup7.values)
        if (status != null)
          RingItem(
            icon: AkIcon.values.asNameMap()[g.name]!,
            label: '${g.label}, ${status.muscles[g]!.done.round()} of ${status.muscles[g]!.target.round()} sets',
            fraction: status.muscles[g]!.target <= 0 ? 0 : status.muscles[g]!.done / status.muscles[g]!.target,
            recovering: status.muscles[g]!.recovery == pl.Recovery.recovering,
            ready: status.muscles[g]!.recovery != pl.Recovery.recovering && status.muscles[g]!.remaining > 0,
          ),
    ];
    return AkPress(
      onTap: onOpen,
      label: 'This week. ${weekSummary(data)}',
      radius: t.radiusPanel,
      minHeight: 48,
      child: AkPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('This week', style: Type.heading.copyWith(color: t.ink)),
                ),
                Ico(AkIcon.goForward, size: 20, color: t.muted),
              ],
            ),
            const SizedBox(height: Space.s),
            Text(weekSummary(data), style: Type.body.copyWith(color: t.muted)),
            if (items.isNotEmpty) ...[const SizedBox(height: Space.l), WeekRings(items: items)],
            const SizedBox(height: Space.m),
            Text(_ringsCaption(status), style: Type.caption.copyWith(color: t.muted)),
          ],
        ),
      ),
    );
  }

  Widget _recap(Tokens t) {
    final r = data.lastRecap;
    final big = MediaQuery.textScalerOf(context).scale(16) > 20;
    if (data.problem != null) {
      return AkPanel(
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Could not load history.', style: Type.body.copyWith(color: t.muted)),
            AkTextAction('Retry', onTap: data.retry),
          ],
        ),
      );
    }
    if (r == null) {
      return AkPanel(
        child: Text('Your first session starts the fills.', style: Type.body.copyWith(color: t.muted)),
      );
    }
    final head = 'Last time: ${r.title ?? 'Training'}';
    final ago = _ago(r.day);
    return AkPress(
      label: '$head, $ago. Open Growth.',
      onTap: () => tabRequests.open(2),
      radius: 24,
      minHeight: Sizes.primary,
      child: AkPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (big) ...[
              Text(head, style: Type.heading),
              Text(ago, style: Type.caption.copyWith(color: t.muted)),
            ] else
              Row(
                children: [
                  Expanded(
                    child: Text(head, style: Type.heading, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: Space.s),
                  Text(ago, style: Type.caption.copyWith(color: t.muted)),
                ],
              ),
            const SizedBox(height: Space.m),
            _SplitBar(counts: r.counts),
            const SizedBox(height: Space.m),
            DifficultyCounts(counts: r.counts),
          ],
        ),
      ),
    );
  }

  /// A bar shows only when the group has progress in its level; otherwise just "Lv N".
  Widget? _strength(Tokens t, bool big) {
    if (!data.showXp || data.sets.isEmpty) return null;
    final levels = data.muscleLevels.entries.toList()
      ..sort((a, b) {
        final byLevel = b.value.level.compareTo(a.value.level);
        if (byLevel != 0) return byLevel;
        return (b.value.setsIntoLevel / b.value.setsForNext).compareTo(a.value.setsIntoLevel / a.value.setsForNext);
      });
    final best = data.bestChange4w;
    final top = levels.take(3).toList();
    return AkPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (big) ...[
            Text('Strength, 4 weeks', style: Type.heading),
            if (best != null) Text('${formatKgDelta(best.kg)} kg', style: Type.title.copyWith(color: t.accentText)),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text('Strength, 4 weeks', style: Type.heading)),
                if (best != null) Text('${formatKgDelta(best.kg)} kg', style: Type.title.copyWith(color: t.accentText)),
              ],
            ),
          if (best != null) Text('${best.group.label}, estimate', style: Type.caption.copyWith(color: t.muted)),
          const SizedBox(height: Space.l),
          for (final (i, e) in top.indexed)
            Padding(
              padding: EdgeInsets.only(bottom: i == top.length - 1 ? 0 : Space.m),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(e.key.label, style: Type.label.copyWith(color: t.ink)),
                  ),
                  if (e.value.setsIntoLevel > 0) ...[
                    Expanded(
                      flex: 4,
                      child: AkBar(value: (e.value.setsIntoLevel / e.value.setsForNext).clamp(0.06, 1.0)),
                    ),
                    const SizedBox(width: Space.m),
                  ] else
                    const Spacer(flex: 4),
                  Text('Lv ${e.value.level}', style: Type.label.copyWith(color: t.ink)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _loading() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: const [
      Center(child: AkLoader()),
      SizedBox(height: Space.m),
      Skeleton(width: 140, height: 20),
      SizedBox(height: Space.xs),
      Skeleton(width: 220, height: 32),
      SizedBox(height: Space.l),
      Skeleton(height: 220),
      SizedBox(height: Space.m),
      Skeleton(height: 120),
      SizedBox(height: Space.m),
      Skeleton(height: 180),
    ],
  );

  String _greeting() {
    final h = data.now.hour;
    return h < 5
        ? 'Hello'
        : h < 12
        ? 'Good morning'
        : h < 17
        ? 'Good afternoon'
        : 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final plan = data.loaded ? data.plan : null;
    final w = data.workout;
    final big = MediaQuery.textScalerOf(context).scale(16) > 20;
    void open(String route) => Navigator.of(context).pushNamed(route);
    Widget body;
    if (!data.loaded && data.problem == null) {
      body = _loading();
    } else if (data.loaded && data.showWelcome) {
      body = _Welcome(data: data, onSmallStart: () => _smallStart(context), onNormal: data.closeWelcome);
    } else {
      final items = plan?.items ?? const <Planned>[];
      final minutes = plan == null ? null : (plan.minutes ?? _minutes(plan));
      final title = data.restToday
          ? 'Rest day'
          : plan == null
          ? 'Pick your first day'
          : plan.title;
      final line = data.restToday
          ? 'Rest counts too.'
          : plan == null
          ? 'Choose muscles for today.'
          : '${items.length} ${items.length == 1 ? 'exercise' : 'exercises'}'
                '${minutes == null ? '' : ', about $minutes min'}';
      final badge = data.showXp
          ? Tap(
              label: 'Level ${data.level}. Open your ground.',
              onTap: () => open('/ananta'),
              child: RankBadge(rank: data.rank.index, level: data.level),
            )
          : null;
      const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
      final heading = Arrive(
        id: 'today.head',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(days[data.now.weekday - 1], style: Type.body.copyWith(color: t.muted)),
            Semantics(
              header: true,
              child: Text(_greeting(), style: t.title.copyWith(color: t.ink)),
            ),
          ],
        ),
      );
      final strength = _strength(t, big);
      final String buttonLabel;
      final VoidCallback onStart;
      if (data.restToday) {
        buttonLabel = 'Train anyway';
        onStart = () => _train(context, plan);
      } else if (w != null) {
        buttonLabel = 'Resume ${w.title}';
        onStart = () => _train(context, plan);
      } else if (plan == null) {
        buttonLabel = 'Choose muscles';
        onStart = () => open('/focus');
      } else {
        buttonLabel = data.finishedToday ? 'Train some more' : 'Start workout';
        onStart = () => _train(context, plan);
      }
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (badge == null)
            heading
          else if (big) ...[
            heading,
            const SizedBox(height: Space.s),
            Align(alignment: Alignment.centerLeft, child: badge),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: heading),
                badge,
              ],
            ),
          if (data.showXp) ...[const SizedBox(height: Space.s), _xpStrip(t)],
          const SizedBox(height: Space.l),
          Arrive(
            id: 'today.start',
            order: 1,
            child: AkHero(
              padding: const EdgeInsets.all(Space.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_heroLabel(plan), style: Type.label.copyWith(color: t.ink)),
                  Text(title, style: t.hero.copyWith(color: t.ink)),
                  const SizedBox(height: Space.xs),
                  Text(line, style: Type.body.copyWith(color: t.ink)),
                  if (_planReason() != null) ...[
                    const SizedBox(height: Space.xs),
                    Text(_planReason()!, style: Type.body.copyWith(color: t.muted)),
                  ],
                  const SizedBox(height: Space.l),
                  AkButton(label: buttonLabel, onPressed: onStart),
                ],
              ),
            ),
          ),
          const SizedBox(height: Space.s),
          Builder(
            builder: (context) {
              // The action pads its text by Space.m for the 48 dp target; shift it so the text lines up with the 16 dp margin.
              final change = Transform.translate(
                offset: const Offset(-Space.m, 0),
                child: AkTextAction('Change day', onTap: () => _changeDay(context, plan)),
              );
              if (data.restToday || data.energy != null || plan == null) {
                return Align(alignment: Alignment.centerLeft, child: change);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [change, const SizedBox(height: Space.xs), _energyCheckIn(t)],
              );
            },
          ),
          const SizedBox(height: Space.l),
          Arrive(id: 'today.week', order: 2, child: _weekPanel(t, () => open('/week'))),
          const SizedBox(height: Space.l),
          Arrive(id: 'today.recap', order: 2, child: _recap(t)),
          if (strength != null) ...[
            const SizedBox(height: Space.l),
            Arrive(id: 'today.strength', order: 3, child: strength),
          ],
          if (_open && !data.restToday) ..._exerciseList(t, plan),
          if (data.focus.isNotEmpty) ...[
            const SizedBox(height: Space.m),
            Align(
              alignment: Alignment.centerLeft,
              child: AkButton(label: 'Back to my routine', primary: false, onPressed: () => data.setFocus(const [])),
            ),
          ],
        ],
      );
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.xxl), children: [body]),
      ),
    );
  }

  List<Widget> _exerciseList(Tokens t, Plan? plan) => [
    const SizedBox(height: Space.m),
    if (_lastRemoved case final removed?) ...[
      UndoBar(
        text: 'Removed ${removed.label}.',
        onUndo: () {
          setState(() => _lastRemoved = null);
          data.addTodayExercise(removed);
        },
      ),
      const SizedBox(height: Space.s),
    ],
    for (final (i, item) in (plan?.items ?? const <Planned>[]).indexed)
      Appear(
        key: ValueKey(item.exercise),
        order: i,
        child: Line(
          child: Row(
            children: [
              Expanded(
                child: Tap(
                  onTap: () => Navigator.of(context).pushNamed('/exercise/${item.exercise.name}'),
                  child: SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: Space.xs),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.exercise.label, style: Type.heading),
                          Text(_detail(item), style: Type.caption.copyWith(color: t.muted)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              AkPress(
                label: 'Remove ${item.exercise.label} from today',
                onTap: () {
                  setState(() => _lastRemoved = item.exercise);
                  data.removeTodayExercise(item.exercise);
                },
                child: Center(widthFactor: 1, child: Ico(AkIcon.remove, size: 24, color: t.muted)),
              ),
            ],
          ),
        ),
      ),
    const SizedBox(height: Space.m),
    Align(
      alignment: Alignment.centerLeft,
      child: AkButton(
        label: 'Add exercise',
        primary: false,
        icon: AkIcon.add,
        onPressed: () => _openAddExercise(context, plan),
      ),
    ),
    if (plan?.nudge case final nudge?)
      Padding(
        padding: const EdgeInsets.only(top: Space.m),
        child: Text(nudge, style: Type.body.copyWith(color: t.muted)),
      ),
  ];
}

/// Shown after a week or more away: no days counted, nothing lost, a small way back in.
class _Welcome extends StatelessWidget {
  const _Welcome({required this.data, required this.onSmallStart, required this.onNormal});

  final AppData data;
  final VoidCallback onSmallStart, onNormal;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final exercise = mostDone(data.sets);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text('Good to see you.', style: Type.title)),
        const SizedBox(height: Space.s),
        Text('Your progress is as you left it.', style: Type.body),
        if (data.showXp) Text('${data.rank.label} · level ${data.level}', style: Type.body),
        const SizedBox(height: Space.l),
        if (exercise != null)
          Text('A small start: 1 set of ${exercise.label}. Go lighter if you like.', style: Type.body),
        if (data.showXp) Text('Finishing adds a welcome-back bonus.', style: Type.caption.copyWith(color: t.muted)),
        if (daysAway(data.sets, data.today) >= goalQuestionDays && data.weeklyGoal > 2) ...[
          const SizedBox(height: Space.l),
          Text('Keep ${data.weeklyGoal} sessions a week, or make it 2?', style: Type.body),
          const SizedBox(height: Space.s),
          Align(
            alignment: Alignment.centerLeft,
            child: AkButton(label: 'Make it 2', primary: false, onPressed: () => data.setWeeklyGoal(2)),
          ),
        ],
        const SizedBox(height: Space.l),
        AkButton(label: 'Start small', onPressed: onSmallStart),
        const SizedBox(height: Space.s),
        AkButton(label: 'Normal workout', primary: false, onPressed: onNormal),
      ],
    );
  }
}

/// Opens a bottom sheet that respects reduced motion and closes with Back or tapping outside.
Future<void> pushSheet(BuildContext context, Widget sheet) {
  final still = MediaQuery.disableAnimationsOf(context);
  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: const Color(0x66000000),
      transitionDuration: still ? const Duration(milliseconds: 150) : const Duration(milliseconds: 260),
      reverseTransitionDuration: still ? const Duration(milliseconds: 150) : const Duration(milliseconds: 220),
      pageBuilder: (context, _, _) => sheet,
      transitionsBuilder: (context, animation, _, child) {
        final eased = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeIn);
        return still
            ? FadeTransition(opacity: eased, child: child)
            : SlideTransition(
                position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(eased),
                child: child,
              );
      },
    ),
  );
}

/// Lightweight exercise picker with search and equipment filters for one-off additions to today.
class _AddExerciseSheet extends StatefulWidget {
  const _AddExerciseSheet({required this.profile, required this.current, required this.onPick});

  final Profile profile;
  final Set<Exercise> current;
  final ValueChanged<Exercise> onPick;

  @override
  State<_AddExerciseSheet> createState() => _AddExerciseSheetState();
}

class _AddExerciseSheetState extends State<_AddExerciseSheet> {
  final _search = TextEditingController();
  final _focus = FocusNode();
  String _query = '';
  bool _onlyMyKit = true;
  Gear? _gear;

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<Exercise> _filtered() {
    final q = _query.trim().toLowerCase();
    return [
      for (final e in Exercise.values)
        if (!widget.current.contains(e) &&
            (!_onlyMyKit || widget.profile.allows(e)) &&
            (_gear == null || e.gear == _gear) &&
            (q.isEmpty || e.label.toLowerCase().contains(q) || e.equipment.toLowerCase().contains(q)))
          e,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final matches = _filtered();
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: 'Add exercise',
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('Add exercise', style: Type.title.copyWith(color: t.ink)),
                            ),
                            Tap(
                              label: 'Close',
                              onTap: () => Navigator.of(context).pop(),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: Space.s),
                                child: Text('Close', style: Type.label.copyWith(color: t.muted)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Space.s),
                        Container(
                          constraints: const BoxConstraints(minHeight: Sizes.target),
                          padding: const EdgeInsets.symmetric(horizontal: Space.m),
                          decoration: BoxDecoration(
                            color: t.surface,
                            border: Border.all(color: t.control),
                            borderRadius: BorderRadius.circular(t.radiusButton),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Stack(
                                  alignment: Alignment.centerLeft,
                                  children: [
                                    if (_query.isEmpty)
                                      Text('Search exercises', style: Type.body.copyWith(color: t.muted)),
                                    Semantics(
                                      label: 'Search exercises',
                                      child: EditableText(
                                        controller: _search,
                                        focusNode: _focus,
                                        maxLines: 1,
                                        style: Type.body.copyWith(color: t.ink),
                                        cursorColor: t.ink,
                                        backgroundCursorColor: t.muted,
                                        selectionColor: t.pressed,
                                        onChanged: (value) => setState(() => _query = value),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_query.isNotEmpty)
                                Tap(
                                  label: 'Clear search',
                                  onTap: () {
                                    _search.clear();
                                    setState(() => _query = '');
                                  },
                                  child: Ico(AkIcon.close, size: 24, color: t.muted),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Space.s),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Chip(
                                label: 'My equipment',
                                selected: _onlyMyKit,
                                onTap: () => setState(() => _onlyMyKit = !_onlyMyKit),
                              ),
                              for (final g in Gear.values) ...[
                                const SizedBox(width: Space.s),
                                Chip(
                                  label: g.label,
                                  selected: _gear == g,
                                  onTap: () => setState(() => _gear = _gear == g ? null : g),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: Space.s),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
                          child: matches.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(vertical: Space.l),
                                  child: Text(
                                    'No exercises match. Try clearing a filter.',
                                    style: Type.body.copyWith(color: t.muted),
                                  ),
                                )
                              : ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: matches.length,
                                  itemBuilder: (context, i) {
                                    final e = matches[i];
                                    return LinkRow(
                                      title: e.label,
                                      detail: '${e.gear.label} · ${e.equipment}',
                                      onTap: () {
                                        widget.onPick(e);
                                        Navigator.of(context).pop();
                                      },
                                    );
                                  },
                                ),
                        ),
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

/// The flat surface of a bottom sheet: a plain fill and a hairline, no blur.
class SheetBox extends StatelessWidget {
  const SheetBox({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.radiusSheet),
        border: Border.all(color: t.divider),
      ),
      child: child,
    );
  }
}

/// "Change day": switch routine day, pick muscles instead (equipment filter lives there) or see the exercises.
class _ChangeSheet extends StatelessWidget {
  const _ChangeSheet({
    required this.days,
    required this.currentIndex,
    required this.showList,
    required this.canList,
    required this.canRest,
    required this.onRest,
    required this.onPick,
    required this.onMuscles,
    required this.onToggleList,
    this.onAdd,
  });

  final List<Day> days;
  final int? currentIndex;
  final bool showList, canList, canRest;
  final ValueChanged<int> onPick;
  final VoidCallback onMuscles, onToggleList, onRest;

  /// Opens the add-exercise picker for today's plan; null when there is no plan.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    void close() => Navigator.of(context).pop();
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: 'Change day',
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('Change day', style: t.title.copyWith(color: t.ink)),
                          ),
                          AkTextAction('Close', onTap: close),
                        ],
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            for (final (i, day) in days.indexed)
                              LinkRow(
                                title: day.name,
                                detail: '${day.exercises.length} exercises',
                                selected: i == currentIndex,
                                end: i == currentIndex ? tickMark : '',
                                onTap: () {
                                  onPick(i);
                                  close();
                                },
                              ),
                            LinkRow(
                              title: 'Choose muscles',
                              detail: 'With your equipment',
                              onTap: () {
                                close();
                                onMuscles();
                              },
                            ),
                            if (onAdd != null)
                              LinkRow(
                                title: 'Add an exercise',
                                detail: 'To today only',
                                onTap: () {
                                  close();
                                  onAdd!();
                                },
                              ),
                            if (canList)
                              LinkRow(
                                title: showList ? 'Hide exercises' : 'See exercises',
                                onTap: () {
                                  onToggleList();
                                  close();
                                },
                              ),
                            if (canRest)
                              LinkRow(
                                title: 'Make today a rest day',
                                onTap: () {
                                  onRest();
                                  close();
                                },
                              ),
                          ],
                        ),
                      ),
                    ],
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
