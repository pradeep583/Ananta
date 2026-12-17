import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/picker.dart';
import 'package:ananta/domain/profile.dart';
import 'package:ananta/domain/routines.dart';
import 'package:ananta/domain/today.dart';
import 'package:ananta/domain/training.dart';
import 'package:flutter_test/flutter_test.dart';

const trained = Profile(experience: Experience.years);
const legMuscles = {Muscle.quadriceps, Muscle.hamstrings, Muscle.glutes, Muscle.innerThighs};

var _id = 0;
SetRecord on(String day, Exercise e) =>
    SetRecord(id: ++_id, exercise: e, day: day, at: DateTime.parse(day), kg: 20, reps: 8);

Plan plan(
  List<SetRecord> sets, {
  Profile profile = trained,
  TrainingSplit split = TrainingSplit.pushPullLegs,
  Energy? energy,
  List<Exercise> focus = const [],
  List<Day> custom = const [],
  int? dayIndex,
  List<Exercise> added = const [],
  List<Exercise> removed = const [],
}) => planFor(
  profile: profile,
  split: split,
  sets: sets,
  today: '2026-12-14',
  energy: energy,
  focus: focus,
  custom: custom,
  dayIndex: dayIndex,
  added: added,
  removed: removed,
)!;

void main() {
  group('muscle picker', () {
    const picked = {Group.triceps, Group.lats};

    test('triceps and lats shows the pushing and pulling work, and no leg work', () {
      final shown = ranked(picked, trained);
      expect(
        shown,
        containsAll([
          Exercise.pushdown,
          Exercise.overheadExtension,
          Exercise.pullUp,
          Exercise.pulldown,
          Exercise.row,
          Exercise.seatedRow,
          Exercise.dips,
        ]),
      );
      for (final e in shown) {
        expect(e.main.intersection(legMuscles), isEmpty, reason: e.name);
      }
      // Bench press only helps the triceps, so it is not a triceps exercise.
      expect(shown, isNot(contains(Exercise.bench)));
    });

    test('someone new still sees pull-ups and dips, but they are not ticked for them', () {
      const starting = Profile();
      final shown = ranked(picked, starting);
      expect(
        shown,
        containsAll([
          Exercise.pushdown,
          Exercise.overheadExtension,
          Exercise.pullUp,
          Exercise.pulldown,
          Exercise.row,
          Exercise.dips,
        ]),
      );
      final ticked = preselected(shown, picked, starting);
      expect(ticked, containsAll([Exercise.pushdown, Exercise.overheadExtension, Exercise.pulldown]));
      expect(ticked.where((e) => e.level == Level.hard), isEmpty);
    });

    test('a better fit comes first, then whatever was done longest ago', () {
      final shown = ranked(picked, trained, lastDone: {Exercise.pushdown: '2026-12-13'});
      for (var i = 1; i < shown.length; i++) {
        expect(fit(shown[i - 1], picked), greaterThanOrEqualTo(fit(shown[i], picked)));
      }
      final sameScore = shown.where((e) => fit(e, picked) == fit(Exercise.pushdown, picked)).toList();
      expect(sameScore.last, Exercise.pushdown);
    });

    test('at most two per group and six in all are ticked', () {
      const three = {Group.legs, Group.chest, Group.lats};
      final ticked = preselected(ranked(three, trained), three, trained);
      expect(ticked.length, 6);
      for (final g in three) {
        expect(ticked.where((e) => groupOf(e, three) == g).length, 2, reason: g.name);
      }
    });

    test('equipment and experience are respected', () {
      const home = Profile(gear: {Gear.dumbbell, Gear.bodyweight});
      final shown = ranked(picked, home);
      expect(shown, isNotEmpty);
      for (final e in shown) {
        expect(home.gear, contains(e.gear), reason: e.name);
      }
      expect(preselected(shown, picked, home).where((e) => e.level == Level.hard), isEmpty);
    });

    test('every group has something for a full gym', () {
      for (final g in Group.values) {
        expect(ranked({g}, const Profile()), isNotEmpty, reason: g.name);
      }
    });
  });

  group('routines', () {
    test('the days that suit a week train each muscle about twice where they can', () {
      expect(TrainingSplit.forDays(2), TrainingSplit.fullBody);
      expect(TrainingSplit.forDays(3), TrainingSplit.fullBody);
      expect(TrainingSplit.forDays(4), TrainingSplit.upperLower);
      expect(TrainingSplit.forDays(6), TrainingSplit.pushPullLegs);
    });

    test('a full gym gets at least four exercises a day, without repeats', () {
      for (final split in [TrainingSplit.fullBody, TrainingSplit.upperLower, TrainingSplit.pushPullLegs]) {
        for (final day in daysOf(split, const Profile())) {
          expect(day.exercises.length, greaterThanOrEqualTo(4), reason: day.name);
          expect(day.exercises.toSet().length, day.exercises.length, reason: day.name);
        }
      }
    });

    test('with one kind of kit, every exercise offered uses it', () {
      for (final gear in Gear.values) {
        final profile = Profile(gear: {gear});
        for (final split in [TrainingSplit.fullBody, TrainingSplit.upperLower, TrainingSplit.pushPullLegs]) {
          for (final day in daysOf(split, profile)) {
            expect(day.exercises.every((e) => e.gear == gear), isTrue, reason: '${gear.name} ${day.name}');
          }
        }
      }
    });

    test('day helpers rename, add, remove and reorder without duplicates', () {
      const start = Day('Push', [Exercise.bench, Exercise.press, Exercise.pushdown]);
      expect(start.renamed('Heavy push').name, 'Heavy push');
      expect(start.withExercise(Exercise.bench).exercises, start.exercises);
      expect(start.withExercise(Exercise.inclinePress).exercises.last, Exercise.inclinePress);
      expect(start.withoutExercise(Exercise.press).exercises, [Exercise.bench, Exercise.pushdown]);
      expect(start.moveExercise(0, 2).exercises, [Exercise.press, Exercise.pushdown, Exercise.bench]);
      expect(start.moveExercise(2, 0).exercises, [Exercise.pushdown, Exercise.bench, Exercise.press]);
      expect(start.moveExercise(-1, 1).exercises, start.exercises);
    });
  });

  group('today', () {
    test('starts with the first day, and the next one follows what was done last', () {
      expect(plan(const []).title, 'Push day');
      expect(plan([on('2026-12-12', Exercise.bench), on('2026-12-12', Exercise.pushdown)]).title, 'Pull day');
      expect(plan([on('2026-12-12', Exercise.squat)]).title, 'Push day');
    });

    test('today\'s own sets do not move the plan on', () {
      final sets = [on('2026-12-12', Exercise.bench), on('2026-12-14', Exercise.pulldown)];
      expect(plan(sets).title, 'Pull day');
    });

    test('after work outside the split, the muscles that waited longest come next', () {
      // Curls on the 12th match nothing in this split; legs were never trained.
      final custom = [
        const Day('Chest', [Exercise.bench]),
        const Day('Legs', [Exercise.squat]),
      ];
      final sets = [on('2026-12-08', Exercise.dumbbellBench), on('2026-12-12', Exercise.curl)];
      expect(plan(sets, split: TrainingSplit.custom, custom: custom).title, 'Legs');
    });

    test('energy changes the amount, never the choice', () {
      final ok = plan(const [], energy: Energy.ok);
      final low = plan(const [], energy: Energy.low);
      final high = plan(const [], energy: Energy.high);
      expect(low.items.map((i) => i.exercise), ok.items.map((i) => i.exercise));
      expect(low.items.first.sets, ok.items.first.sets - 1);
      expect(high.items.length, ok.items.length + 1);
      expect(high.items.last.extra, isTrue);
    });

    test('the user\'s own pick wins', () {
      final picked = plan(const [], focus: [Exercise.curl]);
      expect(picked.title, 'Your pick');
      expect(picked.dayIndex, isNull);
      expect(picked.dayCount, 0);
      expect(picked.items.single.exercise, Exercise.curl);
    });

    test('switching dayIndex cycles through the split without losing routine context', () {
      final push = plan(const [], dayIndex: 0);
      final pull = plan(const [], dayIndex: 1);
      final legs = plan(const [], dayIndex: 2);
      final wrapped = plan(const [], dayIndex: 3);
      expect(push.title, 'Push day');
      expect(push.dayIndex, 0);
      expect(push.dayCount, 3);
      expect(pull.title, 'Pull day');
      expect(pull.dayIndex, 1);
      expect(legs.title, 'Leg day');
      expect(legs.dayIndex, 2);
      expect(wrapped.title, 'Push day');
      expect(wrapped.dayIndex, 0);
    });

    test('adding or removing a one-off exercise keeps the routine day title', () {
      final base = plan(const [], dayIndex: 0);
      final withExtra = plan(const [], dayIndex: 0, added: [Exercise.curl, base.items.first.exercise]);
      expect(withExtra.title, 'Push day');
      expect(withExtra.items.length, base.items.length + 1);
      expect(withExtra.items.last.exercise, Exercise.curl);

      final removedOne = plan(const [], dayIndex: 0, removed: [base.items.first.exercise]);
      expect(removedOne.title, 'Push day');
      expect(removedOne.items.map((i) => i.exercise), isNot(contains(base.items.first.exercise)));
    });

    test('the nudge is one plain line, and silent after a week away', () {
      final sets = [on('2026-12-08', Exercise.squat), on('2026-12-12', Exercise.bench)];
      expect(plan(sets).nudge, 'Legs: last trained 6 days ago.');
      expect(plan([on('2026-12-01', Exercise.squat)]).nudge, isNull);
      expect(plan([...sets, on('2026-12-14', Exercise.bench)]).nudge, isNull);
      expect(plan(const []).nudge, isNull);
    });

    test('no saved days means no plan, not an empty one', () {
      expect(planFor(profile: trained, split: TrainingSplit.custom, sets: const [], today: '2026-12-14'), isNull);
    });
  });
}
