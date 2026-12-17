// Writes the R2 design sheets into ../docs/mockups/:
//   flutter test tool/design_sheet.dart
// (U1 sheets: u1-components-{chalk,mitti}-{light,dark}.png as well.)
// r2-icons-{chalk,mitti}-{light,dark}.png      all 51 icons at 20 and 24 dp, with names
// r2-components-{chalk,mitti}-{light,dark}.png  every component, demo data
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ananta/design/design.dart';
import 'package:ananta/domain/difficulty.dart';
import 'package:ananta/tokens.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final _key = GlobalKey();

Future<void> _fonts() async {
  final families = <String, List<String>>{};
  String? family;
  for (final line in File('pubspec.yaml').readAsLinesSync()) {
    final f = RegExp(r'family:\s*(.+)').firstMatch(line);
    if (f != null) family = f.group(1)!.trim();
    final a = RegExp(r'asset:\s*(.+\.[ot]tf)').firstMatch(line);
    if (a != null && family != null) families.putIfAbsent(family, () => []).add(a.group(1)!.trim());
  }
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
    }
    await loader.load();
  }
}

Widget _page(AppStyle style, Brightness b, Widget child) {
  final t = Tokens.resolve(style, b);
  return MediaQuery(
    data: MediaQueryData(size: const Size(720, 2000), platformBrightness: b),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: StyleScope(
        style: style,
        child: RepaintBoundary(
          key: _key,
          child: ColoredBox(
            color: t.bg,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 720,
                child: DefaultTextStyle(
                  style: Type.body.copyWith(color: t.ink),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _icons(Tokens t) => Padding(
  padding: const EdgeInsets.all(Space.l),
  child: Wrap(
    children: [
      for (final i in AkIcon.values)
        SizedBox(
          width: 168,
          height: 48,
          child: Row(
            children: [
              Ico(i, size: 20),
              const SizedBox(width: Space.s),
              Ico(i, size: 24),
              const SizedBox(width: Space.s),
              Expanded(
                child: Text(i.name, style: Type.caption.copyWith(color: t.muted), maxLines: 1),
              ),
            ],
          ),
        ),
    ],
  ),
);

Widget _components(Tokens t) {
  Widget label(String s) => Padding(
    padding: const EdgeInsets.only(top: Space.l, bottom: Space.xs),
    child: Text(s, style: Type.caption.copyWith(color: t.muted)),
  );
  return Padding(
    padding: const EdgeInsets.all(Space.l),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Demo data', style: Type.caption.copyWith(color: t.muted)),
        label('AkHero, AkStat'),
        AkHero(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TODAY', style: Type.label.copyWith(color: t.onAccent)),
              Text('Legs', style: t.hero.copyWith(color: t.onAccent)),
              Text('5 exercises, about 45 min', style: t.body.copyWith(color: t.onAccent)),
              const SizedBox(height: Space.l),
              AkButton(label: 'Start workout', onPressed: () {}),
            ],
          ),
        ),
        const SizedBox(height: Space.s),
        Row(
          children: const [
            Expanded(
              child: AkPanel(
                child: AkStat(big: '+7.5 kg', caption: 'Strength, 4 weeks', accent: true),
              ),
            ),
            SizedBox(width: Space.s),
            Expanded(
              child: AkPanel(
                pressedTone: true,
                child: AkStat(big: '12', caption: 'Sets this week'),
              ),
            ),
          ],
        ),
        label('AkButton, AkPill'),
        Row(
          children: [
            Expanded(
              child: AkButton(label: 'Start workout', onPressed: () {}),
            ),
            const SizedBox(width: Space.m),
            Expanded(
              child: AkButton(label: 'Add exercise', primary: false, icon: AkIcon.add, onPressed: () {}),
            ),
          ],
        ),
        const SizedBox(height: Space.s),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AkPill(label: '4 weeks', selected: true, onTap: () {}),
            AkPill(label: '3 months', onTap: () {}),
            const AkPill.small(label: 'Gold'),
          ],
        ),
        label('SetTile'),
        SetTile(number: 1, kg: 40, reps: 8, difficulty: Difficulty.good, done: true, onTick: () {}),
        const SizedBox(height: Space.xs),
        SetTile(number: 2, kg: 42.5, reps: 8, onTick: () {}),
        label('DifficultyRow'),
        DifficultyRow(selected: Difficulty.hard, onSelect: (_) {}),
        label('MuscleCard'),
        MuscleCard(icon: AkIcon.chest, name: 'Chest', level: 7, progress: 0.47, count: '7 of 15 sets'),
        const SizedBox(height: Space.xs),
        MuscleCard(icon: AkIcon.legs, name: 'Legs', level: 4, progress: 0.8, count: '12 of 15 sets'),
        label('DeltaChip, AkBar, RankBadge'),
        Wrap(
          spacing: Space.m,
          runSpacing: Space.s,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: const [DeltaChip(kg: 7.5), DeltaChip(kg: 0), DeltaChip(kg: -2.5), RankBadge(rank: 2, level: 7)],
        ),
        const SizedBox(height: Space.s),
        const AkBar(value: 0.47, count: '7 of 15 sets'),
        label('FuelCard, FactStrip, QuestCard'),
        FuelCard(title: 'Before the workout', line: 'Banana and curd', icon: AkIcon.preWorkout, onSkip: () {}),
        const SizedBox(height: Space.xs),
        FactStrip(line: 'Sleep helps muscles recover.', onHide: () {}),
        const SizedBox(height: Space.xs),
        QuestCard(line: 'Finish one set of squats.', onTick: () {}, onDismiss: () {}),
        label('Skeleton'),
        const Skeleton(height: 24),
        const SizedBox(height: Space.s),
        const Skeleton(width: 240),
        label('AkRestBar'),
        AkRestBar(
          left: const Duration(seconds: 72),
          total: const Duration(seconds: 90),
          onMinus: () {},
          onPlus: () {},
          onSkip: () {},
        ),
        label('AkTabBar'),
        AkTabBar(index: 1, onTap: (_) {}),
      ],
    ),
  );
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pump(const Duration(milliseconds: 400));
  await tester.runAsync(() async {
    final boundary = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.5);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('../docs/mockups/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  for (final style in AppStyle.values) {
    for (final b in Brightness.values) {
      testWidgets('sheets ${style.name} ${b.name}', (tester) async {
        tester.view.physicalSize = const Size(720, 2000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.runAsync(_fonts);
        final t = Tokens.resolve(style, b);
        await tester.pumpWidget(_page(style, b, _icons(t)));
        await _shot(tester, 'r2-icons-${style.name}-${b.name}');
        await tester.pumpWidget(_page(style, b, _components(t)));
        await _shot(tester, 'u1-components-${style.name}-${b.name}');
      });
    }
  }
}
