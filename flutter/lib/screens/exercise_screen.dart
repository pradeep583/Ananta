import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../domain/days.dart';
import '../domain/exercises.dart';
import '../domain/game.dart';
import '../domain/training.dart';
import '../figure/form_figure.dart';
import '../haptics.dart';
import '../logger.dart';
import '../motion.dart';
import '../muscle_map.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'parts.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key, required this.data, required this.exercise});

  final AppData data;
  final Exercise exercise;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  Notice? _notice;

  /// Sets already drawn. One that is not here yet is new, and arrives gently.
  late final Set<int> _seen = {for (final s in _data.allSets) s.id};

  @override
  void initState() {
    super.initState();
    _seen.length; // Filled now, before any new set arrives.
  }

  AppData get _data => widget.data;

  Future<void> _add(NewSet set) async {
    final number = setsOn(_data.sets, _data.today, widget.exercise).length + 1;
    final id = await _data.addSet(widget.exercise, kg: set.kg, reps: set.reps, seconds: set.seconds);
    if (id == null || !mounted) return;
    setState(() {
      _notice = Notice('Set $number saved', () async {
        setState(() => _notice = null);
        final entry = _data.sets.where((s) => s.id == id).firstOrNull;
        await _data.deleteSet(entry ?? SetRecord(id: id, exercise: widget.exercise, day: _data.today, at: _data.now));
      });
    });
  }

  Future<void> _delete(SetRecord set, int number) async {
    Haptics.tick();
    await _data.deleteSet(set);
    if (!mounted) return;
    setState(() {
      _notice = Notice('Set $number deleted', () async {
        setState(() => _notice = null);
        await _data.restoreSet(set);
      });
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: _data, builder: (context, _) => _screen(context));

  Widget _screen(BuildContext context) {
    final t = Tokens.of(context);
    final exercise = widget.exercise;
    final media = MediaQuery.of(context);
    // With large text or a short screen the logger scrolls with the page instead of covering it.
    final pinned = media.textScaler.scale(16) <= 20 && media.size.height > 560;
    final today = setsOn(_data.sets, _data.today, exercise);
    final previous = lastTime(_data.sets, exercise, _data.today);
    final logger = _data.loaded
        ? Logger(exercise: exercise, last: latestSet(_data.sets, exercise), notice: _notice, onAdd: _add)
        : const SizedBox.shrink();

    final page = ListView(
      padding: const EdgeInsets.only(bottom: Space.xxl),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Space.s),
              const BackLink(),
              Semantics(header: true, child: Text(exercise.label, style: Type.title)),
              Text(
                '${exercise.equipment} · ${exercise.level.label.toLowerCase()}',
                style: Type.caption.copyWith(color: t.muted),
              ),
              if (_data.workout case final w? when w.items.any((i) => i.exercise == exercise))
                Text(
                  "In today's workout: ${w.title} · ${w.doneOf(w.items.firstWhere((i) => i.exercise == exercise), _data.sets)} of ${w.items.firstWhere((i) => i.exercise == exercise).sets} sets",
                  style: Type.caption.copyWith(color: t.accentLine),
                ),
              if (_data.showXp && _data.practised(exercise) > 0)
                Text('Practice level ${exerciseLevel(_data.practised(exercise))}', style: Type.caption),
              if (_data.problem case final problem?) ...[
                const SizedBox(height: Space.l),
                ProblemBanner(text: problem, onRetry: _data.retry),
              ],
              if (exercise.drawing)
                Hero(
                  tag: 'figure:${exercise.name}',
                  flightShuttleBuilder: (_, _, _, _, _) => DecoratedBox(
                    decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(20)),
                  ),
                  child: FormFigure(exercise: exercise, description: exercise.movement),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.xl),
                  child: Text(
                    'Drawing coming. ${exercise.movement.replaceFirst('Side view. ', '')}',
                    style: Type.body.copyWith(color: t.muted),
                  ),
                ),
              Section(
                title: 'How to do it',
                children: [
                  for (final (i, cue) in exercise.cues.indexed)
                    Line(
                      padding: const EdgeInsets.symmetric(vertical: Space.m),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: MediaQuery.textScalerOf(context).scale(32),
                            child: Text('${i + 1}', style: Type.numeric),
                          ),
                          Expanded(child: Text(cue, style: Type.body)),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: Space.s),
                    child: Text('General guidance.', style: Type.caption.copyWith(color: t.muted)),
                  ),
                ],
              ),
              Section(
                title: 'Muscles worked',
                children: [MuscleMap(main: exercise.main, helping: exercise.helping)],
              ),
              Section(
                title: "Today's sets",
                children: [
                  if (!_data.loaded && _data.problem == null) const LoadingLine(),
                  if (previous != null)
                    Text(
                      'Last time, ${dayName(previous.day, _data.now)}: ${describeSet(previous)}',
                      style: Type.body.copyWith(color: t.muted),
                    ),
                  if (_data.loaded && today.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: Space.m),
                      child: Text(
                        exercise.timed
                            ? 'No holds yet today. Set the seconds, then add your first.'
                            : 'No sets yet today. Set the weight and reps, then add your first.',
                        style: Type.body,
                      ),
                    ),
                  for (final (i, set) in today.indexed)
                    Appear(
                      key: ValueKey(set.id),
                      play: _seen.add(set.id),
                      child: Line(
                        child: Row(
                          children: [
                            Expanded(
                              child: Text('Set ${i + 1}', style: Type.body.copyWith(color: t.muted)),
                            ),
                            Expanded(flex: 2, child: Text(describeSet(set), style: Type.numeric)),
                            Tap(
                              label: 'Delete set ${i + 1}, ${describeSet(set)}',
                              onTap: () => _delete(set, i + 1),
                              child: Text('Delete', style: Type.label.copyWith(color: t.muted)),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (!pinned)
          Padding(
            padding: const EdgeInsets.only(top: Space.xl),
            child: logger,
          ),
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
                page: page,
                below: [
                  if (pinned)
                    DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: t.divider)),
                      ),
                      child: logger,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
