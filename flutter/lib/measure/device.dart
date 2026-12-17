// Numbers that only Android knows, read through a small platform channel (MainActivity.kt).
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

abstract final class Device {
  static const _channel = MethodChannel('ananta/device');

  /// Stores how long this cold start took, from process start to the first frame on screen.
  static Future<void> recordColdStart() async {
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    try {
      await _channel.invokeMethod<void>('recordColdStart');
    } on MissingPluginException {
      // Not running on Android.
    }
  }

  static Future<void> keepScreenOn(bool on) async {
    try {
      await _channel.invokeMethod<void>('keepScreenOn', on);
    } on MissingPluginException {
      // Not running on Android.
    }
  }

  static Future<Map<String, Object?>> info() async =>
      (await _channel.invokeMapMethod<String, Object?>('info')) ?? const {};

  /// CPU time used by the whole app so far (all threads), in ms, and its memory in MB.
  static Future<(int, double)> usage() async {
    final m = (await _channel.invokeMapMethod<String, Object?>('usage'))!;
    return (m['cpuMs']! as int, (m['pssKb']! as int) / 1024);
  }
}
