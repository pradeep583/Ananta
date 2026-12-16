// What was just done, and a clear place to stop. No sharing, no rating of the whole session, no "one more".
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/design.dart';
import '../domain/difficulty.dart';
import '../domain/game.dart';
import '../domain/muscle_groups.dart';
import '../domain/planner/planner.dart' as pl;
import '../domain/overload.dart';
import '../domain/session.dart';
import '../domain/training.dart';
import '../haptics.dart';
import '../level_up.dart';
import '../tokens.dart';
import 'today_screen.dart' show tabRequests;

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({
    super.key,
    required this.data,
    required this.workout,
    required this.session,
    required this.xpBefore,
    required this.levelBefore,
  });

  final int xpBefore, levelBefore;

  final AppData data;
  final Workout workout;

  /// The id of the saved record.
  final int session;

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  bool _clicked = false;

  // Taken once: the summary is of the moment the workout was finished.
  late final DateTime _finished = widget.data.now;

  /// The one reward moment: the rank emblem, the level (a level-up is this same moment, played once),
  /// the XP gained counting up and the bar filling. Nothing else celebrates.
  Widget _xp(Tokens t) {
    final data = widget.data;
    final leveled = data.level > widget.levelBefore;
    final newRank = Rank.at(data.level) != Rank.at(widget.levelBefore);
    if (leveled && !_clicked) {
      _clicked = true;
      Haptics.click();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: RankBadge(rank: data.rank.index, level: data.level, large: true),
        ),
        const SizedBox(height: Space.s),
        Center(
          child: leveled
              ? LevelUp(level: data.level)
              : Text('${data.rank.label} · Level ${data.level}', style: Type.label.copyWith(color: t.muted)),
        ),
        if (leveled && newRank)
          Text(
            '${data.rank.label} now.',
            style: Type.heading.copyWith(color: t.ink),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }

  /// The XP gained, counting up, and the bar filling over 400 ms.
  Widget _xpPanel(Tokens t) {
    final data = widget.data;
    final at = levelFor(data.xp);
    final gained = data.xp - widget.xpBefore;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AkPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                label: '+$gained XP',
                excludeSemantics: true,
                child: CountUp(
                  value: gained,
                  builder: (context, shown) => Text('+$shown XP', style: Type.big.copyWith(color: t.accentText)),
                ),
              ),
              const SizedBox(height: Space.s),
              AkBar(
                value: at.step == 0 ? 0 : at.into / at.step,
                count: '${at.into} of ${at.step} to level ${data.level + 1}',
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The week as seven rings, read-only: where each muscle stands now.
  Widget _rings(Tokens t) {
    final data = widget.data;
    if (!data.loaded) return const SizedBox.shrink();
    final status = pl.weekStatus(data.plannerInputs());
    final items = <RingItem>[
      for (final g in MuscleGroup7.values)
        RingItem(
          icon: AkIcon.values.asNameMap()[g.name]!,
          label: '${g.label}, ${status.muscles[g]!.done.round()} of ${status.muscles[g]!.target.round()} sets',
          fraction: status.muscles[g]!.target <= 0 ? 0 : status.muscles[g]!.done / status.muscles[g]!.target,
          recovering: status.muscles[g]!.recovery == pl.Recovery.recovering,
          ready: status.muscles[g]!.recovery != pl.Recovery.recovering && status.muscles[g]!.remaining > 0,
        ),
    ];
    return AkPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('This week', style: Type.heading.copyWith(color: t.ink)),
          const SizedBox(height: Space.s),
          WeekRings(items: items),
        ],
      ),
    );
  }

  /// The biggest rise in top weight over the last time, as "Lat pulldown +2.5 kg".
  String? _growth(List<SetRecord> today) {
    final all = widget.data.sets;
    String? best;
    var most = 0.0;
    for (final e in {for (final s in today) s.exercise}) {
      final before = history(all, e, before: widget.workout.day);
      if (before.isEmpty || e.timed) continue;
      double top(Iterable<SetRecord> sets) => sets.fold(0.0, (m, s) => (s.kg ?? 0) > m ? s.kg! : m);
      final rise = top(today.where((s) => s.exercise == e)) - top(before.last);
      if (rise > most) {
        most = rise;
        best = '${e.label} +${formatKg(rise)} kg';
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: widget.data, builder: (context, _) => _page(context));

  /// Centred in the free space, with the actions pinned under it.
  Widget _frame(Widget content, List<Widget> actions) {
    final t = Ak.tokens(context);
    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.l),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight - Space.l * 2),
                        child: Center(child: content),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.l, 0, Space.l, Space.l),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: actions,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context) {
    final t = Ak.tokens(context);
    final w = widget.workout;
    final all = widget.data.sets;
    final today = all.where((s) => s.day == w.day).toList();
    void home() => Navigator.of(context).popUntil((r) => r.isFirst);
    if (today.isEmpty) {
      return _frame(
        Semantics(
          header: true,
          child: Text('Nothing logged. Fine.', style: t.title.copyWith(color: t.ink)),
        ),
        [AkButton(label: 'Done', onPressed: home)],
      );
    }
    final hard = today.where((s) => s.difficulty == Difficulty.hard).length;
    final minutes = _finished.difference(w.startedAt).inMinutes;
    final growth = _growth(today);
    final bests = [
      for (final e in {for (final s in today) s.exercise})
        if (today.where((s) => s.exercise == e && isBest(s, all)).toList() case final found when found.isNotEmpty)
          '${e.label}, ${describeSet(bestSet(found)!)}',
    ];
    final gained = widget.data.xp - widget.xpBefore;
    final large = MediaQuery.textScalerOf(context).scale(16) > 20;
    final game = widget.data.showXp && gained > 0;
    final stats = [
      CountUp(
        value: today.length,
        builder: (_, shown) => AkStat(big: '$shown', caption: today.length == 1 ? 'Set' : 'Sets'),
      ),
      AkStat(big: '$hard', caption: hard == 1 ? 'Hard set' : 'Hard sets'),
      CountUp(
        value: minutes,
        builder: (_, shown) => AkStat(big: '$shown', caption: 'Min'),
      ),
    ];
    final note = growth ?? (bests.isNotEmpty ? 'Best yet: ${bests.first}' : null);
    return _frame(
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (game) _xp(t) else Center(child: _TickDisc()),
          const SizedBox(height: Space.m),
          Semantics(
            header: true,
            child: Text(
              'Good session.',
              style: t.hero.copyWith(color: t.ink),
              textAlign: TextAlign.center,
            ),
          ),
          Text(
            w.title,
            style: Type.body.copyWith(color: t.muted),
            textAlign: TextAlign.center,
          ),
          if (widget.data.problem != null)
            Text(
              'XP will add next time.',
              style: Type.body.copyWith(color: t.muted),
              textAlign: TextAlign.center,
            ),
          if (game) ...[const SizedBox(height: Space.m), _xpPanel(t), const SizedBox(height: Space.m), _rings(t)],
          const SizedBox(height: Space.m),
          AkPanel(
            child: large
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final s in stats)
                        Padding(
                          padding: const EdgeInsets.only(bottom: Space.s),
                          child: s,
                        ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [for (final s in stats) Expanded(child: s)],
                  ),
          ),
          if (note != null) ...[
            const SizedBox(height: Space.m),
            Text(
              note,
              style: Type.body.copyWith(color: t.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
      [
        AkButton(
          label: 'See growth',
          onPressed: () {
            tabRequests.open(2);
            home();
          },
        ),
        const SizedBox(height: Space.s),
        AkButton(label: 'Done', primary: false, onPressed: home),
      ],
    );
  }
}

/// An accent disc with a check mark that draws in over 200 ms (at once with reduced motion).
class _TickDisc extends StatefulWidget {
  @override
  State<_TickDisc> createState() => _TickDiscState();
}

class _TickDiscState extends State<_TickDisc> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: tickDrawTime);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    MediaQuery.disableAnimationsOf(context) ? _c.value = 1 : _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 80,
        child: CustomPaint(
          painter: _DiscPainter(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic), t.accent, t.onAccent),
        ),
      ),
    );
  }
}

class _DiscPainter extends CustomPainter {
  _DiscPainter(this.progress, this.disc, this.mark) : super(repaint: progress);

  final Animation<double> progress;
  final Color disc, mark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(size.center(Offset.zero), size.width / 2, Paint()..color = disc);
    final path = Path()
      ..moveTo(size.width * .28, size.height * .52)
      ..lineTo(size.width * .44, size.height * .67)
      ..lineTo(size.width * .73, size.height * .34);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress.value),
      Paint()
        ..color = mark
        ..strokeWidth = size.width * .08
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_DiscPainter old) => old.disc != disc || old.mark != mark;
}
