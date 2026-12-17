import 'dart:io';

import 'package:ananta/data/app_data.dart';
import 'package:ananta/data/database.dart';
import 'package:ananta/domain/difficulty.dart';
import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/food.dart';
import 'package:ananta/domain/profile.dart';
import 'package:ananta/domain/routines.dart';
import 'package:ananta/domain/today.dart';
import 'package:ananta/domain/training.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

/// Waits until the streams have delivered what was just written.
Future<void> until(bool Function() done) async {
  for (var i = 0; i < 500 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  expect(done(), isTrue);
}

void main() {
  late Directory folder;
  var now = DateTime(2026, 12, 14, 18);

  setUp(() => folder = Directory.systemTemp.createTempSync('ananta_test'));
  tearDown(() => folder.deleteSync(recursive: true));

  Future<AppData> open() async {
    final data = AppData(AppDatabase(NativeDatabase(File('${folder.path}/db.sqlite'))), clock: () => now);
    await until(() => data.loaded);
    return data;
  }

  Future<void> close(AppData data) async {
    data.dispose();
    await data.db.close();
  }

  test('a new database matches the saved version 3 schema', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final connection = await verifier.startAt(3);
    final db = AppDatabase(connection);
    await verifier.migrateAndValidate(db, 3);
    await db.close();
  });

  test('version 1 data survives the move to version 3', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(1);
    final at = DateTime(2026, 12, 10, 18).millisecondsSinceEpoch ~/ 1000;
    schema.rawDatabase
      ..execute(
        "INSERT INTO logged_sets (id, exercise, day, at, kg, reps) VALUES (7, 'squat', '2026-12-10', $at, 42.5, 5)",
      )
      ..execute("INSERT INTO food_days (day, protein, water, status) VALUES ('2026-12-10', 2, 3, 'enough')")
      ..execute("INSERT INTO rest_days (day) VALUES ('2026-12-11')")
      ..execute("INSERT INTO prefs (key, value) VALUES ('weeklyGoal', '4')");

    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 3);
    final data = AppData(db, clock: () => DateTime(2026, 12, 14, 18));
    await until(() => data.loaded);
    expect(data.sets.single.id, 7);
    expect(describeSet(data.sets.single), '42.5 kg × 5');
    expect(data.food['2026-12-10']!.of(Portion.water), 3);
    expect(data.food['2026-12-10']!.status, FoodStatus.enough);
    expect(data.restDays, {'2026-12-11'});
    expect(data.weeklyGoal, 4);
    final row = await db.select(db.loggedSets).getSingle();
    expect(row.warmUp, isFalse);
    expect(row.note, isNull);
    await close(data);
  });

  test('setup answers, saved days and today\'s choices survive closing the app', () async {
    now = DateTime(2026, 12, 14, 18);
    var data = await open();
    expect(data.onboarded, isFalse);
    await data.saveProfile(const Profile(goal: Goal.strength, gear: {Gear.dumbbell}, diet: Diet.egg));
    await data.setOnboarded();
    await data.saveDay('Arms', [Exercise.hammerCurl, Exercise.overheadExtension]);
    await data.setFocus([Exercise.pushUp]);
    await data.setEnergy(Energy.low);
    await until(() => data.savedDays.length == 1 && data.savedDays.single.exercises.length == 2 && data.energy != null);
    await close(data);

    data = await open();
    await until(() => data.savedDays.length == 1 && data.savedDays.single.exercises.length == 2);
    expect(data.onboarded, isTrue);
    expect(data.profile.goal, Goal.strength);
    expect(data.profile.gear, {Gear.dumbbell});
    expect(data.profile.diet, Diet.egg);
    expect(data.focus, [Exercise.pushUp]);
    expect(data.energy, Energy.low);
    now = DateTime(2026, 12, 15, 9);
    expect(data.focus, isEmpty, reason: 'yesterday\'s pick does not carry over');
    expect(data.energy, isNull);

    await data.deleteDay(data.savedDays.single.id);
    await until(() => data.savedDays.isEmpty);
    expect(await data.db.select(data.db.routineItems).get(), isEmpty);
    await close(data);
  });

  test('sets, food, rest days and the goal survive closing the app', () async {
    now = DateTime(2026, 12, 14, 18);
    var data = await open();
    expect(data.sets, isEmpty);
    expect(data.weeklyGoal, defaultWeeklyGoal);
    await data.setRest(true);
    await until(() => data.restToday);
    final id = await data.addSet(Exercise.squat, kg: 42.5, reps: 5);
    await data.addSet(Exercise.plank, seconds: 40);
    await data.changeFood(Portion.protein, 1);
    await data.changeFood(Portion.protein, 1);
    await data.setWeeklyGoal(3);
    await until(() => data.sets.length == 2 && data.weeklyGoal == 3 && !data.restToday);
    await close(data);

    data = await open();
    expect(data.sets.map(describeSet), containsAll(['42.5 kg × 5', '40 s']));
    expect(data.foodToday.of(Portion.protein), 2);
    expect(data.weeklyGoal, 3);

    final set = data.sets.firstWhere((s) => s.id == id);
    await data.deleteSet(set);
    await until(() => data.sets.length == 1);
    await data.restoreSet(set);
    await until(() => data.sets.length == 2);
    expect(data.sets.firstWhere((s) => s.id == id).at, set.at);
    await close(data);
  });

  test('saved ids stay the same and read back', () {
    for (final e in Exercise.values) {
      expect(Exercise.byId(e.name), e);
    }
    expect(Exercise.pulldown.name, 'pulldown');
  });

  test('the full intro is once a day, also after reopening', () async {
    now = DateTime(2026, 12, 14, 8);
    var data = await open();
    expect(await data.claimFullIntro(), isTrue);
    expect(await data.claimFullIntro(), isFalse);
    await close(data);
    data = await open();
    now = DateTime(2026, 12, 14, 23, 59);
    expect(await data.claimFullIntro(), isFalse);
    now = DateTime(2026, 12, 15, 0, 1);
    expect(await data.claimFullIntro(), isTrue);
    await close(data);
  });

  test('a new day starts with empty food and no sets for today', () async {
    now = DateTime(2026, 12, 14, 23, 59);
    final data = await open();
    await data.changeFood(Portion.water, 1);
    await data.addSet(Exercise.curl, kg: 10, reps: 10);
    await until(() => data.sets.length == 1);
    now = DateTime(2026, 12, 15, 0, 1);
    expect(data.foodToday.of(Portion.water), 0);
    expect(setsOn(data.sets, data.today, Exercise.curl), isEmpty);
    expect(lastTime(data.sets, Exercise.curl, data.today), isNotNull);
    await close(data);
  });

  test('a failed write is reported and nothing is lost', () async {
    now = DateTime(2026, 12, 14, 18);
    final data = await open();
    await data.addSet(Exercise.squat, kg: 40, reps: 8);
    await until(() => data.sets.length == 1);
    await data.db.customStatement(
      "CREATE TRIGGER full BEFORE INSERT ON logged_sets BEGIN SELECT RAISE(ABORT, 'full'); END",
    );
    expect(await data.addSet(Exercise.squat, kg: 45, reps: 8), isNull);
    expect(data.problem, contains("Couldn't save"));
    expect(data.sets.length, 1);
    await close(data);
  });

  test('cloning a built-in split and editing saved days persists', () async {
    now = DateTime(2026, 12, 14, 18);
    var data = await open();
    await data.saveProfile(const Profile(gear: {Gear.dumbbell, Gear.bodyweight}));
    await data.cloneSplit(TrainingSplit.pushPullLegs);
    await until(() => data.split == TrainingSplit.custom && data.savedDays.length == 3);
    expect(data.savedDays.map((d) => d.name), ['Push day', 'Pull day', 'Leg day']);

    final pushId = data.savedDays.first.id;
    final originalExercises = [...data.savedDays.first.exercises];
    await data.renameDay(pushId, 'Upper push');
    await until(() => data.savedDays.first.name == 'Upper push');

    await data.addExerciseToDay(pushId, Exercise.plank);
    await until(() => data.savedDays.first.exercises.contains(Exercise.plank));

    await data.reorderDayExercises(pushId, data.savedDays.first.exercises.length - 1, 0);
    await until(() => data.savedDays.first.exercises.first == Exercise.plank);

    await data.removeExerciseFromDay(pushId, originalExercises.first);
    await until(() => !data.savedDays.first.exercises.contains(originalExercises.first));
    await close(data);

    data = await open();
    expect(data.split, TrainingSplit.custom);
    expect(data.savedDays.first.name, 'Upper push');
    expect(data.savedDays.first.exercises.first, Exercise.plank);
    expect(data.savedDays.first.exercises, isNot(contains(originalExercises.first)));
    await close(data);
  });

  test('cycling today\'s day and adding or removing one-off exercises preserves routine title', () async {
    now = DateTime(2026, 12, 14, 18);
    var data = await open();
    await data.setSplit(TrainingSplit.pushPullLegs);
    await until(() => data.split == TrainingSplit.pushPullLegs);
    // A manual pick of the routine day; without one Today follows the week planner (v25).
    await data.setTodayDay(0);
    await until(() => data.plan!.title == 'Push day');
    expect(data.plan!.title, 'Push day');

    await data.cycleTodayDay();
    await until(() => data.plan!.title == 'Pull day');
    await data.cycleTodayDay();
    await until(() => data.plan!.title == 'Leg day');
    await data.cycleTodayDay();
    await until(() => data.plan!.title == 'Push day');

    final firstExercise = data.plan!.items.first.exercise;
    await data.addTodayExercise(Exercise.plank);
    await until(() => data.plan!.items.any((i) => i.exercise == Exercise.plank));
    expect(data.plan!.title, 'Push day');

    await data.removeTodayExercise(firstExercise);
    await until(() => !data.plan!.items.any((i) => i.exercise == firstExercise));
    expect(data.plan!.title, 'Push day');

    await data.addTodayExercise(firstExercise);
    await until(() => data.plan!.items.any((i) => i.exercise == firstExercise));

    await data.removeTodayExercise(Exercise.plank);
    await until(() => !data.plan!.items.any((i) => i.exercise == Exercise.plank));
    await close(data);

    data = await open();
    await data.cycleTodayDay();
    await until(() => data.plan!.title == 'Pull day');
    now = DateTime(2026, 12, 15, 9);
    expect(data.todayDayIndex, isNull);
    expect(data.todayAdded, isEmpty);
    expect(data.todayRemoved, isEmpty);
    // The next day has no manual pick, so Today follows the week planner again (v25).
    expect(data.plan!.dayIndex, isNull);
    expect(data.plan!.date, isNotNull);
    await close(data);
  });

  test('logPastSession and setRestForDay save missed days without lowering XP', () async {
    now = DateTime(2026, 12, 16, 18);
    final data = await open();
    await data.addSet(Exercise.squat, kg: 50, reps: 8);
    await until(() => data.sets.length == 1 && data.xp > 0);
    final beforeXp = data.xp;

    final yesterday = DateTime(2026, 12, 15);
    await data.setRestForDay(yesterday, true);
    await until(() => data.restDays.contains('2026-12-15'));

    // Future dates are rejected.
    expect(
      await data.logPastSession(
        day: DateTime(2026, 12, 17),
        title: 'Future',
        items: const [(exercise: Exercise.bench, sets: 3, kg: 40, reps: 8, seconds: null, difficulty: null)],
      ),
      isNull,
    );

    final sessionId = await data.logPastSession(
      day: yesterday,
      title: 'Push day',
      items: const [(exercise: Exercise.bench, sets: 3, kg: 40, reps: 8, seconds: null, difficulty: Difficulty.good)],
      feel: Difficulty.good,
    );
    expect(sessionId, isNotNull);
    await until(() => data.sets.length == 4 && data.sessions.length == 1 && !data.restDays.contains('2026-12-15'));
    expect(data.sessions.single.day, '2026-12-15');
    expect(data.sessions.single.title, 'Push day');
    expect(data.xp, greaterThanOrEqualTo(beforeXp));
    await close(data);
  });
}
