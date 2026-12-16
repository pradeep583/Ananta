// Movements as data: two keyframes each, posed on the shared rig. Adding an exercise means adding
// an entry here, not drawing anything. Pure Dart.
//
// Angles are screen degrees: 0 points right (the way the figure faces), 90 down, -90 up. The first
// keyframe is where the effort ends (depth 0), the second the stretched position (depth 1).
import '../domain/exercises.dart';
import 'shapes.dart';

typedef Spot = (double, double);

/// How a two-part limb is placed.
sealed class Limb {
  const Limb();
}

/// The end of the limb (hand or ankle) goes to a point; the joint in between is worked out.
class Reach extends Limb {
  const Reach(this.x, this.y);
  final double x, y;
}

/// The two bones point in these directions.
class Angles extends Limb {
  const Angles(this.first, this.second);
  final double first, second;
}

class Key {
  const Key({required this.hip, required this.torso, required this.leg, required this.arm});

  final Spot hip;

  /// Direction from hip to shoulder.
  final double torso;
  final Limb leg, arm;
}

/// What moves with the figure besides its body.
enum Load { none, barbell, dumbbell, handle, barAtHip, roller, sled }

class Move {
  const Move(
    this.top,
    this.bottom, {
    this.load = Load.none,
    this.radius = 17,
    this.cableFrom,
    this.zoom = 1,
    this.setting = const [],
    this.backFoot,
    this.backTurn = 0,
    this.footTurn,
  });

  final Key top, bottom;
  final Load load;

  /// Plate or dumbbell radius.
  final double radius;

  /// A cable or lever from this point to the hand.
  final Spot? cableFrom;
  final double zoom;
  final List<Layer> setting;

  /// The far foot (start, end of the move) when it matters: a step-up's trailing leg, a rear foot on a bench.
  /// Drawn as a second leg behind the near one, turned [backTurn] degrees.
  final (Spot, Spot)? backFoot;
  final double backTurn;

  /// Fixes the near foot's angle (a kneeling or prone foot points back along the floor, not down).
  final double? footTurn;
}

// Common positions.
const _standHip = (150.0, 98.0);
const _feet = Reach(150, 204);
const _seatLegs = Angles(0, 90);
const _lieLegs = Reach(216, 204);
const _down = Angles(90, 90);

Key _standing(Limb arm, {double torso = -87}) => Key(hip: _standHip, torso: torso, leg: _feet, arm: arm);
Key _seated(Limb arm, {double torso = -92}) => Key(hip: (135, 152), torso: torso, leg: _seatLegs, arm: arm);
Key _lying(Limb arm) => Key(hip: (170, 151), torso: 180, leg: _lieLegs, arm: arm);

List<Layer> _seat() => [frame('M135 170 L135 214'), pad(box(108, 162, 56, 8))];
List<Layer> _flatBench() => [frame('M100 170 L100 214 M176 170 L176 214'), pad(box(86, 162, 100, 8))];
List<Layer> _post(double x, double top) => [frame('M$x 214 L$x $top')];

final Map<Exercise, Move> moves = {
  // Chest
  Exercise.pushUp: Move(
    const Key(hip: (143.7, 163.5), torso: -19, leg: Reach(43.5, 198), arm: Reach(196, 208)),
    const Key(hip: (149.2, 190), torso: -4.3, leg: Reach(43.5, 198), arm: Reach(196, 208)),
    zoom: 1.15,
    setting: [cloth('M39 196 C34 203 35 212 41 214 L53 214 C55 208 51 199 48 195 Z')],
  ),
  Exercise.dumbbellBench: Move(
    _lying(const Angles(-88, -92)),
    _lying(const Angles(40, -80)),
    load: Load.dumbbell,
    radius: 11,
    zoom: 1.2,
    setting: _flatBench(),
  ),
  Exercise.inclinePress: Move(
    const Key(hip: (160, 156), torso: -135, leg: _seatLegs, arm: Angles(-90, -90)),
    const Key(hip: (160, 156), torso: -135, leg: _seatLegs, arm: Angles(50, -80)),
    load: Load.dumbbell,
    radius: 11,
    setting: [frame('M150 172 L150 214'), frame('M163 172 L112 121', 9), pad(box(136, 167, 48, 8))],
  ),
  Exercise.chestPress: Move(
    _seated(const Angles(5, 0), torso: -95),
    _seated(const Angles(130, -10), torso: -95),
    load: Load.handle,
    cableFrom: (232, 36),
    setting: [..._seat(), frame('M118 166 L108 92', 9), ..._post(234, 34)],
  ),
  Exercise.dips: Move(
    const Key(hip: (142.6, 107), torso: -80, leg: Angles(100, 180), arm: Reach(152, 118)),
    const Key(hip: (156.6, 145), torso: -70, leg: Angles(108, 208), arm: Reach(152, 118)),
    setting: [frame('M138 121 L206 121'), ..._post(204, 121)],
  ),

  // Back
  Exercise.pullUp: Move(
    const Key(hip: (144, 80), torso: -90, leg: Angles(80, 172), arm: Reach(158, 0)),
    const Key(hip: (158, 118), torso: -90, leg: Angles(88, 182), arm: Reach(158, 0)),
    zoom: 0.8,
    setting: [frame('M248 214 L248 -8 L158 0'), pad(circle(158, 0, 5))],
  ),
  Exercise.seatedRow: Move(
    const Key(hip: (118, 168), torso: -95, leg: Angles(-20, 35), arm: Angles(135, 5)),
    const Key(hip: (118, 168), torso: -72, leg: Angles(-20, 35), arm: Angles(25, 5)),
    load: Load.handle,
    cableFrom: (268, 140),
    setting: [frame('M118 186 L118 214'), pad(box(94, 180, 60, 8)), frame('M220 176 L220 214', 9), ..._post(270, 132)],
  ),
  Exercise.straightArmPulldown: Move(
    _standing(const Angles(100, 100), torso: -72),
    _standing(const Angles(-30, -30), torso: -72),
    load: Load.handle,
    cableFrom: (240, -10),
    zoom: 0.85,
    setting: _post(244, -14),
  ),
  Exercise.dumbbellRow: const Move(
    Key(hip: (140, 110), torso: -15, leg: _feet, arm: Angles(160, 80)),
    Key(hip: (140, 110), torso: -15, leg: _feet, arm: _down),
    load: Load.dumbbell,
    radius: 10,
  ),
  Exercise.backExtension: Move(
    const Key(hip: (164, 110), torso: -45, leg: Angles(135, 135), arm: Angles(100, -30)),
    const Key(hip: (164, 110), torso: 35, leg: Angles(135, 135), arm: Angles(180, 50)),
    setting: [frame('M154 140 L154 214'), frame('M168 126 L138 156', 11), ..._post(82, 182)],
  ),
  Exercise.facePull: Move(
    _standing(const Angles(180, -30)),
    _standing(const Angles(0, 0)),
    load: Load.handle,
    cableFrom: (252, 30),
    setting: _post(254, 24),
  ),

  // Shoulders
  Exercise.dumbbellPress: Move(
    _seated(const Angles(-90, -90)),
    _seated(const Angles(75, -85)),
    load: Load.dumbbell,
    radius: 11,
    zoom: 0.9,
    setting: [..._seat(), frame('M119 166 L119 100', 9)],
  ),
  Exercise.lateralRaise: Move(_standing(const Angles(5, 5)), _standing(_down), load: Load.dumbbell, radius: 8),
  Exercise.frontRaise: Move(_standing(const Angles(0, 0)), _standing(_down), load: Load.dumbbell, radius: 9),

  // Arms
  Exercise.hammerCurl: Move(
    _standing(const Angles(88, -60)),
    _standing(const Angles(88, 88)),
    load: Load.dumbbell,
    radius: 9,
  ),
  Exercise.cableCurl: Move(
    _standing(const Angles(88, -60)),
    _standing(const Angles(88, 80)),
    load: Load.handle,
    cableFrom: (214, 208),
    setting: _post(216, 196),
  ),
  Exercise.pushdown: Move(
    _standing(const Angles(92, 85), torso: -80),
    _standing(const Angles(92, -20), torso: -80),
    load: Load.handle,
    cableFrom: (206, 6),
    setting: _post(212, 2),
  ),
  Exercise.overheadExtension: Move(
    _standing(const Angles(-95, -90)),
    _standing(const Angles(-95, -230)),
    load: Load.dumbbell,
    radius: 10,
    zoom: 0.8,
  ),
  Exercise.skullCrusher: Move(
    _lying(const Angles(-95, -90)),
    _lying(const Angles(-95, -190)),
    load: Load.barbell,
    radius: 11,
    zoom: 1.2,
    setting: _flatBench(),
  ),

  // Legs
  Exercise.legPress: Move(
    const Key(hip: (120, 170), torso: -150, leg: Reach(204, 112), arm: Angles(80, 20)),
    const Key(hip: (120, 170), torso: -150, leg: Reach(168, 140), arm: Angles(80, 20)),
    load: Load.sled,
    setting: [frame('M130 186 L130 214'), frame('M126 186 L62 150', 11), pad(box(104, 182, 44, 8))],
  ),
  Exercise.romanianDeadlift: const Move(
    Key(hip: _standHip, torso: -87, leg: _feet, arm: _down),
    Key(hip: (122, 108), torso: -10, leg: _feet, arm: _down),
    load: Load.barbell,
    radius: 15,
  ),
  Exercise.hipThrust: Move(
    const Key(hip: (160, 150), torso: 180, leg: Reach(214, 204), arm: Reach(158, 140)),
    const Key(hip: (152, 188), torso: 220, leg: Reach(214, 204), arm: Reach(152, 174)),
    load: Load.barAtHip,
    setting: [pad(box(70, 163, 42, 10)), frame('M80 173 L80 214 M102 173 L102 214')],
  ),
  Exercise.gobletSquat: const Move(
    Key(hip: _standHip, torso: -87, leg: _feet, arm: Angles(80, -55)),
    Key(hip: (122, 160), torso: -65, leg: _feet, arm: Angles(65, -70)),
    load: Load.dumbbell,
    radius: 10,
  ),
  Exercise.legExtension: Move(
    const Key(hip: (128, 140), torso: -100, leg: Angles(0, 8), arm: Angles(95, 60)),
    const Key(hip: (128, 140), torso: -100, leg: Angles(0, 100), arm: Angles(95, 60)),
    load: Load.roller,
    setting: [frame('M135 158 L135 214'), pad(box(108, 152, 72, 8)), frame('M112 156 L100 84', 9)],
  ),
  Exercise.legCurl: Move(
    const Key(hip: (150, 140), torso: 0, leg: Angles(180, 300), arm: Angles(80, 10)),
    const Key(hip: (150, 140), torso: 0, leg: Angles(180, 180), arm: Angles(80, 10)),
    load: Load.roller,
    setting: [frame('M110 160 L110 214 M200 160 L200 214'), pad(box(92, 152, 124, 8))],
  ),

  // Added later
  Exercise.cableFly: Move(
    _standing(const Angles(5, 0)),
    _standing(const Angles(150, 140)),
    load: Load.handle,
    cableFrom: (246, 70),
    setting: _post(248, 64),
  ),
  Exercise.pecDeck: Move(
    _seated(const Angles(5, 0), torso: -95),
    _seated(const Angles(140, 110), torso: -95),
    setting: [..._seat(), frame('M118 166 L108 92', 9)],
  ),
  Exercise.inclinePushUp: Move(
    const Key(hip: (151.4, 144.3), torso: -30.5, leg: Reach(60, 198), arm: Reach(196, 178)),
    const Key(hip: (162.4, 170.6), torso: -15, leg: Reach(60, 198), arm: Reach(196, 178)),
    zoom: 1.1,
    setting: [pad(box(184, 178, 44, 8)), frame('M190 186 L190 214 M222 186 L222 214')],
  ),
  Exercise.dumbbellFly: Move(
    _lying(const Angles(-88, -92)),
    _lying(const Angles(125, 110)),
    load: Load.dumbbell,
    radius: 11,
    zoom: 1.2,
    setting: _flatBench(),
  ),
  Exercise.chestSupportedRow: Move(
    const Key(hip: (118, 168), torso: -82, leg: Angles(-20, 35), arm: Angles(135, 5)),
    const Key(hip: (118, 168), torso: -82, leg: Angles(-20, 35), arm: Angles(25, 5)),
    load: Load.handle,
    cableFrom: (268, 140),
    setting: [frame('M118 186 L118 214'), pad(box(94, 180, 60, 8)), ..._post(270, 132)],
  ),
  Exercise.invertedRow: Move(
    const Key(hip: (146.7, 159.3), torso: -21.4, leg: Reach(48, 198), arm: Reach(196, 118)),
    const Key(hip: (153.3, 185.2), torso: -6.9, leg: Reach(48, 198), arm: Reach(196, 118)),
    zoom: 1.1,
    setting: [frame('M250 214 L250 118 L190 118')],
  ),
  Exercise.dumbbellPullover: Move(
    _lying(const Angles(-90, -90)),
    _lying(const Angles(170, 175)),
    load: Load.dumbbell,
    radius: 11,
    zoom: 1.2,
    setting: _flatBench(),
  ),
  Exercise.reverseFly: const Move(
    Key(hip: (140, 110), torso: -15, leg: _feet, arm: Angles(120, 100)),
    Key(hip: (140, 110), torso: -15, leg: _feet, arm: _down),
    load: Load.dumbbell,
    radius: 8,
  ),
  Exercise.machineShoulderPress: Move(
    _seated(const Angles(-85, -90)),
    _seated(const Angles(30, -85)),
    zoom: 0.9,
    setting: [..._seat(), frame('M119 166 L119 100', 9)],
  ),
  Exercise.arnoldPress: Move(
    _seated(const Angles(-90, -90)),
    _seated(const Angles(60, -100)),
    load: Load.dumbbell,
    radius: 11,
    zoom: 0.9,
    setting: [..._seat(), frame('M119 166 L119 100', 9)],
  ),
  Exercise.preacherCurl: Move(
    _seated(const Angles(50, -110)),
    _seated(const Angles(50, 60)),
    load: Load.barbell,
    radius: 8,
    setting: [..._seat(), frame('M172 128 L206 166', 9)],
  ),
  Exercise.concentrationCurl: Move(
    _seated(const Angles(75, -70), torso: -60),
    _seated(const Angles(75, 75), torso: -60),
    load: Load.dumbbell,
    radius: 8,
    setting: _seat(),
  ),
  Exercise.closeGripPushUp: Move(
    const Key(hip: (143.7, 163.5), torso: -19, leg: Reach(43.5, 198), arm: Reach(196, 208)),
    const Key(hip: (149.2, 190), torso: -4.3, leg: Reach(43.5, 198), arm: Reach(196, 208)),
    zoom: 1.15,
    setting: [cloth('M39 196 C34 203 35 212 41 214 L53 214 C55 208 51 199 48 195 Z')],
  ),
  Exercise.dumbbellKickback: const Move(
    Key(hip: (140, 110), torso: -15, leg: _feet, arm: Angles(165, 165)),
    Key(hip: (140, 110), torso: -15, leg: _feet, arm: Angles(165, 90)),
    load: Load.dumbbell,
    radius: 8,
  ),
  Exercise.deadBug: const Move(
    Key(hip: (160, 199), torso: 180, leg: Angles(-90, 0), arm: Angles(-90, -90)),
    Key(hip: (160, 199), torso: 180, leg: Angles(-12, -6), arm: Angles(-180, -180)),
    zoom: 1.1,
  ),
  Exercise.gluteBridge: const Move(
    Key(hip: (158, 170), torso: 147.5, leg: Reach(214, 204), arm: Angles(20, 0)),
    Key(hip: (160, 199), torso: 180, leg: Reach(214, 204), arm: Angles(20, 0)),
    zoom: 1.2,
  ),
  Exercise.wallSit: Move(
    const Key(hip: (112, 152), torso: -90, leg: _seatLegs, arm: Angles(20, 10)),
    const Key(hip: (112, 152), torso: -90, leg: _seatLegs, arm: Angles(25, 10)),
    setting: [frame('M96 214 L96 30', 9)],
  ),
  Exercise.bodyweightSquat: const Move(
    Key(hip: _standHip, torso: -87, leg: _feet, arm: Angles(0, 0)),
    Key(hip: (122, 160), torso: -65, leg: _feet, arm: Angles(0, 0)),
  ),
  Exercise.hangingKneeRaise: Move(
    const Key(hip: (158, 116), torso: -90, leg: Angles(10, 100), arm: Reach(158, 0)),
    const Key(hip: (158, 116), torso: -90, leg: Angles(88, 92), arm: Reach(158, 0)),
    zoom: 0.8,
    setting: [frame('M248 214 L248 -8 L158 0'), pad(circle(158, 0, 5))],
  ),

  // Core
  Exercise.crunch: const Move(
    Key(hip: (160, 199), torso: 215, leg: Reach(214, 204), arm: Angles(0, 210)),
    Key(hip: (160, 199), torso: 180, leg: Reach(214, 204), arm: Angles(-40, 180)),
    zoom: 1.2,
  ),
  Exercise.legRaise: const Move(
    Key(hip: (160, 199), torso: 180, leg: Angles(-80, -80), arm: Angles(20, 0)),
    Key(hip: (160, 199), torso: 180, leg: Angles(-6, -6), arm: Angles(20, 0)),
    zoom: 1.1,
  ),

  // Added in R4
  Exercise.benchDip: Move(
    const Key(hip: (150, 164), torso: -85, leg: Reach(248, 204), arm: Reach(122, 160)),
    const Key(hip: (150, 188), torso: -85, leg: Reach(248, 204), arm: Reach(122, 160)),
    zoom: 0.95,
    setting: [pad(box(54, 162, 82, 8)), frame('M62 170 L62 214 M128 170 L128 214')],
  ),
  Exercise.superman: Move(
    const Key(hip: (130, 197), torso: -12, leg: Angles(192, 192), arm: Angles(-16, -16)),
    const Key(hip: (130, 199), torso: 0, leg: Angles(180, 180), arm: Angles(0, 0)),
    zoom: 1.05,
    footTurn: 170,
  ),
  Exercise.birdDog: Move(
    const Key(hip: (146, 146), torso: 0, leg: Angles(90, 170), arm: Angles(90, 90)),
    const Key(hip: (146, 146), torso: 0, leg: Angles(184, 186), arm: Angles(-3, -3)),
    footTurn: 175,
  ),
  Exercise.cableCrunch: Move(
    const Key(hip: (150, 151), torso: -85, leg: Angles(90, 172), arm: Angles(45, -80)),
    const Key(hip: (150, 151), torso: -25, leg: Angles(90, 172), arm: Angles(60, -60)),
    load: Load.handle,
    cableFrom: (250, 20),
    footTurn: 175,
    setting: _post(252, 14),
  ),
  Exercise.stepUp: Move(
    const Key(hip: (178, 66), torso: -88, leg: Reach(178, 170), arm: _down),
    const Key(hip: (150, 100), torso: -80, leg: Reach(178, 170), arm: _down),
    zoom: 0.85,
    backFoot: ((160, 150), (130, 204)),
    setting: [pad(box(150, 180, 56, 34))],
  ),
  Exercise.bulgarianSplitSquat: Move(
    const Key(hip: (165, 104), torso: -88, leg: Reach(190, 204), arm: _down),
    const Key(hip: (168, 146), torso: -80, leg: Reach(190, 204), arm: _down),
    backFoot: ((84, 162), (84, 162)),
    backTurn: 60,
    setting: [pad(box(46, 172, 66, 8)), frame('M54 180 L54 214 M104 180 L104 214')],
  ),
};
