// Frame timing summaries. Pure Dart.
class Frame {
  const Frame(this.vsyncMicros, this.buildMs, this.rasterMs);
  final int vsyncMicros;
  final double buildMs, rasterMs;
}

double percentile(List<double> values, double p) {
  if (values.isEmpty) return 0;
  final sorted = [...values]..sort();
  return sorted[((sorted.length - 1) * p).round()];
}

/// One table row: frames per second, build and raster times, and the share of frames over budget.
String summarise(String name, List<Frame> frames, double budgetMs) {
  if (frames.length < 2) return '$name: ${frames.length} frames (nothing redrawn)';
  final span = (frames.last.vsyncMicros - frames.first.vsyncMicros) / 1e6;
  String times(List<double> v) =>
      '${percentile(v, 0.5).toStringAsFixed(1)}/${percentile(v, 0.9).toStringAsFixed(1)}/'
      '${percentile(v, 0.99).toStringAsFixed(1)}/${percentile(v, 1).toStringAsFixed(1)}';
  final late = frames.where((f) => f.buildMs > budgetMs || f.rasterMs > budgetMs).length;
  return '$name: ${frames.length} frames, ${((frames.length - 1) / span).toStringAsFixed(1)} fps, '
      'build ms ${times([for (final f in frames) f.buildMs])}, '
      'raster ms ${times([for (final f in frames) f.rasterMs])}, '
      'over budget ${(100 * late / frames.length).toStringAsFixed(1)}%';
}
