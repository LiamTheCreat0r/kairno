import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tables.dart';

export 'tables.dart' show DayStatus, HabitType;

part 'database.g.dart';

/// Tout reste sur le téléphone : ni compte, ni serveur.
///
/// Après un changement dans `tables.dart` : `dart run build_runner build`, et,
/// dès que l'appli est entre les mains de quelqu'un, augmenter [schemaVersion]
/// avec une migration.
@DriftDatabase(tables: [Habits, HabitLogs, Days, TimerRuns, SettingsTable])
class KairnoDatabase extends _$KairnoDatabase {
  KairnoDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'kairno'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(settingsTable)
          .insert(const SettingsTableCompanion(id: Value(1)));
    },
    onUpgrade: (m, from, _) async {
      // Version 2 : on ne redescend plus, la tempête devient une halte.
      if (from < 2) {
        await customStatement(
          "UPDATE days SET status = 'halt' WHERE status = 'storm'",
        );
      }
      // Version 3 : des tâches pour un jour précis.
      if (from < 3) await m.addColumn(habits, habits.onDay);
      // Version 4 : un prénom dans le profil.
      if (from < 4) await m.addColumn(settingsTable, settingsTable.name);
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

/// S'ouvre à la première requête.
final databaseProvider = Provider<KairnoDatabase>((ref) {
  final database = KairnoDatabase();
  ref.onDispose(database.close);
  return database;
});
