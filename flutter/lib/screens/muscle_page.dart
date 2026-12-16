// One muscle group: its level, a short guide, the exercises that train it and a growth line.
import 'package:flutter/widgets.dart';

import '../content/muscle_guides.dart';
import '../data/app_data.dart';
import '../design/design.dart';
import '../domain/exercises.dart';
import '../domain/library.dart';
import '../domain/muscle_groups.dart';
import '../domain/muscle_stats.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'parts.dart';

class MusclePage extends StatelessWidget {
  const MusclePage({super.key, required this.data, required this.group});

  final AppData data;
  final MuscleGroup7 group;

  static AkIcon levelIcon(Level l) => switch (l) {
    Level.easy => AkIcon.levelEasy,
    Level.medium => AkIcon.levelMedium,
    Level.hard => AkIcon.levelHard,
  };

  /// "+5 kg in 4 weeks", or null when there is no rise (a fall is never shown).
  static String? growthLine(({double before, double after})? change) {
    if (change == null) return null;
    final diff = change.after - change.before;
    if (diff <= 0) return null;
    final text = diff % 1 == 0 ? diff.toStringAsFixed(0) : diff.toStringAsFixed(1);
    return '+$text kg in 4 weeks';
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: data,
    builder: (context, _) {
      final t = Ak.tokens(context);
      final guide = guideFor(group);
      final level = data.muscleLevels[group]!;
      final growth = growthLine(beforeAfter(data.sets, group, const Duration(days: 28), now: data.now));
      final exercises = exercisesFor({group}, gear: data.profile.gear);
      final change = beforeAfter(data.sets, group, const Duration(days: 28), now: data.now);
      final rise = growth == null ? 0.0 : change!.after - change.before;
      return SubPage(
        title: group.label,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Ico(AkIcon.values.asNameMap()[group.name]!, size: 64, color: t.ink),
              const SizedBox(width: Space.l),
              if (data.showXp)
                Expanded(
                  child: AkStat(big: '${level.level}', caption: 'Level'),
                ),
            ],
          ),
          if (data.showXp) ...[
            const SizedBox(height: Space.m),
            AkBar(
              value: (level.setsIntoLevel / level.setsForNext).clamp(0.0, 1.0),
              count: '${level.setsIntoLevel.floor()} of ${level.setsForNext} sets to level ${level.level + 1}',
            ),
          ],
          if (growth != null) ...[
            const SizedBox(height: Space.m),
            Semantics(
              container: true,
              label: growth,
              excludeSemantics: true,
              child: Wrap(
                spacing: Space.s,
                runSpacing: Space.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DeltaChip(kg: rise),
                  Text('in 4 weeks', style: Type.caption.copyWith(color: t.muted)),
                ],
              ),
            ),
          ],
          if (guide != null) ...[
            const SizedBox(height: Space.m),
            AkPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Block(title: 'How to train it', text: guide.howToTrain, first: true),
                  _Block(title: 'Common mistake', text: guide.mistake),
                  _Block(title: 'You should feel it in', text: guide.feelIt),
                ],
              ),
            ),
          ],
          Section(
            title: 'Exercises',
            children: [
              if (exercises.isEmpty) Text('Nothing fits your kit. Change it in Setup.', style: Type.body),
              if (exercises.isNotEmpty)
                AkPanel(
                  padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [for (final e in exercises) _ExerciseRow(exercise: e)],
                  ),
                ),
            ],
          ),
        ],
      );
    },
  );
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.text, this.first = false});

  final String title, text;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return Padding(
      padding: EdgeInsets.only(top: first ? 0 : Space.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: Type.caption.copyWith(color: t.muted)),
          ),
          Text(text, style: Type.body.copyWith(color: t.ink)),
        ],
      ),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final kit = AkIcon.values.asNameMap()[exercise.gear.name]!;
    return AkPress(
      onTap: () => Navigator.of(context).pushNamed('/exercise/${exercise.name}'),
      label: '${exercise.label}, ${exercise.gear.label}, ${exercise.level.label.toLowerCase()}',
      minHeight: Sizes.primary,
      radius: t.radiusPanel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Sizes.primary),
        child: Row(
          children: [
            Ico(kit, size: 28, color: t.ink),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exercise.label, style: Type.heading),
                  Text(
                    '${exercise.gear.label} · ${exercise.level.label}',
                    style: Type.caption.copyWith(color: t.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.s),
            Ico(AkIcon.goForward, size: 20, color: t.muted),
          ],
        ),
      ),
    );
  }
}
