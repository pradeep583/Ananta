// Side-view kinematics. Pure Dart. Stage units: 320 x 230, y grows downwards, angles in degrees.
import 'dart:math' as math;

const stageWidth = 320.0;
const stageHeight = 230.0;

/// One full repetition.
const cycle = Duration(milliseconds: 3600);

/// Where a body part's own origin sits, and how it is turned.
class Placed {
  const Placed(this.x, this.y, [this.degrees = 0]);
  final double x, y, degrees;
  static const none = Placed(0, 0);
}

double _rad(double d) => d * math.pi / 180;
double _deg(double r) => r * 180 / math.pi;
double _ease(double t) => (1 - math.cos(math.pi * t)) / 2;
(double, double) _along(double x, double y, double length, double degrees) =>
    (x + length * math.cos(_rad(degrees)), y + length * math.sin(_rad(degrees)));

/// 0 is the start position, 1 the bottom: lower, pause, drive up, stand.
double depthAt(double t) {
  if (t < 0.42) return _ease(t / 0.42);
  if (t < 0.52) return 1;
  if (t < 0.85) return 1 - _ease((t - 0.52) / 0.33);
  return 0;
}

/// Strength of the muscle highlight: full on the way up, softer elsewhere.
double effortAt(double t) {
  if (t < 0.42) return 0.7 + 0.15 * _ease(t / 0.42);
  if (t < 0.52) return 0.85 + 0.15 * ((t - 0.42) / 0.1);
  if (t < 0.85) return 1;
  return 1 - 0.3 * _ease((t - 0.85) / 0.15);
}

class SquatPose {
  const SquatPose(this.shank, this.thigh, this.torso);
  final Placed shank, thigh, torso;

  static const ankleX = 150.0, ankleY = 204.0;
  static const shankLength = 52.0, thighLength = 54.0;

  /// Where the bar rests in torso coordinates, and the x it travels straight up and down on.
  static const barAlong = 58.0, barBack = 9.0, barX = 154.0;

  static SquatPose at(double depth) {
    final shankAngle = -90 + 32 * depth;
    final thighAngle = -90 - 95 * depth;
    final (kneeX, kneeY) = _along(ankleX, ankleY, shankLength, shankAngle);
    final (hipX, hipY) = _along(kneeX, kneeY, thighLength, thighAngle);
    // Lean the torso exactly far enough to keep the bar over the middle of the foot.
    final lean =
        math.atan2(barBack, barAlong) + math.asin((barX - hipX) / math.sqrt(barAlong * barAlong + barBack * barBack));
    return SquatPose(
      Placed(ankleX, ankleY, shankAngle),
      Placed(kneeX, kneeY, thighAngle),
      Placed(hipX, hipY, -90 + _deg(lean)),
    );
  }
}

class BenchPose {
  const BenchPose(this.upperArm, this.forearm, this.plate);
  final Placed upperArm, forearm, plate;

  static const shoulderX = 112.0, shoulderY = 150.0;
  static const upperLength = 36.0, foreLength = 34.0;

  static BenchPose at(double depth) {
    final handX = shoulderX - 2 + 28 * depth;
    final handY = shoulderY - 69 + 51 * depth;
    final dx = handX - shoulderX, dy = handY - shoulderY;
    final distance = math.min(math.sqrt(dx * dx + dy * dy), upperLength + foreLength - 0.01);
    final spread = math.acos(
      (upperLength * upperLength + distance * distance - foreLength * foreLength) / (2 * upperLength * distance),
    );
    final upperAngle = _deg(math.atan2(dy, dx) + spread);
    final (elbowX, elbowY) = _along(shoulderX, shoulderY, upperLength, upperAngle);
    return BenchPose(
      Placed(shoulderX, shoulderY, upperAngle),
      Placed(elbowX, elbowY, _deg(math.atan2(handY - elbowY, handX - elbowX))),
      Placed(handX, handY),
    );
  }
}
