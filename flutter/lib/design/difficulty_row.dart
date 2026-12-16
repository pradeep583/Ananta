// DifficultyRow: Easy, Good, Hard, Failed. Four 76 dp tiles, icon over word; the selected one is
// accent-filled. Selection also shows in the icon bars and the word, never colour alone.
import 'package:flutter/widgets.dart';

import '../domain/difficulty.dart';
import '../tokens.dart';
import 'icons.dart';
import 'spring.dart';
import 'press.dart';
import 'set_tile.dart' show difficultyIcon;
import 'style_scope.dart';

const _tileHeight = 76.0;

class DifficultyRow extends StatelessWidget {
  const DifficultyRow({super.key, this.selected, required this.onSelect});

  final Difficulty? selected;
  final ValueChanged<Difficulty> onSelect;

  @override
  Widget build(BuildContext context) {
    // At large text four columns would crush the words, so they go two by two.
    final big = MediaQuery.textScalerOf(context).scale(14) > 21;
    Widget cell(Difficulty d) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(Space.xs),
        child: _Cell(d, selected: d == selected, onTap: () => onSelect(d)),
      ),
    );
    const all = Difficulty.values;
    if (big) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [cell(all[0]), cell(all[1])]),
          Row(children: [cell(all[2]), cell(all[3])]),
        ],
      );
    }
    return Row(children: [for (final d in all) cell(d)]);
  }
}

class _Cell extends StatefulWidget {
  const _Cell(this.d, {required this.selected, required this.onTap});

  final Difficulty d;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_Cell> createState() => _CellState();
}

class _CellState extends State<_Cell> with SingleTickerProviderStateMixin {
  // 0 to 1 on a critically damped spring when chosen: the tile settles from 0.94 and the icon's bars
  // draw upward. Reduced motion: it is simply 1.
  late final AnimationController _c = AnimationController(
    vsync: this,
    value: 1,
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void didUpdateWidget(_Cell old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected && !MediaQuery.disableAnimationsOf(context)) {
      _c.value = 0;
      springTo(_c, 1);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final selected = widget.selected;
    final fg = selected ? t.onAccent : t.ink;
    return AkPress(
      onTap: widget.onTap,
      label: widget.d.label,
      selected: selected,
      radius: t.radiusPanel,
      minHeight: _tileHeight,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => Transform.scale(scale: 0.94 + 0.06 * _c.value, child: child),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? t.accent : t.pressed,
            borderRadius: BorderRadius.circular(t.radiusPanel),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _tileHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.s, horizontal: Space.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _c,
                    builder: (context, child) => ClipRect(clipper: _Rise(selected ? _c.value : 1), child: child),
                    child: Ico(difficultyIcon(widget.d), size: 24, color: fg),
                  ),
                  const SizedBox(height: Space.xs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(widget.d.label, style: Type.label.copyWith(color: fg), maxLines: 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows the lower part of the icon, growing to all of it: the bars draw in from the bottom.
class _Rise extends CustomClipper<Rect> {
  const _Rise(this.progress);

  final double progress;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, size.height * (1 - progress), size.width, size.height);

  @override
  bool shouldReclip(_Rise old) => old.progress != progress;
}
