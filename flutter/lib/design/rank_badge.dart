// RankBadge: a placeholder mark for the rank (id 0 to 4) and the level number.
// A raised-tone pill, 48 dp high, in both styles.
import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'icons.dart';
import 'style_scope.dart';

const _marks = [AkIcon.rankBronze, AkIcon.rankSilver, AkIcon.rankGold, AkIcon.rankPlatinum, AkIcon.rankDiamond];

class RankBadge extends StatelessWidget {
  const RankBadge({super.key, required this.rank, required this.level});

  /// 0 (Bronze) to 4 (Diamond).
  final int rank;
  final int level;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final icon = _marks[rank.clamp(0, 4)];
    return Semantics(
      container: true,
      label: 'Level $level',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Sizes.target),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.xs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Ico(icon, size: 24, color: t.accentText),
                const SizedBox(width: Space.s),
                Flexible(
                  child: Text('Level $level', style: t.numeric.copyWith(color: t.ink, fontSize: 20)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
