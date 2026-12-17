// Choose a split, copy it to My days, or rename, reorder, add, and remove saved days.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../domain/exercises.dart';
import '../domain/picker.dart';
import '../domain/profile.dart';
import '../domain/routines.dart';
import '../domain/today.dart';
import '../glass.dart';
import '../design/design.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'parts.dart';
import 'you_screen.dart' show PanelRow;

class RoutineScreen extends StatefulWidget {
  const RoutineScreen({super.key, required this.data});

  final AppData data;

  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
  /// The day just removed, for Undo.
  SavedDay? _removed;

  /// Previous split and saved-day ids before a one-tap copy, for Undo.
  (TrainingSplit, Set<int>)? _cloned;
  String? _clonedLabel;

  /// The SavedDay currently being renamed inline.
  int? _editingDayId;
  final TextEditingController _renameController = TextEditingController();
  final FocusNode _renameFocus = FocusNode();

  AppData get data => widget.data;

  @override
  void dispose() {
    _renameController.dispose();
    _renameFocus.dispose();
    super.dispose();
  }

  Future<void> _remove(SavedDay day) async {
    setState(() {
      _cloned = null;
      _clonedLabel = null;
      _removed = day;
      if (_editingDayId == day.id) _editingDayId = null;
    });
    await data.deleteDay(day.id);
  }

  Future<void> _undoRemove() async {
    final day = _removed;
    if (day == null) return;
    setState(() => _removed = null);
    await data.restoreDay(day);
  }

  Future<void> _copySplit(TrainingSplit split) async {
    final beforeIds = {for (final d in data.savedDays) d.id};
    await data.cloneSplit(split);
    if (!mounted || data.problem != null) return;
    setState(() {
      _removed = null;
      _cloned = (split, beforeIds);
      _clonedLabel = split.label;
    });
  }

  Future<void> _undoClone() async {
    final cloned = _cloned;
    if (cloned == null) return;
    final (previousSplit, beforeIds) = cloned;
    setState(() {
      _cloned = null;
      _clonedLabel = null;
    });
    final addedIds = [
      for (final d in data.savedDays)
        if (!beforeIds.contains(d.id)) d.id,
    ];
    for (final id in addedIds) {
      await data.deleteDay(id);
    }
    await data.setSplit(previousSplit);
  }

  void _startRename(SavedDay day) {
    setState(() {
      _editingDayId = day.id;
      _renameController.text = day.name;
    });
    _renameFocus.requestFocus();
  }

  Future<void> _saveRename(SavedDay day) async {
    final next = _renameController.text.trim();
    setState(() => _editingDayId = null);
    if (next.isEmpty || next == day.name) return;
    await data.renameDay(day.id, next);
  }

  void _cancelRename() {
    setState(() => _editingDayId = null);
  }

  Future<T?> _pushModalSheet<T>(Widget sheet) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Navigator.of(context).push<T>(
      PageRouteBuilder<T>(
        opaque: false,
        barrierDismissible: true,
        barrierLabel: 'Close',
        barrierColor: const Color(0x66000000),
        transitionDuration: still ? micro : standard,
        reverseTransitionDuration: still ? micro : const Duration(milliseconds: 220),
        pageBuilder: (context, _, _) => sheet,
        transitionsBuilder: (context, animation, _, child) {
          final eased = CurvedAnimation(parent: animation, curve: spring, reverseCurve: Curves.easeIn);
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

  Future<void> _openPicker(SavedDay day) => _pushModalSheet<void>(_ExercisePickerSheet(data: data, dayId: day.id));

  Future<void> _openAddDay(int nextNumber) async {
    final added = await _pushModalSheet<bool>(_NewDaySheet(data: data, nextNumber: nextNumber));
    if (added == true && mounted) {
      setState(() {
        _removed = null;
        _cloned = null;
        _clonedLabel = null;
      });
    }
  }

  Widget? _footer() {
    if (_removed case final removed?) {
      return UndoBar(text: 'Removed ${removed.name}.', onUndo: _undoRemove);
    }
    if (_clonedLabel case final label?) {
      return UndoBar(text: 'Copied $label to My days.', onUndo: _undoClone);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: data, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final t = Tokens.of(context);
    final split = data.split;
    final days = daysOf(split, data.profile, custom: data.savedDays);
    final suited = TrainingSplit.forDays(data.weeklyGoal);

    return SubPage(
      title: 'Routine',
      // Held at the bottom, so it is in reach wherever the list has moved to.
      footer: _footer(),
      children: [
        if (data.problem case final problem?) ProblemBanner(text: problem, onRetry: data.retry),
        Text(
          'For ${data.weeklyGoal} ${data.weeklyGoal == 1 ? 'day' : 'days'} a week, ${suited.label.toLowerCase()} fits well.',
          style: Type.body.copyWith(color: t.muted),
        ),
        const SizedBox(height: Space.m),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            for (final s in TrainingSplit.values)
              AkPill(label: s.label, selected: s == split, onTap: () => data.setSplit(s)),
          ],
        ),
        if (split == TrainingSplit.custom && days.isEmpty) ...[
          const SizedBox(height: Space.xl),
          AkPanel(
            padding: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(Space.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('No saved days yet', style: Type.heading),
                  const SizedBox(height: Space.s),
                  Text(
                    'Copy a built-in split to customize it, or pick muscles to build your own day.',
                    style: Type.body.copyWith(color: t.muted),
                  ),
                  const SizedBox(height: Space.l),
                  Wrap(
                    spacing: Space.s,
                    runSpacing: Space.s,
                    children: [
                      AkButton(primary: false, icon: AkIcon.add, label: 'Add a day', onPressed: () => _openAddDay(1)),
                      AkButton(primary: false, label: 'Copy a split', onPressed: () => data.setSplit(suited)),
                      AkButton(
                        primary: false,
                        label: 'Pick muscles',
                        onPressed: () => Navigator.of(context).pushNamed('/focus'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        if (split != TrainingSplit.custom && days.isNotEmpty) ...[
          const SizedBox(height: Space.l),
          Align(
            alignment: Alignment.centerLeft,
            child: AkButton(primary: false, label: 'Copy to My days', onPressed: () => _copySplit(split)),
          ),
        ],
        for (final day in days) ...[
          const SizedBox(height: Space.l),
          if (day is SavedDay) _savedDayCard(t, day) else _builtInDayCard(day),
        ],
        if (split == TrainingSplit.custom && days.isNotEmpty) ...[
          const SizedBox(height: Space.l),
          Wrap(
            spacing: Space.s,
            runSpacing: Space.s,
            children: [
              AkButton(
                primary: false,
                icon: AkIcon.add,
                label: 'Add a day',
                onPressed: () => _openAddDay(days.length + 1),
              ),
              AkButton(
                primary: false,
                label: 'Pick muscles',
                onPressed: () => Navigator.of(context).pushNamed('/focus'),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _builtInDayCard(Day day) => AkPanel(
    padding: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(Space.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(day.name, style: Type.heading)),
          const SizedBox(height: Space.s),
          for (final e in day.exercises)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Sizes.primary),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(e.label, style: Type.body),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _savedDayCard(Tokens t, SavedDay day) {
    final editing = _editingDayId == day.id;
    return AkPanel(
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (editing)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(minHeight: Sizes.target),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: Space.m),
                      decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(Radii.medium)),
                      child: Semantics(
                        label: 'Day name',
                        child: EditableText(
                          controller: _renameController,
                          focusNode: _renameFocus,
                          maxLines: 1,
                          style: Type.heading.copyWith(color: t.ink),
                          cursorColor: t.ink,
                          backgroundCursorColor: t.muted,
                          selectionColor: t.pressed,
                          onSubmitted: (_) => _saveRename(day),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: Space.s),
                  Tap(
                    label: 'Save day name',
                    background: t.pressed,
                    onTap: () => _saveRename(day),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.m),
                      child: Text('Save', style: Type.label.copyWith(color: t.ink)),
                    ),
                  ),
                  const SizedBox(width: Space.xs),
                  Tap(
                    label: 'Cancel rename',
                    onTap: _cancelRename,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.s),
                      child: Text('Cancel', style: Type.label.copyWith(color: t.muted)),
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: Tap(
                      label: 'Rename ${day.name}',
                      onTap: () => _startRename(day),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: Space.xs),
                          child: Semantics(header: true, child: Text(day.name, style: Type.heading)),
                        ),
                      ),
                    ),
                  ),
                  Tap(
                    label: 'Rename ${day.name}',
                    onTap: () => _startRename(day),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.s),
                      child: Text('Rename', style: Type.label.copyWith(color: t.muted)),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: Space.s),
            if (day.exercises.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.s),
                child: Text('No exercises yet. Add one below.', style: Type.body.copyWith(color: t.muted)),
              ),
            for (final (i, e) in day.exercises.indexed)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Sizes.primary),
                child: Row(
                  children: [
                    Expanded(child: Text(e.label, style: Type.body)),
                    Tap(
                      label: 'Move ${e.label} up',
                      onTap: i == 0 ? null : () => data.reorderDayExercises(day.id, i, i - 1),
                      child: RotatedBox(
                        quarterTurns: 1,
                        child: Ico(AkIcon.goBack, size: 20, color: i == 0 ? t.divider : t.ink),
                      ),
                    ),
                    Tap(
                      label: 'Move ${e.label} down',
                      onTap: i == day.exercises.length - 1 ? null : () => data.reorderDayExercises(day.id, i, i + 1),
                      child: RotatedBox(
                        quarterTurns: 1,
                        child: Ico(
                          AkIcon.goForward,
                          size: 20,
                          color: i == day.exercises.length - 1 ? t.divider : t.ink,
                        ),
                      ),
                    ),
                    Tap(
                      label: 'Remove ${e.label}',
                      onTap: () => data.removeExerciseFromDay(day.id, e),
                      child: Ico(AkIcon.close, size: 20, color: t.muted),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: Space.m),
            Row(
              children: [
                AkButton(primary: false, label: 'Add exercise', icon: AkIcon.add, onPressed: () => _openPicker(day)),
              ],
            ),
            const SizedBox(height: Space.l),
            Center(
              child: AkButton(primary: false, label: 'Remove ${day.name}', onPressed: () => _remove(day)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inline bottom sheet for adding exercises to a [SavedDay] with search, equipment, and energy filters.
class _ExercisePickerSheet extends StatefulWidget {
  const _ExercisePickerSheet({required this.data, required this.dayId});

  final AppData data;
  final int dayId;

  @override
  State<_ExercisePickerSheet> createState() => _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends State<_ExercisePickerSheet> {
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _allGear = false;
  late bool _lighter = widget.data.energy == Energy.low;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  String _groupLabel(Exercise e) {
    for (final g in Group.values) {
      if (e.main.any(g.muscles.contains)) return g.label;
    }
    return e.main.isEmpty ? '' : e.main.first.label;
  }

  List<Exercise> _filtered() {
    final profile = _allGear ? const Profile() : widget.data.profile;
    final query = _search.text.trim().toLowerCase();
    return [
      for (final e in Exercise.values)
        if (profile.gear.contains(e.gear) &&
            (!_lighter || e.level != Level.hard) &&
            (query.isEmpty || e.label.toLowerCase().contains(query)))
          e,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return ListenableBuilder(
      listenable: widget.data,
      builder: (context, _) {
        final day = widget.data.savedDays.where((d) => d.id == widget.dayId).firstOrNull;
        final current = day?.exercises ?? const <Exercise>[];
        final list = _filtered();
        return Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: 'Add exercise',
          child: SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 480, maxHeight: MediaQuery.sizeOf(context).height * 0.85),
                child: Padding(
                  padding: const EdgeInsets.all(Space.s),
                  child: AkPanel(
                    padding: EdgeInsets.zero,
                    radius: 28,
                    child: Padding(
                      padding: const EdgeInsets.all(Space.l),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    day == null ? 'Add exercise' : 'Add to ${day.name}',
                                    style: Type.heading.copyWith(color: t.ink),
                                  ),
                                ),
                              ),
                              Tap(
                                label: 'Done',
                                onTap: () => Navigator.of(context).pop(),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: Space.s),
                                  child: Text('Done', style: Type.label.copyWith(color: t.ink)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: Space.m),
                          Container(
                            constraints: const BoxConstraints(minHeight: Sizes.target),
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: Space.m),
                            decoration: BoxDecoration(
                              color: t.pressed,
                              borderRadius: BorderRadius.circular(Radii.medium),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Stack(
                                    alignment: Alignment.centerLeft,
                                    children: [
                                      if (_search.text.isEmpty)
                                        Text('Search exercises', style: Type.body.copyWith(color: t.muted)),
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
                            children: [
                              for (final all in const [false, true])
                                AkPill(
                                  label: all ? 'All equipment' : 'My equipment',
                                  selected: _allGear == all,
                                  onTap: () => setState(() => _allGear = all),
                                ),
                            ],
                          ),
                          const SizedBox(height: Space.s),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: AkPill(
                              label: 'Lighter today',
                              selected: _lighter,
                              onTap: () => setState(() => _lighter = !_lighter),
                            ),
                          ),
                          const SizedBox(height: Space.s),
                          Expanded(
                            child: list.isEmpty
                                ? Center(
                                    child: Text('No matching exercises.', style: Type.body.copyWith(color: t.muted)),
                                  )
                                : ListView.builder(
                                    itemCount: list.length,
                                    itemBuilder: (context, index) {
                                      final e = list[index];
                                      final added = current.contains(e);
                                      return PanelRow(
                                        title: e.label,
                                        detail: [
                                          _groupLabel(e),
                                          e.gear.label,
                                          if (e.level == Level.hard) 'hard',
                                        ].join(' · '),
                                        end: added ? tickMark : '+',
                                        selected: added,
                                        onTap: () {
                                          if (added) {
                                            widget.data.removeExerciseFromDay(widget.dayId, e);
                                          } else {
                                            widget.data.addExerciseToDay(widget.dayId, e);
                                          }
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
        );
      },
    );
  }
}

/// Lightweight bottom sheet for creating a new empty day in My days.
class _NewDaySheet extends StatefulWidget {
  const _NewDaySheet({required this.data, required this.nextNumber});

  final AppData data;
  final int nextNumber;

  @override
  State<_NewDaySheet> createState() => _NewDaySheetState();
}

class _NewDaySheetState extends State<_NewDaySheet> {
  final TextEditingController _name = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final raw = _name.text.trim();
    final name = raw.isEmpty ? 'Day ${widget.nextNumber}' : raw;
    await widget.data.saveDay(name, const []);
    if (!mounted) return;
    if (widget.data.problem != null) {
      setState(() => _saving = false);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: 'New day',
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.all(Space.s),
                child: AkPanel(
                  padding: EdgeInsets.zero,
                  radius: 28,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(Space.l),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: Text('New day', style: Type.heading.copyWith(color: t.ink)),
                              ),
                            ),
                            AkTextAction('Close', onTap: () => Navigator.of(context).pop()),
                          ],
                        ),
                        const SizedBox(height: Space.m),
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
                                    if (_name.text.isEmpty)
                                      Text('e.g. Back + Triceps', style: Type.body.copyWith(color: t.muted)),
                                    Semantics(
                                      label: 'Day name',
                                      child: EditableText(
                                        controller: _name,
                                        focusNode: _focus,
                                        autofocus: true,
                                        maxLines: 1,
                                        style: Type.body.copyWith(color: t.ink),
                                        cursorColor: t.ink,
                                        backgroundCursorColor: t.muted,
                                        selectionColor: t.pressed,
                                        onChanged: (_) => setState(() {}),
                                        onSubmitted: (_) => _save(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_name.text.isNotEmpty)
                                Tap(
                                  label: 'Clear day name',
                                  onTap: () {
                                    _name.clear();
                                    setState(() {});
                                  },
                                  child: Ico(AkIcon.close, size: 20, color: t.muted),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Space.s),
                        Text(
                          'Leave blank to name it Day ${widget.nextNumber}.',
                          style: Type.caption.copyWith(color: t.muted),
                        ),
                        if (widget.data.problem case final problem?) ...[
                          const SizedBox(height: Space.s),
                          Text(problem, style: Type.caption.copyWith(color: t.danger)),
                        ],
                        const SizedBox(height: Space.l),
                        AkButton(label: _saving ? 'Adding...' : 'Add day', onPressed: _saving ? null : _save),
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
