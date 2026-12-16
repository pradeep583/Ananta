// Critically damped spring (docs/decisions.md D3, amended 2026-12-16): no overshoot, no bounce.
import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/physics.dart';

abstract final class AkSpring {
  static const _mass = 1.0;
  // Stiffness 500 settles within 0.01 of the target in 300 ms; 420 takes about 320 ms.
  static const _stiffness = 500.0;

  /// Damping = 2 * sqrt(stiffness * mass): the critical value, so the curve never passes its target.
  static final critical = SpringDescription(
    mass: _mass,
    stiffness: _stiffness,
    damping: 2 * math.sqrt(_stiffness * _mass),
  );
}

/// Runs [c] to [target] on [AkSpring.critical], carrying over the controller's current velocity.
TickerFuture springTo(AnimationController c, double target) =>
    c.animateWith(SpringSimulation(AkSpring.critical, c.value, target, c.velocity));
