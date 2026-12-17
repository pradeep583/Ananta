import 'package:ananta/data/app_data.dart';
import 'package:ananta/data/database.dart';
import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/muscle_groups.dart';
import 'package:ananta/domain/planner/planner.dart' as pl;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('plannerInputs reads defaults from the profile and saves settings and planned days', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final data = AppData(db, clock: () => DateTime(2026, 12, 16, 12));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    var i = data.plannerInputs();
    expect(i.goal, pl.Goal.general);
    expect(i.experience, pl.Experience.beginner);
    expect(i.sessionCapMinutes, 60);
    expect(i.recoveryGap, const Duration(hours: 48));
    expect(i.targetOverride, isNull);

    await data.setPlannerGoal(pl.Goal.strength);
    await data.setPlannerSessionCap(45);
    await data.setPlannerRecoveryHours(200);
    await data.setPlannerTargets({MuscleGroup7.chest: 14});
    await Future<void>.delayed(const Duration(milliseconds: 200)); // let the database streams settle
    final plan = pl.planWeek(data.plannerInputs());
    await data.savePlanned(plan);
    await Future<void>.delayed(const Duration(milliseconds: 200)); // let the database streams settle
    i = data.plannerInputs();
    expect(i.goal, pl.Goal.strength);
    expect(i.sessionCapMinutes, 45);
    expect(i.recoveryGap, const Duration(hours: 96));
    expect(i.targetOverride, {MuscleGroup7.chest: 14});
    expect(i.planned.length, plan.days.length);
    expect(i.planned.first.exercises, isNotEmpty);
    expect(plan.days.every((d) => d.minutes <= 45), isTrue);
    expect(Exercise.values, isNotEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    data.dispose();
    await db.close();
  });
}
