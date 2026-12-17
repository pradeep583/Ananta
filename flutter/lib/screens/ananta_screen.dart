// "Your ground": the ground you build by showing up, the next rank, and at most one optional quest.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/design.dart';
import '../domain/game.dart';
import '../tokens.dart';
import 'you_screen.dart';

class AnantaScreen extends StatelessWidget {
  const AnantaScreen({super.key, required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: data, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final t = Ak.tokens(context);
    final muted = t.body.copyWith(color: t.muted);
    if (!data.showXp) {
      return YouPage(
        title: 'Your ground',
        children: [
          Text(
            data.gameOn ? 'Calm mode is on. Settings turns it off.' : 'The game is off. Settings turns it back on.',
            style: muted,
          ),
        ],
      );
    }
    final at = levelFor(data.xp);
    final next = data.rank.next;
    final (quest, _, taken) = data.quest;
    return YouPage(
      title: 'Your ground',
      children: [
        AnantaGround(level: data.level),
        const SizedBox(height: Space.m),
        Text('${data.rank.label} · level ${data.level}', style: Type.heading.copyWith(color: t.ink)),
        Text(data.rank.meaning, style: Type.caption.copyWith(color: t.muted)),
        const SizedBox(height: Space.s),
        ExcludeSemantics(child: AkBar(value: at.into / at.step)),
        const SizedBox(height: Space.xs),
        Text('${at.step - at.into} XP to level ${data.level + 1}', style: t.body.copyWith(color: t.ink)),
        if (next != null) Text('Next: ${next.label} at level ${next.level}', style: muted),
        const SizedBox(height: Space.xl),
        Semantics(
          header: true,
          child: Text('A quest, if you like', style: Type.heading.copyWith(color: t.ink)),
        ),
        const SizedBox(height: Space.s),
        Text(quest.label, style: t.body.copyWith(color: t.ink)),
        const SizedBox(height: Space.s),
        if (data.questDone) ...[
          Text('Done. Nicely.', style: Type.heading.copyWith(color: t.ink)),
          const SizedBox(height: Space.s),
          AkButton(label: 'Show another', primary: false, onPressed: data.passQuest),
        ] else
          Wrap(
            spacing: Space.s,
            runSpacing: Space.s,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (taken)
                Text('On your list, no rush.', style: muted)
              else
                AkButton(label: 'Take it', primary: false, onPressed: data.takeQuest),
              AkButton(label: 'Not this', primary: false, onPressed: data.passQuest),
            ],
          ),
      ],
    );
  }
}

/// Flat line art of the training ground. Each rank adds one thing; the newest has the orange detail.
class AnantaGround extends StatelessWidget {
  const AnantaGround({super.key, required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    final rank = Rank.at(level);
    final things = [for (final r in Rank.values.take(rank.index + 1)) r.unlock].join(', ');
    return Semantics(
      image: true,
      label: 'Your ground: $things',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: AspectRatio(aspectRatio: 2, child: CustomPaint(painter: _Ground(rank, t))),
      ),
    );
  }
}

class _Ground extends CustomPainter {
  const _Ground(this.rank, this.tokens);

  final Rank rank;
  final Tokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 200 × 100 sheet.
    canvas.scale(size.width / 200);
    Paint line(Color color, [double width = 2]) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final ink = line(tokens.ink);
    final accent = line(tokens.accentLine, 3);
    Paint pen(Rank r) => r == rank ? accent : ink;
    bool has(Rank r) => rank.index >= r.index;

    // The ground and the turned soil, there from the first day.
    canvas.drawLine(const Offset(6, 82), const Offset(194, 82), ink);
    for (var x = 22.0; x < 180; x += 22) {
      canvas.drawPath(
        Path()
          ..moveTo(x, 90)
          ..quadraticBezierTo(x + 6, 86, x + 12, 90),
        pen(Rank.bronze),
      );
    }
    if (has(Rank.silver)) {
      // Nal: a heavy stone ring with a grip across it.
      canvas.drawOval(const Rect.fromLTWH(20, 62, 30, 20), pen(Rank.silver));
      canvas.drawOval(const Rect.fromLTWH(28, 67, 14, 9), pen(Rank.silver));
      canvas.drawLine(const Offset(35, 67), const Offset(35, 76), pen(Rank.silver));
    }
    if (has(Rank.gold)) {
      // Jori: two clubs standing on their heads.
      for (final x in [66.0, 86.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(x, 46)
            ..lineTo(x, 58)
            ..cubicTo(x - 10, 66, x - 9, 82, x, 82)
            ..cubicTo(x + 9, 82, x + 10, 66, x, 58),
          pen(Rank.gold),
        );
        canvas.drawCircle(Offset(x, 44), 2.5, pen(Rank.gold));
      }
    }
    if (has(Rank.platinum)) {
      // Mallakhamb: a tapering pole with a round top.
      canvas.drawPath(
        Path()
          ..moveTo(118, 82)
          ..lineTo(121, 26)
          ..lineTo(127, 26)
          ..lineTo(130, 82),
        pen(Rank.platinum),
      );
      canvas.drawCircle(const Offset(124, 18), 7, pen(Rank.platinum));
    }
    if (has(Rank.diamond)) {
      canvas.drawPath(
        Path()
          ..moveTo(168, 82)
          ..lineTo(168, 48)
          ..moveTo(168, 62)
          ..lineTo(156, 50)
          ..moveTo(168, 56)
          ..lineTo(180, 44),
        pen(Rank.diamond),
      );
      for (final (x, y, r) in const [(150.0, 40.0, 13.0), (168.0, 26.0, 17.0), (184.0, 40.0, 12.0)]) {
        canvas.drawCircle(Offset(x, y), r, pen(Rank.diamond));
      }
    }
  }

  @override
  bool shouldRepaint(_Ground old) => old.rank != rank || old.tokens != tokens;
}
