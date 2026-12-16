// Everything is stored on the phone in SQLite, through Drift.
import 'package:drift/drift.dart';

part 'database.g.dart';

@TableIndex(name: 'logged_sets_day', columns: {#day})
class LoggedSets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get exercise => text()();

  /// Local date, yyyy-mm-dd.
  TextColumn get day => text()();
  DateTimeColumn get at => dateTime()();
  RealColumn get kg => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get seconds => integer().nullable()();

  /// Added in version 2. Older sets have neither and count as working sets.
  BoolColumn get warmUp => boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();

  /// Added in version 3. A Difficulty name; null means not rated.
  TextColumn get difficulty => text().nullable()();

  /// Added in version 3. The workout this set belongs to; null for older sets.
  IntColumn get session => integer().nullable()();
}

@DataClassName('FoodRow')
class FoodDays extends Table {
  TextColumn get day => text()();
  IntColumn get protein => integer().withDefault(const Constant(0))();
  IntColumn get vegFruit => integer().withDefault(const Constant(0))();
  IntColumn get carbs => integer().withDefault(const Constant(0))();
  IntColumn get water => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('open'))();

  @override
  Set<Column<Object>> get primaryKey => {day};
}

class RestDays extends Table {
  TextColumn get day => text()();

  @override
  Set<Column<Object>> get primaryKey => {day};
}

class Prefs extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// One finished workout. XP is fixed when it is finished. Used from Phase 3C.
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get day => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  TextColumn get feel => text().nullable()();
  IntColumn get xp => integer().withDefault(const Constant(0))();

  /// Added in version 3.
  TextColumn get title => text().nullable()();
  TextColumn get focus => text().nullable()();
}

/// A day the user saved for their own split.
class Routines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
}

class RoutineItems extends Table {
  IntColumn get routine => integer().references(Routines, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get exercise => text()();

  @override
  Set<Column<Object>> get primaryKey => {routine, position};
}

/// Added in version 3: the pre and post workout meal choices. [slot] is 'pre' or 'post'.
@TableIndex(name: 'meal_logs_day', columns: {#day})
class MealLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get day => text()();
  DateTimeColumn get at => dateTime()();
  TextColumn get slot => text()();
  TextColumn get meal => text()();
  BoolColumn get skipped => boolean().withDefault(const Constant(false))();
}

@DriftDatabase(tables: [LoggedSets, FoodDays, RestDays, Prefs, Sessions, Routines, RoutineItems, MealLogs])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Raise this with every schema change, add the step below, and dump the new schema (see README).
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Each later version adds its step here. Only add: nothing the user saved is rewritten.
    onUpgrade: (m, from, to) async {
      if (from < 1 || to != 3) throw StateError('No migration from schema $from to $to');
      if (from < 2) {
        await m.addColumn(loggedSets, loggedSets.warmUp);
        await m.addColumn(loggedSets, loggedSets.note);
        await m.createTable(sessions);
        await m.createTable(routines);
        await m.createTable(routineItems);
      }
      if (from < 3) {
        await m.addColumn(loggedSets, loggedSets.difficulty);
        await m.addColumn(loggedSets, loggedSets.session);
        // A v1 upgrade has just created sessions with these columns already.
        if (from >= 2) {
          await m.addColumn(sessions, sessions.title);
          await m.addColumn(sessions, sessions.focus);
        }
        await m.createTable(mealLogs);
        await m.createIndex(mealLogsDay);
      }
    },
    beforeOpen: (details) async => customStatement('PRAGMA foreign_keys = ON'),
  );
}
