// Every exercise, grouped by the muscle it mainly works, with two filters: the kit you have and how
// much energy you have. Nothing chosen means everything.
import 'package:flutter/widgets.dart';

import '../design/design.dart';
import '../domain/exercises.dart';
import '../domain/picker.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'parts.dart';
import 'you_screen.dart' show PanelRow;

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  /// Each exercise appears once, under the first group that holds one of its main muscles.
  static Group home(Exercise e) => Group.values.firstWhere((g) => e.main.any(g.muscles.contains));

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final Set<Gear> _gear = {};
  final Set<Level> _level = {};

  bool _shown(Exercise e) => (_gear.isEmpty || _gear.contains(e.gear)) && (_level.isEmpty || _level.contains(e.level));

  static void _flip<T>(Set<T> set, T value) => set.contains(value) ? set.remove(value) : set.add(value);

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final shown = Exercise.values.where(_shown).toList();
    return SubPage(
      title: 'All exercises',
      children: [
        Text('Kit', style: Type.caption.copyWith(color: t.muted)),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            for (final g in Gear.values)
              AkPill(label: g.label, selected: _gear.contains(g), onTap: () => setState(() => _flip(_gear, g))),
          ],
        ),
        const SizedBox(height: Space.m),
        Text('Energy', style: Type.caption.copyWith(color: t.muted)),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            for (final l in Level.values)
              AkPill(label: l.label, selected: _level.contains(l), onTap: () => setState(() => _flip(_level, l))),
          ],
        ),
        const SizedBox(height: Space.s),
        Semantics(
          liveRegion: true,
          child: Text('${shown.length} of ${Exercise.values.length} movements', style: Type.caption),
        ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.l),
            child: Text('Nothing matches. Turn one filter off.', style: Type.body),
          ),
        for (final group in Group.values)
          if (shown.any((e) => LibraryScreen.home(e) == group))
            Section(
              title: group.label,
              children: [
                for (final exercise in shown)
                  if (LibraryScreen.home(exercise) == group)
                    PanelRow(
                      title: exercise.label,
                      detail: '${exercise.gear.label} · ${exercise.level.label.toLowerCase()}',
                      onTap: () => Navigator.of(context).pushNamed('/exercise/${exercise.name}'),
                    ),
              ],
            ),
      ],
    );
  }
}
