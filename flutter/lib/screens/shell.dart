// The four tabs. Each has an icon and a label; the current one is bold with a line above it.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../design/design.dart';
import '../motion.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'muscles_screen.dart';
import 'growth_screen.dart';
import 'you_screen.dart';
import 'setup_screen.dart';
import 'today_screen.dart';

const _tabNames = ['Today', 'Muscles', 'Growth', 'You'];

class Shell extends StatefulWidget {
  const Shell({super.key, required this.data});

  final AppData data;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0, _from = 0;

  @override
  void initState() {
    super.initState();
    tabRequests.addListener(_onTabRequest);
  }

  @override
  void dispose() {
    tabRequests.removeListener(_onTabRequest);
    super.dispose();
  }

  /// Today and Summary ask for another tab (for example "See growth").
  void _onTabRequest() {
    final i = tabRequests.tab;
    if (i == null || i == _tab || i < 0 || i > 3 || !mounted) return;
    setState(() {
      _from = _tab;
      _tab = i;
    });
  }

  /// Decided once, when the data first arrives, so saving an answer does not close the questions.
  bool? _setup;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final data = widget.data;
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        if (data.loaded) _setup ??= !data.onboarded;
        if (_setup == true) return SetupScreen(data: data, onDone: () => setState(() => _setup = false));
        return _tabsView(t, data);
      },
    );
  }

  Widget _page(AppData data) => TabEnter(
    key: ValueKey(_tab),
    from: (_tab - _from).sign,
    child: ListenableBuilder(
      listenable: data,
      builder: (context, _) => switch (_tab) {
        0 => TodayScreen(data: data),
        1 => MusclesScreen(data: data),
        2 => GrowthScreen(data: data),
        _ => YouScreen(data: data),
      },
    ),
  );

  Widget _resumeBar(Tokens t, AppData data) {
    final w = data.workout;
    if (w == null || (_tab == 0 && !data.restToday && !data.showWelcome)) return const SizedBox.shrink();
    final p = w.progress(data.sets);
    return Appear(
      key: const ValueKey('resume'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, Space.m),
        child: MediaQuery(
          // Big text must not push the arrow off the bar.
          data: MediaQuery.of(context)
              .copyWith(textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2)),
          child: Tap(
            label: 'Resume ${w.title}, ${p.done} of ${p.planned} sets',
            onTap: () => Navigator.of(context).pushNamed('/session'),
            background: t.accent,
            minHeight: Sizes.primary,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${w.title} · ${p.done} of ${p.planned} sets',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Type.label.copyWith(color: t.onAccent),
                    ),
                  ),
                  const SizedBox(width: Space.s),
                  Text('Resume', style: Type.heading.copyWith(color: t.onAccent)),
                  const SizedBox(width: Space.xs),
                  Ico(AkIcon.goForward, size: 20, color: t.onAccent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabsView(Tokens t, AppData data) {
    Trail.tab = _tabNames[_tab];
    return PopScope(
      // Back from another tab returns to Today before leaving the app.
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          setState(() {
            _from = _tab;
            _tab = 0;
          });
        }
      },
      child: ColoredBox(
        color: t.bg,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(child: _page(data)),
              _resumeBar(t, data),
              AkTabBar(
                index: _tab,
                onTap: (i) {
                  if (i == _tab) return;
                  setState(() {
                    _from = _tab;
                    _tab = i;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
