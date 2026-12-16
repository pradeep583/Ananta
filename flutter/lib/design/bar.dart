// AkBar: a 10 dp rounded progress bar on a raised-tone track, with a count label (for example
// "7 of 15 sets"). Fill grows over 260 ms; a value of 0 draws no fill.
import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'loader.dart' show barFillTime;
import 'style_scope.dart';

class AkBar extends StatelessWidget {
  const AkBar({super.key, required this.value, this.count});

  /// 0 to 1.
  final double value;

  /// Shown beside the bar. The caller supplies the words.
  final String? count;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final still = MediaQuery.disableAnimationsOf(context);
    const high = 10.0;
    const radius = high / 2;
    final v = value.clamp(0.0, 1.0);
    final bar = SizedBox(
      height: high,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: Color.lerp(t.pressed, t.ink, 0.12)!),
            if (v > 0)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: still ? v : 0, end: v),
                duration: still ? Duration.zero : barFillTime,
                curve: Curves.easeOutCubic,
                builder: (_, f, child) => Transform(
                  alignment: Alignment.centerLeft,
                  transform: Matrix4.diagonal3Values(f, 1, 1),
                  child: child,
                ),
                child: ColoredBox(color: t.accentLine),
              ),
          ],
        ),
      ),
    );
    return Semantics(
      label: count,
      value: '${(v * 100).round()} percent',
      excludeSemantics: true,
      child: MediaQuery.textScalerOf(context).scale(13) > 18 && count != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar,
                const SizedBox(height: Space.xs),
                Text(count!, style: Type.caption.copyWith(color: t.muted)),
              ],
            )
          : Row(
              children: [
                Expanded(child: bar),
                if (count != null) ...[
                  const SizedBox(width: Space.m),
                  Flexible(
                    child: Text(count!, style: Type.caption.copyWith(color: t.muted)),
                  ),
                ],
              ],
            ),
    );
  }
}
