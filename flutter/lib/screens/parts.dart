// Pieces shared by the screens added for planning: a pushed page, chips, rows and buttons.
import 'package:flutter/widgets.dart';

import '../motion.dart';
import '../design/design.dart';
import '../tokens.dart';
import '../widgets.dart';

/// A full page with a way back, a title, a scrolling body and an optional pinned footer.
class SubPage extends StatelessWidget {
  const SubPage({super.key, required this.title, required this.children, this.footer, this.back = true});

  final String title;
  final List<Widget> children;
  final Widget? footer;
  final bool back;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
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
                      if (back) const BackLink(),
                      Semantics(header: true, child: Text(title, style: Type.title)),
                      const SizedBox(height: Space.s),
                      ...children,
                    ],
                  ),
                ),
                if (footer case final footer?)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: t.divider)),
                    ),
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

/// The one filled button of a screen.
class PrimaryAction extends StatelessWidget {
  const PrimaryAction({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return Tap(
      onTap: onTap,
      background: onTap == null ? t.pressed : t.accent,
      minHeight: Sizes.primary,
      child: Padding(
        padding: const EdgeInsets.all(Space.s),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Type.heading.copyWith(color: onTap == null ? t.muted : t.onAccent),
        ),
      ),
    );
  }
}

/// A choice that is filled and ticked when picked, so colour is not the only mark.
class Chip extends StatelessWidget {
  const Chip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return Tap(
      onTap: onTap,
      selected: selected,
      label: label,
      background: selected ? t.ink : null,
      border: Border.all(color: selected ? t.ink : t.control),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[Tick(color: t.bg), const SizedBox(width: Space.xs)],
            Flexible(
              child: Text(label, style: Type.label.copyWith(color: selected ? t.bg : t.ink)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A page with controls held at the bottom. Whether they are held must not depend on the keyboard:
/// moving a field to another place in the tree throws it away and closes the keyboard. When room is
/// short, the held part scrolls instead, keeping its last button in view.
/// Back, naming the page it goes back to.
class BackLink extends StatelessWidget {
  const BackLink({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Tap(
      label: 'Back',
      onTap: () => Navigator.of(context).pop(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Ico(AkIcon.goBack, size: 20, color: Tokens.of(context).ink),
          const SizedBox(width: Space.xs),
          Flexible(child: Text(Trail.labelFor(context), style: Type.label)),
        ],
      ),
    ),
  );
}

class PinnedBelow extends StatelessWidget {
  const PinnedBelow({super.key, required this.page, required this.below, this.maxFraction = 1});

  final Widget page;
  final List<Widget> below;

  /// The most of the height the pinned part may take; it scrolls inside when it needs more.
  final double maxFraction;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Column(
      children: [
        Expanded(child: page),
        if (below.isNotEmpty)
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: box.maxHeight * maxFraction),
            child: CapTextScale(
              child: SingleChildScrollView(
                reverse: true,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: below),
              ),
            ),
          ),
      ],
    ),
  );
}

/// A bar filled from the left. The fill moves with a transform only.
class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, {super.key});

  final double value;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return SizedBox(
      height: Space.s,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: t.divider),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0, 1)),
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, fill, child) =>
                Transform.scale(scaleX: fill, scaleY: 1, alignment: Alignment.centerLeft, child: child),
            child: ColoredBox(color: t.accentLine),
          ),
        ],
      ),
    );
  }
}

/// Asks a [LinkRow] for a drawn tick at its end.
const tickMark = 'tick';

class Tick extends StatelessWidget {
  const Tick({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.textScalerOf(context).scale(14);
    return CustomPaint(size: Size.square(size), painter: _TickPainter(color));
  }
}

class _TickPainter extends CustomPainter {
  const _TickPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(size.width * .08, size.height * .55)
        ..lineTo(size.width * .38, size.height * .84)
        ..lineTo(size.width * .94, size.height * .2),
      Paint()
        ..color = color
        ..strokeWidth = size.width * .16
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.color != color;
}

/// A list row that can be tapped, with a title, a line under it and a mark at the end.
class LinkRow extends StatelessWidget {
  const LinkRow({super.key, required this.title, this.detail, required this.onTap, this.end = '›', this.selected});

  final String title;
  final String? detail;
  final String end;
  final bool? selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return Tap(
      onTap: onTap,
      selected: selected,
      child: Line(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Type.heading),
                  if (detail case final detail?) Text(detail, style: Type.caption.copyWith(color: t.muted)),
                ],
              ),
            ),
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(left: Space.s),
                // The app's font has no tick, so it is drawn.
                child: end == tickMark
                    ? Tick(color: t.ink)
                    : end == '›'
                    ? Ico(AkIcon.goForward, size: 20, color: t.muted)
                    : end == '+'
                    ? Ico(AkIcon.add, size: 20, color: t.ink)
                    : Text(end, style: Type.numeric.copyWith(color: t.muted)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
