// MuscleCard: one muscle row. A small body icon with the region lit, the name, a fill bar and "Lv N".
// The row has no surface of its own: screens put seven of them inside one AkPanel (tonal, flat).
import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'bar.dart';
import 'icons.dart';
import 'press.dart';
import 'style_scope.dart';

class MuscleCard extends StatelessWidget {
  const MuscleCard({
    super.key,
    required this.icon,
    required this.name,
    required this.level,
    required this.progress,
    this.count,
    this.onTap,
  });

  final AkIcon icon;
  final String name;
  final int level;

  /// 0 to 1. Null draws no bar (the group has no progress yet).
  final double? progress;

  /// Optional words beside the bar, such as "7 of 15 sets".
  final String? count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final body = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Sizes.primary),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Ico(icon, size: 32, color: t.ink),
          const SizedBox(width: Space.m),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(name, style: Type.heading.copyWith(color: t.ink)),
                  if (progress != null) ...[const SizedBox(height: Space.xs), AkBar(value: progress!, count: count)],
                ],
              ),
            ),
          ),
          const SizedBox(width: Space.m),
          Text('Lv $level', style: t.numeric.copyWith(color: t.ink, fontSize: 20)),
        ],
      ),
    );
    if (onTap == null) {
      return Semantics(container: true, label: '$name, level $level', child: body);
    }
    return AkPress(
      onTap: onTap,
      label: '$name, level $level',
      radius: t.radiusPanel,
      minHeight: Sizes.primary,
      child: body,
    );
  }
}
