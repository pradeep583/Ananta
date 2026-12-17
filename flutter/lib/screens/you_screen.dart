// You: one idea, "me". Six rows with an icon and one word: Rank, Quests, Routine, Training setup,
// Settings, About. Flat tonal panels in both styles.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/design.dart';
import '../domain/game.dart';
import '../measure/measure_screen.dart';
import '../motion.dart';
import '../tokens.dart';
import 'parts.dart' show Tick, tickMark;
import 'settings_screen.dart';

/// Shown in About. Keep in step with pubspec.yaml.
const anantaVersion = '26.0.0';

class YouScreen extends StatelessWidget {
  const YouScreen({super.key, required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: data, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final t = Ak.tokens(context);
    void open(String route) => Navigator.of(context).pushNamed(route);
    void push(Widget page) => Navigator.of(context).push(pageRoute<void>((_) => page));

    Widget body;
    if (!data.loaded) {
      body = const Column(
        children: [
          SizedBox(height: Space.s),
          Skeleton(height: Sizes.primary),
          SizedBox(height: Space.s),
          Skeleton(height: Sizes.primary),
          SizedBox(height: Space.s),
          Skeleton(height: Sizes.primary),
        ],
      );
    } else {
      final rows = <Widget>[
        if (data.gameOn) _rankRow(context, t),
        if (data.gameOn && !data.calm) _questRow(t),
        YouRow(icon: AkIcon.timer, label: 'Routine', detail: data.split.label, onTap: () => open('/routine')),
        YouRow(
          icon: AkIcon.note,
          label: 'Training setup',
          detail: '${data.profile.goal.label} · ${data.profile.experience.label}',
          onTap: () => open('/setup'),
        ),
        YouRow(
          icon: AkIcon.settings,
          label: 'Settings',
          onTap: () => push(SettingsScreen(data: data, pushed: true)),
        ),
        YouRow(
          icon: AkIcon.info,
          label: 'About',
          onTap: () => push(AboutScreen(data: data)),
        ),
      ];
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (data.problem case final problem?)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.s),
              child: Text(problem, style: t.body.copyWith(color: t.danger)),
            ),
          ...rows,
        ],
      );
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.xxl),
          children: [
            Semantics(
              header: true,
              child: Text('You', style: t.title.copyWith(color: t.ink)),
            ),
            const SizedBox(height: Space.s),
            body,
          ],
        ),
      ),
    );
  }

  Widget _rankRow(BuildContext context, Tokens t) {
    final rank = data.rank;
    final calm = data.calm;
    final at = levelFor(data.xp);
    final line = Row(
      children: [
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Space.s,
            children: [
              if (calm)
                Ico(AkIcon.values[AkIcon.rankBronze.index + rank.index], size: 28, color: t.ink)
              else
                RankBadge(rank: rank.index, level: data.level),
              Text('Rank', style: t.body.copyWith(color: t.muted)),
              Text(rank.label, style: Type.heading.copyWith(color: t.ink)),
            ],
          ),
        ),
      ],
    );
    return YouRow(
      icon: null,
      label: 'Rank',
      semantic: calm ? 'Rank, ${rank.label}' : 'Rank, ${rank.label}, level ${data.level}',
      onTap: () => Navigator.of(context).pushNamed('/ananta'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          line,
          if (!calm) ...[
            Text('${at.step - at.into} XP to level ${data.level + 1}', style: Type.caption.copyWith(color: t.muted)),
            Text(
              data.xp == 0 ? 'No cosmetic yet.' : 'Cosmetic: ${rank.unlock}',
              style: Type.caption.copyWith(color: t.muted),
            ),
          ],
        ],
      ),
    );
  }

  Widget _questRow(Tokens t) {
    final (quest, _, taken) = data.quest;
    return YouRow(
      icon: AkIcon.check,
      label: 'Quests',
      semantic: 'Quest, ${quest.label}',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Quests', style: t.body.copyWith(color: t.muted)),
          Text(quest.label, style: Type.heading.copyWith(color: t.ink)),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (data.questDone) ...[
                Text('Done. Nicely.', style: Type.caption.copyWith(color: t.muted)),
                AkTextAction('Show another', onTap: data.passQuest),
              ] else ...[
                if (taken)
                  Text('On your list, no rush.', style: Type.caption.copyWith(color: t.muted))
                else
                  AkTextAction('Take it', onTap: data.takeQuest),
                AkTextAction('Not this', onTap: data.passQuest),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// A 56 dp row: icon, one word (and an optional line), and a forward arrow when it opens a page.
/// [content] replaces the label block; [leading] replaces the icon.
class YouRow extends StatelessWidget {
  const YouRow({
    super.key,
    required this.icon,
    required this.label,
    this.detail,
    this.onTap,
    this.content,
    this.leading,
    this.semantic,
    this.control,
    this.color,
    this.flat = false,
  });

  /// No panel of its own: the row sits inside a group panel.
  final bool flat;
  final AkIcon? icon;
  final String label;
  final String? detail;
  final VoidCallback? onTap;
  final Widget? content, leading, control;
  final String? semantic;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final ink = color ?? t.ink;
    final text =
        content ??
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: Type.heading.copyWith(color: ink)),
            if (detail case final detail?) Text(detail, style: Type.caption.copyWith(color: t.muted)),
          ],
        );
    final row = Row(
      children: [
        if (icon != null || leading != null) ...[
          SizedBox(
            width: 40,
            child: Align(
              alignment: Alignment.centerLeft,
              child: leading ?? Ico(icon!, size: 24, color: ink),
            ),
          ),
          const SizedBox(width: Space.s),
        ],
        Expanded(
          // A control drops under the label when text is large.
          child: control == null
              ? text
              : Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: Space.s,
                  runSpacing: Space.s,
                  children: [text, control!],
                ),
        ),
        if (onTap != null) Ico(AkIcon.goForward, size: 20, color: t.muted),
      ],
    );
    final inner = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Sizes.primary),
      child: Align(alignment: Alignment.centerLeft, child: row),
    );
    final panel = flat
        ? inner
        : AkPanel(
            minHeight: Sizes.primary,
            padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
            child: row,
          );
    return Padding(
      padding: EdgeInsets.only(bottom: flat ? 0 : Space.s),
      child: onTap == null
          ? panel
          : AkPress(onTap: onTap, label: semantic ?? label, radius: t.radiusPanel, child: panel),
    );
  }
}

/// A tonal list row: a title, a line under it and a mark at the end (forward arrow, a drawn tick, or a plus).
class PanelRow extends StatelessWidget {
  const PanelRow({super.key, required this.title, this.detail, required this.onTap, this.end = '›', this.selected});

  final String title;
  final String? detail;
  final String end;
  final bool? selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s),
      child: AkPress(
        onTap: onTap,
        selected: selected,
        radius: t.radiusPanel,
        minHeight: Sizes.primary,
        child: AkPanel(
          minHeight: Sizes.primary,
          padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Type.heading.copyWith(color: t.ink)),
                    if (detail case final detail?) Text(detail, style: Type.caption.copyWith(color: t.muted)),
                  ],
                ),
              ),
              ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(left: Space.s),
                  child: end == tickMark
                      ? Tick(color: t.ink)
                      : end == '+'
                      ? Ico(AkIcon.add, size: 20, color: t.ink)
                      : Ico(AkIcon.goForward, size: 20, color: t.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A flat pushed page: a way back, a title, a scrolling body. Used by Settings, About, Ananta and Setup.
class YouPage extends StatelessWidget {
  const YouPage({super.key, required this.title, required this.children, this.footer, this.back = true});

  final String title;
  final List<Widget> children;
  final Widget? footer;
  final bool back;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, Space.xxl),
                    children: [
                      if (back)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: AkPress(
                            label: 'Back',
                            onTap: () => Navigator.of(context).pop(),
                            radius: t.radiusButton,
                            child: Padding(
                              padding: const EdgeInsets.only(right: Space.m),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Ico(AkIcon.goBack, size: 20, color: t.ink),
                                  const SizedBox(width: Space.xs),
                                  Text('Back', style: Type.label.copyWith(color: t.ink)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      Semantics(
                        header: true,
                        child: Text(title, style: t.title.copyWith(color: t.ink)),
                      ),
                      const SizedBox(height: Space.s),
                      ...children,
                    ],
                  ),
                ),
                if (footer case final footer?)
                  ColoredBox(
                    color: t.bg,
                    child: Padding(padding: const EdgeInsets.all(Space.l), child: footer),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Version, where the data lives, who it is for, and the phone measuring tool.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) {
    return YouPage(
      title: 'About',
      children: [
        YouRow(icon: AkIcon.info, label: 'Version', detail: anantaVersion),
        const YouRow(
          icon: AkIcon.offline,
          label: 'Stored on this phone',
          detail: 'No account. Ananta sends nothing, but your phone\'s Google backup may keep a copy.',
        ),
        const YouRow(icon: AkIcon.good, label: 'For people 18 and over.'),
        const YouRow(icon: AkIcon.info, label: 'General guidance for healthy adults, not medical advice.'),
        YouRow(
          icon: AkIcon.timer,
          label: 'Measure this phone',
          onTap: () => Navigator.of(context).push(pageRoute<void>((_) => const MeasureScreen())),
        ),
      ],
    );
  }
}
