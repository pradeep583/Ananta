import 'package:flutter/widgets.dart';

import 'figure/form_figure.dart';
import 'figure/scene.dart';
import 'log_rules.dart';
import 'logger.dart';
import 'measure/measure_screen.dart';
import 'muscle_map.dart';
import 'tokens.dart';
import 'widgets.dart';

class ExerciseInfo {
  const ExerciseInfo(this.name, this.equipment, this.movement, this.cues, this.main, this.helping);
  final String name, equipment, movement;
  final List<String> cues;
  final Set<Muscle> main, helping;
}

// Cues have not been reviewed by a coach yet; the screen says so.
const exercises = {
  Exercise.squat: ExerciseInfo(
    'Squat',
    'Barbell and rack',
    'Side view. With a bar across the upper back, the lifter sits down until the hips are just below the knees, then stands up.',
    [
      'Feet about shoulder width, whole foot on the floor.',
      'Sit down between your hips, knees following your toes.',
      'Stand up with hips and chest rising together.',
    ],
    {Muscle.quadriceps, Muscle.glutes},
    {Muscle.innerThighs, Muscle.hamstrings, Muscle.lowerBack},
  ),
  Exercise.bench: ExerciseInfo(
    'Bench press',
    'Barbell, bench and rack',
    'Side view. Lying on a bench, the lifter lowers the bar to the middle of the chest, then presses it back up.',
    [
      'Feet planted, shoulder blades pulled back and down.',
      'Lower the bar to mid-chest, forearms upright.',
      'Press up until your arms are straight. Use safety bars or a spotter.',
    ],
    {Muscle.chest},
    {Muscle.frontShoulders, Muscle.triceps},
  ),
};

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key});

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  Exercise _exercise = Exercise.squat;
  final Map<Exercise, List<SetEntry>> _sets = {Exercise.squat: [], Exercise.bench: []};
  Notice? _notice;
  int _nextId = 0;

  List<SetEntry> get _today => _sets[_exercise]!;

  void _add(double kg, int reps) {
    final entry = SetEntry(_nextId++, kg, reps);
    final list = _today;
    setState(() {
      list.add(entry);
      _notice = Notice(
        'Set ${list.length} added',
        () => setState(() {
          list.remove(entry);
          _notice = null;
        }),
      );
    });
  }

  void _delete(int index) {
    final list = _today;
    final entry = list[index];
    setState(() {
      list.removeAt(index);
      _notice = Notice(
        'Set ${index + 1} deleted',
        () => setState(() {
          list.insert(index, entry);
          _notice = null;
        }),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final info = exercises[_exercise]!;
    final media = MediaQuery.of(context);
    // With large text or a short screen the logger scrolls with the page instead of covering it.
    final pinned = media.textScaler.scale(16) <= 20 && media.size.height - media.viewInsets.bottom > 560;
    final logger = Logger(
      key: ValueKey(_exercise),
      weight: _today.lastOrNull?.kg ?? 20, // 20 kg is an empty bar.
      reps: _today.lastOrNull?.reps ?? 8,
      notice: _notice,
      onAdd: _add,
    );

    final page = ListView(
      padding: const EdgeInsets.only(bottom: Space.xxl),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Space.s),
              Choices<Exercise>(
                values: Exercise.values,
                current: _exercise,
                nameOf: (e) => exercises[e]!.name,
                onChoose: (e) => setState(() {
                  _exercise = e;
                  _notice = null;
                }),
              ),
              const SizedBox(height: Space.s),
              Text(info.equipment, style: Type.caption.copyWith(color: t.muted)),
              FormFigure(key: ValueKey(_exercise), exercise: _exercise, description: info.movement),
              Section(
                title: 'How to do it',
                children: [
                  for (final (i, cue) in info.cues.indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: Space.m),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: t.divider)),
                      ),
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
                    child: Text(
                      'These cues have not been checked by a coach yet.',
                      style: Type.caption.copyWith(color: t.muted),
                    ),
                  ),
                ],
              ),
              Section(
                title: 'Muscles worked',
                children: [MuscleMap(main: info.main, helping: info.helping)],
              ),
              Section(
                title: "Today's sets",
                children: [
                  if (_today.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: Space.m),
                      child: Text('No sets yet today. Set the weight and reps, then add your first.', style: Type.body),
                    ),
                  for (final (i, set) in _today.indexed)
                    Container(
                      constraints: const BoxConstraints(minHeight: Sizes.primary),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: t.divider)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text('Set ${i + 1}', style: Type.body.copyWith(color: t.muted)),
                          ),
                          Expanded(flex: 2, child: Text('${show(set.kg)} kg × ${set.reps}', style: Type.numeric)),
                          Tap(
                            label: 'Delete set ${i + 1}, ${show(set.kg)} kilograms, ${set.reps} reps',
                            onTap: () => _delete(i),
                            child: Text('Delete', style: Type.label.copyWith(color: t.muted)),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: Space.s),
                    child: Text(
                      'Test build: sets are not saved when the app closes.',
                      style: Type.caption.copyWith(color: t.muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.xl),
              Center(
                child: OutlineAction(
                  label: 'Spike: measure this phone',
                  onTap: () =>
                      Navigator.of(context)
                          .push(PageRouteBuilder<void>(pageBuilder: (_, _, _) => const MeasureScreen())),
                ),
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
              child: Column(
                children: [
                  Expanded(child: page),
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
