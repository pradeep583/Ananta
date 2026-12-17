import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:ananta/design/design.dart';
import 'package:ananta/design/body_art.dart';
import 'package:ananta/domain/difficulty.dart';
import 'package:ananta/domain/muscle_groups.dart';
import 'package:ananta/tokens.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _combos = [
  (AppStyle.chalk, Brightness.light),
  (AppStyle.chalk, Brightness.dark),
  (AppStyle.mitti, Brightness.light),
  (AppStyle.mitti, Brightness.dark),
];

Widget host(AppStyle style, Brightness b, double scale, Widget child) => MediaQuery(
  data: MediaQueryData(size: const Size(360, 740), platformBrightness: b, textScaler: TextScaler.linear(scale)),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: StyleScope(
      style: style,
      child: ColoredBox(
        color: Tokens.resolve(style, b).bg,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 360, child: SingleChildScrollView(child: child)),
        ),
      ),
    ),
  ),
);

void main() {
  group('springs', () {
    test('critical spring never overshoots and settles within 300 ms', () {
      final sim = SpringSimulation(AkSpring.critical, 0, 1, 0);
      expect(AkSpring.critical.damping, closeTo(2 * math.sqrt(AkSpring.critical.stiffness), 1e-9));
      var peak = 0.0;
      for (var ms = 0; ms <= 1000; ms += 2) {
        peak = math.max(peak, sim.x(ms / 1000));
      }
      expect(peak, lessThanOrEqualTo(1.0001));
      expect((sim.x(0.3) - 1).abs(), lessThan(0.01));
    });

    testWidgets('press release never scales above 1', (tester) async {
      await tester.pumpWidget(host(AppStyle.chalk, Brightness.light, 1.0, AkButton(label: 'Go', onPressed: () {})));
      double scale() => tester.widget<ScaleTransition>(find.byType(ScaleTransition)).scale.value;
      final g = await tester.startGesture(tester.getCenter(find.text('Go')));
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump(const Duration(milliseconds: 120));
      expect(scale(), closeTo(0.97, 1e-3));
      await g.up();
      var peak = 0.0;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        peak = math.max(peak, scale());
      }
      expect(peak, lessThanOrEqualTo(1.0 + 1e-3));
      expect(scale(), closeTo(1, 1e-3));
    });

    testWidgets('reduced motion: press does not scale', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: host(AppStyle.chalk, Brightness.light, 1.0, AkButton(label: 'Go', onPressed: () {})),
        ),
      );
      final g = await tester.startGesture(tester.getCenter(find.text('Go')));
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.widget<ScaleTransition>(find.byType(ScaleTransition)).scale.value, 1);
      await g.up();
    });

    testWidgets('tab pill springs without overshoot; reduced motion jumps', (tester) async {
      double pillX() {
        final t = tester.widgetList<Transform>(
          find.descendant(of: find.byType(AkTabBar), matching: find.byType(Transform)),
        );
        return t.first.transform.getTranslation().x;
      }

      Widget bar(int i, {bool still = false}) => host(
        AppStyle.chalk,
        Brightness.light,
        1.0,
        MediaQuery(
          data: MediaQueryData(size: const Size(360, 740), disableAnimations: still),
          child: AkTabBar(index: i, onTap: (_) {}),
        ),
      );
      await tester.pumpWidget(bar(0));
      final start = pillX();
      await tester.pumpWidget(bar(3));
      var peak = 0.0, prev = start;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final x = pillX();
        expect(x, greaterThanOrEqualTo(prev - 1e-6));
        prev = x;
        peak = x;
      }
      await tester.pumpAndSettle();
      final end = pillX();
      expect(peak, lessThanOrEqualTo(end + 0.01));
      expect(end, greaterThan(start + 200));

      await tester.pumpWidget(bar(0, still: true));
      await tester.pumpWidget(bar(2, still: true));
      expect(pillX(), closeTo(start + 2 * 90, 0.5));
    });

    testWidgets('difficulty tile settles with no overshoot; reduced motion jumps', (tester) async {
      Widget row(Difficulty? d, {bool still = false}) => MediaQuery(
        data: MediaQueryData(size: const Size(360, 740), disableAnimations: still),
        child: host(AppStyle.chalk, Brightness.light, 1.0, DifficultyRow(selected: d, onSelect: (_) {})),
      );
      double biggest() => tester
          .widgetList<Transform>(find.descendant(of: find.byType(DifficultyRow), matching: find.byType(Transform)))
          .map((t) => t.transform.getMaxScaleOnAxis())
          .reduce(math.max);
      await tester.pumpWidget(row(null));
      await tester.pumpWidget(row(Difficulty.good));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(biggest(), lessThanOrEqualTo(1.0 + 1e-3));
      }
      await tester.pumpWidget(row(null, still: true));
      await tester.pumpWidget(row(Difficulty.hard, still: true));
      expect(biggest(), closeTo(1, 1e-9));
    });
  });

  test('54 icons', () => expect(AkIcon.values.length, 54));

  test('the seven muscle icons are body crops with a filled region (D16)', () {
    for (final g in MuscleGroup7.values) {
      final crop = bodyCrops[g]!;
      expect((crop.front ? frontRegions : backRegions)[g], isNotEmpty, reason: g.name);
      expect(AkIconGeometry.bounds(AkIcon.values.asNameMap()[g.name]!), const Rect.fromLTRB(2, 2, 22, 22));
    }
    expect(AkIcon.settings.label, 'Settings');
  });

  // U1: Chalk tones changed to the three-step tonal set (docs/ux-upgrade.md section 4).
  test('Tokens.of returns the Chalk+ values', () {
    expect(Tokens.light.bg, const Color(0xFFEDE9DF));
    expect(Tokens.light.surface, const Color(0xFFFBF9F4));
    expect(Tokens.light.pressed, const Color(0xFFE4DFD2));
    expect(Tokens.dark.surface, const Color(0xFF1C1A18));
    expect(Tokens.dark.pressed, const Color(0xFF26231F));
    expect(Tokens.light.accent, const Color(0xFFE8541E));
    expect(Tokens.light.onAccent, const Color(0xFF161513));
    expect(Tokens.light.accentLine, const Color(0xFFC94314));
    expect(Tokens.dark.bg, const Color(0xFF121110));
    expect(Tokens.dark.accentLine, const Color(0xFFFF6B2C));
    expect(Tokens.dark.accent, const Color(0xFFFF6B2C));
    expect(Tokens.resolve(AppStyle.chalk, Brightness.light), same(Tokens.light));
    expect(Tokens.resolve(AppStyle.chalk, Brightness.dark), same(Tokens.dark));
  });

  testWidgets('Tokens.of uses Chalk for the phone brightness', (tester) async {
    late Tokens seen;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(platformBrightness: Brightness.dark),
        child: Builder(
          builder: (c) {
            seen = Tokens.of(c);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen, same(Tokens.dark));
  });

  test('fill ramp runs from pressed to accent', () {
    final t = Tokens.mittiDark;
    expect(t.fill(0), t.pressed);
    expect(t.fill(4), t.accent);
    expect(t.fill(2), Color.lerp(t.pressed, t.accent, 0.4));
  });

  test('shape tokens per style', () {
    expect(Tokens.light.radiusPanel, 24);
    expect(Tokens.light.radiusHero, 28);
    expect(Tokens.light.radiusButton, 28);
    expect(Tokens.light.radiusSheet, 28);
    expect(Tokens.light.panelKind, PanelKind.tonal);
    expect(Tokens.mittiLight.radiusPanel, 28);
    expect(Tokens.mittiLight.radiusHero, 32);
    expect(Tokens.mittiLight.radiusButton, 28);
    expect(Tokens.mittiLight.radiusSheet, 32);
    expect(Tokens.mittiLight.panelKind, PanelKind.tonal);
    expect(Type.hero.fontSize, 52);
    expect(Type.big.fontSize, 40);
  });

  group('icons', () {
    for (final icon in AkIcon.values) {
      test('${icon.name} lies inside the live area', () {
        final b = AkIconGeometry.bounds(icon);
        expect(b.left, greaterThanOrEqualTo(AkIconGeometry.liveMin - 1e-6), reason: '$b');
        expect(b.top, greaterThanOrEqualTo(AkIconGeometry.liveMin - 1e-6), reason: '$b');
        expect(b.right, lessThanOrEqualTo(AkIconGeometry.liveMax + 1e-6), reason: '$b');
        expect(b.bottom, lessThanOrEqualTo(AkIconGeometry.liveMax + 1e-6), reason: '$b');
      });
    }

    for (final (style, b) in _combos) {
      testWidgets('all icons build, $style $b', (tester) async {
        await tester.pumpWidget(
          host(
            style,
            b,
            1.0,
            Wrap(children: [for (final i in AkIcon.values) Ico(i, size: 24, semanticLabel: i.label)]),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(Ico), findsNWidgets(54));
      });
    }

    testWidgets('stroke is size / 12 and joins follow the style', (tester) async {
      for (final size in [20.0, 24.0, 32.0]) {
        await tester.pumpWidget(host(AppStyle.chalk, Brightness.light, 1.0, Ico(AkIcon.check, size: size)));
        final p =
            tester
                    .widget<CustomPaint>(find.descendant(of: find.byType(Ico), matching: find.byType(CustomPaint)))
                    .painter!
                as AkIconPainter;
        expect(p.strokeAt(size), closeTo(size / 12, 1e-9));
        expect(p.round, isFalse);
      }
      await tester.pumpWidget(host(AppStyle.mitti, Brightness.light, 1.0, const Ico(AkIcon.check)));
      final p =
          tester.widget<CustomPaint>(find.descendant(of: find.byType(Ico), matching: find.byType(CustomPaint))).painter!
              as AkIconPainter;
      expect(p.round, isTrue);
    });

    testWidgets('semantic label is exposed, decorative is hidden', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(AppStyle.chalk, Brightness.light, 1.0, const Ico(AkIcon.check, semanticLabel: 'Done')),
      );
      expect(find.bySemanticsLabel('Done'), findsOneWidget);
      await tester.pumpWidget(host(AppStyle.chalk, Brightness.light, 1.0, const Ico(AkIcon.check)));
      expect(find.bySemanticsLabel('Done'), findsNothing);
      handle.dispose();
    });
  });

  Map<String, Widget> components() => {
    'AkButton primary': AkButton(label: 'Start workout', onPressed: () {}),
    'AkButton in a hero': AkHero(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Legs'),
          AkButton(label: 'Start workout', onPressed: () {}),
        ],
      ),
    ),
    'AkStat': const AkStat(big: '+7.5 kg', caption: 'Strength, 4 weeks', accent: true),
    'AkPill': Wrap(
      children: [
        AkPill(label: 'Four weeks', selected: true, onTap: () {}),
        AkPill(label: 'Three months', onTap: () {}),
        const AkPill.small(label: 'Gold'),
      ],
    ),
    'AkRestBar': AkRestBar(
      left: const Duration(seconds: 72),
      total: const Duration(seconds: 90),
      onMinus: () {},
      onPlus: () {},
      onSkip: () {},
    ),
    'AkBar zero': const AkBar(value: 0, count: '0 of 15 sets'),
    'AkButton outline': AkButton(label: 'Add exercise', primary: false, icon: AkIcon.add, onPressed: () {}),
    'SetTile': SetTile(number: 3, kg: 40, reps: 8, difficulty: Difficulty.good, done: true, onTick: () {}),
    'SetTile open': SetTile(number: 12, kg: 102.5, reps: 10, onTick: () {}),
    'DifficultyRow': DifficultyRow(selected: Difficulty.hard, onSelect: (_) {}),
    'MuscleCard': MuscleCard(
      icon: AkIcon.chest,
      name: 'Chest',
      level: 7,
      progress: 0.5,
      count: '7 of 15 sets',
      onTap: () {},
    ),
    'DeltaChip up': const DeltaChip(kg: 7.5),
    'DeltaChip same': const DeltaChip(kg: 0),
    'DeltaChip less': const DeltaChip(kg: -2.5),
    'AkBar': const AkBar(value: 0.47, count: '7 of 15 sets'),
    'RankBadge': const RankBadge(rank: 2, level: 7),
    'FuelCard': FuelCard(title: 'Before the workout', line: 'Banana and curd', icon: AkIcon.preWorkout, onSkip: () {}),
    'FactStrip': FactStrip(line: 'Sleep helps muscles recover.', onHide: () {}),
    'QuestCard': QuestCard(line: 'Finish one set of squats.', onTick: () {}, onDismiss: () {}),
    'Skeleton': const Column(children: [Skeleton(height: 24), SizedBox(height: 8), Skeleton(width: 200)]),
    'AkTabBar': AkTabBar(index: 1, onTap: (_) {}),
  };

  group('components build without overflow', () {
    for (final (style, b) in _combos) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('$style $b x$scale', (tester) async {
          for (final e in components().entries) {
            await tester.pumpWidget(host(style, b, scale, e.value));
            await tester.pump(const Duration(milliseconds: 300));
            expect(tester.takeException(), isNull, reason: e.key);
          }
        });
      }
    }
  });

  group('tap targets are at least 48 dp', () {
    for (final (style, b) in _combos) {
      testWidgets('$style $b', (tester) async {
        await tester.pumpWidget(
          host(
            style,
            b,
            1.0,
            Column(
              children: [
                AkButton(label: 'Go', onPressed: () {}),
                AkButton(label: 'Go', primary: false, onPressed: () {}),
                AkPill(label: 'Go', onTap: () {}),
                AkRestBar(left: const Duration(seconds: 72), total: const Duration(seconds: 90), onSkip: () {}),
                SetTile(number: 1, kg: 40, reps: 8, onTick: () {}),
                AkTabBar(index: 0, onTap: (_) {}),
                FactStrip(line: 'Line', onHide: () {}),
              ],
            ),
          ),
        );
        for (final f in find.byType(AkPress).evaluate()) {
          final size = tester.getSize(find.byWidget(f.widget));
          expect(size.height, greaterThanOrEqualTo(48), reason: '${f.widget}');
          expect(size.width, greaterThanOrEqualTo(48), reason: '${f.widget}');
        }
      });
    }
  });

  group('behaviour', () {
    testWidgets('DifficultyRow calls onSelect with the right value', (tester) async {
      for (final scale in [1.0, 2.0]) {
        final picked = <Difficulty>[];
        await tester.pumpWidget(host(AppStyle.chalk, Brightness.light, scale, DifficultyRow(onSelect: picked.add)));
        for (final d in Difficulty.values) {
          await tester.tap(find.bySemanticsLabel(d.label).hitTestable(), warnIfMissed: true);
        }
        expect(picked, Difficulty.values);
      }
    });

    testWidgets('DifficultyRow semantics: selected', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(AppStyle.mitti, Brightness.dark, 1.0, DifficultyRow(selected: Difficulty.good, onSelect: (_) {})),
      );
      final data = tester.getSemantics(find.bySemanticsLabel('Good')).getSemanticsData();
      expect(data.flagsCollection.isSelected, Tristate.isTrue);
      expect(data.flagsCollection.isButton, isTrue);
      handle.dispose();
    });

    testWidgets('AkTabBar reports the tapped index', (tester) async {
      final taps = <int>[];
      await tester.pumpWidget(host(AppStyle.mitti, Brightness.light, 1.0, AkTabBar(index: 0, onTap: taps.add)));
      for (final w in ['Today', 'Muscles', 'Growth', 'You']) {
        await tester.tap(find.text(w));
      }
      expect(taps, [0, 1, 2, 3]);
    });

    testWidgets('SetTile tick and Fuel Skip call back', (tester) async {
      var ticks = 0, skips = 0;
      await tester.pumpWidget(
        host(
          AppStyle.chalk,
          Brightness.light,
          1.0,
          Column(
            children: [
              SetTile(number: 1, kg: 40, reps: 8, onTick: () => ticks++),
              FuelCard(title: 'Meal', line: 'Rice and dal', onSkip: () => skips++),
            ],
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Mark done'));
      await tester.tap(find.text('Skip'));
      expect((ticks, skips), (1, 1));
    });

    testWidgets('DeltaChip words', (tester) async {
      await tester.pumpWidget(host(AppStyle.chalk, Brightness.light, 1.0, const DeltaChip(kg: 7.5)));
      expect(find.text('+7.5 kg'), findsOneWidget);
      await tester.pumpWidget(host(AppStyle.chalk, Brightness.light, 1.0, const DeltaChip(kg: 0)));
      expect(find.text('same'), findsOneWidget);
      await tester.pumpWidget(host(AppStyle.chalk, Brightness.light, 1.0, const DeltaChip(kg: -5)));
      expect(find.text('lighter week'), findsOneWidget);
    });

    testWidgets('AkRestBar buttons call back', (tester) async {
      final hit = <String>[];
      await tester.pumpWidget(
        host(
          AppStyle.chalk,
          Brightness.dark,
          1.0,
          AkRestBar(
            left: const Duration(seconds: 72),
            total: const Duration(seconds: 90),
            onMinus: () => hit.add('-'),
            onPlus: () => hit.add('+'),
            onSkip: () => hit.add('skip'),
          ),
        ),
      );
      expect(find.text('1:12'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('15 seconds more'));
      await tester.tap(find.text('Skip'));
      await tester.tap(find.bySemanticsLabel('15 seconds less'));
      expect(hit, ['+', 'skip', '-']);
    });

    testWidgets('AkBar with value 0 draws no fill', (tester) async {
      await tester.pumpWidget(host(AppStyle.chalk, Brightness.light, 1.0, const AkBar(value: 0)));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
    });

    testWidgets('AkPill.small is not tappable', (tester) async {
      await tester.pumpWidget(host(AppStyle.chalk, Brightness.light, 1.0, const AkPill.small(label: 'Gold')));
      expect(find.byType(AkPress), findsNothing);
      expect(tester.getSize(find.byType(AkPill)).height, 32);
    });

    testWidgets('StyleScope defaults to Chalk', (tester) async {
      late AppStyle seen;
      await tester.pumpWidget(
        Builder(
          builder: (c) {
            seen = StyleScope.of(c);
            return const SizedBox();
          },
        ),
      );
      expect(seen, AppStyle.chalk);
    });
  });
}
