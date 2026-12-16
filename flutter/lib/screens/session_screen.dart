// The workout: planned against done, one exercise open at a time, one button per set, and rest.
// Leaving the screen keeps the workout; finishing it records it.
import 'dart:async';

import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/design.dart';
import '../domain/difficulty.dart';
import '../domain/exercises.dart';
import '../domain/game.dart' show levelFor, setXp;
import '../domain/log_rules.dart';
import '../domain/muscle_groups.dart';
import '../domain/overload.dart';
import '../domain/session.dart';
import '../domain/training.dart';
import '../figure/form_figure.dart';
import '../haptics.dart';
import '../logger.dart';
import '../measure/device.dart';
import '../motion.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'parts.dart';
import 'session_options.dart';
import 'summary_screen.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key, required this.data});

  final AppData data;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  int? _selected;

  /// The exercise last drawn open, and where it is, so a change can be scrolled to.
  int? _shown;
  final _openKey = GlobalKey();
  final _rateKey = GlobalKey();

  /// Sets already drawn. One that is not here yet is new, and arrives gently.
  late final Set<int> _seen = {for (final s in _data.allSets) s.id};
  Notice? _notice;

  /// The set just ticked, whose difficulty row is open under it.
  int? _rateId;

  /// The working set saved last, which wears the small "+10" XP tick.
  int? _xpTickId;
  String? _best;
  Timer? _tick;
  int? _noteFor;

  /// "More" asked for the next logged set to be a warm-up.
  bool _warmNext = false;
  final _note = TextEditingController();
  final _noteFocus = FocusNode();

  AppData get _data => widget.data;

  @override
  void initState() {
    super.initState();
    Device.keepScreenOn(true);
    _seen.length; // Filled now, before any new set arrives.
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _second());
  }

  @override
  void dispose() {
    _tick?.cancel();
    Device.keepScreenOn(false);
    _note.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  int get _restLeft {
    final ends = _data.workout?.restEnds;
    if (ends == null) return 0;
    final left = ends.difference(_data.now).inMilliseconds;
    return left <= 0 ? 0 : (left / 1000).ceil();
  }

  /// Redraws the clock and, when a rest ends, gives two short pulses.
  Future<void> _second() async {
    final w = _data.workout;
    if (!mounted || w?.restEnds == null) return;
    if (_restLeft > 0) {
      setState(() {});
      return;
    }
    // A rest that ran out while the app was closed is cleared without a buzz.
    final late = _data.now.difference(w!.restEnds!) > const Duration(seconds: 5);
    await _data.saveWorkout(w.copyWith(clearRest: true));
    if (late) return;
    Haptics.pulse();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    Haptics.pulse();
  }

  List<SetRecord> _today(Exercise e) => setsOn(_data.allSets, _data.today, e);

  /// The same set as last time, moved to the target when one is due.
  NewSet? _start(Exercise e) {
    final working = setsOn(_data.sets, _data.today, e);
    if (working.isNotEmpty) {
      final s = working.last;
      return (kg: s.kg, reps: s.reps, seconds: s.seconds);
    }
    final target = _target(e);
    if (target == null) return null;
    final back = _heavy[e];
    if (back != null) return (kg: back, reps: _data.profile.repsFor(e).$1, seconds: null);
    return (kg: e.timed ? null : target.kg, reps: target.reps, seconds: target.seconds);
  }

  /// Weights the user chose with "Back to ... kg" in this workout.
  final _heavy = <Exercise, double>{};

  /// The heavier recent weight to offer for [e], before its first set today; null when none.
  double? _heavierFor(Exercise e) {
    if (_heavy.containsKey(e) || setsOn(_data.sets, _data.today, e).isNotEmpty) return null;
    final target = _target(e);
    if (target == null) return null;
    return heavierRecently(_data.sets, e, today: _data.today, aimKg: target.kg, step: _data.stepFor(e));
  }

  Target? _target(Exercise e) {
    final days = history(_data.sets, e, before: _data.today);
    if (days.isEmpty) return null;
    return nextTargetFor(days.last, e, range: _data.profile.repsFor(e), step: _data.stepFor(e));
  }

  Future<void> _log(Exercise e, NewSet set, {bool warmUp = false}) async {
    final id = await _data.addSet(e, kg: set.kg, reps: set.reps, seconds: set.seconds, warmUp: warmUp);
    if (id == null || !mounted) return;
    final record = SetRecord(
      id: id,
      exercise: e,
      day: _data.today,
      at: _data.now,
      kg: set.kg,
      reps: set.reps,
      seconds: set.seconds,
    );
    final best = !warmUp && isBest(record, _data.sets);
    if (best) Haptics.click();
    final w = _data.workout;
    if (w != null && !warmUp) {
      await _data.saveWorkout(w.copyWith(restEnds: _data.now.add(Duration(seconds: _data.restFor(e)))));
    }
    if (!mounted) return;
    final at = w?.items.indexWhere((i) => i.exercise == e) ?? -1;
    final count = {for (final s in setsOn(_data.sets, _data.today, e)) s.id, if (!warmUp) id}.length;
    setState(() {
      // Stay on this exercise, and move on by itself the moment it has its planned sets.
      _selected = at < 0 || (!warmUp && count == w!.items[at].sets) ? null : at;
      _best = best ? 'Best yet: ${describeSet(record)}.' : null;
      _rateId = warmUp ? null : id;
      _xpTickId = warmUp ? null : id;
      if (!warmUp) _showRating();
      _warmNext = false;
      _notice = Notice(warmUp ? 'Warm-up saved' : 'Set saved', () async {
        setState(() {
          _notice = null;
          _best = null;
        });
        await _data.deleteSet(record);
      });
    });
  }

  /// Rates a set that is already saved. The set never waits for this.
  Future<void> _rate(int id, Difficulty d) async {
    setState(() => _rateId = null);
    await _data.setDifficulty(id, d);
  }

  /// Two Hard sets in a row at one weight: the weight stays for the next one.
  bool _holdWeight(List<SetRecord> sets) {
    final working = [
      for (final s in sets)
        if (!s.warmUp) s,
    ];
    if (working.length < 2) return false;
    final a = working[working.length - 2], b = working.last;
    return a.difficulty == Difficulty.hard && b.difficulty == Difficulty.hard && (a.kg ?? 0) == (b.kg ?? 0);
  }

  Future<void> _delete(SetRecord set) async {
    Haptics.tick();
    await _data.deleteSet(set);
    if (!mounted) return;
    setState(() {
      _best = null;
      _notice = Notice('Set deleted', () async {
        setState(() => _notice = null);
        await _data.restoreSet(set);
      });
    });
  }

  /// Brings the four rating tiles into view after a set is saved (matters at large text, where they
  /// would otherwise sit below the pinned entry bar).
  void _showRating() {
    final still = MediaQuery.disableAnimationsOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _rateKey.currentContext;
      if (!mounted || row == null) return;
      Scrollable.ensureVisible(
        row,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: still ? Duration.zero : appearTime,
        curve: Curves.easeOutCubic,
      );
    });
  }

  /// Keeps the open exercise on screen when another one opens.
  void _bringIntoView() {
    final still = MediaQuery.disableAnimationsOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final open = _openKey.currentContext;
      if (!mounted || open == null) return;
      Scrollable.ensureVisible(
        open,
        alignment: 0.1,
        duration: still ? Duration.zero : appearTime,
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _finish(Workout w) async {
    if (!_data.sets.any((s) => s.day == w.day)) {
      // Nothing was done, so nothing is recorded.
      await _data.discardWorkout();
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final xpBefore = _data.xpAtStartOf(w) ?? _data.xp;
    final levelBefore = xpBefore == _data.xp ? _data.level : levelFor(xpBefore).level;
    final groups = [
      for (final g in MuscleGroup7.values)
        if (w.items.any((i) => !i.skipped && i.exercise.main.any(g.muscles.contains))) g.label,
    ];
    final id = await _data.finishWorkout(w, title: w.title, focus: groups.isEmpty ? null : groups.join(', '));
    if (id == null || !mounted) return;
    Navigator.of(context).pushReplacement(
      pageRoute<void>(
        (_) => SummaryScreen(data: _data, workout: w, session: id, xpBefore: xpBefore, levelBefore: levelBefore),
      ),
    );
  }

  Future<void> _options(Workout w, int index) async {
    final result = await Navigator.of(context)
        .push<SessionChoice>(pageRoute<SessionChoice>((_) => SessionOptions(data: _data, workout: w, index: index)));
    final now = _data.workout;
    if (!mounted || result == null || now == null) return;
    switch (result) {
      case SessionChoice.finish:
        await _finish(now);
      case SessionChoice.skip:
        await _toggleSkip(now, index);
      case SessionChoice.warmUp:
        setState(() => _warmNext = true);
      case SessionChoice.note:
        final last = _today(w.items[index].exercise).lastOrNull;
        if (last == null) return;
        setState(() {
          _noteFor = last.id;
          _note.text = last.note ?? '';
        });
        _noteFocus.requestFocus();
      case SessionChoice.deleteLast:
        final last = _today(w.items[index].exercise).lastOrNull;
        if (last != null) await _delete(last);
      case SessionChoice.up || SessionChoice.down:
        final by = result == SessionChoice.up ? -1 : 1;
        await _data.saveWorkout(now.move(index, by));
        setState(() => _selected = (index + by).clamp(0, now.items.length - 1));
    }
  }

  Future<void> _toggleSkip(Workout w, int index) async {
    final item = w.items[index];
    await _data.saveWorkout(w.replace(index, SessionItem(item.exercise, item.sets, skipped: !item.skipped)));
    if (mounted) setState(() => _selected = null);
  }

  Future<void> _saveNote() async {
    final id = _noteFor;
    if (id == null) return;
    final text = _note.text;
    setState(() => _noteFor = null);
    await _data.setNote(id, text);
  }

  String _group(Exercise e) {
    for (final g in MuscleGroup7.values) {
      if (e.main.any(g.muscles.contains)) return g.label;
    }
    return e.gear.label;
  }

  /// The exercise card: its figure in a raised square, the name, the plan and the aim.
  Widget _exercisePanel(Tokens t, Workout w, int index) {
    final item = w.items[index];
    final e = item.exercise;
    final sets = _today(e);
    final target = _target(e);
    final (low, high) = _data.profile.repsFor(e);
    final plan = e.timed ? '${item.sets} sets' : '${item.sets} sets of $low to $high';
    final aim = target == null
        ? null
        : e.timed
        ? 'Aim: ${target.seconds} s'
        : 'Aim: ${_heavy[e] != null
                  ? '${show(_heavy[e]!)} kg'
                  : target.kg == 0
                  ? 'bodyweight'
                  : '${show(target.kg)} kg'} × ${_heavy[e] != null ? low : target.reps}'
              '${target.raised ? ' (weight up)' : ''}';
    final figure = AkPress(
      label: 'How to do ${e.label}',
      radius: 20,
      minHeight: 84,
      minWidth: 84,
      onTap: () => Navigator.of(context).pushNamed('/exercise/${e.name}'),
      child: Hero(
        tag: 'figure:${e.name}',
        flightShuttleBuilder: (_, _, _, _, _) => DecoratedBox(
          decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(20)),
        ),
        child: SizedBox.square(
          dimension: 84,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: ColoredBox(
              color: t.pressed,
              child: e.drawing
                  ? FittedBox(
                      child: SizedBox(
                        width: 320,
                        child: FormFigure(exercise: e, description: e.movement, controls: false),
                      ),
                    )
                  : Center(child: Ico(AkIcon.dumbbell, size: 32, color: t.muted)),
            ),
          ),
        ),
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(e.label, style: t.title.copyWith(color: t.ink)),
        ),
        Text('${_group(e)} · ${e.gear.label} · $plan', style: Type.caption.copyWith(color: t.muted)),
        if (item.skipped)
          Text('Skipped today.', style: Type.body.copyWith(color: t.muted))
        else if (aim != null)
          Text(aim, style: Type.label.copyWith(color: t.accentText))
        else if (sets.isEmpty)
          Text('First time: start light', style: Type.label.copyWith(color: t.muted)),
        if (!item.skipped && _heavierFor(e) != null)
          AkTextAction('Back to ${show(_heavierFor(e)!)} kg', onTap: () => setState(() => _heavy[e] = _heavierFor(e)!)),
      ],
    );
    final big = MediaQuery.textScalerOf(context).scale(16) > 20;
    return KeyedSubtree(
      key: _openKey,
      child: AkPanel(
        child: big
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  figure,
                  const SizedBox(height: Space.m),
                  words,
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  figure,
                  const SizedBox(width: Space.l),
                  Expanded(child: words),
                ],
              ),
      ),
    );
  }

  /// Done sets as tiles; the one just logged has its four rating tiles under it.
  List<Widget> _sets(Tokens t, Workout w, int index) {
    final e = w.items[index].exercise;
    final sets = _today(e);
    var number = 0;
    return [
      for (final set in sets) ...[
        Appear(
          key: ValueKey(set.id),
          play: _seen.add(set.id),
          child: Padding(
            padding: const EdgeInsets.only(top: Space.s),
            child: set.warmUp
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.s, vertical: Space.xs),
                    child: Text('Warm-up · ${describeSet(set)}', style: Type.body.copyWith(color: t.muted)),
                  )
                : _SetRow(number: ++number, set: set, xpTick: _data.showXp && set.id == _xpTickId),
          ),
        ),
        if (set.note case final note?)
          Padding(
            padding: const EdgeInsets.only(left: Space.l, top: Space.xs),
            child: Text(note, style: Type.caption.copyWith(color: t.muted)),
          ),
        if (set.id == _rateId && set.difficulty == null)
          Appear(
            key: ValueKey('rate:${set.id}'),
            child: Padding(
              padding: const EdgeInsets.only(top: Space.xs),
              child: KeyedSubtree(
                key: _rateKey,
                child: DifficultyRow(onSelect: (d) => _rate(set.id, d)),
              ),
            ),
          ),
      ],
      if (!w.items[index].skipped)
        for (var n = sets.where((x) => !x.warmUp).length + 1; n <= w.items[index].sets; n++)
          Padding(
            padding: const EdgeInsets.only(top: Space.s),
            child: ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(t.radiusPanel)),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.xs),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 28,
                          child: Text('$n', style: t.numeric.copyWith(color: t.muted, fontSize: 20)),
                        ),
                        const SizedBox(width: Space.s),
                        Text('To do', style: Type.body.copyWith(color: t.muted)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      if (_holdWeight(sets))
        Padding(
          padding: const EdgeInsets.only(top: Space.s, left: Space.s),
          child: Text('Same weight next set', style: Type.body),
        ),
      if (_noteFor != null && sets.any((s) => s.id == _noteFor))
        Padding(
          padding: const EdgeInsets.only(top: Space.s),
          child: Row(
            children: [
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(24)),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: Sizes.target),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.l),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Semantics(
                          label: 'Note for this set',
                          child: EditableText(
                            controller: _note,
                            focusNode: _noteFocus,
                            maxLines: 1,
                            style: Type.body.copyWith(color: t.ink),
                            cursorColor: t.ink,
                            backgroundCursorColor: t.muted,
                            selectionColor: t.pressed,
                            onSubmitted: (_) => _saveNote(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: Space.s),
              AkButton(label: 'Save note', primary: false, onPressed: _saveNote),
            ],
          ),
        ),
      if (_best case final best?)
        Padding(
          padding: const EdgeInsets.only(top: Space.s, left: Space.s),
          child: Semantics(liveRegion: true, child: Text(best, style: Type.heading)),
        ),
    ];
  }

  /// While the rating tiles are open the entry card steps aside: one line with the next set.
  Widget _quickRow(Tokens t, Exercise e, NewSet next) {
    final text = e.timed
        ? 'Next set: ${next.seconds} s'
        : '${next.kg == null || next.kg == 0 ? 'Next set: bodyweight' : 'Next set: ${formatKg(next.kg!)} kg'}'
              ' x ${next.reps}';
    return AkPanel(
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_notice case final notice?)
            Row(
              children: [
                Expanded(
                  child: Text(notice.text, style: Type.caption.copyWith(color: t.muted)),
                ),
                AkTextAction('Undo', onTap: notice.undo),
              ],
            ),
          Wrap(
            spacing: Space.s,
            runSpacing: Space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(text, style: Type.label.copyWith(color: t.ink)),
              AkPill(label: 'Edit', onTap: () => setState(() => _rateId = null)),
              AkPill(
                label: 'Log set',
                selected: true,
                onTap: () {
                  Haptics.tick();
                  _log(e, next);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _restBar(Workout w, Exercise e) {
    void change(int by) => _data.saveWorkout(w.copyWith(restEnds: w.restEnds!.add(Duration(seconds: by))));
    return AkRestBar(
      left: Duration(seconds: _restLeft),
      total: Duration(seconds: _data.restFor(e)),
      onMinus: () => change(-15),
      onPlus: () => change(15),
      onSkip: () => _data.saveWorkout(w.copyWith(clearRest: true)),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: _data, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final t = Tokens.of(context);
    final w = _data.workout;
    if (w == null || w.items.isEmpty) {
      return SubPage(
        title: 'Workout',
        children: [Text('No workout in progress.', style: Type.body)],
      );
    }
    final next = w.nextIndex(_data.sets);
    final index = (_selected ?? next ?? w.items.length - 1).clamp(0, w.items.length - 1);
    final current = w.items[index];
    final progress = w.progress(_data.sets);
    final media = MediaQuery.of(context);
    final large = media.textScaler.scale(16) > 20;
    final number = setsOn(_data.sets, _data.today, current.exercise).length + 1;

    final rating = _rateId != null && _today(current.exercise).any((x) => x.id == _rateId && x.difficulty == null);
    final nextStart = _start(current.exercise);
    final collapsed = !current.skipped && rating && nextStart != null && !_warmNext;
    final quick = collapsed ? _quickRow(t, current.exercise, nextStart) : null;
    final logger = current.skipped
        ? const SizedBox.shrink()
        : Logger(
            // A new set or a new exercise starts the fields again.
            key: ValueKey('${current.exercise.name}:$number:${_heavy[current.exercise] ?? ''}'),
            exercise: current.exercise,
            last: latestSet(_data.sets, current.exercise),
            start: _start(current.exercise),
            weightStep: _data.stepFor(current.exercise),
            notice: _notice,
            embedded: true,
            action: _warmNext ? 'Log warm-up' : 'Log set',
            onAdd: (set) => _log(current.exercise, set, warmUp: _warmNext),
          );
    final rest = _restLeft > 0 ? Appear(child: _restBar(w, current.exercise)) : const SizedBox.shrink();
    if (_shown != null && _shown != index) _bringIntoView();
    _shown = index;

    final more = AkPress(
      label: 'Options for ${current.exercise.label}',
      radius: 24,
      onTap: () => _options(w, index),
      child: DecoratedBox(
        decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
          child: Center(
            widthFactor: 1,
            child: Text('More', style: Type.label.copyWith(color: t.ink)),
          ),
        ),
      ),
    );
    final finish = AkTextAction('Finish', onTap: () => _finish(w));
    final currentDone = w.doneOf(current, _data.sets) >= current.sets || current.skipped;
    final nextIdx = w.items.indexWhere((x) => !x.skipped, index + 1);

    final list = ListView(
      padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, Space.xl),
      children: [
        if (large) ...[
          const BackLink(),
          Wrap(spacing: Space.s, crossAxisAlignment: WrapCrossAlignment.center, children: [more, finish]),
        ] else
          Row(
            children: [
              const Expanded(child: BackLink()),
              more,
              finish,
            ],
          ),
        const SizedBox(height: Space.s),
        Text(
          'Exercise ${index + 1} of ${w.items.length} · ${progress.done} of ${progress.planned} sets'
          '${progress.extra > 0 ? ', ${progress.extra} extra' : ''}',
          style: Type.body.copyWith(fontSize: 14, height: 20 / 14, color: t.muted),
        ),
        const SizedBox(height: Space.s),
        AkBar(value: progress.planned == 0 ? 0 : progress.done / progress.planned),
        if (_data.problem != null) ProblemBanner(text: 'Not saved. Nothing is lost.', onRetry: _data.retry),
        const SizedBox(height: Space.m),
        _exercisePanel(t, w, index),
        if (!current.skipped) ..._sets(t, w, index),
        const SizedBox(height: Space.m),
        if (next == null)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('All planned sets done.', style: Type.heading),
                const SizedBox(height: Space.s),
                AkButton(label: 'Finish workout', onPressed: () => _finish(w)),
              ],
            ),
          ),
        // Other exercises wait until this one is done; only the next one shows meanwhile.
        for (final (i, item) in w.items.indexed)
          if (i != index && (currentDone || i == nextIdx || (!large && i > index && i <= index + 2 && !item.skipped)))
            Padding(
              padding: const EdgeInsets.only(bottom: Space.s),
              child: AkPress(
                label: '${i == nextIdx && !currentDone ? 'Next: ' : ''}${item.exercise.label}',
                radius: 24,
                minHeight: Sizes.primary,
                onTap: () => setState(() {
                  _selected = i;
                  _best = null;
                }),
                child: AkPanel(
                  padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.m),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${i == nextIdx && !currentDone ? 'Next: ' : ''}${item.exercise.label}',
                          style: Type.label.copyWith(color: t.ink),
                        ),
                      ),
                      const SizedBox(width: Space.s),
                      Text(
                        item.skipped
                            ? 'Skipped'
                            : w.doneOf(item, _data.sets) >= item.sets
                            ? 'Done'
                            : '${w.doneOf(item, _data.sets)} of ${item.sets}',
                        style: Type.caption.copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        const SizedBox(height: Space.s),
      ],
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: PinnedBelow(
                page: list,
                maxFraction: large ? 0.42 : 0.75,
                below: [
                  quick ?? logger,
                  if (_restLeft > 0) ...[const SizedBox(height: Space.xs), rest],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A saved set: its number, "40 kg × 8", the difficulty icon and a done tick. Bodyweight and timed
/// sets use their own words.
class _SetRow extends StatelessWidget {
  const _SetRow({required this.number, required this.set, this.xpTick = false});

  final int number;
  final SetRecord set;

  /// Show the small "+10" near the tick (game on, not calm).
  final bool xpTick;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final Widget row = _row(t);
    if (!xpTick) return row;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        row,
        Positioned(
          right: 64,
          top: 0,
          bottom: 0,
          child: Center(child: _XpTick(key: ValueKey('xp:${set.id}'))),
        ),
      ],
    );
  }

  Widget _row(Tokens t) {
    if ((set.kg ?? 0) > 0 && set.reps != null && set.seconds == null) {
      return SetTile(number: number, kg: set.kg!, reps: set.reps!, difficulty: set.difficulty, done: true);
    }
    return AkPanel(
      pressedTone: true,
      minHeight: 64,
      radius: t.radiusPanel,
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.xs),
      child: Semantics(
        container: true,
        label: 'Set $number, ${describeSet(set)}${set.difficulty == null ? '' : ', ${set.difficulty!.label}'}',
        excludeSemantics: true,
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text('$number', style: t.numeric.copyWith(color: t.muted, fontSize: 20)),
            ),
            const SizedBox(width: Space.s),
            Flexible(
              child: Text(describeSet(set), style: t.numeric.copyWith(color: t.ink, fontSize: 26)),
            ),
            if (set.difficulty case final d?) ...[
              const SizedBox(width: Space.m),
              Ico(difficultyIcon(d), size: 24, color: t.ink),
            ],
            const Spacer(),
            DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: t.ink),
              child: SizedBox.square(
                dimension: 36,
                child: Center(child: Ico(AkIcon.check, size: 20, color: t.bg)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "+10": the XP a saved set earned. Fades in over 200 ms, then stays; at once with reduced motion.
class _XpTick extends StatelessWidget {
  const _XpTick({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: still ? Duration.zero : const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        builder: (context, v, child) => Opacity(opacity: v, child: child),
        child: Text('+$setXp', style: Type.label.copyWith(color: t.accentText)),
      ),
    );
  }
}
