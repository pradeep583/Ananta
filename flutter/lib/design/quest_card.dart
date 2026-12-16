// QuestCard: one line, a tick, and Not this. There is no penalty for not doing it.
import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'icons.dart';
import 'panel.dart';
import 'press.dart';
import 'style_scope.dart';
import 'button.dart';

class QuestCard extends StatelessWidget {
  const QuestCard({super.key, required this.line, this.done = false, this.onTick, this.onDismiss});

  final String line;
  final bool done;
  final VoidCallback? onTick, onDismiss;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return AkPanel(
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.xs),
      minHeight: Sizes.primary,
      child: Row(
        children: [
          AkPress(
            onTap: onTick,
            label: done ? 'Done' : 'Mark done',
            selected: done,
            radius: 24,
            child: SizedBox.square(
              dimension: 48,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? t.accent : null,
                    border: done ? null : Border.all(color: t.control, width: 2),
                  ),
                  child: SizedBox.square(
                    dimension: 36,
                    child: done ? Center(child: Ico(AkIcon.check, size: 20, color: t.onAccent)) : null,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: Space.s),
          Expanded(
            child: Text(line, style: t.body.copyWith(color: t.ink)),
          ),
          if (onDismiss != null) AkTextAction('Not this', onTap: onDismiss),
        ],
      ),
    );
  }
}
