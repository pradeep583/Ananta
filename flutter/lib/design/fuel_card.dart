// FuelCard: a meal slot (title), one line, and Skip. Choices only; no numbers about food.
import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'icons.dart';
import 'panel.dart';
import 'style_scope.dart';
import 'button.dart';

class FuelCard extends StatelessWidget {
  const FuelCard({super.key, required this.title, required this.line, this.icon = AkIcon.meal, this.onSkip});

  final String title, line;
  final AkIcon icon;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return AkPanel(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Ico(icon, size: 24, color: t.ink),
          ),
          const SizedBox(width: Space.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Type.heading.copyWith(color: t.ink)),
                const SizedBox(height: Space.xs),
                Text(line, style: t.body.copyWith(color: t.muted)),
              ],
            ),
          ),
          if (onSkip != null) AkTextAction('Skip', onTap: onSkip),
        ],
      ),
    );
  }
}
