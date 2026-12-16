import 'package:akhada/domain/exercises.dart';
import 'package:akhada/domain/game.dart';
import 'package:akhada/domain/training.dart';
import 'package:flutter_test/flutter_test.dart';

var _id = 0;
List<SetRecord> sets(String day, int count, [Exercise e = Exercise.bench]) => [
  for (var i = 0; i < count; i++) SetRecord(id: ++_id, exercise: e, day: day, at: DateTime.parse(day), kg: 40, reps: 8),
];

Map<String, int> run(
  List<SetRecord> all, {
  Set<String> finished = const {},
  Set<String> rests = const {},
  int goal = 2,
  String today = '2026-12-14',
  Map<String, int> ledger = const {},
}) => earned(sets: all, finished: finished, rests: rests, weeklyGoal: goal, today: today, ledger: ledger);

void main() {
  test('level curve matches the table in the design', () {
    int total(int level) => [for (var l = 1; l < level; l++) stepFrom(l)].fold(0, (a, b) => a + b);
    expect([total(2), total(5), total(12), total(22), total(31), total(50)], [200, 1040, 4400, 12600, 23400, 50000]);
    expect(levelFor(0).level, 1);
    expect(levelFor(199).level, 1);
    expect(levelFor(200).level, 2);
    expect((levelFor(250).into, levelFor(250).step), (50, 240));
  });

  test('ranks start at their levels', () {
    expect(
      [Rank.at(1), Rank.at(4), Rank.at(5), Rank.at(12), Rank.at(22), Rank.at(50), Rank.at(80)],
      [Rank.bronze, Rank.bronze, Rank.silver, Rank.gold, Rank.platinum, Rank.diamond, Rank.diamond],
    );
    expect(Rank.diamond.next, isNull);
  });

  test('exercise levels need 3n(n-1) sets', () {
    expect([0, 5, 6, 17, 18, 60, 270].map(exerciseLevel), [1, 1, 2, 2, 3, 5, 10]);
  });

  test('sets earn 10 each up to 20 even if the workout is left; finishing adds the 100', () {
    final all = sets('2026-12-14', 25);
    // v24: an abandoned workout still pays its sets (200), only the session bonus waits for the finish.
    expect(totalXp(run(all, goal: 7)), 200);
    final got = run(all, finished: {'2026-12-14'}, goal: 7);
    expect(totalXp(got), 300);
    expect(got['ex:bench:2026-12-14'], 6, reason: 'at most six a day count towards practice');
    expect(totalXp(got), 300, reason: 'practice entries are not XP');
  });

  test('a finished day with no sets earns nothing', () {
    expect(totalXp(run(const [], finished: {'2026-12-14'})), 0);
  });

  test('the weekly goal pays 150 once', () {
    final all = [...sets('2026-12-14', 1), ...sets('2026-12-15', 1)];
    final got = run(all, finished: {'2026-12-14', '2026-12-15'}, today: '2026-12-15');
    expect(got['goal:2026-12-14'], 150);
    expect(totalXp(got), 100 + 100 + 10 + 10 + 150);
  });

  test('rest days pay when their week closes, four at most', () {
    final all = sets('2026-12-07', 1);
    final rests = {'2026-12-08', '2026-12-09', '2026-12-10', '2026-12-11', '2026-12-12'};
    Map<String, int> at(String today) => run(all, finished: {'2026-12-07'}, rests: rests, today: today);
    expect(at('2026-12-13').keys.where((k) => k.startsWith('rest:')), isEmpty);
    expect(at('2026-12-14')['rest:2026-12-07'], 80);
    expect(run(const [], rests: rests)['rest:2026-12-07'], isNull, reason: 'no training that week');
  });

  test('welcome back pays after seven days, once in thirty', () {
    final all = [
      ...sets('2026-11-01', 1),
      ...sets('2026-11-08', 1),
      ...sets('2026-11-20', 1),
      ...sets('2026-12-10', 1),
    ];
    final got = run(all, finished: {'2026-11-08', '2026-11-20', '2026-12-10'});
    expect(got['back:2026-11-08'], 150);
    expect(got['back:2026-11-20'], isNull);
    expect(got['back:2026-12-10'], 150);
    final again = run(all, finished: {'2026-11-20'}, ledger: {'back:2026-11-08': 150});
    expect(again['back:2026-11-20'], isNull);
  });

  test('nothing is ever taken away', () {
    var ledger = run(sets('2026-12-14', 12), finished: {'2026-12-14'});
    final before = totalXp(ledger);
    final after = run(sets('2026-12-14', 2), finished: {'2026-12-14'}, ledger: ledger);
    ledger = {...ledger, ...raised(ledger, after)};
    expect(totalXp(ledger), before);
    ledger = {...ledger, ...raised(ledger, run(const [], ledger: ledger))};
    expect(totalXp(ledger), before);
  });

  test('quests', () {
    final all = [...sets('2026-12-01', 1), ...sets('2026-12-14', 1, Exercise.squat)];
    bool done(Quest q, [List<(String, String?)> sessions = const []]) =>
        q.done(sets: all, sessions: sessions, since: '2026-12-10', today: '2026-12-14');
    expect(done(Quest.newExercise), isTrue);
    expect(done(Quest.twoSessions), isFalse);
    expect(done(Quest.logFeeling, [('2026-12-14', null)]), isFalse);
    expect(done(Quest.logFeeling, [('2026-12-14', 'easy')]), isTrue);
  });

  test('away after a week, and the movement done most', () {
    final all = [...sets('2026-12-01', 3, Exercise.squat), ...sets('2026-12-07', 1)];
    expect(isAway(all, '2026-12-13'), isFalse);
    expect(isAway(all, '2026-12-14'), isTrue);
    expect(isAway(const [], '2026-12-14'), isFalse);
    expect(mostDone(all), Exercise.squat);
  });
}
