// The app's one source of state: it watches the database and offers the few writes the screens need.
import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../domain/days.dart';
import '../domain/difficulty.dart';
import '../domain/exercises.dart';
import '../domain/food.dart';
import '../domain/game.dart';
import '../domain/muscle_groups.dart';
import '../domain/muscle_level.dart';
import '../domain/muscle_stats.dart';
import '../domain/overload.dart';
import '../domain/planner/planner.dart' as pl;
import '../domain/profile.dart';
import '../domain/recap.dart' as r;
import '../domain/routines.dart';
import '../domain/session.dart';
import '../domain/today.dart';
import '../domain/training.dart';
import '../tokens.dart' show AppAccent, AppStyle;
import 'database.dart';

enum ThemeChoice {
  system('System'),
  light('Light'),
  dark('Dark');

  const ThemeChoice(this.label);
  final String label;
}

/// How the app's own movement treats the phone's "remove animations" setting.
enum MotionMode {
  phone('Follow phone'),
  always('Always'),
  off('Off');

  const MotionMode(this.label);
  final String label;
}

/// A day the user saved, with its database id.
class SavedDay extends Day {
  const SavedDay(this.id, super.name, super.exercises);
  final int id;
}

class AppData extends ChangeNotifier {
  AppData(this.db, {DateTime Function()? clock}) : clock = clock ?? DateTime.now {
    _listen();
  }

  final AppDatabase db;
  final DateTime Function() clock;

  /// Working sets only: what every record, count and suggestion is based on.
  List<SetRecord> sets = const [];

  /// Working sets and warm-ups.
  List<SetRecord> allSets = const [];

  /// Finished workouts.
  List<Session> sessions = const [];
  Map<String, FoodDay> food = const {};
  Set<String> restDays = const {};
  int weeklyGoal = defaultWeeklyGoal;
  Profile profile = const Profile();
  List<SavedDay> savedDays = const [];
  Map<String, String> _prefs = const {};
  List<Routine> _routines = const [];
  List<RoutineItem> _items = const [];

  /// Set when something could not be read or written. Nothing already saved is touched.
  String? problem;

  final _subscriptions = <StreamSubscription<Object?>>[];
  static const _sources = ['sets', 'food', 'rest', 'prefs', 'routines', 'items', 'sessions'];
  final _waiting = {..._sources};

  bool get loaded => _waiting.isEmpty;
  DateTime get now => clock();
  String get today => dayKey(now);
  FoodDay get foodToday => food[today] ?? const FoodDay();
  bool get restToday => restDays.contains(today);

  ThemeChoice get theme => ThemeChoice.values.asNameMap()[_prefs['theme']] ?? ThemeChoice.dark;

  Future<void> setTheme(ThemeChoice value) => _write(() => _put('theme', value.name));

  /// The visual direction. Chalk unless Mitti was chosen.
  AppStyle get style => _prefs['style'] == 'mitti' ? AppStyle.mitti : AppStyle.chalk;

  Future<void> setStyle(AppStyle value) => _setNow('style', value.name);

  /// The chosen accent colour; null follows the style (Chalk orange, Mitti saffron).
  AppAccent? get accent => AppAccent.values.asNameMap()[_prefs['accent']];

  Future<void> setAccent(AppAccent? value) => _setNow('accent', value?.name ?? '');

  /// Level of each of the 7 muscle groups, never lower than the highest one reached before.
  /// When the saved high-water level is above the computed one, the level is kept and `setsIntoLevel`
  /// is 0, so screens show "Lv N" without a bar rather than an empty one.
  Map<MuscleGroup7, MuscleLevel> get muscleLevels => {
    for (final g in MuscleGroup7.values)
      g: () {
        final now = muscleLevel(sets, g);
        final kept = int.tryParse(_prefs['mlevel:${g.name}'] ?? '') ?? 1;
        return kept > now.level ? (level: kept, setsIntoLevel: 0.0, setsForNext: now.setsForNext) : now;
      }(),
  };

  /// What the last training day looked like, before today.
  r.Recap? get lastRecap => r.lastRecap(
    sets,
    before: today,
    sessions: [
      for (final s in sessions) (day: s.day, title: s.title, startedAt: s.startedAt, finishedAt: s.finishedAt),
    ],
  );

  /// The group whose strength index rose most over 4 weeks, or null when none rose.
  ({MuscleGroup7 group, double kg})? get bestChange4w {
    ({MuscleGroup7 group, double kg})? best;
    for (final g in MuscleGroup7.values) {
      final c = beforeAfter(sets, g, const Duration(days: 28), now: now);
      if (c == null) continue;
      final change = c.after - c.before;
      if (change > 0 && (best == null || change > best.kg)) best = (group: g, kg: change);
    }
    return best;
  }

  /// Calm mode hides food counts and, with the game, XP, levels, ranks and quests. Data is kept.
  bool get calm => _prefs['calm'] == '1';
  bool get gameOn => _prefs['game'] != '0';
  bool get dailyLineOn => _prefs['line'] != '0';

  /// The app's own switches; the phone's "remove animations" counts as well.
  MotionMode get motionMode => switch (_prefs['motion']) {
    '0' => MotionMode.off,
    '2' => MotionMode.always,
    _ => MotionMode.phone,
  };
  bool get motion => motionMode != MotionMode.off;
  bool get haptics => _prefs['haptics'] != '0';
  bool get lineHiddenToday => _prefs['lineHidden'] == today;

  Future<void> setCalm(bool on) => _setNow('calm', on ? '1' : '0');
  Future<void> setGame(bool on) => _setNow('game', on ? '1' : '0');
  Future<void> setDailyLine(bool on) => _setNow('line', on ? '1' : '0');
  Future<void> setMotionMode(MotionMode mode) => _setNow('motion', switch (mode) {
    MotionMode.off => '0',
    MotionMode.always => '2',
    MotionMode.phone => '1',
  });
  Future<void> setHaptics(bool on) => _setNow('haptics', on ? '1' : '0');
  Future<void> hideLineToday() => _setNow('lineHidden', today);

  /// Shown at once and saved behind.
  Future<void> _setNow(String key, String value) {
    _prefs = {..._prefs, key: value};
    notifyListeners();
    return _write(() => _put(key, value));
  }

  /// The only reset, because the user asked for it. Every table goes, in one step.
  Future<void> deleteEverything() => _write(
    () => db.transaction(() async {
      // Children before parents.
      for (final table in <TableInfo>[
        db.routineItems,
        db.routines,
        db.mealLogs,
        db.sessions,
        db.loggedSets,
        db.foodDays,
        db.restDays,
        db.prefs,
      ]) {
        await db.delete(table).go();
      }
    }),
  );

  /// Whether the first-run questions have been answered or skipped.
  bool get onboarded => _prefs['onboarded'] == '1';

  /// The chosen split, or the one that suits the number of days.
  TrainingSplit get split => TrainingSplit.values.asNameMap()[_prefs['split']] ?? TrainingSplit.forDays(weeklyGoal);

  // ---- Weekly planner settings (kept in prefs under "pl."; nothing leaves the device) ----

  /// The planner's goal: the saved choice, else taken from the profile.
  pl.Goal get plannerGoal =>
      pl.Goal.values.asNameMap()[_prefs['pl.goal']] ??
      switch (profile.goal) {
        Goal.strength => pl.Goal.strength,
        Goal.muscle => pl.Goal.size,
        _ => pl.Goal.general,
      };

  pl.Experience get plannerExperience =>
      pl.Experience.values.asNameMap()[_prefs['pl.experience']] ??
      switch (profile.experience) {
        Experience.starting => pl.Experience.beginner,
        Experience.some => pl.Experience.intermediate,
        Experience.years => pl.Experience.advanced,
      };

  int get plannerDaysPerWeek =>
      (int.tryParse(_prefs['pl.days'] ?? '') ?? weeklyGoal).clamp(minWeeklyGoal, maxWeeklyGoal);
  int get plannerSessionCap => (int.tryParse(_prefs['pl.cap'] ?? '') ?? pl.defaultSessionCapMinutes).clamp(10, 240);
  int get plannerRecoveryHours => (int.tryParse(_prefs['pl.recovery'] ?? '') ?? pl.defaultRecoveryHours).clamp(
    pl.minRecoveryHours,
    pl.maxRecoveryHours,
  );

  /// Per-group weekly targets the user changed, e.g. "chest=14,legs=10".
  Map<MuscleGroup7, int> get plannerTargets => {
    for (final part in (_prefs['pl.targets'] ?? '').split(','))
      if (part.contains('=') && MuscleGroup7.values.asNameMap()[part.split('=').first] != null)
        if (int.tryParse(part.split('=').last) != null)
          MuscleGroup7.values.asNameMap()[part.split('=').first]!: int.parse(part.split('=').last),
  };

  Future<void> setPlannerGoal(pl.Goal v) => _setNow('pl.goal', v.name);
  Future<void> setPlannerExperience(pl.Experience v) => _setNow('pl.experience', v.name);
  Future<void> setPlannerDaysPerWeek(int v) => _setNow('pl.days', '${v.clamp(minWeeklyGoal, maxWeeklyGoal)}');
  Future<void> setPlannerSessionCap(int minutes) => _setNow('pl.cap', '${minutes.clamp(10, 240)}');
  Future<void> setPlannerRecoveryHours(int h) =>
      _setNow('pl.recovery', '${h.clamp(pl.minRecoveryHours, pl.maxRecoveryHours)}');
  Future<void> setPlannerTargets(Map<MuscleGroup7, int> targets) =>
      _setNow('pl.targets', [for (final e in targets.entries) '${e.key.name}=${e.value}'].join(','));

  /// Records the planned exercises of the day the user actually started from This week, so only plans
  /// that were really offered to train count as "planned" (an unseen plan is never "skipped").
  Future<void> savePlannedStarted(DateTime day, List<Exercise> exercises) {
    final kept = {for (final d in pl.decodePlanned(_prefs['pl.planned'])) dayKey(d.day): d};
    kept[dayKey(day)] = pl.PlannedDay(day, exercises);
    final days = kept.values.toList()..sort((a, b) => a.day.compareTo(b.day));
    final last = days.length > 28 ? days.sublist(days.length - 28) : days;
    return _setNow('pl.planned', pl.encodePlanned(last));
  }

  /// Remembers what was planned, so the planner can see which exercises are never done. Keeps the last 28 days.
  Future<void> savePlanned(pl.WeekPlan plan) {
    final kept = {for (final d in pl.decodePlanned(_prefs['pl.planned'])) dayKey(d.day): d};
    for (final d in plan.days) {
      kept[dayKey(d.day)] = pl.PlannedDay(d.day, [for (final i in d.items) i.exercise]);
    }
    final days = kept.values.toList()..sort((a, b) => a.day.compareTo(b.day));
    final last = days.length > 28 ? days.sublist(days.length - 28) : days;
    return _setNow('pl.planned', pl.encodePlanned(last));
  }

  /// Everything the planner reads, taken from the saved sets, workouts and settings.
  pl.PlannerInput plannerInputs() {
    final cached = _inputsCache;
    if (cached != null && _inputsAt != null && now.difference(_inputsAt!).inSeconds.abs() < 60) return cached;
    _inputsAt = now;
    return _inputsCache = _buildPlannerInputs();
  }

  pl.PlannerInput? _inputsCache;
  DateTime? _inputsAt;

  @override
  void notifyListeners() {
    _inputsCache = null;
    super.notifyListeners();
  }

  pl.PlannerInput _buildPlannerInputs() => pl.PlannerInput(
    today: now,
    goal: plannerGoal,
    experience: plannerExperience,
    daysPerWeek: plannerDaysPerWeek,
    equipment: profile.gear,
    sessionCapMinutes: plannerSessionCap,
    sets: sets,
    planned: pl.decodePlanned(_prefs['pl.planned']),
    recoveryGap: Duration(hours: plannerRecoveryHours),
    targetOverride: plannerTargets.isEmpty ? null : plannerTargets,
    sessionMinutes: [
      for (final s in [...sessions]..sort((a, b) => a.startedAt.compareTo(b.startedAt)))
        if (s.finishedAt != null && s.finishedAt!.isAfter(s.startedAt)) s.finishedAt!.difference(s.startedAt).inMinutes,
    ],
  );

  /// Stored as "day:value", so yesterday's answer does not carry over.
  String? _todayPref(String key) {
    final value = _prefs[key];
    return value != null && value.startsWith('$today:') ? value.substring(today.length + 1) : null;
  }

  Energy? get energy => Energy.values.asNameMap()[_todayPref('energy')];

  List<Exercise> _todayExercises(String key) => [
    for (final id in (_todayPref(key) ?? '').split(',')) ?Exercise.byId(id),
  ];

  /// Exercises the user picked for today.
  List<Exercise> get focus => _todayExercises('focus');

  /// Routine day index chosen for today, or null to follow the rotation.
  int? get todayDayIndex => int.tryParse(_todayPref('dayIndex') ?? '');

  /// One-off exercises added to or removed from today's plan.
  List<Exercise> get todayAdded => _todayExercises('todayAdded');
  List<Exercise> get todayRemoved => _todayExercises('todayRemoved');

  /// Usable days in the active split.
  List<Day> get routineDays => daysOf(split, profile, custom: savedDays).where((d) => d.exercises.isNotEmpty).toList();

  /// What Today offers. When the user has not picked a day or muscles, it is the week planner's next
  /// day, so Today and This week always agree. A pick, a chosen routine day or no history falls back
  /// to the routine rotation (planFor).
  Plan? get plan {
    final base = _rotationPlan;
    if (focus.isNotEmpty || todayDayIndex != null) return base;
    final days = [
      for (final d in pl.planWeek(plannerInputs()).days)
        if (d.items.isNotEmpty) d,
    ];
    if (days.isEmpty) return base;
    final d = days.first;
    final low = energy == Energy.low;
    final items = <Planned>[
      for (final i in d.items)
        if (!todayRemoved.contains(i.exercise)) Planned(i.exercise, low && i.sets > 1 ? i.sets - 1 : i.sets),
    ];
    for (final e in todayAdded) {
      if (!items.any((p) => p.exercise == e)) items.add(Planned(e, profile.sets));
    }
    if (energy == Energy.high && base != null) {
      for (final p in base.items) {
        if (p.extra && !items.any((x) => x.exercise == p.exercise)) items.add(p);
      }
    }
    if (items.isEmpty) return base;
    return Plan(
      pl.dayTitle(d),
      items,
      nudge: base?.nudge,
      dayCount: routineDays.length,
      minutes: d.minutes,
      date: d.day,
    );
  }

  Plan? get _rotationPlan => planFor(
    profile: profile,
    split: split,
    sets: sets,
    today: today,
    custom: savedDays,
    focus: focus,
    energy: energy,
    dayIndex: todayDayIndex,
    added: todayAdded,
    removed: todayRemoved,
  );

  /// XP entries already earned. Stored among the preferences as "xp:...".
  Map<String, int> get _ledger => _ledgerOf(_prefs);
  static Map<String, int> _ledgerOf(Map<String, String> prefs) => {
    for (final e in prefs.entries)
      if (e.key.startsWith('xp:')) e.key.substring(3): int.tryParse(e.value) ?? 0,
  };

  int get xp => totalXp(_ledger);

  /// The highest level ever reached is kept, so a changed curve could never lower it.
  int get level {
    final now = levelFor(xp).level;
    final kept = int.tryParse(_prefs['level'] ?? '') ?? 1;
    return now > kept ? now : kept;
  }

  Rank get rank => Rank.at(level);
  bool get showXp => gameOn && !calm;
  int practised(Exercise e) => setsPractised(_ledger, e);

  bool _syncing = false, _again = false;

  /// Adds whatever the history has newly earned. Reads the database itself, in one step, so a
  /// half-delivered change (as during "Delete everything") is never counted.
  Future<void> _syncGame() async {
    if (_syncing) {
      _again = true;
      return;
    }
    _syncing = true;
    try {
      do {
        _again = false;
        await db.transaction(() async {
          final rows = await db.select(db.loggedSets).get();
          final done = await db.select(db.sessions).get();
          final resting = await db.select(db.restDays).get();
          final prefs = {for (final r in await db.select(db.prefs).get()) r.key: r.value};
          final ledger = _ledgerOf(prefs);
          final records = [
            for (final r in rows)
              if (Exercise.byId(r.exercise) case final e? when !r.warmUp)
                SetRecord(id: r.id, exercise: e, day: r.day, at: r.at),
          ];
          // Muscle levels only go up: keep the highest ever reached.
          final seen = {for (final g in MuscleGroup7.values) g: int.tryParse(prefs['mlevel:${g.name}'] ?? '') ?? 1};
          final raisedLevels = raiseOnly(seen, {for (final g in MuscleGroup7.values) g: muscleLevel(records, g).level});
          for (final g in MuscleGroup7.values) {
            if (raisedLevels[g]! > seen[g]!) await _put('mlevel:${g.name}', '${raisedLevels[g]}');
          }
          final next = earned(
            sets: records,
            finished: {
              for (final s in done)
                if (s.finishedAt != null) s.day,
            },
            rests: {for (final r in resting) r.day},
            weeklyGoal: int.tryParse(prefs['weeklyGoal'] ?? '') ?? defaultWeeklyGoal,
            today: today,
            ledger: ledger,
          );
          final grown = raised(ledger, next);
          if (grown.isEmpty) return;
          for (final e in grown.entries) {
            await _put('xp:${e.key}', '${e.value}');
          }
          final level = levelFor(totalXp({...ledger, ...grown})).level;
          if (level > (int.tryParse(prefs['level'] ?? '') ?? 1)) await _put('level', '$level');
        });
      } while (_again);
    } catch (error) {
      // XP is recomputed from the history next time, so nothing is lost by failing here.
      debugPrint('game sync failed: $error');
    } finally {
      _syncing = false;
    }
  }

  /// The quest on show, the day it was offered or taken, and whether it was taken.
  (Quest, String, bool) get quest {
    final parts = (_prefs['quest'] ?? '').split(':');
    if (parts.length == 3) {
      if (Quest.values.asNameMap()[parts[0]] case final q?) {
        final taken = parts[2] == '1';
        // An offer left alone for a week quietly gives way to the next.
        if (!taken && daysBetween(parts[1], today) >= 7) {
          return (Quest.values[(q.index + 1) % Quest.values.length], today, false);
        }
        return (q, parts[1], taken);
      }
    }
    return (Quest.values.first, today, false);
  }

  bool get questDone {
    final (q, since, taken) = quest;
    return taken &&
        q.done(sets: sets, sessions: [for (final s in sessions) (s.day, s.feel)], since: since, today: today);
  }

  Future<void> takeQuest() => _setNow('quest', '${quest.$1.name}:$today:1');

  /// Moves on to the next one.
  Future<void> passQuest() =>
      _setNow('quest', '${Quest.values[(quest.$1.index + 1) % Quest.values.length].name}:$today:0');

  bool get showWelcome => gameOn && loaded && workout == null && _prefs['welcome'] != today && isAway(sets, today);

  Future<void> closeWelcome() => _setNow('welcome', today);

  void _listen() {
    void on<T>(String name, Stream<T> stream, void Function(T) apply) {
      _subscriptions.add(
        stream.listen(
          (value) {
            apply(value);
            _waiting.remove(name);
            notifyListeners();
            if (name == 'sets' || name == 'sessions' || name == 'rest' || name == 'prefs') _syncGame();
          },
          onError: (Object error) {
            debugPrint('read $name failed: $error');
            problem = "Couldn't read your saved data. It is still on this phone.";
            notifyListeners();
          },
        ),
      );
    }

    on('sets', db.select(db.loggedSets).watch(), (rows) {
      allSets = [
        for (final r in rows)
          if (Exercise.byId(r.exercise) case final exercise?)
            SetRecord(
              id: r.id,
              exercise: exercise,
              day: r.day,
              at: r.at,
              kg: r.kg,
              reps: r.reps,
              seconds: r.seconds,
              warmUp: r.warmUp,
              note: r.note,
              difficulty: Difficulty.parse(r.difficulty),
              session: r.session,
            ),
      ];
      sets = [
        for (final s in allSets)
          if (!s.warmUp) s,
      ];
    });
    on('sessions', db.select(db.sessions).watch(), (rows) => sessions = rows);
    on('food', db.select(db.foodDays).watch(), (rows) {
      food = {
        for (final r in rows)
          r.day: FoodDay(
            status: FoodStatus.values.asNameMap()[r.status] ?? FoodStatus.open,
            counts: {
              Portion.protein: r.protein,
              Portion.vegFruit: r.vegFruit,
              Portion.carbs: r.carbs,
              Portion.water: r.water,
            },
          ),
      };
    });
    on('rest', db.select(db.restDays).watch(), (rows) => restDays = {for (final r in rows) r.day});
    on('prefs', db.select(db.prefs).watch(), (rows) {
      _prefs = {for (final r in rows) r.key: r.value};
      final goal = int.tryParse(_prefs['weeklyGoal'] ?? '');
      weeklyGoal = (goal ?? defaultWeeklyGoal).clamp(minWeeklyGoal, maxWeeklyGoal);
      final gear = {for (final name in (_prefs['gear'] ?? '').split(',')) ?Gear.values.asNameMap()[name]};
      profile = Profile(
        goal: Goal.values.asNameMap()[_prefs['goal']] ?? Goal.fitness,
        experience: Experience.values.asNameMap()[_prefs['experience']] ?? Experience.starting,
        gear: gear.isEmpty ? const Profile().gear : gear,
        diet: Diet.values.asNameMap()[_prefs['diet']],
      );
    });
    on('routines', (db.select(db.routines)..orderBy([(r) => OrderingTerm(expression: r.id)])).watch(), (rows) {
      _routines = rows;
      _buildDays();
    });
    on('items', (db.select(db.routineItems)..orderBy([(i) => OrderingTerm(expression: i.position)])).watch(), (rows) {
      _items = rows;
      _buildDays();
    });
  }

  void _buildDays() {
    savedDays = [
      for (final r in _routines)
        SavedDay(r.id, r.name, [
          for (final item in _items.where((i) => i.routine == r.id)) ?Exercise.byId(item.exercise),
        ]),
    ];
  }

  Future<void> _put(String key, String value) =>
      db.into(db.prefs).insertOnConflictUpdate(PrefsCompanion.insert(key: key, value: value));

  Future<void> saveProfile(Profile value) => _write(
    () => db.transaction(() async {
      await _put('goal', value.goal.name);
      await _put('experience', value.experience.name);
      await _put('gear', value.gear.map((g) => g.name).join(','));
      if (value.diet case final diet?) await _put('diet', diet.name);
    }),
  );

  Future<void> setOnboarded() => _write(() => _put('onboarded', '1'));

  Future<void> setSplit(TrainingSplit value) => _write(() => _put('split', value.name));

  /// An empty list goes back to the routine.
  Future<void> setFocus(List<Exercise> picked) =>
      _write(() => _put('focus', '$today:${picked.map((e) => e.name).join(',')}'));

  /// Switches today's routine day without leaving the routine, or clears the override with null.
  Future<void> setTodayDay(int? index) => _write(
    () => db.transaction(() async {
      await _put('dayIndex', '$today:${index ?? ''}');
      if (index != null) {
        await _put('focus', '$today:');
        await _put('todayAdded', '$today:');
        await _put('todayRemoved', '$today:');
      }
    }),
  );

  /// Cycles to the next usable day in the active split.
  Future<void> cycleTodayDay() {
    final days = routineDays;
    if (days.length <= 1) return Future.value();
    final raw = todayDayIndex;
    final current = raw != null ? raw % days.length : days.indexOf(nextDay(days, sets, today));
    final safeCurrent = current < 0 ? 0 : current;
    return setTodayDay((safeCurrent + 1) % days.length);
  }

  /// Adds a one-off exercise to today's plan without losing the routine day's title.
  Future<void> addTodayExercise(Exercise exercise) {
    final nextAdded = [...todayAdded];
    final nextRemoved = [...todayRemoved];
    if (nextRemoved.contains(exercise)) {
      nextRemoved.remove(exercise);
    } else if (!(plan?.items.any((i) => i.exercise == exercise) ?? false) && !nextAdded.contains(exercise)) {
      nextAdded.add(exercise);
    }
    return _write(
      () => db.transaction(() async {
        await _put('todayAdded', '$today:${nextAdded.map((e) => e.name).join(',')}');
        await _put('todayRemoved', '$today:${nextRemoved.map((e) => e.name).join(',')}');
      }),
    );
  }

  /// Removes a one-off or planned exercise from today's plan without losing the routine day's title.
  Future<void> removeTodayExercise(Exercise exercise) {
    final nextAdded = [...todayAdded];
    final nextRemoved = [...todayRemoved];
    if (nextAdded.contains(exercise)) {
      nextAdded.remove(exercise);
    } else if (!nextRemoved.contains(exercise)) {
      nextRemoved.add(exercise);
    }
    return _write(
      () => db.transaction(() async {
        await _put('todayAdded', '$today:${nextAdded.map((e) => e.name).join(',')}');
        await _put('todayRemoved', '$today:${nextRemoved.map((e) => e.name).join(',')}');
      }),
    );
  }

  Future<void> setEnergy(Energy? value) => _write(() => _put('energy', '$today:${value?.name ?? ''}'));

  Future<void> saveDay(String name, List<Exercise> exercises) => _write(
    () => db.transaction(() async {
      final id = await db.into(db.routines).insert(RoutinesCompanion.insert(name: name));
      for (final (i, e) in exercises.indexed) {
        await db.into(db.routineItems).insert(RoutineItemsCompanion.insert(routine: id, position: i, exercise: e.name));
      }
    }),
  );

  /// Clones a built-in split into custom saved days ('My days') in one step.
  Future<void> cloneSplit(TrainingSplit source, {bool switchToCustom = true, bool replace = false}) {
    if (source == TrainingSplit.custom) return Future.value();
    final days = daysOf(source, profile);
    return _write(
      () => db.transaction(() async {
        if (replace) await db.delete(db.routines).go();
        for (final day in days) {
          final id = await db.into(db.routines).insert(RoutinesCompanion.insert(name: day.name));
          for (final (i, e) in day.exercises.indexed) {
            await db
                .into(db.routineItems)
                .insert(RoutineItemsCompanion.insert(routine: id, position: i, exercise: e.name));
          }
        }
        if (switchToCustom) await _put('split', TrainingSplit.custom.name);
      }),
    );
  }

  /// Updates a saved day's name and/or exercise list in one transaction.
  Future<void> updateDay(int id, {String? name, List<Exercise>? exercises}) => _write(
    () => db.transaction(() async {
      if (name != null) {
        final trimmed = name.trim();
        if (trimmed.isNotEmpty) {
          await (db.update(db.routines)..where((r) => r.id.equals(id))).write(RoutinesCompanion(name: Value(trimmed)));
        }
      }
      if (exercises != null) {
        await (db.delete(db.routineItems)..where((i) => i.routine.equals(id))).go();
        for (final (i, e) in exercises.indexed) {
          await db
              .into(db.routineItems)
              .insert(RoutineItemsCompanion.insert(routine: id, position: i, exercise: e.name));
        }
      }
    }),
  );

  Future<void> renameDay(int id, String name) => updateDay(id, name: name);

  Future<void> addExerciseToDay(int id, Exercise exercise) {
    final day = savedDays.where((d) => d.id == id).firstOrNull;
    if (day == null) return Future.value();
    return updateDay(id, exercises: day.withExercise(exercise).exercises);
  }

  Future<void> removeExerciseFromDay(int id, Exercise exercise) {
    final day = savedDays.where((d) => d.id == id).firstOrNull;
    if (day == null) return Future.value();
    return updateDay(id, exercises: day.withoutExercise(exercise).exercises);
  }

  Future<void> reorderDayExercises(int id, int from, int to) {
    final day = savedDays.where((d) => d.id == id).firstOrNull;
    if (day == null) return Future.value();
    return updateDay(id, exercises: day.moveExercise(from, to).exercises);
  }

  /// Its exercises go with it. Logged sets are not touched.
  Future<void> deleteDay(int id) => _write(() => (db.delete(db.routines)..where((r) => r.id.equals(id))).go());

  /// Puts a removed day back as it was.
  Future<void> restoreDay(SavedDay day) => _write(
    () => db.transaction(() async {
      await db.into(db.routines).insert(RoutinesCompanion.insert(id: Value(day.id), name: day.name));
      for (final (i, e) in day.exercises.indexed) {
        await db
            .into(db.routineItems)
            .insert(RoutineItemsCompanion.insert(routine: day.id, position: i, exercise: e.name));
      }
    }),
  );

  /// Redraw, for example because the date may have changed.
  void refresh() => notifyListeners();

  /// Try again after a read problem.
  Future<void> retry() async {
    await _cancel();
    problem = null;
    _waiting.addAll(_sources);
    notifyListeners();
    _listen();
  }

  Future<T?> _write<T>(Future<T> Function() write) async {
    try {
      final result = await write();
      if (problem != null) {
        problem = null;
        notifyListeners();
      }
      return result;
    } catch (error) {
      debugPrint('write failed: $error');
      problem = "Couldn't save on this phone. What you saved earlier is safe. Try again.";
      notifyListeners();
      return null;
    }
  }

  /// Logs a set for today and returns its id, or null if it could not be saved.
  Future<int?> addSet(
    Exercise exercise, {
    double? kg,
    int? reps,
    int? seconds,
    bool warmUp = false,
    Difficulty? difficulty,
    int? session,
  }) => _write(() async {
    final at = now;
    final id = await db
        .into(db.loggedSets)
        .insert(
          LoggedSetsCompanion.insert(
            exercise: exercise.name,
            day: dayKey(at),
            at: at,
            kg: Value(kg),
            reps: Value(reps),
            seconds: Value(seconds),
            warmUp: Value(warmUp),
            difficulty: Value(difficulty?.name),
            session: Value(session),
          ),
        );
    // Logging a set means today is a training day after all.
    await (db.delete(db.restDays)..where((r) => r.day.equals(dayKey(at)))).go();
    return id;
  });

  Future<void> deleteSet(SetRecord set) =>
      _write(() => (db.delete(db.loggedSets)..where((s) => s.id.equals(set.id))).go());

  /// Puts a deleted set back exactly as it was.
  Future<void> restoreSet(SetRecord set) => _write(
    () => db
        .into(db.loggedSets)
        .insert(
          LoggedSetsCompanion.insert(
            id: Value(set.id),
            exercise: set.exercise.name,
            day: set.day,
            at: set.at,
            kg: Value(set.kg),
            reps: Value(set.reps),
            seconds: Value(set.seconds),
            warmUp: Value(set.warmUp),
            note: Value(set.note),
            difficulty: Value(set.difficulty?.name),
            session: Value(set.session),
          ),
        ),
  );

  /// Rates a set. Null clears the rating.
  Future<void> setDifficulty(int setId, Difficulty? d) => _write(
    () => (db.update(
      db.loggedSets,
    )..where((s) => s.id.equals(setId))).write(LoggedSetsCompanion(difficulty: Value(d?.name))),
  );

  Future<void> setNote(int id, String note) => _write(
    () => (db.update(
      db.loggedSets,
    )..where((s) => s.id.equals(id))).write(LoggedSetsCompanion(note: Value(note.trim().isEmpty ? null : note.trim()))),
  );

  /// The workout in progress today, if there is one.
  Workout? get workout {
    final w = Workout.decode(_prefs['session']);
    return w == null || w.day != today ? null : w;
  }

  bool get finishedToday => sessions.any((s) => s.day == today && s.finishedAt != null);

  /// Shown at once and saved behind, so quick taps build on each other.
  Future<void> saveWorkout(Workout value) {
    // The XP at the moment a workout begins, so the Summary can show everything earned in it
    // (sets now pay at once, before the finish).
    final isNew = (_prefs['session'] ?? '').isEmpty;
    final mark = isNew ? '${value.startedAt.microsecondsSinceEpoch}:$xp' : null;
    _prefs = {..._prefs, 'session': value.encode(), 'xpmark': ?mark};
    notifyListeners();
    return _write(() async {
      await _put('session', value.encode());
      if (mark != null) await _put('xpmark', mark);
    });
  }

  /// The XP this workout started with, or null when it was not recorded (an older workout).
  int? xpAtStartOf(Workout value) {
    final raw = _prefs['xpmark'];
    final prefix = '${value.startedAt.microsecondsSinceEpoch}:';
    if (raw == null || !raw.startsWith(prefix)) return null;
    return int.tryParse(raw.substring(prefix.length));
  }

  /// Closes the workout and returns the id of its record, or null if it could not be saved.
  Future<int?> finishWorkout(Workout value, {String? title, String? focus}) => _write(
    () => db.transaction(() async {
      final id = await db
          .into(db.sessions)
          .insert(
            SessionsCompanion.insert(
              day: value.day,
              startedAt: value.startedAt,
              finishedAt: Value(now),
              title: Value(title ?? value.title),
              focus: Value(focus),
            ),
          );
      // The day's sets logged since the workout began belong to it.
      await (db.update(db.loggedSets)
            ..where((s) => s.day.equals(value.day) & s.at.isBiggerOrEqualValue(value.startedAt) & s.session.isNull()))
          .write(LoggedSetsCompanion(session: Value(id)));
      await _put('session', '');
      return id;
    }),
  );

  Future<void> discardWorkout() => _write(() => _put('session', ''));

  Future<void> setFeel(int session, String feel) => _write(
    () => (db.update(db.sessions)..where((s) => s.id.equals(session))).write(SessionsCompanion(feel: Value(feel))),
  );

  /// Rest between sets, in seconds.
  int restFor(Exercise e) => int.tryParse(_prefs['rest:${e.name}'] ?? '') ?? 90;
  Future<void> setRestFor(Exercise e, int seconds) => _write(() => _put('rest:${e.name}', '$seconds'));

  double stepFor(Exercise e) => double.tryParse(_prefs['step:${e.name}'] ?? '') ?? defaultStep(e);
  Future<void> setStepFor(Exercise e, double kg) => _write(() => _put('step:${e.name}', '$kg'));

  /// "use:day" after the easier week was taken, "no:day" after it was turned down.
  (bool, int)? _easier(Exercise e) {
    final parts = (_prefs['easy:${e.name}'] ?? '').split(':');
    if (parts.length != 2) return null;
    final days = parseDay(today).difference(parseDay(parts[1])).inHours ~/ 24;
    return (parts[0] == 'use', days);
  }

  /// Offer it when progress has stalled, unless answered lately.
  bool offerEasier(Exercise e) {
    final answered = _easier(e);
    return (answered == null || answered.$2 >= 28) && hasHeldSteady(sets, e);
  }

  /// One set fewer, for the week after it was accepted.
  bool easierNow(Exercise e) {
    final answered = _easier(e);
    return answered != null && answered.$1 && answered.$2 < 7;
  }

  Future<void> answerEasier(Exercise e, bool use) =>
      _write(() => _put('easy:${e.name}', '${use ? 'use' : 'no'}:$today'));

  /// Records a missed workout on [day] (up to today) with its sets and optional session feel.
  /// XP and muscle levels only ever increase from the saved history.
  Future<int?> logPastSession({
    required DateTime day,
    required String title,
    required List<({Exercise exercise, int sets, double? kg, int? reps, int? seconds, Difficulty? difficulty})> items,
    Difficulty? feel,
  }) {
    var totalSets = 0;
    for (final item in items) {
      if (item.sets > 0) totalSets += item.sets;
    }
    if (totalSets <= 0) return Future.value(null);
    final current = now;
    final currentKey = dayKey(current);
    final targetKey = dayKey(day);
    if (targetKey.compareTo(currentKey) > 0) return Future.value(null);
    final at = targetKey == currentKey ? current : DateTime(day.year, day.month, day.day, 12);
    final key = dayKey(at);
    final resolvedTitle = title.trim().isEmpty ? 'Past workout' : title.trim();
    final groups = [
      for (final g in MuscleGroup7.values)
        if (items.any((i) => i.sets > 0 && i.exercise.main.any(g.muscles.contains))) g.label,
    ];
    return _write(
      () => db.transaction(() async {
        final sessionId = await db
            .into(db.sessions)
            .insert(
              SessionsCompanion.insert(
                day: key,
                startedAt: at,
                finishedAt: Value(at.add(Duration(minutes: (totalSets * 3).clamp(5, 120)))),
                title: Value(resolvedTitle),
                feel: Value(feel?.name),
                focus: Value(groups.isEmpty ? null : groups.join(', ')),
              ),
            );
        var idx = 0;
        for (final item in items) {
          for (var i = 0; i < item.sets; i++) {
            await db
                .into(db.loggedSets)
                .insert(
                  LoggedSetsCompanion.insert(
                    exercise: item.exercise.name,
                    day: key,
                    at: at.add(Duration(seconds: idx++)),
                    kg: Value(item.kg),
                    reps: Value(item.reps),
                    seconds: Value(item.seconds),
                    difficulty: Value(item.difficulty?.name),
                    session: Value(sessionId),
                  ),
                );
          }
        }
        await (db.delete(db.restDays)..where((r) => r.day.equals(key))).go();
        return sessionId;
      }),
    );
  }

  Future<void> setRest(bool rest) => setRestForDay(now, rest);

  /// Marks or unmarks [day] (up to today) as a rest day.
  Future<void> setRestForDay(DateTime day, bool rest) {
    final key = dayKey(day);
    if (rest && key.compareTo(today) > 0) return Future.value();
    return _write(
      () => rest
          ? db.into(db.restDays).insertOnConflictUpdate(RestDaysCompanion.insert(day: key))
          : (db.delete(db.restDays)..where((r) => r.day.equals(key))).go(),
    );
  }

  /// Records a pre or post workout meal choice (or that it was skipped).
  Future<void> logMeal({required String day, required String slot, required String meal, bool skipped = false}) =>
      _write(
        () => db
            .into(db.mealLogs)
            .insert(MealLogsCompanion.insert(day: day, at: now, slot: slot, meal: meal, skipped: Value(skipped))),
      );

  /// All meal choices, oldest first, updated as they change.
  Stream<List<MealLog>> mealLogs() =>
      (db.select(db.mealLogs)..orderBy([(m) => OrderingTerm(expression: m.id)])).watch();

  Future<void> saveFood(FoodDay value) => _write(
    () => db
        .into(db.foodDays)
        .insertOnConflictUpdate(
          FoodDaysCompanion.insert(
            day: today,
            protein: Value(value.of(Portion.protein)),
            vegFruit: Value(value.of(Portion.vegFruit)),
            carbs: Value(value.of(Portion.carbs)),
            water: Value(value.of(Portion.water)),
            status: Value(value.status.name),
          ),
        ),
  );

  /// Changes one portion count. Reads the newest value, so quick taps are not lost.
  Future<void> changeFood(Portion portion, int by) => setFood(foodToday.change(portion, by));

  Future<void> setFood(FoodDay next) {
    food = {...food, today: next};
    notifyListeners();
    return saveFood(next);
  }

  /// True on the first start of each day, and notes that it was. If storage fails, the short intro
  /// is the harmless answer.
  Future<bool?> claimFullIntro() async {
    try {
      // With animations switched off there is no opening to play.
      final motion = await (db.select(db.prefs)..where((p) => p.key.equals('motion'))).getSingleOrNull();
      if (motion?.value == '0') return null;
      final day = today;
      final seen = await (db.select(db.prefs)..where((p) => p.key.equals('introDay'))).getSingleOrNull();
      if (seen?.value == day) return false;
      await db.into(db.prefs).insertOnConflictUpdate(PrefsCompanion.insert(key: 'introDay', value: day));
      return true;
    } catch (error) {
      debugPrint('intro day failed: $error');
      return false;
    }
  }

  Future<void> setWeeklyGoal(int goal) => _write(
    () => db
        .into(db.prefs)
        .insertOnConflictUpdate(
          PrefsCompanion.insert(key: 'weeklyGoal', value: '${goal.clamp(minWeeklyGoal, maxWeeklyGoal)}'),
        ),
  );

  /// Every listener stops at once, so none can report into a disposed object.
  Future<void> _cancel() {
    final stopping = [for (final s in _subscriptions) s.cancel()];
    _subscriptions.clear();
    return Future.wait(stopping);
  }

  @override
  void dispose() {
    _cancel();
    super.dispose();
  }
}
