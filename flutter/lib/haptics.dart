// Where the app buzzes, from docs/design-system-v2.md: set done, rest over, a new best or level,
// and a deletion. Steppers, chips, switches and tabs are silent. One switch turns all of it off.
import 'package:flutter/services.dart';

abstract final class Haptics {
  /// Follows the Vibration switch in Settings.
  static bool on = true;

  /// A set done or deleted.
  static void tick() {
    if (on) HapticFeedback.lightImpact();
  }

  /// A new best, a new level, or everything deleted.
  static void click() {
    if (on) HapticFeedback.mediumImpact();
  }

  /// Half of the two pulses that end a rest.
  static void pulse() {
    if (on) HapticFeedback.vibrate();
  }
}
