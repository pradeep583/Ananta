// Settings, flat (D2), tonal panels: groups Look, Game, Training, Feel, Tips, Data. Changes show and save at once;
// the one destructive action sits apart at the bottom and asks first. Opened from You, or still
// usable as a tab while the shell shows it there.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/design.dart';
import '../domain/training.dart';
import '../glass.dart';
import '../haptics.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'you_screen.dart';

/// D18: the Chalk / Mitti and Accent choices are hidden. Flip to show them again.
const _showLookChoices = false;

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.data, this.pushed = false});

  final AppData data;

  /// True when opened from You: it then has its own background and a way back.
  final bool pushed;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _deleted = false;

  AppData get _data => widget.data;

  Future<void> _deleteEverything() async {
    final sure = await confirmDestructive(
      context,
      title: 'Delete everything?',
      message:
          'Every set, food count, rest day, saved day and setup answer on this phone will be removed. '
          'This cannot be undone.',
      action: 'Delete everything',
    );
    if (!sure) return;
    Haptics.click();
    await _data.deleteEverything();
    if (mounted && _data.problem == null) setState(() => _deleted = true);
  }

  List<Widget> _groups(BuildContext context, Tokens t) => [
    _Group(
      title: 'Look',
      blocks: [
        _Block(
          label: 'Theme',
          child: _Pills<ThemeChoice>(
            values: const [ThemeChoice.light, ThemeChoice.dark, ThemeChoice.system],
            current: _data.theme,
            nameOf: (c) => c == ThemeChoice.system ? 'Follow phone' : c.label,
            onChoose: _data.setTheme,
          ),
        ),
        // One look only (D18): Style and Accent stay in the code, hidden until S2 decides.
        if (_showLookChoices)
          _Block(
            label: 'Style',
            child: _Pills<AppStyle>(
              values: AppStyle.values,
              current: _data.style,
              nameOf: (st) => st == AppStyle.chalk ? 'Chalk' : 'Mitti',
              onChoose: _data.setStyle,
            ),
          ),
        if (_showLookChoices)
          _Block(
            label: 'Accent',
            child: Wrap(
              spacing: Space.m,
              runSpacing: Space.m,
              children: [
                for (final accent in <AppAccent?>[null, ...AppAccent.values])
                  _AccentChoice(accent: accent, selected: _data.accent == accent, onTap: () => _data.setAccent(accent)),
              ],
            ),
          ),
      ],
    ),
    _Group(
      title: 'Game',
      note: 'Calm mode hides XP, ranks and food numbers.',
      blocks: [
        YouRow(
          flat: true,
          icon: AkIcon.good,
          label: 'Game',
          detail: 'XP, ranks, quests, welcome back',
          control: _Switch(value: _data.gameOn, label: 'Game', onChange: _data.setGame),
        ),
        YouRow(
          flat: true,
          icon: AkIcon.restDay,
          label: 'Calm mode',
          control: _Switch(value: _data.calm, label: 'Calm mode', onChange: _data.setCalm),
        ),
      ],
    ),
    _Group(
      title: 'Training',
      note: 'Any days count. A new week starts clean.',
      blocks: [
        YouRow(
          flat: true,
          icon: AkIcon.today,
          label: 'Sessions a week',
          control: _Stepper(value: _data.weeklyGoal, onChange: (by) => _data.setWeeklyGoal(_data.weeklyGoal + by)),
        ),
      ],
    ),
    _Group(
      title: 'Feel',
      note: 'Follow phone uses your phone\'s animation setting.',
      blocks: [
        _Block(
          label: 'Animations',
          child: _Pills<MotionMode>(
            values: MotionMode.values,
            current: _data.motionMode,
            nameOf: (m) => m.label,
            onChoose: _data.setMotionMode,
          ),
        ),
        YouRow(
          flat: true,
          icon: AkIcon.hard,
          label: 'Vibration',
          detail: 'Set done, rest over, a new best',
          control: _Switch(value: _data.haptics, label: 'Vibration', onChange: _data.setHaptics),
        ),
      ],
    ),
    _Group(
      title: 'Tips',
      blocks: [
        YouRow(
          flat: true,
          icon: AkIcon.info,
          label: 'Daily line',
          detail: 'One short line on Today',
          control: _Switch(value: _data.dailyLineOn, label: 'Daily line', onChange: _data.setDailyLine),
        ),
      ],
    ),
    // Apart from the rest, with nothing primary near it.
    Padding(
      padding: const EdgeInsets.only(top: Space.l),
      child: _Group(
        title: 'Data',
        note: 'Removes what you logged. You will be asked first.',
        blocks: [YouRow(icon: AkIcon.error, label: 'Delete everything', color: t.danger, onTap: _deleteEverything)],
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: _data, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final t = Ak.tokens(context);
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final head = <Widget>[
      if (_data.problem case final problem?) ProblemBanner(text: problem, onRetry: _data.retry),
      if (!_data.loaded && _data.problem == null) const Skeleton(height: Sizes.primary),
      if (_deleted)
        Semantics(
          liveRegion: true,
          child: Text('Everything on this phone was deleted.', style: t.body.copyWith(color: t.ink)),
        ),
    ];
    final groups = _data.loaded ? _groups(context, t) : const <Widget>[];
    if (widget.pushed) return YouPage(title: 'Settings', children: [...head, ...groups]);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: CustomScrollView(
          slivers: [
            SliverPersistentHeader(pinned: true, delegate: CollapsingTitle('Settings', scale)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(Space.l, 0, Space.l, Space.xxl),
              sliver: SliverList.list(children: [...head, ...groups]),
            ),
          ],
        ),
      ),
    );
  }
}

/// An accent swatch: a circle in that colour (the style's own for null), its name, and a tick when chosen.
class _AccentChoice extends StatelessWidget {
  const _AccentChoice({required this.accent, required this.selected, required this.onTap});

  final AppAccent? accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final here = Ak.tokens(context);
    final swatch = Tokens.resolve(StyleScope.of(context), MediaQuery.platformBrightnessOf(context), accent: accent);
    final name = accent?.label ?? 'Match style';
    return AkPress(
      label: name,
      selected: selected,
      onTap: onTap,
      radius: 12,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 72),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: Sizes.target,
              height: Sizes.target,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: swatch.accent, shape: BoxShape.circle),
              child: selected ? Ico(AkIcon.check, size: 24, color: swatch.onAccent) : null,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.xs),
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: Type.label.copyWith(color: here.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Minus, the number and plus, each reachable by finger, screen reader and keyboard.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.onChange});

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
        radius: 24,
        child: Container(
          width: Sizes.target,
          height: Sizes.target,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(24)),
          child: Ico(icon, size: 20, color: can ? t.ink : t.muted),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(-1, AkIcon.remove, 'Take one off weekly sessions'),
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(40),
          child: Semantics(
            container: true,
            label: '$value weekly sessions',
            excludeSemantics: true,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: t.numeric.copyWith(color: t.ink),
            ),
          ),
        ),
        button(1, AkIcon.add, 'Add one weekly sessions'),
      ],
    );
  }
}

/// A heading, one tonal panel holding its rows, and one line of explanation.
class _Group extends StatelessWidget {
  const _Group({required this.title, required this.blocks, this.note});

  final String title;
  final List<Widget> blocks;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return Padding(
      padding: const EdgeInsets.only(top: Space.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Space.s),
            child: Semantics(
              header: true,
              child: Text(title, style: Type.label.copyWith(color: t.muted)),
            ),
          ),
          AkPanel(
            padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, b) in blocks.indexed) ...[if (i > 0) const SizedBox(height: Space.m), b],
              ],
            ),
          ),
          if (note case final note?)
            Padding(
              padding: const EdgeInsets.only(top: Space.s),
              child: Text(note, style: Type.caption.copyWith(color: t.muted)),
            ),
        ],
      ),
    );
  }
}

/// A labelled control that is not a single switch: a heading line, then the control under it.
class _Block extends StatelessWidget {
  const _Block({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: Type.heading.copyWith(color: t.ink)),
        const SizedBox(height: Space.s),
        child,
      ],
    );
  }
}

/// Choices as 48 dp pills; the chosen one is filled (and named by the screen reader as selected).
class _Pills<T> extends StatelessWidget {
  const _Pills({required this.values, required this.current, required this.nameOf, required this.onChoose});

  final List<T> values;
  final T current;
  final String Function(T) nameOf;
  final ValueChanged<T> onChoose;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Space.s,
    runSpacing: Space.s,
    children: [for (final v in values) AkPill(label: nameOf(v), selected: v == current, onTap: () => onChoose(v))],
  );
}

/// On or off: a tonal track, ink when on, with a knob that moves with a transform. 48 dp to touch.
class _Switch extends StatelessWidget {
  const _Switch({required this.value, required this.label, required this.onChange});

  final bool value;
  final String label;
  final ValueChanged<bool> onChange;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return AkPress(
      label: label,
      selected: value,
      onTap: () => onChange(!value),
      radius: 24,
      minWidth: 56,
      child: SizedBox(
        height: Sizes.target,
        width: 56,
        child: Center(
          child: Container(
            width: 52,
            height: 32,
            decoration: BoxDecoration(
              color: value ? t.ink : t.pressed,
              borderRadius: BorderRadius.circular(16),
              // Off: a 3:1 outline so the track reads on a light card too.
              border: value ? null : Border.all(color: t.control, width: 2),
            ),
            child: AnimatedAlign(
              duration: still ? Duration.zero : const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: value ? t.bg : t.muted),
                  child: const SizedBox.square(dimension: 24),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
