// v24 simulation, 7 days, driven through the real screens (taps counted). Three personas, a fresh database each.
// Output: docs/research/sim-logs/<persona>-week.md. Asserts the rules that never bend: XP and level never fall,
// no banned words, no exception or overflow, Today answers what to train and the week status.
import 'package:ananta/domain/difficulty.dart';
import 'package:ananta/domain/exercises.dart';
import 'package:ananta/domain/game.dart';
import 'package:ananta/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'simulation_core_test.dart';

class Driver {
  Driver(this.tester, this.sim);
  final WidgetTester tester;
  final Sim sim;
  int taps = 0;
  String? todayText;
  final notes = <String>[];

  Future<void> tapc(Finder f, {String? what}) async {
    if (f.evaluate().isEmpty) {
      final lists = find.byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical);
      for (var k = 0; k < 20 && f.evaluate().isEmpty && lists.evaluate().isNotEmpty; k++) {
        await tester.drag(lists.last, const Offset(0, -260));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
    if (f.evaluate().isEmpty) {
      notes.add('could not find ${what ?? 'a finder'}');
      return;
    }
    await tester.ensureVisible(f.first);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(f.first);
    taps++;
    await settleUi(tester, 3);
  }

  Future<void> mount() async {
    setView(tester);
    await tester.pumpWidget(AnantaApp(key: UniqueKey(), data: sim.data, intro: false));
    await settleUi(tester);
  }

  /// Reads a page in a tall window (so every row is built), then goes back to the phone size.
  PageLog read(String checkpoint, String page, int taps) {
    tester.view.physicalSize = const Size(1080, 9000);
    return readPage(tester, sim.persona.id, checkpoint, page, taps);
  }

  Future<PageLog> readTall(String checkpoint, String page, int taps) async {
    tester.view.physicalSize = const Size(1080, 9000);
    await tester.pump(const Duration(milliseconds: 100));
    final tabs = const {'Today', 'Muscles', 'Growth', 'You'};
    final p = readPage(tester, sim.persona.id, checkpoint, page, taps, under: tabs.contains(page) ? null : todayText);
    if (page == 'Today') todayText = p.text;
    setView(tester);
    await tester.pump(const Duration(milliseconds: 100));
    return p;
  }

  /// Start, tick every planned set, rate, finish, read the summary and say Done. Returns the page logs.
  Future<List<PageLog>> session(String cp, {bool abandonHalf = false}) async {
    final out = <PageLog>[];
    final before = taps;
    await tapc(find.text('Start workout'), what: 'Start workout');
    final planned = sim.data.workout?.progress(sim.data.sets).planned ?? 0;
    var guard = 0, ticks = 0, rated = 0;
    while (sim.data.workout?.nextIndex(sim.data.sets) != null && guard++ < 80) {
      if (abandonHalf && ticks >= planned ~/ 2) break;
      sim.clock = sim.clock.add(const Duration(minutes: 3));
      await tapc(find.bySemanticsLabel('Log set'), what: 'Log set');
      ticks++;
      final d = sim.rate(false);
      final chip = find.text(d.label);
      if (chip.evaluate().isNotEmpty) {
        await tapc(chip, what: 'rating ${d.label}');
        rated++;
      }
    }
    out.add(readPage(tester, sim.persona.id, cp, 'Session (end)', taps - before, under: todayText));
    if (abandonHalf) {
      notes.add('left the session after $ticks of $planned sets (app closed)');
      return out;
    }
    // "Finish" is in the page header: scroll back up first.
    for (var i = 0; i < 20 && find.text('Finish').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tapc(find.text('Finish'), what: 'Finish');
    out.add(await readTall(cp, 'Summary', taps - before));
    notes.add(
      'session: $planned planned sets, $ticks ticks, $rated rated; taps from Today to Summary: ${taps - before}; taps per set ${(taps - before) / (ticks == 0 ? 1 : ticks)}',
    );
    await tapc(find.text('Done'), what: 'Done');
    return out;
  }
}

void main() {
  for (final persona in personas) {
    testWidgets('7 days through the screens: ${persona.title}', (tester) async {
      final sim = Sim(persona, tester);
      addTearDown(sim.dispose);
      await sim.setUp();
      final dr = Driver(tester, sim);
      final pages = <PageLog>[];
      final md = StringBuffer('# ${persona.title}: 7 days through the screens\n\n');
      var prevXp = 0, prevLevel = 1;
      var scheduledCount = 0;

      for (var i = 0; i < 7; i++) {
        final date = simStart.add(Duration(days: i));
        final cp = 'day ${i + 1}';
        sim.clock = date.add(const Duration(hours: 18));
        dr.taps = 0;
        dr.notes.clear();
        await dr.mount();
        final today = await dr.readTall(cp, 'Today', 0);
        pages.add(today);
        md.writeln(
          '## $cp (${['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i]})\n- Today: ${today.words} words; what to train ${today.q1 ? 'answered' : 'NOT answered'}; week status ${today.q2 ? 'answered' : 'NOT answered'}; last effort ${today.q3 ? 'answered' : 'NOT answered'}${today.welcome ? '; welcome-back view' : ''}',
        );
        md.writeln('- Today text: ${today.text.replaceAll(RegExp(r'\n+'), ' | ')}');

        var trains = persona.weekdays.contains(date.weekday);
        if (trains) scheduledCount++;
        // P1 skips Wednesday, P3 abandons its first session at half way and calm + game off on day 4.
        final skipThis = persona.id == 'p1' && date.weekday == DateTime.wednesday;
        final abandon = persona.id == 'p3' && scheduledCount == 1 && trains;
        if (skipThis) trains = false;

        if (persona.id == 'p3' && i == 3) {
          // Through the settings page, like a person would.
          await dr.tapc(find.bySemanticsLabel('You'), what: 'You tab');
          await dr.tapc(find.text('Settings'), what: 'Settings row');
          await dr.tapc(find.bySemanticsLabel('Calm mode'), what: 'Calm mode switch');
          await dr.tapc(find.bySemanticsLabel('Game'), what: 'Game switch');
          pages.add(await dr.readTall(cp, 'Settings', 3));
          md.writeln('- Settings: calm=${sim.data.calm}, game on=${sim.data.gameOn}, taps ${dr.taps}');
          if (sim.data.gameOn) dr.notes.add('Game switch did not turn the game off through the UI');
          if (!sim.data.calm) dr.notes.add('Calm switch did not turn calm on through the UI');
          await dr.mount();
        }

        if (persona.id == 'p2' && date.weekday == DateTime.monday) {
          // Add one extra exercise through the Today sheet.
          final t0 = dr.taps;
          await dr.tapc(find.text('Change day'), what: 'Change day');
          await dr.tapc(find.text('See exercises'), what: 'See exercises');
          await dr.tapc(find.text('Add exercise'), what: 'Add exercise');
          final sheet = pageText(tester);
          var picked = '';
          for (final e in Exercise.values) {
            if (find.text(e.label).evaluate().isNotEmpty && !sim.data.plan!.items.any((p) => p.exercise == e)) {
              await dr.tapc(find.text(e.label), what: 'pick ${e.label}');
              picked = e.label;
              break;
            }
          }
          md.writeln(
            '- Add one exercise to Today: ${dr.taps - t0} taps (Change day, See exercises, Add exercise, pick); picked "$picked"; the sheet shows ${RegExp(r'\S+').allMatches(sheet).length} words',
          );
        }

        if (skipThis) {
          // Open This week, skip the day and read the calm "moved" wording.
          await dr.tapc(find.text('This week'), what: 'This week panel');
          final w1 = await dr.readTall(cp, 'This week', dr.taps);
          pages.add(w1);
          await dr.tapc(find.text('Skip this day'), what: 'Skip this day');
          for (var k = 0; k < 20; k++) {
            await tester.drag(
              find.byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical).first,
              const Offset(0, 400),
            );
          }
          await settleUi(tester, 2);
          final w2 = await dr.readTall(cp, 'This week after Skip', dr.taps);
          md.writeln('- This week before skip: ${w1.text.replaceAll(RegExp(r'\n+'), ' | ')}');
          md.writeln('- This week after skip: ${w2.text.replaceAll(RegExp(r'\n+'), ' | ')}');
          pages.add(w2);
          final moved = RegExp(r'Moved to[^\n]*').firstMatch(w2.text)?.group(0);
          md.writeln('- Skipped Wednesday on This week (${dr.taps} taps). Moved wording: ${moved ?? 'NOT SHOWN'}');
          if (moved == null) dr.notes.add('Skip this day did not show Moved to ...');
        }

        if (trains) {
          pages.addAll(await dr.session(cp, abandonHalf: abandon));
          if (persona.id == 'p2' && i == 2) {
            // Delete a set and undo it, through the data layer (the swipe is not driven here).
            final s = sim.data.sets.last;
            await sim.data.deleteSet(s);
            await tester.pump(const Duration(milliseconds: 50));
            await sim.data.restoreSet(s);
            await tester.pump(const Duration(milliseconds: 50));
            dr.notes.add('deleted and restored one set through the data layer (swipe affordance not driven)');
          }
        }

        // Evening: look at the other tabs now and then.
        if (i == 0 || i == 3 || i == 6) {
          await dr.mount();
          for (final name in ['Muscles', 'Growth', 'You']) {
            await dr.tapc(find.bySemanticsLabel(name), what: '$name tab');
            pages.add(await dr.readTall(cp, name, 1));
          }
          await dr.tapc(find.bySemanticsLabel('Today'));
          if (persona.id == 'p1' && i == 0 || i == 6) {
            await dr.tapc(find.text('This week'), what: 'This week');
            pages.add(await dr.readTall(cp, 'This week', 1));
          }
        }

        await tester.pump(const Duration(milliseconds: 100));
        await sim.flush();
        final xp = sim.data.xp, level = sim.data.level;
        md.writeln(
          '- end of day: XP $xp, level $level (${sim.data.rank.label}), sets ${sim.data.sets.length}, taps today ${dr.taps}',
        );
        for (final n in dr.notes) {
          md.writeln('- note: $n');
        }
        expect(xp, greaterThanOrEqualTo(prevXp), reason: 'XP fell on $cp');
        expect(level, greaterThanOrEqualTo(prevLevel), reason: 'level fell on $cp');
        prevXp = xp;
        prevLevel = level;
        expect(tester.takeException(), isNull, reason: 'exception on $cp');
      }

      // Text size and theme matrix at the end of the week: any overflow shows as an exception.
      md.writeln('\n## Text size and theme (phone size, every tab and This week)');
      for (final (scale, dark) in [(1.0, true), (1.0, false), (2.0, true), (2.0, false)]) {
        setView(tester, scale: scale, dark: dark);
        sim.clock = simStart.add(const Duration(days: 6, hours: 20));
        await tester.pumpWidget(AnantaApp(key: UniqueKey(), data: sim.data, intro: false));
        await settleUi(tester);
        var ex = 0;
        final rows = <String>[];
        Future<void> look(String name) async {
          final e = tester.takeException();
          if (e != null) {
            ex++;
            rows.add('$name: ${e.toString().split('\n').first}');
          }
        }

        await look('Today');
        for (final name in ['Muscles', 'Growth', 'You', 'Today']) {
          await tester.tap(find.bySemanticsLabel(name).first);
          await settleUi(tester);
          await look(name);
        }
        tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed('/week');
        await settleUi(tester);
        await look('This week');
        md.writeln(
          '- text ${(scale * 100).round()}%, ${dark ? 'dark' : 'light'}: ${ex == 0 ? 'no overflow or exception' : rows.join('; ')}',
        );
        expect(ex, 0, reason: 'overflow at ${scale * 100}% ${dark ? 'dark' : 'light'}: $rows');
        await tester.pumpWidget(const SizedBox());
      }
      tester.view.reset();
      tester.platformDispatcher.clearAllTestValues();

      md.writeln('\n## Page log\n${pagesMd(pages)}');
      md.writeln(
        '\n- ${persona.title}: final XP ${sim.data.xp}, level ${sim.data.level}, sessions finished ${sim.data.sessions.length}, rank ${sim.data.rank.label}',
      );
      writeLog('${persona.id}-week', md.toString());

      final bad = pages.where((p) => p.bannedHit);
      expect(bad, isEmpty, reason: 'banned words on ${bad.map((p) => '${p.checkpoint} ${p.page}: ${p.banned}')}');
      expect(
        pages.where((p) => p.page == 'Today' && !p.welcome).every((p) => p.q1 && p.q2),
        isTrue,
        reason: 'Today must answer what to train and the week status',
      );
      expect(Difficulty.values.length, 4);
      expect(Rank.values.length, 5);
    }, timeout: const Timeout(Duration(minutes: 4)));
  }
}
