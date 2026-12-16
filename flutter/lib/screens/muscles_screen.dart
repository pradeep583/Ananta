// Muscles tab: one big body panel (the hero), then one panel of seven rows (the accessible way to
// the same pages). Tone only: no outlines, no shadow.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/body_map.dart';
import '../design/design.dart';
import '../domain/muscle_groups.dart';
import '../tokens.dart';
import '../widgets.dart';

class MusclesScreen extends StatelessWidget {
  const MusclesScreen({super.key, required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final levels = data.muscleLevels;
    final show = data.showXp;
    void open(MuscleGroup7 g) => Navigator.of(context).pushNamed('/muscle/${g.name}');
    final empty = data.sets.isEmpty;
    final steps = {
      for (final g in MuscleGroup7.values) g: fillStep(level: levels[g]!.level, hasSets: groupHasSets(data.sets, g)),
    };
    return TabPage(
      title: 'Muscles',
      children: [
        Text('Tap a muscle to open it', style: Type.body.copyWith(color: t.muted)),
        const SizedBox(height: Space.m),
        if (!data.loaded)
          const Column(
            children: [
              Center(child: AkLoader()),
              SizedBox(height: Space.m),
              Skeleton(height: 280),
              SizedBox(height: Space.m),
              Skeleton(height: Sizes.primary),
              SizedBox(height: Space.s),
              Skeleton(height: Sizes.primary),
            ],
          )
        else ...[
          AkPanel(
            padding: const EdgeInsets.symmetric(vertical: Space.l),
            child: Center(
              child: BodyMap(
                steps: steps,
                flat: !show,
                legend: show,
                levels: show ? {for (final g in MuscleGroup7.values) g: levels[g]!.level} : null,
                onTap: open,
              ),
            ),
          ),
          if (empty && show) ...[
            const SizedBox(height: Space.s),
            Text('Your first sets fill the map.', style: Type.body.copyWith(color: t.muted)),
          ],
          const SizedBox(height: Space.m),
          AkPanel(
            padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final g in MuscleGroup7.values)
                  if (show)
                    MuscleCard(
                      icon: AkIcon.values.asNameMap()[g.name]!,
                      name: g.label,
                      level: levels[g]!.level,
                      // No bar at all when nothing is in progress (never an empty track).
                      progress: groupHasSets(data.sets, g) && levels[g]!.setsIntoLevel > 0
                          ? (levels[g]!.setsIntoLevel / levels[g]!.setsForNext).clamp(0.0, 1.0)
                          : null,
                      onTap: () => open(g),
                    )
                  else
                    AkPress(
                      onTap: () => open(g),
                      label: g.label,
                      minHeight: Sizes.primary,
                      radius: t.radiusPanel,
                      child: Row(
                        children: [
                          Ico(AkIcon.values.asNameMap()[g.name]!, size: 32, color: t.ink),
                          const SizedBox(width: Space.m),
                          Expanded(
                            child: Text(g.label, style: Type.heading.copyWith(color: t.ink)),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
