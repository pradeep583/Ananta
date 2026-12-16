// FactStrip: an icon, one line, and Hide.
import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'icons.dart';
import 'panel.dart';
import 'style_scope.dart';
import 'button.dart';

class FactStrip extends StatelessWidget {
  const FactStrip({super.key, required this.line, this.icon = AkIcon.info, this.onHide});

  final String line;
  final AkIcon icon;
  final VoidCallback? onHide;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return AkPanel(
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.xs),
      minHeight: Sizes.primary,
      child: Row(
        children: [
          Ico(icon, size: 24, color: t.muted),
          const SizedBox(width: Space.m),
          Expanded(
            child: Text(line, style: t.body.copyWith(color: t.ink)),
          ),
          if (onHide != null) AkTextAction('Hide', onTap: onHide),
        ],
      ),
    );
  }
}
