// Five short questions, all skippable. No body measurements, no weight goals.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/design.dart';
import '../domain/exercises.dart';
import '../domain/profile.dart';
import '../domain/training.dart';
import '../motion.dart';
import '../tokens.dart';
import '../widgets.dart' show ProblemBanner;
import 'ananta_screen.dart';
import 'you_screen.dart';

const _steps = 5;

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.data, required this.onDone});

  final AppData data;
  final VoidCallback onDone;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int _step = 0;

  /// Shown once, before the questions.
  late bool _welcome = !widget.data.onboarded;

  /// Whether a step is arriving (after the welcome or another step) or was already there.
  bool _moved = false;
  late Profile _profile = widget.data.profile;
  late int _days = widget.data.weeklyGoal;

  /// Saved at each step, so closing half-way keeps what was answered.
  Future<void> _next() async {
    await widget.data.saveProfile(_profile);
    if (_step == 3) await widget.data.setWeeklyGoal(_days);
    await widget.data.setOnboarded();
    if (!mounted) return;
    if (_step == _steps - 1) {
      widget.onDone();
    } else {
      setState(() => _step++);
    }
  }

  /// Leaves this question as it was.
  Future<void> _skip() async {
    setState(() {
      _profile = widget.data.profile;
      _days = widget.data.weeklyGoal;
    });
    await widget.data.setOnboarded();
    if (!mounted) return;
    if (_step == _steps - 1) {
      widget.onDone();
    } else {
      setState(() => _step++);
    }
  }

  Future<void> _skipAll() async {
    await widget.data.setOnboarded();
    if (mounted) widget.onDone();
  }

  Widget _option(BuildContext context, String label, bool selected, VoidCallback onTap) {
    final t = Ak.tokens(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.m),
      child: AkPress(
        onTap: onTap,
        label: label,
        selected: selected,
        radius: t.radiusPanel,
        child: AkPanel(
          minHeight: Sizes.primary,
          pressedTone: selected,
          border: selected ? t.accentLine : t.divider,
          borderWidth: selected ? 1.5 : 1,
          padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: Type.heading.copyWith(color: t.ink)),
              ),
              if (selected) Ico(AkIcon.check, size: 20, color: t.accentText),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _choices(BuildContext context, Tokens t) => switch (_step) {
    0 => [
      for (final g in Goal.values)
        _option(context, g.label, _profile.goal == g, () => setState(() => _profile = _profile.copyWith(goal: g))),
    ],
    1 => [
      for (final x in Experience.values)
        _option(
          context,
          x.label,
          _profile.experience == x,
          () => setState(() => _profile = _profile.copyWith(experience: x)),
        ),
    ],
    2 => [
      Text('Tap to remove what you do not have.', style: t.body.copyWith(color: t.muted)),
      const SizedBox(height: Space.m),
      for (final gear in Gear.values)
        _option(context, gear.label, _profile.gear.contains(gear), () {
          final next = {..._profile.gear};
          if (!next.remove(gear)) next.add(gear);
          // At least one stays: with nothing there would be nothing to suggest.
          if (next.isNotEmpty) setState(() => _profile = _profile.copyWith(gear: next));
        }),
    ],
    3 => [
      const SizedBox(height: Space.l),
      Center(
        child: _DaysStepper(value: _days, onChange: (by) => setState(() => _days += by)),
      ),
    ],
    _ => [
      for (final d in Diet.values)
        _option(context, d.label, _profile.diet == d, () => setState(() => _profile = _profile.copyWith(diet: d))),
      const SizedBox(height: Space.m),
      _option(context, 'Hide food numbers (calm mode)', widget.data.calm, () async {
        await widget.data.setCalm(!widget.data.calm);
        if (mounted) setState(() {});
      }),
    ],
  };

  Widget _welcomePage(Tokens t) => YouPage(
    title: 'Ananta',
    back: false,
    footer: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AkButton(label: 'Get started', onPressed: () => setState(() => _welcome = false)),
        const SizedBox(height: Space.s),
        Center(child: AkTextAction('Skip all', onTap: _skipAll)),
      ],
    ),
    children: [
      Appear(
        child: Text('Your own training ground.', style: Type.heading.copyWith(color: t.ink)),
      ),
      const SizedBox(height: Space.l),
      const Appear(order: 2, child: AnantaGround(level: 50)),
      const SizedBox(height: Space.l),
      for (final (i, line) in const ['Log your sets', 'Earn XP that never drops', 'Works offline, no account'].indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: Space.s),
          child: Appear(
            order: 4 + i * 2,
            child: AkPanel(
              minHeight: Sizes.primary,
              border: t.divider,
              padding: const EdgeInsets.symmetric(vertical: Space.s, horizontal: Space.l),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(line, style: t.body.copyWith(color: t.ink)),
              ),
            ),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final question = const [
      'What do you want from it?',
      'How long have you trained?',
      'What can you use?',
      'How many days a week?',
      'What do you eat?',
    ][_step];
    if (_welcome) return _welcomePage(t);
    _moved = _moved || _step > 0 || !widget.data.onboarded;
    return Appear(
      key: ValueKey(_step),
      play: _moved,
      child: PopScope(
        canPop: _step == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) setState(() => _step--);
        },
        child: YouPage(
          title: question,
          back: false,
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.data.problem case final problem?) ProblemBanner(text: problem, onRetry: widget.data.retry),
              AkButton(label: _step == _steps - 1 ? 'Finish' : 'Next', onPressed: _next),
              const SizedBox(height: Space.s),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: Space.s,
                runSpacing: Space.s,
                children: [
                  AkTextAction('Skip', onTap: _skip),
                  AkTextAction('Skip all', onTap: _skipAll),
                ],
              ),
            ],
          ),
          children: [
            Text('Step ${_step + 1} of $_steps', style: Type.caption.copyWith(color: t.muted)),
            const SizedBox(height: Space.m),
            ..._choices(context, t),
          ],
        ),
      ),
    );
  }
}

/// Minus, the number and plus, drawn with icons.
class _DaysStepper extends StatelessWidget {
  const _DaysStepper({required this.value, required this.onChange});

  final int value;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    Widget button(int by, AkIcon icon, String label) {
      final can = value + by >= minWeeklyGoal && value + by <= maxWeeklyGoal;
      return AkPress(
        label: label,
        onTap: can ? () => onChange(by) : null,
        radius: t.radiusButton,
        child: DecoratedBox(
          decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(t.radiusButton)),
          child: SizedBox.square(
            dimension: Sizes.target,
            child: Center(child: Ico(icon, size: 20, color: can ? t.ink : t.muted)),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(-1, AkIcon.remove, 'Take one off days a week'),
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(40),
          child: Semantics(
            container: true,
            label: '$value days a week',
            excludeSemantics: true,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: t.numeric.copyWith(color: t.ink),
            ),
          ),
        ),
        button(1, AkIcon.add, 'Add one day a week'),
      ],
    );
  }
}
