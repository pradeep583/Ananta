// Spike only: builds the Rive version of the figure from the same shapes and poses the painter uses.
//
//   dart run tool/make_rive.dart        writes rive/scene.rml
//   rive rive --publish                 signs and writes the .riv (needs `rive login`)
//
// Rive's own converter (`rive svg`) turns the shapes into markup; this adds the motion. Colours are
// the light theme's, because a .riv file does not read the app's tokens without data binding.
import 'dart:io';
import 'dart:math' as math;

import 'package:ananta/figure/pose.dart';
import 'package:ananta/figure/scene.dart';

const _colours = {
  Tone.skin: '#7F7D79',
  Tone.ink: '#161513',
  Tone.accent: '#E8541E',
  Tone.floor: '#7E776C',
  Tone.pad: '#EAE5DA',
  Tone.ground: '#F4F1EA',
};

const _fps = 60;
const _step = 3;

String _svg(Exercise exercise) {
  final zoom = zoomOf(exercise);
  final out = StringBuffer('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 230">');
  out.write(
    '<g id="zoom" transform="translate($zoomAnchorX $zoomAnchorY) scale($zoom) '
    'translate(${-zoomAnchorX} ${-zoomAnchorY})">',
  );
  for (final part in sceneOf(exercise)) {
    out.write('<g id="${part.name}">');
    for (final layer in part.layers) {
      out.write(
        '<path d="${layer.d}" fill="${layer.fill == null ? 'none' : _colours[layer.fill]}" '
        'fill-opacity="${layer.alpha}"',
      );
      if (layer.stroke != null) {
        out.write(
          ' stroke="${_colours[layer.stroke]}" stroke-width="${layer.width}" '
          'stroke-opacity="${layer.alpha}" stroke-linecap="round"',
        );
      }
      out.write('/>');
    }
    out.write('</g>');
  }
  out.write('</g></svg>');
  return out.toString();
}

String _keys(int property, double Function(double t) value) {
  final frames = cycle.inMilliseconds * _fps ~/ 1000;
  final out = StringBuffer('<KeyedProperty propertyKey="$property">');
  for (var frame = 0; frame <= frames; frame += _step) {
    out.write(
      '<KeyFrameDouble value="${value(frame / frames).toStringAsFixed(4)}" frame="$frame" interpolationType="linear"/>',
    );
  }
  out.write('</KeyedProperty>');
  return out.toString();
}

void main() {
  final rive = '${Platform.environment['USERPROFILE'] ?? Platform.environment['HOME']}/.rive/bin/rive';
  final work = Directory.systemTemp.createTempSync('ananta-rive');
  final artboards = StringBuffer();

  for (final (index, exercise) in const [Exercise.squat, Exercise.bench].indexed) {
    final name = exercise == Exercise.squat ? 'Squat' : 'Bench';
    final svg = File('${work.path}/$name.svg')..writeAsStringSync(_svg(exercise));
    final result = Process.runSync(rive, ['svg', svg.path], workingDirectory: work.path);
    if (result.exitCode != 0) throw StateError('rive svg failed: ${result.stdout}${result.stderr}');
    var board = File('${work.path}/$name.rml').readAsStringSync();
    board = board.substring(board.indexOf('<Artboard'), board.lastIndexOf('</Artboard>'));

    final space = index + 1;
    final keyed = StringBuffer();
    var next = 10;
    for (final part in sceneOf(exercise)) {
      if (part.at == null && !part.effort) continue;
      final id = '$space:${next++}';
      final tag = RegExp('<Node([^>]*)name="${part.name}"');
      if (!tag.hasMatch(board)) throw StateError('no node for ${part.name}');
      board = board.replaceFirstMapped(tag, (m) => '<Node id="$id"${m[1]}name="${part.name}"');
      keyed.write('<KeyedObject objectId="$id">');
      if (part.at case final at?) {
        keyed
          ..write(_keys(13, (t) => at(depthAt(t)).x))
          ..write(_keys(14, (t) => at(depthAt(t)).y))
          ..write(_keys(15, (t) => at(depthAt(t)).degrees * math.pi / 180));
      }
      if (part.effort) keyed.write(_keys(18, effortAt));
      keyed.write('</KeyedObject>');
    }

    board = board
        .replaceFirst(RegExp(r'name="[^"]*" id="[^"]*"'), 'name="$name" id="$space:1"')
        .replaceFirst('<Artboard', '<Artboard defaultStateMachineId="$space:2"');
    artboards.write('''
$board
    <StateMachine name="Loop" id="$space:2">
      <StateMachineLayer name="Layer 1">
        <AnyState/>
        <ExitState/>
        <EntryState><StateTransition stateToId="$space:3"/></EntryState>
        <AnimationState animationId="$space:4" id="$space:3"/>
      </StateMachineLayer>
    </StateMachine>
    <LinearAnimation name="Rep" loopValue="loop" duration="${cycle.inMilliseconds * _fps ~/ 1000}" id="$space:4">
      $keyed
    </LinearAnimation>
</Artboard>
''');
  }

  Directory('rive').createSync();
  File('rive/scene.rml').writeAsStringSync('<Rive version="1" kind="fragment">\n$artboards</Rive>\n');
  File('rive/rive.yaml').writeAsStringSync('name: figure\n');
  work.deleteSync(recursive: true);
  stdout.writeln('wrote rive/scene.rml');
}
