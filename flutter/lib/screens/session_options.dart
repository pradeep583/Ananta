// Everything about one exercise in a workout: swap, skip, reorder, rest, weight step and plates.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../domain/exercises.dart';
import '../domain/log_rules.dart';
import '../domain/overload.dart';
import '../domain/session.dart';
import '../domain/training.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'parts.dart';

/// What the workout screen is asked to do after this page closes.
/// [warmUp] makes the next logged set a warm-up; [note] and [deleteLast] act on the latest set.
enum SessionChoice { skip, up, down, finish, warmUp, note, deleteLast }

class SessionOptions extends StatefulWidget {
  const SessionOptions({super.key, required this.data, required this.workout, required this.index});

  final AppData data;
  final Workout workout;
  final int index;

  @override
  State<SessionOptions> createState() => _SessionOptionsState();
}

class _SessionOptionsState extends State<SessionOptions> {
  late final Exercise _exercise = widget.workout.items[widget.index].exercise;
  late double _total =
      latestSet(widget.data.sets, _exercise)?.kg ?? (_exercise.startKg > 0 ? _exercise.startKg : bars.first);
  double _bar = bars.first;

  AppData get _data => widget.data;

  /// Other movements for the same main muscle that the kit and experience allow, not already planned.
  List<Exercise> get _others {
    final planned = {for (final i in widget.workout.items) i.exercise};
    return [
      for (final e in Exercise.values)
        if (!planned.contains(e) && _data.profile.allows(e) && e.main.intersection(_exercise.main).isNotEmpty) e,
    ];
  }

  Future<void> _swap(Exercise to) async {
    final item = widget.workout.items[widget.index];
    final now = _data.workout;
    if (now != null) await _data.saveWorkout(now.replace(widget.index, SessionItem(to, item.sets)));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: _data, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final t = Tokens.of(context);
    final item = widget.workout.items[widget.index];
    final muted = Type.body.copyWith(color: t.muted);
    final (plates, short) = platesFor(_total, _bar);
    void choose(SessionChoice c) => Navigator.of(context).pop(c);
    Widget chips<T>(List<T> values, bool Function(T) on, String Function(T) name, void Function(T) pick) => Wrap(
      spacing: Space.s,
      runSpacing: Space.s,
      children: [for (final v in values) Chip(label: name(v), selected: on(v), onTap: () => pick(v))],
    );

    final hasSets = setsOn(_data.allSets, _data.today, _exercise).isNotEmpty;
    return SubPage(
      title: _exercise.label,
      children: [
        LinkRow(title: 'Log next set as a warm-up', onTap: () => choose(SessionChoice.warmUp)),
        if (hasSets) LinkRow(title: 'Add a note to the last set', onTap: () => choose(SessionChoice.note)),
        if (hasSets) LinkRow(title: 'Delete the last set', onTap: () => choose(SessionChoice.deleteLast)),
        LinkRow(title: item.skipped ? 'Do it after all' : 'Skip for today', onTap: () => choose(SessionChoice.skip)),
        if (widget.index > 0) LinkRow(title: 'Move up', onTap: () => choose(SessionChoice.up)),
        if (widget.index < widget.workout.items.length - 1)
          LinkRow(title: 'Move down', onTap: () => choose(SessionChoice.down)),
        LinkRow(title: 'Finish workout', onTap: () => choose(SessionChoice.finish)),
        Section(
          title: 'Rest between sets',
          children: [
            chips<int>(
              const [60, 90, 120, 180],
              (s) => _data.restFor(_exercise) == s,
              (s) => '$s s',
              (s) => _data.setRestFor(_exercise, s),
            ),
          ],
        ),
        if (!_exercise.timed)
          Section(
            title: 'Weight step',
            children: [
              chips<double>(
                const [1.25, 2.5, 5],
                (s) => _data.stepFor(_exercise) == s,
                (s) => '${show(s)} kg',
                (s) => _data.setStepFor(_exercise, s),
              ),
            ],
          ),
        if (_exercise.gear == Gear.barbell)
          Section(
            title: 'Plate calculator',
            children: [
              chips<double>(bars, (b) => _bar == b, (b) => '${show(b)} kg bar', (b) => setState(() => _bar = b)),
              const SizedBox(height: Space.m),
              Row(
                children: [
                  OutlineAction(label: '-2.5', onTap: () => setState(() => _total = (_total - 2.5).clamp(_bar, 500))),
                  Expanded(
                    child: Text('${show(_total)} kg', textAlign: TextAlign.center, style: Type.title),
                  ),
                  OutlineAction(label: '+2.5', onTap: () => setState(() => _total = (_total + 2.5).clamp(_bar, 500))),
                ],
              ),
              const SizedBox(height: Space.m),
              Semantics(
                liveRegion: true,
                child: Text(
                  plates.isEmpty ? 'Just the bar.' : 'Each side: ${plates.map(show).join(' + ')} kg',
                  style: Type.body,
                ),
              ),
              if (short > 0) Text('${show(short)} kg a side cannot be made with these plates.', style: muted),
            ],
          ),
        Section(
          title: 'Swap for',
          children: [
            if (_others.isEmpty) Text('Nothing else for this muscle with your equipment.', style: muted),
            for (final e in _others) LinkRow(title: e.label, detail: e.gear.label, onTap: () => _swap(e)),
          ],
        ),
      ],
    );
  }
}
