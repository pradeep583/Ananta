// "Why this?": the plain-words lines behind the weekly plan, each with its source and year, and an honest
// mark on what was checked. Lines and status come from docs/research/evidence.md (read 2026-12-16).
// Numbers the evidence does not support are marked "App default, adjustable": they are the app's own choice.
import 'package:flutter/widgets.dart';

import '../design/design.dart';
import '../tokens.dart';
import 'today_screen.dart' show SheetBox, pushSheet;

/// How well a claim was checked.
enum Backing {
  /// Read in the published abstract or paper.
  checked('Checked'),

  /// Seen only in part (a summary, or only the approximate figure).
  partly('Partly checked'),

  /// The app's own choice. The evidence does not support the number.
  appDefault('App default, adjustable');

  const Backing(this.label);
  final String label;
}

class WhyLine {
  const WhyLine(this.line, this.source, this.backing);

  /// Plain words, one sentence.
  final String line;

  /// Who said it and when. Empty for an app default.
  final String source;
  final Backing backing;

  /// The text shown under the line.
  String get note => source.isEmpty ? backing.label : '$source. ${backing.label}.';
}

/// The claims the weekly plan uses. Order: what the plan is built on first, app defaults last.
const whyLines = <WhyLine>[
  WhyLine('About 10 hard sets a week per muscle is a good start.', 'ACSM position stand, 2026', Backing.partly),
  WhyLine(
    'More weekly sets tend to build more muscle, up to a point.',
    'Schoenfeld, Ogborn and Krieger, 2017',
    Backing.checked,
  ),
  WhyLine(
    'Train a muscle as often as suits you, if weekly sets match.',
    'Schoenfeld, Grgic and Krieger, 2019',
    Backing.checked,
  ),
  WhyLine('Work each big muscle on two or three days a week.', 'Garber and others, ACSM, 2011', Backing.checked),
  WhyLine('Lighter to medium loads, around 6 to 12 reps, build size.', 'ACSM progression models, 2009', Backing.partly),
  WhyLine('Weekly set targets by experience: beginner 10, intermediate 12, advanced up to 20.', '', Backing.appDefault),
  WhyLine('Rest between sets is set by the app.', '', Backing.appDefault),
  WhyLine('Giving a muscle 48 hours before it works again is a rule of thumb.', '', Backing.appDefault),
  WhyLine('Which exercise comes first: ones you have done, then big lifts before small ones.', '', Backing.appDefault),
];

/// Opens the "Why this?" sheet. [notes] are lines learned from this phone's own data, if any.
Future<void> showWhy(BuildContext context, {List<String> notes = const []}) =>
    pushSheet(context, WhySheet(notes: notes));

class WhySheet extends StatelessWidget {
  const WhySheet({super.key, this.notes = const []});

  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    final t = Ak.tokens(context);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: 'Why this?',
      child: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(Space.s),
              child: SheetBox(
                child: Padding(
                  padding: const EdgeInsets.all(Space.l),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text('Why this?', style: t.title.copyWith(color: t.ink)),
                            ),
                          ),
                          AkTextAction('Close', onTap: () => Navigator.of(context).pop()),
                        ],
                      ),
                      Flexible(
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            Text(
                              'General guidance for healthy adults, not medical advice.',
                              style: Type.body.copyWith(color: t.muted),
                            ),
                            const SizedBox(height: Space.s),
                            for (final l in whyLines)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: Space.s),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l.line, style: Type.body.copyWith(color: t.ink)),
                                    Text(l.note, style: Type.caption.copyWith(color: t.muted)),
                                  ],
                                ),
                              ),
                            if (notes.isNotEmpty) ...[
                              const SizedBox(height: Space.s),
                              Text('From your own sessions', style: Type.label.copyWith(color: t.muted)),
                              for (final n in notes)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: Space.xs),
                                  child: Text(n, style: Type.body.copyWith(color: t.ink)),
                                ),
                              Text(
                                'These use only the data on this phone.',
                                style: Type.caption.copyWith(color: t.muted),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
