import 'package:drift/drift.dart';

import '../data/database.dart';

/// Ce que la base sait au moment d'ouvrir une journée.
typedef Journal = ({
  List<Habit> habits,

  /// De la plus ancienne à la plus récente.
  List<Day> days,

  /// Les relevés de la dernière journée ouverte, par habitude.
  Map<int, HabitLog> logs,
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
    final logs = days.isEmpty
        ? const <HabitLog>[]
        : await (_db.select(
            _db.habitLogs,
          )..where((l) => l.date.equalsValue(days.last.date))).get();
    return (
      habits: habits,
      days: days,
      logs: {for (final log in logs) log.habitId: log},
    );
  });

  /// Remplit un sac vide. Provisoire : l'étape 3 permet de créer ses
  /// habitudes, l'étape 7 de choisir les premières.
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

  /// D'un bloc : une journée ne peut pas être fermée sans que la suivante
  /// s'ouvre.
  Future<void> saveDays(Iterable<Day> days) => _db.batch(
    (batch) => batch.insertAllOnConflictUpdate(_db.days, [
      // `false` : une valeur effacée doit l'être aussi dans la base.
      for (final day in days) day.toCompanion(false),
    ]),
  );

  Future<void> saveLog(HabitLog log) =>
      _db.into(_db.habitLogs).insertOnConflictUpdate(log.toCompanion(false));
}
