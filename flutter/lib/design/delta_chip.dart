// DeltaChip: a tonal pill for growth in load against last time. Zero reads "same", less reads "lighter week",
// both in neutral ink. Never red.
import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'icons.dart';
import 'set_tile.dart' show formatKg;
import 'style_scope.dart';

class DeltaChip extends StatelessWidget {
  const DeltaChip({super.key, required this.kg});

  final double kg;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final (icon, text) = kg > 0
        ? (AkIcon.growth, '+${formatKg(kg)} kg')
        : kg == 0
        ? (AkIcon.check, 'same')
        : (AkIcon.restDay, 'lighter week');
    return Semantics(
      container: true,
      label: text,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: t.pressed, borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Ico(icon, size: 20, color: t.ink),
              const SizedBox(width: Space.xs),
              Flexible(
                child: Text(text, style: Type.label.copyWith(color: t.ink)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
