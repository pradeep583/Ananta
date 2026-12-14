import 'package:flutter/widgets.dart';

import '../tokens.dart';
import '../widgets.dart';
import 'figure_painter.dart';
import 'pose.dart';
import 'scene.dart';

/// The looping figure with pause and half speed. With "remove animations" on, it shows the start
/// and bottom positions side by side until the reader asks for motion.
class FormFigure extends StatefulWidget {
  const FormFigure({super.key, required this.exercise, required this.description, this.loop, this.controls = true});

  final Exercise exercise;
  final String description;

  /// Replaces the painted loop (used by the Rive comparison).
  final Widget Function(bool paused, bool slow)? loop;
  final bool controls;

  @override
  State<FormFigure> createState() => _FormFigureState();
}

class _FormFigureState extends State<FormFigure> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: cycle,
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _paused = false, _slow = false, _forceMotion = false;

  bool get _reduced => MediaQuery.disableAnimationsOf(context) && !_forceMotion;

  void _run() {
    if (_paused || _reduced || widget.loop != null) {
      _controller.stop();
    } else {
      _controller.duration = cycle * (_slow ? 2 : 1);
      _controller.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(FormFigure old) {
    super.didUpdateWidget(old);
    _run();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _change(VoidCallback change) {
    setState(change);
    _run();
  }

  Widget _stage(Tokens t, {double? depth}) => AspectRatio(
    aspectRatio: stageWidth / stageHeight,
    child: RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(painter: FigurePainter(widget.exercise, _controller, t, fixedDepth: depth)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final reduced = _reduced;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: widget.description,
          child: reduced
              ? Row(
                  children: [
                    for (final (name, depth) in const [('Start', 0.0), ('Bottom', 1.0)])
                      Expanded(
                        child: Column(
                          children: [
                            _stage(t, depth: depth),
                            Text(name, style: Type.caption.copyWith(color: t.muted)),
                          ],
                        ),
                      ),
                  ],
                )
              : widget.loop == null
              ? _stage(t)
              : AspectRatio(aspectRatio: stageWidth / stageHeight, child: widget.loop!(_paused, _slow)),
        ),
        if (widget.controls)
          Padding(
            padding: const EdgeInsets.only(top: Space.s),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: Space.s,
              runSpacing: Space.s,
              children: [
                if (reduced)
                  OutlineAction(label: 'Play animation', onTap: () => _change(() => _forceMotion = true))
                else ...[
                  OutlineAction(label: _paused ? 'Play' : 'Pause', onTap: () => _change(() => _paused = !_paused)),
                  OutlineAction(label: 'Half speed', selected: _slow, onTap: () => _change(() => _slow = !_slow)),
                  if (_forceMotion && MediaQuery.disableAnimationsOf(context))
                    OutlineAction(label: 'Show still positions', onTap: () => _change(() => _forceMotion = false)),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
