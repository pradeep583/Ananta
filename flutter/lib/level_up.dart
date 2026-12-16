// The one celebration in the app (D3): the new level number fades up 12 px, once, in 700 ms.
// No elastic, no rays, no loop. With animations off the number is simply there.
import 'package:flutter/widgets.dart';

import 'design/style_scope.dart';
import 'tokens.dart';

class LevelUp extends StatefulWidget {
  const LevelUp({super.key, required this.level});

  final int level;

  @override
  State<LevelUp> createState() => _LevelUpState();
}

class _LevelUpState extends State<LevelUp> with SingleTickerProviderStateMixin {
  late final _play = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    animationBehavior: AnimationBehavior.preserve,
  );
  late final _eased = CurvedAnimation(parent: _play, curve: Curves.easeOutCubic);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    MediaQuery.disableAnimationsOf(context) ? _play.value = 1 : _play.forward();
  }

  @override
  void dispose() {
    _eased.dispose();
    _play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return Semantics(
      label: 'Level ${widget.level} reached',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _eased,
        builder: (context, child) => Opacity(
          opacity: _eased.value,
          child: Transform.translate(offset: Offset(0, 12 * (1 - _eased.value)), child: child),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Level', style: Type.caption.copyWith(color: t.muted)),
            Text('${widget.level}', style: t.title.copyWith(fontSize: 56, height: 1, color: t.ink)),
          ],
        ),
      ),
    );
  }
}
