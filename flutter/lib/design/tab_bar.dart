// AkTabBar: Today, Muscles, Growth, You. Icon and word. A raised-tone pill sits behind the active
// icon and springs to the new tab (no overshoot; reduced motion jumps). The bar is on `bg`, no line.
import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'icons.dart';
import 'panel.dart' show CapTextScale;
import 'press.dart';
import 'spring.dart';
import 'style_scope.dart';

const _tabs = [(AkIcon.today, 'Today'), (AkIcon.muscles, 'Muscles'), (AkIcon.growth, 'Growth'), (AkIcon.you, 'You')];

class AkTabBar extends StatefulWidget {
  const AkTabBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  @override
  State<AkTabBar> createState() => _AkTabBarState();
}

class _AkTabBarState extends State<AkTabBar> with SingleTickerProviderStateMixin {
  // The pill's position in tab units, 0 to 3.
  late final AnimationController _pos = AnimationController(
    vsync: this,
    lowerBound: 0,
    upperBound: 3,
    value: widget.index.toDouble(),
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void didUpdateWidget(AkTabBar old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pos.value = widget.index.toDouble();
    } else {
      springTo(_pos, widget.index.toDouble());
    }
  }

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return CapTextScale(
      child: ColoredBox(
        color: t.bg,
        child: Stack(
          children: [
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, box) {
                  final cell = box.maxWidth / _tabs.length;
                  const w = 64.0;
                  return AnimatedBuilder(
                    animation: _pos,
                    builder: (context, _) => Align(
                      alignment: Alignment.topLeft,
                      child: Transform.translate(
                        offset: Offset(cell * (_pos.value + 0.5) - w / 2, Space.s),
                        child: SizedBox(
                          width: w,
                          height: 32,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: _Tab(
                      icon: _tabs[i].$1,
                      label: _tabs[i].$2,
                      active: i == widget.index,
                      onTap: () => widget.onTap(i),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.icon, required this.label, required this.active, required this.onTap});

  final AkIcon icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return AkPress(
      onTap: onTap,
      label: label,
      selected: active,
      minHeight: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.s, horizontal: Space.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 32,
              child: Center(child: Ico(icon, size: 24, color: active ? t.ink : t.muted)),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, maxLines: 1, style: Type.label.copyWith(color: active ? t.ink : t.muted)),
            ),
          ],
        ),
      ),
    );
  }
}
