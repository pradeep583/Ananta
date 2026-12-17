// v24 simulation: 26 weeks (so also 12 weeks) for three personas, day by day, with the app's own calls and an
// injected clock. UI checkpoints at day 1, 4, 7 and weeks 4, 12 and 26 read every page.
// Logs go to docs/research/sim-logs/<persona>-long.md. Times are from this PC, not from a phone.
import 'package:ananta/domain/game.dart';
import 'package:ananta/domain/growth.dart';
import 'package:ananta/domain/log_rules.dart';
import 'package:ananta/domain/muscle_groups.dart';
import 'package:ananta/domain/planner/planner.dart' as pl;
import 'package:flutter_test/flutter_test.dart';

import 'simulation_core_test.dart';

/// 4 weeks in the normal suite (about a minute). Longer runs: flutter test --dart-define=SIM_WEEKS=12 (or 26)
/// test/simulation_long_test.dart. Add --dart-define=SIM_WEEKPAGE=true to also open This week at weeks 4 and later
/// (the planner runs in that page's build and takes minutes on a PC after 12 weeks).
const horizonWeeks = int.fromEnvironment('SIM_WEEKS', defaultValue: 4);
const horizonDays = horizonWeeks * 7;
const full = horizonWeeks > 4;
final checkpoints = {
  for (final e in {0: 'day 1', 3: 'day 4', 6: 'day 7', 27: 'week 4', 83: 'week 12', 181: 'week 26'}.entries)
    if (e.key < horizonDays) e.key: e.value,
};

String f1(double v) => v.isNaN ? 'NaN' : v.toStringAsFixed(1);

void main() {
  for (final persona in personas) {
    testWidgets('$horizonWeeks weeks: ${persona.title}', (tester) async {
      final sim = Sim(persona, tester);
      addTearDown(sim.dispose);
      sim.snapshotWeek = (w) => w < 4 || w % 4 == 0 || persona.offWeeks.contains(w - 1) || w == horizonWeeks - 1;
      await sim.setUp();
      final pages = <PageLog>[];
      final md = StringBuffer('# ${persona.title}: $horizonWeeks weeks (domain run, UI checkpoints)\n\n');
      final perf = StringBuffer();
      var prevXp = 0, prevLevel = 1;
      final prevM = {for (final g in MuscleGroup7.values) g: 1};
      var phoneExceptions = 0;

      for (var i = 0; i < horizonDays; i++) {
        final log = await sim.day(i);
        if (i % 7 == 6) trace('${persona.id} day ${i + 1} sets=${sim.data.allSets.length}');
        // The rules that never bend.
        expect(log.xp, greaterThanOrEqualTo(prevXp), reason: 'XP fell on day ${i + 1}');
        expect(log.level, greaterThanOrEqualTo(prevLevel), reason: 'level fell on day ${i + 1}');
        for (final g in MuscleGroup7.values) {
          expect(log.mlevels[g]!, greaterThanOrEqualTo(prevM[g]!), reason: '${g.name} level fell on day ${i + 1}');
          prevM[g] = log.mlevels[g]!;
        }
        prevXp = log.xp;
        prevLevel = log.level;

        final name = checkpoints[i];
        if (name != null) {
          final sw = Stopwatch()..start();
          // The phone-sized pass runs at day 7; later checkpoints use the tall window (width is still 360, so sideways overflow shows).
          final phone = (i == 6)
              ? await tour(tester, sim, name, tall: false, extra: i >= 27, week: i < 7 || weekPageLate)
              : <PageLog>[];
          phoneExceptions += phone.where((p) => p.exception != null).length;
          for (final p in phone.where((p) => p.exception != null)) {
            md.writeln('- OVERFLOW/EXCEPTION at $name on ${p.page} (phone size): ${p.exception}');
          }
          final tall = await tour(tester, sim, name, tall: true, extra: i >= 27, week: i < 7 || weekPageLate);
          pages.addAll(tall);
          perf.writeln(
            '- tour at $name (${tall.length} pages, tall window${phone.isEmpty ? '' : ' and phone window'}): ${sw.elapsedMilliseconds} ms of PC time',
          );
          // The Today page in full at each checkpoint.
          final today = tall.first;
          md.writeln('\n### Today at ${persona.id} $name\n```\n${today.text.replaceAll(RegExp(r'\n+'), ' | ')}\n```');
        }
      }

      final d = sim.data;
      final now = sim.clock;
      // ---- progress numbers
      final trainedDays = sim.days.where((l) => l.trained).length;
      final abandoned = sim.days.where((l) => l.abandoned).length;
      final totalSets = d.sets.length;
      md.writeln(
        '\n## Totals\n- trained days $trainedDays of $horizonDays, abandoned $abandoned, sets $totalSets, XP ${d.xp}, level ${d.level}, rank ${d.rank.label}',
      );
      md.writeln(
        '- level reached on day: ${sim.levelDay.entries.where((e) => const [2, 3, 5, 8, 12, 15, 22, 30, 40, 50].contains(e.key)).map((e) => 'L${e.key}=d${e.value}').join(', ')}',
      );
      md.writeln(
        '- rank first shown on day: ${sim.rankDay.entries.map((e) => '${e.key.label}=d${e.value}').join(', ')}',
      );
      for (final r in Rank.values) {
        final lvDay = sim.levelDay[r.level];
        md.writeln(
          '- ${r.label} needs level ${r.level}: level reached day ${lvDay ?? 'never in $horizonDays'}, rank shown day ${sim.rankDay[r] ?? 'never'}',
        );
      }
      final lastLevelDay = sim.levelDay.entries.fold(0, (m, e) => e.value > m ? e.value : m);
      md.writeln(
        '- days per level: ${(lastLevelDay / (d.level - 1 == 0 ? 1 : d.level - 1)).toStringAsFixed(1)} overall (to day $lastLevelDay)',
      );
      md.writeln('\n## Muscle levels (day 7 / week 4 / week 12 / last day)');
      for (final g in MuscleGroup7.values) {
        md.writeln(
          '- ${g.label}: ${[
            for (final k in [6, 27, 83, horizonDays - 1])
              if (k < horizonDays) k,
          ].map((i) => sim.days[i].mlevels[g]).join(' / ')}',
        );
      }
      md.writeln('\n## Weekly targets met (share of weekly target at the end of each week, trained weeks only)');
      final trainedWeeks = sim.weeks.where((w) => w.sessions > 0).toList();
      for (final g in MuscleGroup7.values) {
        final vals = [for (final w in trainedWeeks) (w.pct[g] ?? 0)];
        final avg = vals.isEmpty ? 0.0 : vals.reduce((a, b) => a + b) / vals.length;
        final met = vals.where((v) => v >= 0.999).length;
        md.writeln(
          '- ${g.label}: average ${(avg * 100).round()}%, target fully met in $met of ${vals.length} trained weeks',
        );
      }
      md.writeln('\n## Planner over the weeks');
      md.writeln(
        '| week | sessions | sets | plan days (Mon view; sampled weeks only) | longest planned day min | carry sets | notes | planner reason line | Today plan (title) | its exercises also in the planner first day |\n|---|---|---|---|---|---|---|---|---|---|',
      );
      for (final w in sim.weeks.where((w) => w.planDays > 0 || w.week == 0 || sim.snapshotWeek(w.week))) {
        md.writeln(
          '| ${w.week + 1} | ${w.sessions} | ${w.sets} | ${w.planDays} | ${w.planMinutesMax}${w.overCap ? ' OVER CAP' : ''} | ${w.carry} | ${w.noteCount} | ${w.planReason} | ${w.todayTitle} | ${w.overlap} of ${w.todayItems} (planner day has ${w.plannerItems}) |',
        );
      }
      final noteSet = {for (final w in sim.weeks) ...w.notes};
      md.writeln(
        '\n- most notes in one week: ${sim.maxNotes} (screen shows at most 2); distinct note texts over $horizonWeeks weeks: ${noteSet.length}; longest run of identical notes: ${sim.staleMax + (sim.staleMax > 0 ? 1 : 0)} weeks',
      );
      for (final n in noteSet) {
        md.writeln('  - note: $n');
      }
      final noteWeeks = [
        for (final w in sim.weeks)
          if (w.noteCount > 0) w.week + 1,
      ];
      md.writeln('- weeks with notes: ${noteWeeks.join(',')}');
      final firstNote = noteWeeks.isEmpty ? 'none' : 'week ${noteWeeks.first}';
      md.writeln('- first note: $firstNote');

      md.writeln('\n## Growth (12 weeks window, now = last day)');
      final growth = muscleGrowth(d.sets, GrowthRange.weeks12, now: now);
      for (final g in growth) {
        // What the simulated person really lifted: mean kg of main-muscle sets in the first and last 4 weeks.
        double meanKg(Iterable<dynamic> s) => s.isEmpty ? 0 : s.fold<double>(0, (a, x) => a + (x.kg ?? 0)) / s.length;
        final first = d.sets.where(
          (s) => s.exercise.main.any(g.group.muscles.contains) && s.at.isBefore(simStart.add(const Duration(days: 28))),
        );
        final last = d.sets.where(
          (s) =>
              s.exercise.main.any(g.group.muscles.contains) &&
              s.at.isAfter(simStart.add(const Duration(days: horizonDays - 28))),
        );
        final dir = g.before == null || g.after == null
            ? 'n/a'
            : (g.after! > g.before! ? 'up' : (g.after! < g.before! ? 'down' : 'flat'));
        md.writeln(
          '- ${g.group.label}: index ${g.before?.toStringAsFixed(1) ?? '-'} to ${g.after?.toStringAsFixed(1) ?? '-'} ($dir); hard sets/wk ${f1(g.hardSets)}; volume/wk ${g.volumeKg.round()} kg; simulated mean kg first 4 wk ${f1(meanKg(first))}, last 4 wk ${f1(meanKg(last))}',
        );
        expect(g.hardSets.isFinite && g.volumeKg.isFinite, isTrue, reason: '${g.group.name} growth is finite');
      }
      final pbs = personalBests(d.sets);
      md.writeln('- personal bests listed: ${pbs.length}; exercises trained: ${trainedExercises(d.sets).length}');
      final best = d.bestChange4w;
      md.writeln(
        '- Today strength card, 4 weeks: ${best == null ? 'no rise' : '${best.group.label} ${formatKgDelta(best.kg)} kg'}',
      );
      final cal = calendarEntries([
        for (final s in d.sessions) (day: s.day, title: s.title, startedAt: s.startedAt, finishedAt: s.finishedAt),
      ], d.sets);
      md.writeln('- calendar entries: ${cal.length} (sessions ${d.sessions.length})');

      // ---- performance (PC, not a phone)
      final sw = Stopwatch();
      int ms(void Function() f, {int n = 1}) {
        sw
          ..reset()
          ..start();
        for (var k = 0; k < n; k++) {
          f();
        }
        return sw.elapsedMicroseconds ~/ (1000 * n);
      }

      perf.writeln(
        '- data.plan: ${ms(() => d.plan, n: 5)} ms; weekStatus: ${ms(() => pl.weekStatus(d.plannerInputs()))} ms; planWeek: ${ms(() => pl.planWeek(d.plannerInputs()))} ms; learn: ${ms(() => pl.learn(d.plannerInputs()))} ms',
      );
      perf.writeln(
        '- muscleLevels: ${ms(() => d.muscleLevels, n: 5)} ms; lastRecap: ${ms(() => d.lastRecap, n: 5)} ms; bestChange4w: ${ms(() => d.bestChange4w, n: 5)} ms; personalBests: ${ms(() => personalBests(d.sets), n: 5)} ms',
      );
      final todayMs = [
        for (final p in pages)
          if (p.page == 'Today') '${p.checkpoint} ${p.ms} ms',
      ].join(', ');
      perf.writeln('- Today mount + 6 pumps on this PC by checkpoint: $todayMs');
      final pages0 = await sim.db.customSelect('PRAGMA page_count').getSingle();
      final size0 = await sim.db.customSelect('PRAGMA page_size').getSingle();
      final bytes = (pages0.data.values.first as int) * (size0.data.values.first as int);
      perf.writeln(
        '- database: ${(bytes / 1024).round()} KB for ${d.allSets.length} sets and ${d.sessions.length} sessions',
      );
      md.writeln('\n## Performance (this PC, NOT phone speed)\n$perf');
      md.writeln('\n## Events\n${sim.events.map((e) => '- $e').join('\n')}');

      // ---- page logs
      md.writeln('\n## Page log\n${pagesMd(pages)}');
      md.writeln('\n- phone-size exceptions/overflows over all checkpoints: $phoneExceptions');
      writeLog('${persona.id}-${horizonWeeks}w', md.toString());

      expect(phoneExceptions, 0);
      expect(
        pages.where((p) => p.bannedHit),
        isEmpty,
        reason: 'banned words: ${pages.where((p) => p.bannedHit).map((p) => '${p.checkpoint} ${p.page} ${p.banned}')}',
      );
      // learn() may return more than 2 notes; This week shows the first 2. The raw maximum is in the log.
    }, timeout: const Timeout(Duration(minutes: 40)));
  }
}
