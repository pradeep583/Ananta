// Spike only: the same figure played by Rive, from assets/rive/figure.riv.
import 'package:flutter/widgets.dart';
import 'package:rive/rive.dart' as rive;

import 'figure/scene.dart';

const riveAsset = 'assets/rive/figure.riv';

/// Loops one artboard. [factory] picks Rive's own renderer or Flutter's.
class RiveFigure extends StatefulWidget {
  const RiveFigure({super.key, required this.exercise, required this.factory});

  final Exercise exercise;
  final rive.Factory factory;

  @override
  State<RiveFigure> createState() => _RiveFigureState();
}

class _RiveFigureState extends State<RiveFigure> {
  rive.File? _file;
  rive.RiveWidgetController? _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await rive.RiveNative.init();
      final file = await rive.File.asset(riveAsset, riveFactory: widget.factory);
      if (file == null) throw StateError('could not decode');
      final controller = rive.RiveWidgetController(
        file,
        artboardSelector: rive.ArtboardSelector.byName(widget.exercise == Exercise.squat ? 'Squat' : 'Bench'),
      );
      if (!mounted) {
        controller.dispose();
        file.dispose();
        return;
      }
      setState(() {
        _file = file;
        _controller = controller;
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _file?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (_error != null) return Center(child: Text("Rive couldn't load: $_error"));
    if (controller == null) return const SizedBox.shrink();
    // The .riv has light-theme colours baked in, so it always sits on the light background.
    return ColoredBox(
      color: const Color(0xFFF4F1EA),
      child: rive.RiveWidget(controller: controller, fit: rive.Fit.contain),
    );
  }
}
