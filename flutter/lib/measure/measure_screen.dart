// Spike only: plays each figure for a fixed time and reports what the phone did.
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../figure/form_figure.dart';
import '../figure/scene.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'device.dart';
import 'segments.dart';
import 'stats.dart';

const _warmUp = Duration(seconds: 3);
const _measure = Duration(seconds: 10);

class MeasureScreen extends StatefulWidget {
  const MeasureScreen({super.key});

  @override
  State<MeasureScreen> createState() => _MeasureScreenState();
}

class _MeasureScreenState extends State<MeasureScreen> {
  Segment? _current;
  String _report = '';
  bool _copied = false;
  final List<Frame> _frames = [];

  void _collect(List<FrameTiming> timings) {
    for (final f in timings) {
      _frames.add(
        Frame(
          f.timestampInMicroseconds(FramePhase.vsyncStart),
          f.buildDuration.inMicroseconds / 1000,
          f.rasterDuration.inMicroseconds / 1000,
        ),
      );
    }
  }

  Future<void> _run() async {
    final info = await Device.info();
    if (!mounted) return;
    final view = View.of(context);
    final hz = view.display.refreshRate;
    final size = view.physicalSize;
    final lines = <String>[
      'Ananta spike, ${const String.fromEnvironment('MODE', defaultValue: 'release')} build',
      'phone: ${info['model']}, Android ${info['android']} (API ${info['sdk']}), ${info['abi']}',
      'screen: ${size.width.toInt()}x${size.height.toInt()} px at ${view.devicePixelRatio}x, ${hz.toStringAsFixed(0)} Hz',
      'cold start ms, newest last (process start to first frame): ${info['coldStarts']}',
      'frame budget: ${(1000 / hz).toStringAsFixed(1)} ms; times are median/p90/p99/worst',
    ];
    for (final segment in segments) {
      if (!mounted) return;
      setState(() => _current = segment);
      await Future<void>.delayed(_warmUp);
      _frames.clear();
      final (cpuBefore, _) = await Device.usage();
      SchedulerBinding.instance.addTimingsCallback(_collect);
      await Future<void>.delayed(_measure);
      final (cpuAfter, memory) = await Device.usage();
      // Timings are delivered in batches, so wait for the last one.
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      SchedulerBinding.instance.removeTimingsCallback(_collect);
      lines.add(
        '${summarise(segment.name, _frames, 1000 / hz)}, '
        'CPU ${(100 * (cpuAfter - cpuBefore) / _measure.inMilliseconds).toStringAsFixed(1)}% of one core, '
        'memory ${memory.toStringAsFixed(0)} MB',
      );
    }
    if (mounted) {
      setState(() {
        _current = null;
        _report = lines.join('\n');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final segment = _current;
    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Space.l),
          children: [
            Text('Measure this phone', style: Type.title),
            const SizedBox(height: Space.s),
            if (segment != null) ...[
              Text('Running: ${segment.name}. Leave the phone alone.', style: Type.body),
              const SizedBox(height: Space.l),
              KeyedSubtree(
                key: ValueKey(segment.name),
                child:
                    segment.build?.call() ??
                    FormFigure(
                      exercise: segment.exercise ?? Exercise.squat,
                      description: segment.name,
                      controls: false,
                    ),
              ),
            ] else ...[
              Text(
                'Takes about ${segments.length * 14} seconds. For cold start, close the app fully and reopen it '
                'three times before you run this.',
                style: Type.body,
              ),
              const SizedBox(height: Space.l),
              OutlineAction(label: 'Run measurements', onTap: _run),
              if (_report.isNotEmpty) ...[
                const SizedBox(height: Space.l),
                OutlineAction(
                  label: _copied ? 'Copied' : 'Copy results',
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: _report));
                    setState(() => _copied = true);
                  },
                ),
                const SizedBox(height: Space.l),
                Text(_report, style: Type.caption),
              ],
              const SizedBox(height: Space.l),
              OutlineAction(label: 'Back', onTap: () => Navigator.of(context).pop()),
            ],
          ],
        ),
      ),
    );
  }
}
