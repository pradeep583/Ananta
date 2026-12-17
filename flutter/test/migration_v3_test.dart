import 'package:ananta/data/app_data.dart';
import 'package:ananta/data/database.dart';
import 'package:ananta/domain/difficulty.dart';
import 'package:ananta/domain/exercises.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

Future<void> until(bool Function() done) async {
  for (var i = 0; i < 500 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  expect(done(), isTrue);
}

void main() {
  final at = DateTime(2026, 12, 10, 18).millisecondsSinceEpoch ~/ 1000;

  Future<void> expectOldRowsKept(AppDatabase db, {required bool v2}) async {
    final sets = await db.select(db.loggedSets).get();
    expect(sets.single.id, 7);
    expect(sets.single.kg, 42.5);
    expect(sets.single.reps, 5);
    expect(sets.single.difficulty, isNull);
    expect(sets.single.session, isNull);
    if (v2) {
      expect(sets.single.warmUp, isTrue);
      expect(sets.single.note, 'felt ok');
      final s = await db.select(db.sessions).getSingle();
      expect((s.id, s.day, s.feel, s.xp), (3, '2026-12-10', 'good', 150));
      expect(s.title, isNull);
      expect(s.focus, isNull);
      final r = await db.select(db.routines).getSingle();
      expect((r.id, r.name), (1, 'Push'));
      expect((await db.select(db.routineItems).getSingle()).exercise, 'bench');
    }
    final food = await db.select(db.foodDays).getSingle();
    expect((food.day, food.protein, food.water, food.status), ('2026-12-10', 2, 3, 'enough'));
    expect((await db.select(db.restDays).getSingle()).day, '2026-12-11');
    expect((await db.select(db.prefs).getSingle()).value, '4');
    expect(await db.select(db.mealLogs).get(), isEmpty);
  }

  const common = [
    "INSERT INTO food_days (day, protein, water, status) VALUES ('2026-12-10', 2, 3, 'enough')",
    "INSERT INTO rest_days (day) VALUES ('2026-12-11')",
    "INSERT INTO prefs (key, value) VALUES ('weeklyGoal', '4')",
  ];

  test('a version 1 database moves to 3 with every old row unchanged', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute(
      "INSERT INTO logged_sets (id, exercise, day, at, kg, reps) VALUES (7, 'squat', '2026-12-10', $at, 42.5, 5)",
    );
    for (final sql in common) {
      schema.rawDatabase.execute(sql);
    }
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 3);
    await expectOldRowsKept(db, v2: false);
    await db.close();
  });

  test('a version 2 database moves to 3 with every old row unchanged', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(2);
    schema.rawDatabase
      ..execute(
        "INSERT INTO logged_sets (id, exercise, day, at, kg, reps, warm_up, note) "
        "VALUES (7, 'squat', '2026-12-10', $at, 42.5, 5, 1, 'felt ok')",
      )
      ..execute(
        "INSERT INTO sessions (id, day, started_at, finished_at, feel, xp) "
        "VALUES (3, '2026-12-10', $at, $at, 'good', 150)",
      )
      ..execute("INSERT INTO routines (id, name) VALUES (1, 'Push')")
      ..execute("INSERT INTO routine_items (routine, position, exercise) VALUES (1, 0, 'bench')");
    for (final sql in common) {
      schema.rawDatabase.execute(sql);
    }
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 3);
    await expectOldRowsKept(db, v2: true);
    await db.close();
  });

  test('a new database matches the saved version 3 schema and has the meal table', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final db = AppDatabase(await verifier.startAt(3));
    await verifier.migrateAndValidate(db, 3);
    expect(await db.select(db.mealLogs).get(), isEmpty);
    await db.close();
  });

  test('new data is stored, and delete everything clears the meal table', () async {
    final data = AppData(AppDatabase(NativeDatabase.memory()), clock: () => DateTime(2026, 12, 14, 18));
    await until(() => data.loaded);
    final id = await data.addSet(Exercise.bench, kg: 40, reps: 8, difficulty: Difficulty.hard, session: 2);
    await until(() => data.sets.length == 1);
    expect((data.sets.single.difficulty, data.sets.single.session), (Difficulty.hard, 2));
    await data.setDifficulty(id!, Difficulty.easy);
    await until(() => data.sets.single.difficulty == Difficulty.easy);
    await data.logMeal(day: '2026-12-14', slot: 'pre', meal: 'banana');
    await data.logMeal(day: '2026-12-14', slot: 'post', meal: 'none', skipped: true);
    expect((await data.db.select(data.db.mealLogs).get()).length, 2);
    expect((await data.mealLogs().first).last.skipped, isTrue);
    await data.deleteEverything();
    expect(await data.db.select(data.db.mealLogs).get(), isEmpty);
    expect(await data.db.select(data.db.loggedSets).get(), isEmpty);
    data.dispose();
    await data.db.close();
  });
}
