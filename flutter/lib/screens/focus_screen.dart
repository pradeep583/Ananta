// "What are you training?": up to three muscle groups, search, and the exercises that fit.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../domain/exercises.dart';
import '../domain/picker.dart';
import '../domain/profile.dart';
import '../domain/today.dart';
import '../glass.dart';
import '../design/design.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'parts.dart';
import 'you_screen.dart' show PanelRow;

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key, required this.data});

  final AppData data;

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  final Set<Group> _picked = {};
  Set<Exercise> _ticked = {};
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  /// Ignore the equipment filter, when the user asks to see everything.
  bool _all = false;
  bool _touched = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _prefillFromPlan();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _prefillFromPlan() {
    if (_touched || widget.data.focus.isEmpty) return;
    final plan = widget.data.plan;
    if (plan == null || plan.items.isEmpty) return;
    _ticked = {for (final item in plan.items) item.exercise};
    for (final item in plan.items) {
      for (final g in Group.values) {
        if (item.exercise.main.any(g.muscles.contains) && _picked.length < maxGroups) {
          _picked.add(g);
        }
      }
    }
    if (_ticked.any((e) => !widget.data.profile.gear.contains(e.gear))) {
      _all = true;
    }
  }

  List<Exercise> _baseList() {
    final profile = _all ? const Profile() : widget.data.profile;
    final query = _search.text.trim().toLowerCase();
    final lighter = widget.data.energy == Energy.low;

    final List<Exercise> source;
    if (_picked.isNotEmpty) {
      source = ranked(_picked, profile, lastDone: lastDone(widget.data.sets));
    } else if (query.isNotEmpty) {
      source = [
        for (final e in Exercise.values)
          if (profile.gear.contains(e.gear)) e,
      ];
    } else {
      return const [];
    }

    return [
      for (final e in source)
        if ((!lighter || e.level != Level.hard || _ticked.contains(e)) &&
            (query.isEmpty || e.label.toLowerCase().contains(query)))
          e,
    ];
  }

  String _groupLabel(Exercise exercise) {
    if (_picked.isNotEmpty && fit(exercise, _picked) > 0) {
      return groupOf(exercise, _picked).label;
    }
    for (final g in Group.values) {
      if (exercise.main.any(g.muscles.contains)) return g.label;
    }
    return exercise.main.isEmpty ? '' : exercise.main.first.label;
  }

  void _toggle(Group group) {
    setState(() {
      _touched = true;
      _message = null;
      if (_picked.remove(group)) {
      } else if (_picked.length == maxGroups) {
        _message = 'Up to $maxGroups. Remove one first.';
        return;
      } else {
        _picked.add(group);
      }
      final profile = _all ? const Profile() : widget.data.profile;
      _ticked = preselected(
        ranked(_picked, profile, lastDone: lastDone(widget.data.sets)),
        _picked,
        widget.data.profile,
      ).toSet();
    });
  }

  void _clear() {
    setState(() {
      _touched = true;
      _picked.clear();
      _ticked.clear();
      _message = null;
    });
  }

  /// In the order shown, not the order ticked.
  List<Exercise> get _chosen {
    final list = _baseList();
    final ordered = [
      for (final e in list)
        if (_ticked.contains(e)) e,
    ];
    for (final e in _ticked) {
      if (!ordered.contains(e)) ordered.add(e);
    }
    return ordered;
  }

  Future<void> _use() async {
    await widget.data.setFocus(_chosen);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _save() async {
    final chosen = _chosen;
    final groups = _picked.isNotEmpty
        ? [
            for (final g in Group.values)
              if (_picked.contains(g)) g.label,
          ]
        : [
            for (final g in Group.values)
              if (chosen.any((e) => e.main.any(g.muscles.contains))) g.label,
          ].take(maxGroups).toList();
    final name = groups.isEmpty ? 'Custom day' : groups.join(' + ');
    await widget.data.saveDay(name, chosen);
    if (mounted && widget.data.problem == null) setState(() => _message = 'Saved to My days: $name');
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: widget.data, builder: (context, _) => _buildPage(context));

  Widget _buildPage(BuildContext context) {
    final t = Tokens.of(context);
    final list = _baseList();
    final count = _chosen.length;
    final query = _search.text.trim();
    final lighter = widget.data.energy == Energy.low;

    return SubPage(
      title: 'What are you training?',
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.data.problem case final problem?) ProblemBanner(text: problem, onRetry: widget.data.retry),
          if (_message case final message?)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.only(bottom: Space.s),
                child: Text(message, style: Type.body),
              ),
            ),
          AkButton(
            label: switch (count) {
              0 => 'Pick exercises',
              1 => 'Use 1 exercise',
              _ => 'Use $count exercises',
            },
            onPressed: count == 0 ? null : _use,
          ),
          if (count > 0) ...[
            const SizedBox(height: Space.s),
            AkButton(primary: false, label: 'Save as my day', onPressed: _save),
          ],
        ],
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Pick up to $maxGroups.', style: Type.body.copyWith(color: t.muted)),
            ),
            if (_picked.isNotEmpty)
              Tap(
                label: 'Clear',
                onTap: _clear,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.s),
                  child: Text('Clear', style: Type.label.copyWith(color: t.ink)),
                ),
              ),
          ],
        ),
        const SizedBox(height: Space.s),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            for (final group in Group.values)
              AkPill(label: group.label, selected: _picked.contains(group), onTap: () => _toggle(group)),
          ],
        ),
        const SizedBox(height: Space.l),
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
                Tap(
                  label: 'Clear search',
                  onTap: () => _search.clear(),
                  child: Ico(AkIcon.close, size: 20, color: t.muted),
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.s),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AkPill(label: 'My equipment', selected: !_all, onTap: () => setState(() => _all = false)),
            AkPill(label: 'All equipment', selected: _all, onTap: () => setState(() => _all = true)),
            AkPill(
              label: 'Lighter today',
              selected: lighter,
              onTap: () => widget.data.setEnergy(lighter ? null : Energy.low),
            ),
          ],
        ),
        if (lighter) ...[
          const SizedBox(height: Space.s),
          Text('Skipping hard movements and trimming 1 set.', style: Type.caption.copyWith(color: t.muted)),
        ],
        const SizedBox(height: Space.l),
        if (_picked.isEmpty && query.isEmpty)
          Text('Pick a muscle group to see exercises.', style: Type.body.copyWith(color: t.muted))
        else if (list.isEmpty)
          Text(
            _all ? 'No matching exercises.' : 'Nothing matches with your equipment. Switch to All equipment above.',
            style: Type.body.copyWith(color: t.muted),
          ),
        for (final exercise in list)
          PanelRow(
            title: exercise.label,
            detail: [_groupLabel(exercise), exercise.gear.label, if (exercise.level == Level.hard) 'hard'].join(' · '),
            end: _ticked.contains(exercise) ? tickMark : '+',
            selected: _ticked.contains(exercise),
            onTap: () => setState(() {
              _touched = true;
              if (!_ticked.remove(exercise)) _ticked.add(exercise);
            }),
          ),
      ],
    );
  }
}
