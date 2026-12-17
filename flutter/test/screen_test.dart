import 'package:ananta/data/app_data.dart';
import 'package:ananta/data/database.dart';
import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/food.dart';
import 'package:ananta/domain/health_lines.dart';
import 'package:ananta/domain/profile.dart';
import 'package:ananta/domain/routines.dart';
import 'package:ananta/level_up.dart';
import 'package:ananta/design/design.dart';
import 'package:ananta/main.dart';
import 'package:ananta/screens/eat_screen.dart';
import 'package:ananta/screens/you_screen.dart' show YouPage;
import 'package:ananta/tokens.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppData> open(
  WidgetTester tester, {
  double textScale = 1,
  bool dark = false,
  bool reduced = false,
  bool intro = false,
  bool seenToday = false,
  bool firstRun = false,
  bool highContrast = false,
  bool rotation = true,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
    disableAnimations: reduced,
    highContrast: highContrast,
  );
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  // Queued before the app starts listening, so the first read already sees it.
  if (!firstRun) db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1'));
  // Most tests are about logging and screens, so they pin today's routine day (a manual pick) to stay
  // deterministic. Pass rotation: false to see what the week planner offers.
  if (rotation) db.into(db.prefs).insert(PrefsCompanion.insert(key: 'dayIndex', value: '2026-12-14:0'));
  final data = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
  addTearDown(() async {
    data.dispose();
    await data.db.close();
  });
  // Not awaited: under the test's fake clock it finishes while the frames are pumped.
  if (seenToday) data.claimFullIntro();
  await tester.pumpWidget(AnantaApp(data: data, intro: intro));
  await settle(tester);
  return data;
}

/// The figure loops for ever, so pumpAndSettle would never return.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await settle(tester);
}

/// The tab bar's own button, not a title that happens to share the word.
Finder tabOf(String name) => find.descendant(of: find.byType(AkTabBar), matching: find.bySemanticsLabel(name));

/// Eat has no tab now (Fuel is R6); its page is still pushed here so its tests keep running.
Future<void> openEat(WidgetTester tester) async {
  final data = tester.widget<AnantaApp>(find.byType(AnantaApp)).data;
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .push(
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) => ListenableBuilder(
            listenable: data,
            builder: (_, _) => EatScreen(data: data),
          ),
        ),
      );
  await settle(tester);
}

Future<void> openPage(WidgetTester tester, String route) async {
  tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(route);
  await settle(tester);
}

Future<void> openExercise(WidgetTester tester, Exercise exercise) => openPage(tester, '/exercise/${exercise.name}');

/// "Finish" sits in the workout header; scroll up until it is on screen, then tap it.
Future<void> tapFinish(WidgetTester tester) async {
  for (var i = 0; i < 30 && find.text('Finish').evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tap(tester, find.text('Finish'));
}

/// The test font draws every letter as a square, so pages are much taller than on a phone.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
  await settle(tester);
}

/// The header's Options pill scrolls away with the page when an exercise is brought into view;
/// scroll up (then down) until it is built.
Future<void> revealOptions(WidgetTester tester, Finder f) async {
  final list = find.byType(Scrollable).first;
  for (var i = 0; i < 12 && f.evaluate().isEmpty; i++) {
    await tester.drag(list, const Offset(0, 300));
    await tester.pump(const Duration(milliseconds: 50));
  }
  for (var i = 0; i < 12 && f.evaluate().isEmpty; i++) {
    await tester.drag(list, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  // Tests get no "first frame is on screen" report, so the intro starts on its 2 s fallback.
  Future<void> startIntro(WidgetTester tester) => tester.pump(const Duration(milliseconds: 1500));

  testWidgets('the first start of the day plays the full intro', (tester) async {
    await open(tester, intro: true);
    await startIntro(tester);
    await settle(tester);
    expect(find.text('ANANTA'), findsOneWidget, reason: 'still playing 0.5 s in');
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.text('ANANTA'), findsNothing);
    expect(find.text('Start workout'), findsOneWidget);
  });

  testWidgets('later starts that day are over in 0.4 s', (tester) async {
    await open(tester, intro: true, seenToday: true);
    await startIntro(tester);
    await settle(tester);
    expect(find.text('ANANTA'), findsNothing);
    expect(find.text('Start workout'), findsOneWidget);
  });

  testWidgets('a tap skips the intro', (tester) async {
    await open(tester, intro: true);
    await tap(tester, find.text('ANANTA'));
    expect(find.text('ANANTA'), findsNothing);
    // The fallback must not start it again.
    await startIntro(tester);
    await settle(tester);
    expect(find.text('ANANTA'), findsNothing);
  });

  testWidgets('no intro when animations are removed', (tester) async {
    await open(tester, intro: true, reduced: true);
    expect(find.text('ANANTA'), findsNothing);
    expect(find.text('Start workout'), findsOneWidget);
  });

  testWidgets('log a set in one tap, delete it, undo', (tester) async {
    await open(tester);
    await openExercise(tester, Exercise.squat);
    await tap(tester, find.text('Add set · 20 kg × 8'));
    expect(find.text('Set 1 saved'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Add 2.5 kilograms'));
    await tap(tester, find.text('Add set · 22.5 kg × 8'));
    expect(find.text('Set 2 saved'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(find.text('Set 2 saved'), findsNothing);
    await tap(tester, find.bySemanticsLabel('Back'));
    await tap(tester, find.text('Change day'));
    await tap(tester, find.text('See exercises'));
    await scrollTo(tester, find.text('1 of 3 sets today'));
    expect(find.text('1 of 3 sets today'), findsOneWidget);
  });

  testWidgets('first run asks five questions, and Skip all goes straight to Today', (tester) async {
    final data = await open(tester, firstRun: true);
    expect(find.text('Your own training ground.'), findsOneWidget);
    await tap(tester, find.text('Get started'));
    expect(find.text('What do you want from it?'), findsOneWidget);
    await scrollTo(tester, find.text('Build muscle'));
    await tap(tester, find.text('Build muscle'));
    await tap(tester, find.text('Next'));
    expect(find.text('How long have you trained?'), findsOneWidget);
    await tap(tester, find.text('Skip all'));
    expect(find.text('Start workout'), findsOneWidget);
    expect(data.onboarded, isTrue);
    expect(data.profile.goal, Goal.muscle);
  });

  testWidgets('first run can be answered to the end', (tester) async {
    final data = await open(tester, firstRun: true);
    await tap(tester, find.text('Get started'));
    for (var i = 0; i < 4; i++) {
      await tap(tester, find.text('Next'));
    }
    await scrollTo(tester, find.text('Vegetarian'));
    await tap(tester, find.text('Vegetarian'));
    await tap(tester, find.text('Finish'));
    expect(find.text('Start workout'), findsOneWidget);
    expect(data.profile.diet, Diet.veg);
  });

  testWidgets('pick muscles and train them today', (tester) async {
    await open(tester);
    await tap(tester, find.text('Change day'));
    await tap(tester, find.text('Choose muscles'));
    expect(find.text('Pick a muscle group to see exercises.'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Triceps'));
    await tap(tester, find.bySemanticsLabel('Lats'));
    await tap(tester, find.textContaining('Use '));
    expect(find.text('Your pick'), findsOneWidget);
    expect(find.text('Squat'), findsNothing);
    await scrollTo(tester, find.text('Back to my routine'));
    await tap(tester, find.text('Back to my routine'));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await settle(tester);
    expect(find.text('Your pick'), findsNothing);
  });

  testWidgets('settings: appearance applies at once and is remembered', (tester) async {
    final data = await open(tester);
    await tap(tester, tabOf('You'));
    await tap(tester, find.text('Settings'));
    Color background() => tester
        .widget<ColoredBox>(find.descendant(of: find.byType(YouPage), matching: find.byType(ColoredBox)).first)
        .color;
    // v21: the default look is dark; Light stays an option.
    expect(background(), Tokens.dark.bg);
    await scrollTo(tester, find.bySemanticsLabel('Light'));
    await tap(tester, find.bySemanticsLabel('Light'));
    expect(data.theme, ThemeChoice.light);
    expect(background(), Tokens.light.bg);
  });

  testWidgets('settings: delete everything asks first, and Cancel keeps it all', (tester) async {
    final data = await open(tester);
    await data.addSet(Exercise.squat, kg: 40, reps: 8);
    await data.setWeeklyGoal(4);
    await tap(tester, tabOf('You'));
    await tap(tester, find.text('Settings'));
    await scrollTo(tester, find.text('Delete everything'));
    await tester.ensureVisible(find.text('Delete everything'));
    await settle(tester);
    await tap(tester, find.text('Delete everything'));
    expect(find.text('Delete everything?'), findsOneWidget);
    await tester.ensureVisible(find.text('Cancel'));
    await settle(tester);
    await tap(tester, find.text('Cancel'));
    expect(data.sets, hasLength(1));
    expect(data.weeklyGoal, 4);

    await tap(tester, find.text('Delete everything'));
    // The sheet's button, not the row behind it.
    await tester.ensureVisible(find.text('Delete everything').last);
    await settle(tester);
    await tap(tester, find.text('Delete everything').last);
    expect(data.sets, isEmpty);
    expect(data.weeklyGoal, 2);
    expect(data.onboarded, isFalse);
    expect(tester.takeException(), isNull);
  });

  for (final highContrast in [false, true]) {
    testWidgets('settings is flat: no blur, even once scrolled, high contrast $highContrast', (tester) async {
      await open(tester, highContrast: highContrast);
      await tap(tester, tabOf('You'));
      await tap(tester, find.text('Settings'));
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
      await settle(tester);
      expect(find.byType(BackdropFilter), findsNothing);
    });
  }

  testWidgets('settings works from a keyboard', (tester) async {
    final data = await open(tester);
    await tap(tester, tabOf('You'));
    await tap(tester, find.text('Settings'));
    // The first stop is Back, the second is Light.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(data.theme, ThemeChoice.light);
  });

  testWidgets('a workout: start, log, rest, warm-up, finish, done for today', (tester) async {
    final data = await open(tester);
    await scrollTo(tester, find.text('Start workout'));
    await tap(tester, find.text('Start workout'));
    expect(find.textContaining('0 of 15 sets'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel(RegExp('^Options for ')));
    await tap(tester, find.text('Log next set as a warm-up'));
    await tap(tester, find.bySemanticsLabel('Log warm-up'));
    expect(data.sets, isEmpty);
    expect(data.allSets.single.warmUp, isTrue);
    expect(find.textContaining('0 of 15 sets'), findsOneWidget, reason: 'warm-ups do not count');
    await tap(tester, find.bySemanticsLabel('Log set'));
    expect(data.sets, hasLength(1));
    expect(data.workout!.restEnds, isNotNull);
    expect(find.text('1:30'), findsOneWidget);
    expect(find.bySemanticsLabel('Log set'), findsOneWidget);

    // Leaving keeps the workout.
    await tap(tester, find.bySemanticsLabel('Back'));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await settle(tester);
    await tap(tester, find.textContaining('Resume').last);
    expect(find.textContaining('1 of 15 sets'), findsOneWidget);

    await tapFinish(tester);
    expect(find.text('Good session.'), findsOneWidget);
    expect(data.sessions.single.finishedAt, isNotNull);
    expect(data.workout, isNull);
    await tap(tester, find.text('Done'));
    expect(find.text('Good session.'), findsNothing);
  });

  testWidgets('a workout: swap, skip and finishing with nothing done', (tester) async {
    final data = await open(tester);
    await scrollTo(tester, find.text('Start workout'));
    await tap(tester, find.text('Start workout'));
    final first = data.workout!.items.first.exercise;
    await tester.ensureVisible(find.bySemanticsLabel('Options for ${first.label}'));
    await settle(tester);
    await tap(tester, find.bySemanticsLabel('Options for ${first.label}'));
    await tap(tester, find.text('Skip for today'));
    expect(data.workout!.items.first.skipped, isTrue);

    final second = data.workout!.items[1].exercise;
    await tester.ensureVisible(find.textContaining(second.label));
    await settle(tester);
    await tap(tester, find.textContaining(second.label));
    await revealOptions(tester, find.bySemanticsLabel('Options for ${second.label}'));
    await tester.ensureVisible(find.bySemanticsLabel('Options for ${second.label}'));
    await settle(tester);
    await tap(tester, find.bySemanticsLabel('Options for ${second.label}'));
    await scrollTo(tester, find.text('Dumbbell bench press'));
    await tap(tester, find.text('Dumbbell bench press'));
    expect(data.workout!.items[1].exercise, Exercise.dumbbellBench);

    await tapFinish(tester);
    expect(data.workout, isNull);
    expect(data.sessions, isEmpty, reason: 'nothing was done, so nothing is recorded');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a set on a later exercise stays on it', (tester) async {
    final data = await open(tester);
    await scrollTo(tester, find.text('Start workout'));
    await tap(tester, find.text('Start workout'));
    final second = data.workout!.items[1].exercise;
    await tester.ensureVisible(find.textContaining(second.label));
    await settle(tester);
    await tap(tester, find.textContaining(second.label));
    await tap(tester, find.bySemanticsLabel('Log set'));
    expect(data.sets.single.exercise, second);
    expect(find.bySemanticsLabel('Log set'), findsOneWidget);
    await revealOptions(tester, find.bySemanticsLabel('Options for ${second.label}'));
    expect(find.bySemanticsLabel('Options for ${second.label}'), findsOneWidget);
  });

  testWidgets('growth shows muscle rows for logged sets', (tester) async {
    final data = await open(tester);
    await data.addSet(Exercise.bench, kg: 40, reps: 8);
    await data.addSet(Exercise.bench, kg: 40, reps: 8);
    await tap(tester, tabOf('Growth'));
    await tap(tester, find.text('4 weeks'));
    await scrollTo(tester, find.text('Strength index is an estimate'));
    expect(find.text('Chest'), findsOneWidget);
    expect(find.text('1 hard set a week'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('food ideas: add, undo, and calm mode hides the numbers', (tester) async {
    final data = await open(tester);
    await openEat(tester);
    await scrollTo(tester, find.text('Ideas for a snack'));
    final add = find.bySemanticsLabel(RegExp('^Add Curd, banana'));
    await scrollTo(tester, add);
    await tester.ensureVisible(add);
    await settle(tester);
    await tap(tester, add);
    expect(data.foodToday.of(Portion.protein), 1);
    await scrollTo(tester, find.text('Undo'));
    await tester.ensureVisible(find.text('Undo'));
    await settle(tester);
    await tap(tester, find.text('Undo'));
    expect(data.foodToday.of(Portion.protein), 0);

    await data.setCalm(true);
    await settle(tester);
    expect(find.text('Add'), findsNothing);
    expect(find.textContaining('Protein'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the daily line can be hidden for the day, or switched off', (tester) async {
    final data = await open(tester);
    expect(find.text(lineFor(data.today).$2), findsNothing, reason: 'the daily line left Today');
    await tap(tester, tabOf('You'));
    await tap(tester, find.text('Settings'));
    await scrollTo(tester, find.bySemanticsLabel('Daily line'));
    await tester.ensureVisible(find.bySemanticsLabel('Daily line'));
    await settle(tester);
    await tap(tester, find.bySemanticsLabel('Daily line'));
    expect(data.dailyLineOn, isFalse);
  });

  testWidgets('the game: XP after finishing, the ananta page, and calm mode hides it', (tester) async {
    final data = await open(tester);
    await scrollTo(tester, find.text('Start workout'));
    await tap(tester, find.text('Start workout'));
    await tap(tester, find.bySemanticsLabel('Log set'));
    expect(data.xp, 10, reason: 'v24: a set pays 10 at once; the 100 session bonus waits for the finish');
    await tapFinish(tester);
    expect(data.xp, 110);
    await settle(tester);
    expect(find.text('+110 XP'), findsOneWidget);
    await scrollTo(tester, find.text('Done'));
    await tap(tester, find.text('Done'));

    // Deleting the set takes nothing away.
    await data.deleteSet(data.sets.single);
    await settle(tester);
    expect(data.xp, 110);

    await openPage(tester, '/ananta');
    expect(find.text('Bronze · level 1'), findsOneWidget);
    await scrollTo(tester, find.text('Take it'));
    await tester.ensureVisible(find.text('Take it'));
    await settle(tester);
    await tap(tester, find.text('Take it'));
    expect(data.quest.$3, isTrue);

    await data.setCalm(true);
    await settle(tester);
    expect(find.textContaining('XP'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('delete everything also clears XP', (tester) async {
    final data = await open(tester);
    await data.addSet(Exercise.squat, kg: 20, reps: 8);
    await settle(tester);
    expect(data.practised(Exercise.squat), 1);
    await data.deleteEverything();
    await settle(tester);
    expect((data.xp, data.practised(Exercise.squat), data.level), (0, 0, 1));
  });

  testWidgets('back after a break: a welcome, and one set to start', (tester) async {
    final data = await open(tester);
    await data.db
        .into(data.db.loggedSets)
        .insert(
          LoggedSetsCompanion.insert(
            exercise: 'squat',
            day: '2026-12-01',
            at: DateTime(2026, 12, 1),
            kg: const Value(40),
            reps: const Value(8),
          ),
        );
    await settle(tester);
    expect(find.text('Good to see you.'), findsOneWidget);
    await scrollTo(tester, find.text('Start small'));
    await tester.ensureVisible(find.text('Start small'));
    await settle(tester);
    await tap(tester, find.text('Start small'));
    expect(data.workout!.items.single.exercise, Exercise.squat);
    expect(data.workout!.items.single.sets, 1);
    await tap(tester, find.bySemanticsLabel('Log set'));
    await tapFinish(tester);
    expect(
      data.xp,
      270,
      reason: 'the old set 10 (v24: sets pay even unfinished), session 100, one set 10, welcome back 150',
    );
  });

  testWidgets('opening the keyboard keeps the field and what was typed', (tester) async {
    await open(tester);
    // Once on the workout screen, once on an exercise's own page.
    await scrollTo(tester, find.text('Start workout'));
    await tap(tester, find.text('Start workout'));
    for (final where in ['workout', 'exercise']) {
      if (where == 'exercise') {
        tester.view.viewInsets = FakeViewPadding.zero;
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await settle(tester);
        await openExercise(tester, Exercise.squat);
      }
      await tester.enterText(find.byType(EditableText).first, '42');
      await settle(tester);
      // A keyboard 300 high on this 780 high screen.
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await settle(tester);
      final field = tester.widget<EditableText>(find.byType(EditableText).first);
      expect((field.controller.text, field.focusNode.hasFocus), ('42', true), reason: where);
      expect(tester.takeException(), isNull, reason: where);
    }
  });

  testWidgets('a closed page leaves at once, and only one tab is ever drawn', (tester) async {
    await open(tester);
    await tap(tester, tabOf('You'));
    await tap(tester, tabOf('Today'));
    await tester.tap(tabOf('Muscles'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Start workout'), findsNothing);
    await settle(tester);

    await openPage(tester, '/routine');
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(find.text('Routine'), findsNothing);
  });

  testWidgets('a quick tap still shows as pressed', (tester) async {
    await open(tester);
    double shown() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(of: find.text('Change day'), matching: find.byType(AnimatedOpacity)).first,
        )
        .opacity;
    await tester.tap(find.text('Change day'));
    await tester.pump(const Duration(milliseconds: 16));
    expect(shown(), 0.7);
    await tester.pump(const Duration(milliseconds: 150));
    expect(shown(), 1);
    await settle(tester);
  });

  testWidgets('a set deleted during a workout can be brought back', (tester) async {
    final data = await open(tester);
    await scrollTo(tester, find.text('Start workout'));
    await tap(tester, find.text('Start workout'));
    await tap(tester, find.bySemanticsLabel('Log set'));
    final id = data.sets.single.id;
    await tap(tester, find.bySemanticsLabel(RegExp('^Options for ')));
    await tap(tester, find.text('Delete the last set'));
    expect(data.sets, isEmpty);
    await tap(tester, find.text('Undo'));
    expect(data.sets.single.id, id);
  });

  testWidgets('a removed saved day can be brought back', (tester) async {
    final data = await open(tester);
    await data.setSplit(TrainingSplit.custom);
    await data.saveDay('Arms', [Exercise.curl, Exercise.pushdown]);
    await openPage(tester, '/routine');
    await scrollTo(tester, find.text('Remove Arms'));
    await tester.ensureVisible(find.text('Remove Arms'));
    await settle(tester);
    await tap(tester, find.text('Remove Arms'));
    expect(data.savedDays, isEmpty);
    await tap(tester, find.text('Undo'));
    expect(data.savedDays.single.exercises, [Exercise.curl, Exercise.pushdown]);
  });

  testWidgets('My days lets the user add more saved days when days already exist', (tester) async {
    final data = await open(tester);
    await data.setSplit(TrainingSplit.custom);
    await data.saveDay('Chest + Biceps', [Exercise.bench, Exercise.curl]);
    await openPage(tester, '/routine');
    await scrollTo(tester, find.text('Add a day'));
    await tap(tester, find.text('Add a day'));
    expect(find.text('New day'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Back + Triceps');
    await settle(tester);
    await tap(tester, find.text('Add day'));
    expect(data.savedDays.map((d) => d.name), ['Chest + Biceps', 'Back + Triceps']);
    expect(find.text('Back + Triceps'), findsOneWidget);
  });

  testWidgets('Setup option cards show borders and spacing in dark mode', (tester) async {
    await open(tester, firstRun: true, dark: true);
    await tap(tester, find.text('Get started'));
    final panels = tester.widgetList<AkPanel>(find.byType(AkPanel)).toList();
    expect(panels.length, 4);
    expect(panels.every((p) => p.border != null), isTrue);
    final top1 = tester.getTopLeft(find.byType(AkPanel).at(0)).dy;
    final bottom1 = tester.getBottomLeft(find.byType(AkPanel).at(0)).dy;
    final top2 = tester.getTopLeft(find.byType(AkPanel).at(1)).dy;
    expect(top2 - bottom1, greaterThanOrEqualTo(Space.m), reason: 'option cards are separated, not touching');
    expect(top1, lessThan(top2));
  });

  testWidgets('new things arrive, and are never replayed for old ones', (tester) async {
    final data = await open(tester);
    await data.addSet(Exercise.squat, kg: 20, reps: 8);
    await openExercise(tester, Exercise.squat);
    double opacity(Finder row) => tester
        .widget<FadeTransition>(find.ancestor(of: row, matching: find.byType(FadeTransition)).first)
        .opacity
        .value;
    final old = find.text('20 kg × 8');
    await scrollTo(tester, old);
    expect(opacity(old), 1);
    await data.addSet(Exercise.squat, kg: 25, reps: 8);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    final fresh = find.text('25 kg × 8');
    if (fresh.evaluate().isNotEmpty) expect(opacity(fresh), lessThan(1));
    await settle(tester);
    await scrollTo(tester, fresh);
    expect(opacity(fresh), 1);
  });

  testWidgets('the animations switch stops movement, and vibration can be turned off', (tester) async {
    final buzzes = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') buzzes.add(call.arguments);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final data = await open(tester);
    await tap(tester, tabOf('You'));
    await tap(tester, find.text('Settings'));
    await scrollTo(tester, find.bySemanticsLabel('Vibration'));
    await tester.ensureVisible(find.bySemanticsLabel('Off'));
    await settle(tester);
    await tap(tester, find.bySemanticsLabel('Off'));
    expect(data.motionMode, MotionMode.off);
    expect(MediaQuery.disableAnimationsOf(tester.element(find.bySemanticsLabel('Off'))), isTrue);
    expect(await data.claimFullIntro(), isNull);
    await tester.ensureVisible(find.bySemanticsLabel('Vibration'));
    await settle(tester);
    await tap(tester, find.bySemanticsLabel('Vibration'));
    expect(buzzes, isEmpty, reason: 'switches are silent');

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);
    await tap(tester, tabOf('Today'));
    await scrollTo(tester, find.text('Start workout'));
    await tap(tester, find.text('Start workout'));
    await tap(tester, find.bySemanticsLabel('Log set'));
    expect(buzzes, isEmpty, reason: 'vibration is off');
    await data.setHaptics(true);
    await settle(tester);
    await tap(tester, find.bySemanticsLabel('Log set'));
    expect(buzzes, ['HapticFeedbackType.lightImpact']);
  });

  testWidgets('the next exercise is brought into view', (tester) async {
    final data = await open(tester);
    await scrollTo(tester, find.text('Start workout'));
    await tap(tester, find.text('Start workout'));
    final items = data.workout!.items;
    for (var set = 1; set <= items.first.sets; set++) {
      await tap(tester, find.bySemanticsLabel('Log set'));
    }
    final next = find.text(
      items[1].exercise.label,
    ); // the open exercise's name; the header above may have scrolled away
    expect(next, findsOneWidget);
    expect(tester.getTopLeft(next).dy, inInclusiveRange(0, 400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the exercise list filters by kit and energy, and a new movement opens', (tester) async {
    await open(tester);
    await openPage(tester, '/exercises');
    final all = Exercise.values.length;
    expect(find.text('$all of $all movements'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Bodyweight'));
    final bodyweight = Exercise.values.where((e) => e.gear == Gear.bodyweight);
    expect(find.text('${bodyweight.length} of $all movements'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Machine'));
    final both = Exercise.values.where((e) => e.gear == Gear.bodyweight || e.gear == Gear.machine);
    expect(find.text('${both.length} of $all movements'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Hard'));
    final hard = both.where((e) => e.level == Level.hard);
    expect(find.text('${hard.length} of $all movements'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await openExercise(tester, Exercise.sidePlank);
    expect(find.text('Side plank'), findsOneWidget);
    expect(find.textContaining('Drawing coming'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a level-up shows its number, and is still with animations off', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(data: MediaQueryData(disableAnimations: true), child: LevelUp(level: 7)),
      ),
    );
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('a rest day, and its undo', (tester) async {
    await open(tester);
    await tap(tester, find.text('Change day'));
    await tap(tester, find.text('Make today a rest day'));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await settle(tester);
    expect(find.text('Rest day'), findsOneWidget);
    await tap(tester, find.text('Train anyway'));
    expect(find.text('Rest day'), findsNothing);
  });

  testWidgets('food: portions, good enough, not tracking', (tester) async {
    await open(tester);
    await openEat(tester);
    await tap(tester, find.bySemanticsLabel('Add one Protein'));
    await tap(tester, find.bySemanticsLabel('Add one Protein'));
    expect(find.bySemanticsLabel('2 Protein'), findsOneWidget);
    // The test font draws every letter as a square, so the page is taller than on a phone.
    await tester.scrollUntilVisible(find.text('Not tracking today'), 200, scrollable: find.byType(Scrollable).first);
    await tap(tester, find.text('Good enough today'));
    expect(find.text('Good enough for today. Anything more is optional.'), findsOneWidget);
    await tap(tester, find.text('Not tracking today'));
    expect(find.text("Not tracking today. That's fine."), findsOneWidget);
    await tap(tester, find.text('Track today'));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await settle(tester);
    expect(find.bySemanticsLabel('2 Protein'), findsOneWidget);
  });

  testWidgets('growth empty state and the weekly goal', (tester) async {
    final data = await open(tester);
    await tap(tester, tabOf('Growth'));
    expect(find.text('Log a session to see growth'), findsOneWidget);
    await tap(tester, tabOf('You'));
    await tap(tester, find.text('Settings'));
    await scrollTo(tester, find.bySemanticsLabel('Add one weekly sessions'));
    await tap(tester, find.bySemanticsLabel('Add one weekly sessions'));
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);
    expect(data.weeklyGoal, 3);
    await tap(tester, find.text('Routine'));
    expect(find.textContaining('3 days a week'), findsOneWidget);
  });

  for (final (name, scale, dark, reduced) in [
    ('plain', 1.0, false, false),
    ('large text', 2.0, false, false),
    ('dark', 1.0, true, false),
    ('reduced motion', 1.0, false, true),
  ]) {
    testWidgets('every screen lays out without overflow: $name', (tester) async {
      await open(tester, textScale: scale, dark: dark, reduced: reduced);
      for (final tab in ['Muscles', 'Growth', 'You', 'Today']) {
        await tap(tester, tabOf(tab));
        expect(tester.takeException(), isNull, reason: tab);
      }
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      // A workout in progress, so its page has something to lay out.
      await tap(tester, tabOf('Today'));
      await scrollTo(tester, find.text('Start workout'));
      await tester.ensureVisible(find.text('Start workout'));
      await settle(tester);
      await tap(tester, find.text('Start workout'));
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: 'session');
      navigator.pop();
      await settle(tester);
      for (final page in ['/focus', '/exercises', '/routine', '/setup']) {
        await openPage(tester, page);
        if (page == '/focus') {
          for (final chip in ['Triceps', 'Lats']) {
            await tester.ensureVisible(find.bySemanticsLabel(chip));
            await settle(tester);
            await tap(tester, find.bySemanticsLabel(chip));
          }
          expect(find.textContaining('Use '), findsOneWidget);
          expect(find.text('Save as my day'), findsOneWidget);
        }
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -6000));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: page);
        navigator.pop();
        await settle(tester);
      }
      for (final exercise in Exercise.values) {
        navigator.pushNamed('/exercise/${exercise.name}');
        await settle(tester);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -6000));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: exercise.name);
        navigator.pop();
        await settle(tester);
      }
    });
  }
}
