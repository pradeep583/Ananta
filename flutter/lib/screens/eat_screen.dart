// Portions only: no calories, no weight, no judging words.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../domain/food.dart';
import '../domain/ideas.dart';
import '../domain/profile.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'parts.dart';

class EatScreen extends StatefulWidget {
  const EatScreen({super.key, required this.data});

  final AppData data;

  @override
  State<EatScreen> createState() => _EatScreenState();
}

class _EatScreenState extends State<EatScreen> {
  int _page = 0;

  /// The day as it was before the last idea was added, for Undo.
  FoodDay? _before;
  String? _added;

  AppData get data => widget.data;

  void _add(Idea idea) {
    setState(() {
      _before = data.foodToday;
      _added = idea.name;
    });
    data.setFood(addIdea(data.foodToday, idea));
  }

  void _undo() {
    final before = _before;
    setState(() => _before = _added = null);
    if (before != null) data.setFood(before);
  }

  List<Widget> _ideas(Tokens t) {
    final meal = Meal.at(data.now.hour);
    final diet = data.profile.diet ?? Diet.veg;
    return [
      Section(
        title: 'Ideas for ${meal.label}',
        children: [
          if (data.profile.diet == null)
            LinkRow(
              title: 'Set your diet',
              detail: 'Showing vegetarian ideas',
              onTap: () => Navigator.of(context).pushNamed('/setup'),
            ),
          for (final idea in ideasFor(meal, diet, page: _page))
            Line(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text(idea.name, style: Type.body)],
                    ),
                  ),
                  if (!data.calm && data.foodToday.status != FoodStatus.notTracking)
                    Tap(
                      label: 'Add ${idea.name}',
                      onTap: () => _add(idea),
                      border: Border.all(color: t.control),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Space.m),
                        child: Text('Add', style: Type.label),
                      ),
                    ),
                ],
              ),
            ),
          if (_added case final added?) UndoBar(text: 'Added $added.', onUndo: _undo),
          const SizedBox(height: Space.s),
          Center(
            child: OutlineAction(label: 'Show others', onTap: () => setState(() => _page++)),
          ),
          const SizedBox(height: Space.s),
          Text('General guidance. Ideas, not advice.', style: Type.caption.copyWith(color: t.muted)),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final day = data.foodToday;
    final tracking = day.status != FoodStatus.notTracking;
    return TabPage(
      title: 'Eat',
      children: [
        if (data.problem case final problem?) ProblemBanner(text: problem, onRetry: data.retry),
        if (!data.loaded && data.problem == null) const LoadingLine(),
        if (data.loaded) ...[
          if (data.calm) ...[
            Text('Eat what suits you. Here are some ideas.', style: Type.body.copyWith(color: t.muted)),
            const SizedBox(height: Space.m),
            Center(
              child: OutlineAction(label: 'Add a glass of water', onTap: () => data.changeFood(Portion.water, 1)),
            ),
          ] else if (!tracking) ...[
            Text("Not tracking today. That's fine.", style: Type.body),
            const SizedBox(height: Space.l),
            Center(
              child: OutlineAction(label: 'Track today', onTap: () => data.saveFood(day.withStatus(FoodStatus.open))),
            ),
          ] else ...[
            Text('Count portions, roughly. Close enough is fine.', style: Type.body.copyWith(color: t.muted)),
            const SizedBox(height: Space.s),
            for (final portion in Portion.values)
              Line(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: Space.s,
                  spacing: Space.l,
                  children: [
                    SizedBox(
                      width: MediaQuery.textScalerOf(context).scale(16) > 20 ? double.infinity : 168,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(portion.label, style: Type.heading),
                          Text(portion.hint, style: Type.caption.copyWith(color: t.muted)),
                        ],
                      ),
                    ),
                    Counter(
                      value: day.of(portion),
                      name: portion.label,
                      max: maxPortions,
                      onChange: (by) => data.changeFood(portion, by),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: Space.xl),
            if (day.status == FoodStatus.enough)
              UndoBar(
                text: 'Good enough for today. Anything more is optional.',
                onUndo: () => data.saveFood(day.withStatus(FoodStatus.open)),
              )
            else
              Tap(
                onTap: () => data.saveFood(day.withStatus(FoodStatus.enough)),
                background: t.accent,
                minHeight: Sizes.primary,
                child: Padding(
                  padding: const EdgeInsets.all(Space.s),
                  child: Text('Good enough today', style: Type.heading.copyWith(color: t.onAccent)),
                ),
              ),
            const SizedBox(height: Space.s),
            Center(
              child: Tap(
                onTap: () => data.saveFood(day.withStatus(FoodStatus.notTracking)),
                child: Text(
                  'Not tracking today',
                  style: Type.label.copyWith(color: t.muted, decoration: TextDecoration.underline),
                ),
              ),
            ),
          ],
          ..._ideas(t),
        ],
      ],
    );
  }
}
