// Shared engine for the customer simulations (v24). Not a product test: it holds three personas, a day
// by day domain driver that makes the same calls the app makes, and a UI tour that reads every page.
// The only test in this file checks the helpers themselves.
import 'dart:io';

import 'package:akhada/data/app_data.dart';
import 'package:akhada/data/database.dart';
import 'package:akhada/domain/days.dart';
import 'package:akhada/domain/difficulty.dart';
import 'package:akhada/domain/exercises.dart';
import 'package:akhada/domain/game.dart';
import 'package:akhada/domain/muscle_groups.dart';
import 'package:akhada/domain/muscle_stats.dart' show weeklyHardSets;
import 'package:akhada/domain/overload.dart';
import 'package:akhada/domain/planner/planner.dart' as pl;
import 'package:akhada/domain/session.dart';
import 'package:akhada/domain/today.dart' show Planned;
import 'package:akhada/main.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Monday 1 June 2026. Day index 0 is this Monday; week 0 is days 0 to 6.
final simStart = DateTime(2026, 6, 1);

final bannedWords = RegExp(r'\b(missed|behind|lazy|fail|failed|penalty|should have)\b', caseSensitive: false);

/// NaN, Infinity, "null", a number with 3 or more decimals, or a stray negative number.
final oddValues = RegExp(r'NaN|Infinity|\bnull\b|\d+\.\d{3,}|(?<![\w–])-\d');

/// Progress lines for long runs, in the system temp folder.
void trace(String m) =>
    File('${Directory.systemTemp.path}/akhada_sim_trace.txt').writeAsStringSync('$m\n', mode: FileMode.append);

class Persona {
  const Persona({
    required this.id,
    required this.title,
    required this.goal,
    required this.weekdays,
    required this.offWeeks,
    required this.deloadWeeks,
    required this.mix,
  });
  final String id, title;
  final int goal;
  final Set<int> weekdays;

  /// Weeks (0-based) with no training at all.
  final Set<int> offWeeks;
  final Set<int> deloadWeeks;

  /// Share of sets rated [easy, good, hard, failed] in a normal week, as cumulative cut-offs of 100.
  final List<int> mix;
}

const p1 = Persona(
  id: 'p1',
  title: 'P1 beginner, 3 days a week',
  goal: 3,
  weekdays: {1, 3, 5},
  offWeeks: {6, 7},
  deloadWeeks: {},
  mix: [10, 90, 100, 100],
);
const p2 = Persona(
  id: 'p2',
  title: 'P2 intermediate, 5 days a week',
  goal: 5,
  weekdays: {1, 2, 3, 4, 5},
  offWeeks: {14},
  deloadWeeks: {5, 11, 17, 23},
  mix: [15, 55, 95, 100],
);
const p3 = Persona(
  id: 'p3',
  title: 'P3 erratic, 2 days a week',
  goal: 2,
  weekdays: {2, 6},
  offWeeks: {2, 3, 8, 9, 10, 16, 17},
  deloadWeeks: {},
  mix: [10, 85, 100, 100],
);
const personas = [p1, p2, p3];

class Rng {
  Rng(this._s);
  int _s;
  int next(int n) {
    _s = (_s * 1103515245 + 12345) & 0x7fffffff;
    return (_s >> 8) % n;
  }
}

/// What one simulated day left behind.
class DayLog {
  DayLog(this.index, this.date);
  final int index;
  final DateTime date;
  bool trained = false, abandoned = false, rested = false, noPlan = false, deleted = false;
  int sets = 0;
  String? title;
  int xp = 0, level = 1;
  Map<MuscleGroup7, int> mlevels = {};
}

class WeekRec {
  WeekRec(this.week);
  final int week;
  int sessions = 0, sets = 0, planDays = 0, planMinutesMax = 0, noteCount = 0;
  List<String> notes = [];
  String planReason = '';
  Map<MuscleGroup7, double> pct = {};
  int xp = 0, level = 1;
  int carry = 0;

  /// Exercises in Today's plan (the split rotation) that are also in the planner's first day, and Today's count.
  int overlap = 0, todayItems = 0, plannerItems = 0;
  String todayTitle = '';
  bool overCap = false;
}

class PageLog {
  PageLog(this.persona, this.checkpoint, this.page, this.taps);
  final String persona, checkpoint, page;
  final int taps;
  int words = 0;
  String text = '';
  String? exception;
  bool bannedHit = false, oddHit = false;
  List<String> banned = [], odd = [];
  bool ratingFailed = false;
  int ms = 0;
  bool q1 = false, q2 = false, q3 = false, welcome = false;
}

/// One persona's database, clock and history.
class Sim {
  Sim(this.persona, this.tester) {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    db.into(db.prefs).insert(PrefsCompanion.insert(key: 'onboarded', value: '1'));
    data = AppData(db, clock: () => clock);
    rng = Rng(persona.id.hashCode & 0xffff);
  }

  final Persona persona;
  final WidgetTester tester;
  late final AppDatabase db;
  late final AppData data;
  late final Rng rng;
  DateTime clock = simStart.add(const Duration(hours: 7));
  final days = <DayLog>[];
  final weeks = <WeekRec>[];
  final events = <String>[];
  int scheduled = 0;
  bool Function(int week) snapshotWeek = (_) => true;
  var expectSets = 0;
  final rankDay = <Rank, int>{};
  final levelDay = <int, int>{};
  int maxNotes = 0;
  String? lastNoteKey;
  int staleRun = 0, staleMax = 0;

  Future<void> dispose() async {
    data.dispose();
    await db.close();
  }

  Future<void> flush([int pumps = 4]) async {
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      if (data.allSets.length == expectSets && data.loaded) break;
    }
    for (var i = 0; i < pumps; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  Future<void> setUp() async {
    await tester.pump(const Duration(milliseconds: 50));
    await data.setWeeklyGoal(persona.goal);
    await data.setPlannerDaysPerWeek(persona.goal);
    await flush();
  }

  Difficulty rate(bool deload) {
    if (deload) return Difficulty.easy;
    final r = rng.next(100);
    final m = persona.mix;
    return r < m[0]
        ? Difficulty.easy
        : r < m[1]
        ? Difficulty.good
        : r < m[2]
        ? Difficulty.hard
        : Difficulty.failed;
  }

  bool offToday(int index) => persona.offWeeks.contains(index ~/ 7);

  /// One whole day: the morning planner snapshot, then what the person does, then the end-of-day state.
  Future<DayLog> day(int index) async {
    final date = simStart.add(Duration(days: index));
    final log = DayLog(index, date);
    final week = index ~/ 7;
    if (weeks.length <= week) weeks.add(WeekRec(week));
    final wk = weeks[week];
    clock = date.add(const Duration(hours: 7));
    await tester.pump(const Duration(milliseconds: 10));

    // Monday morning: what the planner says for the week.
    if (date.weekday == DateTime.monday && snapshotWeek(week)) {
      final input = data.plannerInputs();
      final plan = pl.planWeek(input);
      wk.planDays = plan.days.length;
      wk.planMinutesMax = plan.days.fold(0, (m, d) => d.minutes > m ? d.minutes : m);
      wk.overCap = plan.days.any((d) => d.minutes > input.sessionCapMinutes);
      wk.planReason = plan.days.isEmpty ? '' : plan.days.first.reason;
      final todayPlan = data.plan;
      if (todayPlan != null && plan.days.isNotEmpty) {
        final planner = {for (final i in plan.days.first.items) i.exercise};
        wk.todayItems = todayPlan.items.length;
        wk.plannerItems = planner.length;
        wk.overlap = todayPlan.items.where((i) => planner.contains(i.exercise)).length;
        wk.todayTitle = todayPlan.title;
      }
      wk.carry = plan.carryToNextWeek.values.fold(0.0, (a, b) => a + b).ceil();
      final notes = pl.learn(input).notes;
      wk.notes = notes;
      wk.noteCount = notes.length;
      if (notes.length > maxNotes) maxNotes = notes.length;
      final key = notes.join('|');
      if (notes.isNotEmpty && key == lastNoteKey) {
        staleRun++;
        if (staleRun > staleMax) staleMax = staleRun;
      } else {
        staleRun = 0;
      }
      lastNoteKey = notes.isEmpty ? null : key;
      await data.savePlanned(plan);
    }

    // Calm mode and the game off from day 4 (index 3) for P3.
    if (persona.id == 'p3' && index == 3) {
      await data.setCalm(true);
      await data.setGame(false);
      events.add('day 4: calm mode on, game off');
    }

    final scheduledToday = persona.weekdays.contains(date.weekday) && !offToday(index);
    var go = scheduledToday;
    if (scheduledToday) {
      scheduled++;
      // A sensible person skips now and then: P1 every 5th session, P3 every 3rd.
      if (persona.id == 'p1' && index < 7 && date.weekday == DateTime.wednesday) go = false; // the week-1 skipped day
      if (persona.id == 'p1' && index >= 7 && scheduled % 5 == 0) go = false;
      if (persona.id == 'p3' && scheduled % 3 == 0 && scheduled != 3) go = false;
    }

    // P1 marks one of its other days as a rest day each week, once calm.
    if (!go && persona.id == 'p1' && date.weekday == DateTime.saturday && !offToday(index)) {
      clock = date.add(const Duration(hours: 9));
      await data.setRest(true);
      log.rested = true;
    }

    if (go) await _train(log, wk, index);

    // End of day.
    clock = date.add(const Duration(hours: 22));
    await flush();
    log.xp = data.xp;
    log.level = data.level;
    log.mlevels = {for (final e in data.muscleLevels.entries) e.key: e.value.level};
    levelDay.putIfAbsent(log.level, () => index + 1);
    rankDay.putIfAbsent(data.rank, () => index + 1);
    if (date.weekday == DateTime.sunday) {
      clock = date.add(const Duration(hours: 22));
      final startKey = dayKey(date.subtract(const Duration(days: 6)));
      final thisWeek = [
        for (final x in data.sets)
          if (x.day.compareTo(startKey) >= 0) x,
      ];
      final targets = pl.weeklyTargets(
        pl.PlannerInput(
          today: clock,
          goal: data.plannerGoal,
          experience: data.plannerExperience,
          daysPerWeek: data.plannerDaysPerWeek,
          sessionCapMinutes: data.plannerSessionCap,
          sets: const [],
        ),
      );
      wk.pct = {
        for (final g in MuscleGroup7.values) g: targets[g]! <= 0 ? 0 : weeklyHardSets(thisWeek, g, clock) / targets[g]!,
      };
      wk.xp = log.xp;
      wk.level = log.level;
    }
    days.add(log);
    return log;
  }

  Future<void> _train(DayLog log, WeekRec wk, int index) async {
    final date = log.date;
    final deload = persona.deloadWeeks.contains(index ~/ 7);
    clock = date.add(const Duration(hours: 18));
    await tester.pump(const Duration(milliseconds: 10));
    if (data.restToday) await data.setRest(false);

    // P2 adds one extra exercise on Mondays: the "Add exercise" path.
    if (persona.id == 'p2' && date.weekday == DateTime.monday) {
      final plan0 = data.plan;
      final have = {for (final i in plan0?.items ?? const <Planned>[]) i.exercise};
      final extra = Exercise.values.firstWhere(
        (e) => !have.contains(e) && data.profile.gear.contains(e.gear) && !e.timed,
        orElse: () => Exercise.values.first,
      );
      await data.addTodayExercise(extra);
      await tester.pump(const Duration(milliseconds: 20));
    }

    final plan = data.plan;
    if (plan == null || plan.items.isEmpty) {
      log.noPlan = true;
      events.add('day ${index + 1}: no plan to start from');
      return;
    }
    final items = [
      for (final i in plan.items)
        SessionItem(i.exercise, data.easierNow(i.exercise) && i.sets > 1 ? i.sets - 1 : i.sets),
    ];
    final w = Workout(day: data.today, startedAt: data.now, title: plan.title, items: items);
    await data.saveWorkout(w);
    log.title = plan.title;
    final abandon = persona.id == 'p3' && scheduled == 3;
    var done = 0;
    final useApi = index < 28;
    final pending = <LoggedSetsCompanion>[];
    final total = items.fold(0, (a, i) => a + i.sets);
    var deletedOnce = false;
    for (final item in items) {
      final e = item.exercise;
      final days = history(data.sets, e, before: data.today);
      final target = days.isEmpty
          ? null
          : nextTargetFor(days.last, e, range: data.profile.repsFor(e), step: data.stepFor(e));
      var kg = e.timed ? null : (target?.kg ?? e.startKg);
      if (deload && kg != null && kg > 0) kg = ((kg * 0.9) / 2.5).round() * 2.5;
      var reps = e.timed ? null : (target?.reps ?? e.reps.$1);
      final secs = e.timed ? (target?.seconds ?? 30) : null;
      for (var n = 0; n < item.sets; n++) {
        if (abandon && done >= total ~/ 2) break;
        final d = rate(deload);
        final r = reps == null
            ? null
            : (d == Difficulty.failed
                  ? (reps - 3).clamp(1, 99)
                  : (d == Difficulty.hard ? (reps - 1).clamp(1, 99) : reps));
        clock = clock.add(const Duration(minutes: 3));
        int? id;
        if (useApi) {
          id = await data.addSet(e, kg: kg, reps: r, seconds: secs, difficulty: d);
        } else {
          pending.add(
            LoggedSetsCompanion.insert(
              exercise: e.name,
              day: data.today,
              at: data.now,
              kg: Value(kg),
              reps: Value(r),
              seconds: Value(secs),
              difficulty: Value(d.name),
            ),
          );
          id = -1;
        }
        if (id != null) {
          expectSets++;
          done++;
          log.sets++;
          wk.sets++;
        }
        if (persona.id == 'p2' && index == 9 && !deletedOnce && done == 3 && id != null) {
          // One deleted set, then undo, the way the app offers it.
          await flush(1);
          final rec = data.allSets.firstWhere((s) => s.id == id);
          await data.deleteSet(rec);
          expectSets--;
          await flush(1);
          await data.restoreSet(rec);
          expectSets++;
          deletedOnce = true;
          log.deleted = true;
        }
      }
      if (abandon && done >= total ~/ 2) break;
      await flush(0);
    }
    if (pending.isNotEmpty) {
      // After the first four weeks one day's sets go in as a single batch (same rows addSet writes): the 26-week run stays fast.
      await db.batch((b) => b.insertAll(db.loggedSets, pending));
      await (db.delete(db.restDays)..where((r) => r.day.equals(data.today))).go();
    }
    if (abandon) {
      log.abandoned = true;
      events.add(
        'day ${index + 1}: workout left unfinished after $done of $total sets (Resume was on offer that day only)',
      );
      return;
    }
    clock = clock.add(const Duration(minutes: 2));
    await data.finishWorkout(w, title: w.title);
    log.trained = true;
    wk.sessions++;
  }
}

/// All the text in the page, one line per Text.
String pageText(WidgetTester tester) => [
  for (final w in tester.widgetList<Text>(find.byType(Text, skipOffstage: false)))
    w.data ?? w.textSpan?.toPlainText() ?? '',
].join('\n');

Future<void> settleUi(WidgetTester tester, [int n = 6]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void setView(WidgetTester tester, {double w = 360, double h = 800, double scale = 1, bool dark = true}) {
  tester.view.physicalSize = Size(w * 3, h * 3);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
}

/// [under] is the text of the page beneath a pushed page: it stays built, so its lines are left out of the count.
PageLog readPage(WidgetTester tester, String persona, String checkpoint, String page, int taps, {String? under}) {
  final p = PageLog(persona, checkpoint, page, taps);
  final ex = tester.takeException();
  if (ex != null) p.exception = ex.toString().split('\n').first;
  final skip = {'Today', 'Muscles', 'Growth', 'You', if (under != null) ...under.split('\n')};
  p.text = pageText(tester).split('\n').where((l) => !skip.contains(l)).join('\n');
  // "Too heavy" alone on a line is the rating chip name (Easy, Good, Hard, Too heavy), not copy aimed at the person.
  p.words = RegExp(r'\S+').allMatches(p.text).length;
  p.ratingFailed = p.text.contains('Too heavy');
  // The capital-F rating name (Easy, Good, Hard, Failed) is a label for a kind of set, reported as a finding but not counted as banned copy.
  p.banned = [for (final m in bannedWords.allMatches(p.text.replaceAll('Too heavy', ''))) m.group(0)!];
  p.odd = [for (final m in oddValues.allMatches(p.text)) m.group(0)!];
  p.bannedHit = p.banned.isNotEmpty;
  p.oddHit = p.odd.isNotEmpty;
  final lower = p.text;
  p.q1 = RegExp(r'\d+ exercises?').hasMatch(lower) || lower.contains('Rest day');
  p.q2 = lower.contains('This week');
  p.q3 = lower.contains('Last time') || lower.contains('Your first session starts the fills');
  p.welcome = lower.contains('Welcome back');
  return p;
}

/// The This week page is the slow one (the planner runs in its build). From week 4 on it is only visited when
/// the run is started with --dart-define=SIM_WEEKPAGE=true.
const weekPageLate = bool.fromEnvironment('SIM_WEEKPAGE');

/// Mounts the app and visits the pages. [tall] reads the whole list; otherwise a phone-sized screen.
/// [week] is false to leave out This week. Each page's `ms` is PC time for the tap or push plus settle.
Future<List<PageLog>> tour(
  WidgetTester tester,
  Sim sim,
  String checkpoint, {
  bool tall = true,
  bool extra = false,
  bool week = true,
}) async {
  setView(tester, h: tall ? 3200 : 800);
  final out = <PageLog>[];
  final w = Stopwatch()..start();
  await tester.pumpWidget(AkhadaApp(key: UniqueKey(), data: sim.data, intro: false));
  await settleUi(tester);
  out.add(readPage(tester, sim.persona.id, checkpoint, 'Today', 0)..ms = w.elapsedMilliseconds);
  trace('${sim.persona.id} $checkpoint tall=$tall Today ${out.last.ms} ms');

  Future<void> tab(String name) async {
    await tester.tap(find.bySemanticsLabel(name).first);
    await settleUi(tester);
  }

  for (final name in ['Muscles', 'Growth', 'You']) {
    w.reset();
    await tab(name);
    out.add(readPage(tester, sim.persona.id, checkpoint, name, 1)..ms = w.elapsedMilliseconds);
  }
  await tab('Today');
  Future<void> push(String route, String label, int taps) async {
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    w.reset();
    nav.pushNamed(route);
    await settleUi(tester);
    out.add(
      readPage(tester, sim.persona.id, checkpoint, label, taps, under: out.first.text)..ms = w.elapsedMilliseconds,
    );
    trace('${sim.persona.id} $checkpoint tall=$tall $label ${out.last.ms} ms');
    nav.pop();
    await settleUi(tester);
  }

  if (week) await push('/week', 'This week', 1);
  if (extra) {
    await push('/growth/calendar', 'Growth: calendar', 2);
    await push('/growth/bests', 'Growth: personal bests', 2);
    await push('/growth/lifts', 'Growth: lifts', 2);
    await push('/growth/hard', 'Growth: hardness', 2);
    await push('/muscle/chest', 'Muscle page: Chest', 2);
    await push('/muscle/legs', 'Muscle page: Legs', 2);
    await push('/akhada', 'Rank page (akhada)', 1);
  }
  await tester.pumpWidget(const SizedBox());
  await settleUi(tester, 2);
  tester.view.reset();
  return out;
}

/// Markdown for a persona's page logs.
String pagesMd(List<PageLog> pages) {
  final b = StringBuffer(
    '| checkpoint | page | words | taps | Q1 what | Q2 week | Q3 last | exception | banned | odd values | ms (PC) |\n|---|---|---|---|---|---|---|---|---|---|---|\n',
  );
  for (final p in pages) {
    final isToday = p.page == 'Today';
    String yn(bool v) => !isToday ? '-' : (v ? 'yes' : 'NO');
    b.writeln(
      '| ${p.checkpoint} | ${p.page}${p.welcome ? ' (welcome-back view)' : ''} | ${p.words} | ${p.taps} | ${yn(p.q1)} | ${yn(p.q2)} | ${yn(p.q3)} | '
      '${p.exception ?? 'none'} | ${p.banned.isEmpty ? 'none' : p.banned.join(',')} | ${p.odd.isEmpty ? 'none' : p.odd.take(3).join(' ')} | ${p.ms} |',
    );
  }
  return b.toString();
}

void writeLog(String name, String body) {
  final f = File('../docs/research/sim-logs/$name.md');
  f.createSync(recursive: true);
  f.writeAsStringSync(body);
}

void main() {
  test('the rng is deterministic and the personas are distinct', () {
    final a = Rng(5), b = Rng(5);
    expect([for (var i = 0; i < 5; i++) a.next(100)], [for (var i = 0; i < 5; i++) b.next(100)]);
    expect(personas.map((p) => p.goal).toSet(), {2, 3, 5});
    expect(dayKey(simStart), '2026-06-01');
    expect(simStart.weekday, DateTime.monday);
  });
}
