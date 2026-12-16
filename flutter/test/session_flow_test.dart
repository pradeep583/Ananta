import 'package:akhada/data/app_data.dart';
import 'package:akhada/data/database.dart';
import 'package:akhada/domain/difficulty.dart';
import 'package:akhada/design/week_rings.dart';
import 'package:akhada/domain/exercises.dart';
import 'package:akhada/level_up.dart';
import 'package:akhada/screens/summary_screen.dart';
import 'package:akhada/design/rank_badge.dart';
import 'package:akhada/main.dart';
import 'package:akhada/screens/today_screen.dart';
import 'package:akhada/tokens.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 300, scrollable: find.byType(Scrollable).first);
  }
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(finder);
  await settle(tester);
}

Future<AppData> boot(
  WidgetTester tester, {
  double textScale = 1,
  bool dark = false,
  bool reduced = false,
  AppStyle style = AppStyle.chalk,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: reduced);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1'));
  final data = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
  addTearDown(() async {
    data.dispose();
    await data.db.close();
  });
  await tester.pumpWidget(AkhadaApp(data: data, intro: false));
  await settle(tester);
  if (style != AppStyle.chalk) {
    await data.setStyle(style);
    await settle(tester);
  }
  return data;
}

/// The one Log set button, always on screen while a set is being entered.
final tick = find.bySemanticsLabel('Log set');

/// The rating row sits under the set that was just ticked; at large text it may be below the fold.
Future<void> rate(WidgetTester tester, String word) async {
  await tester.scrollUntilVisible(find.text(word), 300, scrollable: find.byType(Scrollable).first);
  await tap(tester, find.text(word));
}

Future<void> start(WidgetTester tester) => tap(tester, find.text('Start workout'));

/// "Finish" is in the page header, which may be scrolled out at large text.
Future<void> finish(WidgetTester tester) async {
  final button = find.text('Finish');
  for (var i = 0; i < 30 && button.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tap(tester, button);
}

void main() {
  testWidgets('tick then Good saves a rated set in 2 taps (3 from Today)', (tester) async {
    final data = await boot(tester);
    await start(tester); // tap 1
    expect(find.text('Good'), findsNothing, reason: 'no rating until a set is saved');
    await tap(tester, tick); // tap 2
    expect(data.sets, hasLength(1));
    expect(data.sets.single.difficulty, isNull, reason: 'saved at once, before any rating');
    expect(data.workout!.restEnds, isNotNull, reason: 'rest starts on the tick');
    expect(find.text('Easy'), findsOneWidget);
    await tap(tester, find.text('Good')); // tap 3
    expect(data.sets.single.difficulty, Difficulty.good);
    expect(find.text('Good'), findsNothing, reason: 'the rating row closes; the set shows its icon');
    expect(tester.takeException(), isNull);
  });

  testWidgets('an unrated tick still saves and never blocks the next one', (tester) async {
    final data = await boot(tester);
    await start(tester);
    await tap(tester, tick);
    await tap(tester, tick);
    expect(data.sets, hasLength(2));
    expect(data.sets.every((s) => s.difficulty == null), isTrue);
  });

  testWidgets('two Hard sets in a row show the hold line', (tester) async {
    final data = await boot(tester);
    await start(tester);
    await tap(tester, tick);
    await tap(tester, find.text('Hard'));
    expect(find.text('Same weight next set'), findsNothing);
    await tap(tester, tick);
    await tap(tester, find.text('Hard'));
    expect(find.text('Same weight next set'), findsOneWidget);
    expect(data.sets.map((s) => s.difficulty), [Difficulty.hard, Difficulty.hard]);
  });

  testWidgets('a Failed set saves, earns the normal XP and says nothing negative', (tester) async {
    final data = await boot(tester);
    await start(tester);
    await tap(tester, tick);
    await tap(tester, find.text('Too heavy'));
    expect(data.sets.single.difficulty, Difficulty.failed);
    expect(find.textContaining('fail'), findsNothing, reason: 'no negative words beyond the button');
    await finish(tester);
    expect(data.xp, 110, reason: 'same as an unrated or Good set');
  });

  testWidgets('the summary shows the counts, XP and the way on', (tester) async {
    final data = await boot(tester);
    await start(tester);
    await tap(tester, tick);
    await tap(tester, find.text('Good'));
    await tap(tester, tick);
    await tap(tester, find.text('Hard'));
    await finish(tester);
    expect(find.text('Good session.'), findsOneWidget);
    expect(find.text('Sets'), findsOneWidget);
    expect(find.text('2'), findsOneWidget, reason: 'two sets');
    expect(find.text('Min'), findsOneWidget);
    expect(find.byType(LevelUp), findsNothing, reason: 'no level-up, so exactly one reward: the XP');
    expect(find.byType(WeekRings), findsOneWidget);
    expect(find.text('Hard set'), findsOneWidget, reason: 'one hard set, shown as a neutral stat');
    expect(find.text('+110 XP'), findsNothing, reason: 'two sets earn more than one');
    expect(find.textContaining(' XP'), findsOneWidget);
    expect(find.text('How did it feel?'), findsNothing);
    final seen = <int?>[];
    tabRequests.addListener(() => seen.add(tabRequests.tab));
    await tap(tester, find.text('See growth'));
    expect(seen, [2]);
    expect(find.text('Good session.'), findsNothing);
    expect(data.sessions.single.title, isNotNull);
  });

  testWidgets('a summary with nothing logged says so and offers only Done', (tester) async {
    final data = await boot(tester);
    await start(tester);
    await tap(tester, tick);
    final id = data.sets.single.id;
    await finish(tester);
    await data.deleteSet(data.sets.firstWhere((s) => s.id == id));
    await settle(tester);
    expect(find.text('Nothing logged. Fine.'), findsOneWidget);
    expect(find.text('See growth'), findsNothing);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('a level-up is one fade, with the number there when animations are off', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(data: MediaQueryData(), child: LevelUp(level: 7)),
      ),
    );
    await tester.pump();
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0);
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('7'), findsOneWidget);
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
    expect(tester.hasRunningAnimations, isFalse, reason: 'it plays once and stops');
  });

  testWidgets('the +10 XP tick shows after a set, and not in calm mode', (tester) async {
    final data = await boot(tester);
    await start(tester);
    await tap(tester, tick);
    expect(find.text('+10'), findsOneWidget);
    await data.setCalm(true);
    await settle(tester);
    expect(find.text('+10'), findsNothing, reason: 'calm hides XP');
  });

  testWidgets('calm mode: the summary has the stats only, no XP, emblem or rings', (tester) async {
    final data = await boot(tester);
    await data.setCalm(true);
    await start(tester);
    await tap(tester, tick);
    await finish(tester);
    expect(find.text('Good session.'), findsOneWidget);
    expect(find.textContaining(' XP'), findsNothing);
    expect(find.byType(RankBadge), findsNothing);
    expect(find.byType(WeekRings), findsNothing);
    expect(find.text('Set'), findsOneWidget);
  });

  testWidgets('a level-up shows once, as the only reward, and does not replay on a rebuild', (tester) async {
    final data = await boot(tester);
    await start(tester);
    await tap(tester, tick);
    for (var i = 0; i < 9; i++) {
      await data.addSet(Exercise.bench, kg: 40, reps: 8);
    }
    final w = data.workout!;
    final id = (await tester.runAsync(() => data.finishWorkout(w)))!;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(360, 800)),
          child: SummaryScreen(data: data, workout: w, session: id, xpBefore: 0, levelBefore: 1),
        ),
      ),
    );
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LevelUp), findsOneWidget);
    expect(find.byType(RankBadge), findsOneWidget);
    expect(find.text('+200 XP'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse, reason: 'every step has ended; nothing loops');
    final first = tester.state(find.byType(LevelUp));
    await data.setGame(true);
    await settle(tester);
    expect(tester.state(find.byType(LevelUp)), same(first), reason: 'a rebuild keeps the same, finished animation');
  });

  for (final style in AppStyle.values) {
    for (final (name, scale, dark, reduced) in [
      ('plain', 1.0, false, false),
      ('200% text', 2.0, false, false),
      ('dark', 1.0, true, false),
      ('reduced motion', 1.0, false, true),
    ]) {
      testWidgets('Today, Session and Summary lay out without overflow: ${style.name} $name', (tester) async {
        final data = await boot(tester, textScale: scale, dark: dark, reduced: reduced, style: style);
        expect(tester.takeException(), isNull, reason: 'today');
        await start(tester);
        await tap(tester, tick);
        expect(tester.takeException(), isNull, reason: 'session after tick');
        await rate(tester, 'Hard');
        await tap(tester, tick);
        expect(tester.takeException(), isNull, reason: 'session after rating');
        await finish(tester);
        expect(find.text('Good session.'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'summary');
        await tap(tester, find.text('Done'));
        expect(tester.takeException(), isNull, reason: 'back on today');
        expect(data.sessions, hasLength(1));
      });
    }
  }
}
