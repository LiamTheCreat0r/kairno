import 'package:drift/drift.dart';

import '../data/database.dart';

/// Tout ce que la base sait. Quelques lignes par jour : tout tient en mémoire.
typedef Journal = ({
  List<Habit> habits,

  /// De la plus ancienne à la plus récente.
  List<Day> days,
  List<HabitLog> logs,
  List<TimerRun> timers,
  String? name,
});

/// Lit et écrit les journées. Ne connaît pas les règles.
class DayRepository {
  DayRepository(this._db);

  final KairnoDatabase _db;

  Future<Journal> read() => _db.transaction(() async {
    final habits =
        await (_db.select(_db.habits)..orderBy([
              (h) => OrderingTerm.asc(h.position),
              (h) => OrderingTerm.asc(h.id),
            ]))
            .get();
    final days = await (_db.select(
      _db.days,
    )..orderBy([(d) => OrderingTerm.asc(d.date)])).get();
    final logs = await _db.select(_db.habitLogs).get();
    final timers = await _db.select(_db.timerRuns).get();
    final settings = await _db.select(_db.settingsTable).getSingle();
    return (
      habits: habits,
      days: days,
      logs: logs,
      timers: timers,
      name: settings.name,
    );
  });

  /// Remplit une liste vide. Provisoire : l'étape 7 permettra de choisir ses
  /// premières habitudes.
  Future<void> addFirstHabits(DateTime date) => _db.batch(
    (batch) => batch.insertAll(_db.habits, [
      for (final (i, (name, type, target, unit)) in const [
        ('Se lever à 7 h', HabitType.check, 1, null),
        ('Une heure sans téléphone', HabitType.check, 1, null),
        ('Marcher 20 minutes', HabitType.timer, 20, null),
        ('Lire 10 pages', HabitType.count, 10, 'pages'),
      ].indexed)
        HabitsCompanion.insert(
          name: name,
          type: type,
          target: Value(target),
          unit: Value(unit),
          position: i,
          createdOn: date,
        ),
    ]),
  );

  Future<Habit> addHabit(HabitsCompanion habit) =>
      _db.into(_db.habits).insertReturning(habit);

  // `toCompanion(false)` : une valeur effacée doit l'être aussi dans la base.

  Future<void> saveHabit(Habit habit) =>
      _db.into(_db.habits).insertOnConflictUpdate(habit.toCompanion(false));

  /// D'un bloc : une journée ne peut pas être fermée sans que la suivante
  /// s'ouvre.
  Future<void> saveDays(Iterable<Day> days) => _db.batch(
    (batch) => batch.insertAllOnConflictUpdate(_db.days, [
      for (final day in days) day.toCompanion(false),
    ]),
  );

  Future<void> saveLog(HabitLog log) =>
      _db.into(_db.habitLogs).insertOnConflictUpdate(log.toCompanion(false));

  Future<void> saveName(String? name) => _db
      .update(_db.settingsTable)
      .write(SettingsTableCompanion(name: Value(name)));

  Future<void> saveTimer(TimerRun run) =>
      _db.into(_db.timerRuns).insertOnConflictUpdate(run.toCompanion(false));

  Future<void> deleteTimer(int habitId) =>
      (_db.delete(_db.timerRuns)..where((t) => t.habitId.equals(habitId))).go();
}
