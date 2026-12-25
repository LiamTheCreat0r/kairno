import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/data/database.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

void main() {
  late KairnoDatabase db;
  final today = DateTime.utc(2026, 12, 22);

  setUp(() => db = KairnoDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> addHabit({Value<Set<int>> weekdays = const Value.absent()}) => db
      .into(db.habits)
      .insert(
        HabitsCompanion.insert(
          name: 'Lire',
          type: HabitType.count,
          target: const Value(10),
          unit: const Value('pages'),
          weekdays: weekdays,
          position: 0,
          createdOn: today,
        ),
      );

  test('les réglages existent dès la création', () async {
    final settings = await db.select(db.settingsTable).getSingle();
    expect(settings.firstLaunch, isTrue);
    expect(settings.reminders, isFalse);
  });

  test('une habitude relue est la même, tous les jours par défaut', () async {
    await addHabit();
    await addHabit(weekdays: const Value({1, 5, 7}));
    final [every, some] = await db.select(db.habits).get();
    expect(every.weekdays, {1, 2, 3, 4, 5, 6, 7});
    expect(some.weekdays, {1, 5, 7});
    expect(every.type, HabitType.count);
    expect(every.createdOn, today);
    expect(every.archivedOn, isNull);
  });

  test('un seul relevé par habitude et par jour', () async {
    final id = await addHabit();
    Future<void> log(int value) => db
        .into(db.habitLogs)
        .insertOnConflictUpdate(
          HabitLogsCompanion.insert(
            habitId: id,
            // L'heure ne compte pas, seulement la date.
            date: today.add(Duration(hours: value)),
            value: Value(value),
          ),
        );
    await log(4);
    await log(10);
    expect((await db.select(db.habitLogs).getSingle()).value, 10);
  });

  test('un relevé sans habitude est refusé', () {
    expect(
      db
          .into(db.habitLogs)
          .insert(HabitLogsCompanion.insert(habitId: 99, date: today)),
      throwsA(isA<SqliteException>()),
    );
  });

  test('les journées se trient par date', () async {
    for (final date in [today, DateTime.utc(2026, 9, 30)]) {
      await db
          .into(db.days)
          .insert(
            DaysCompanion.insert(
              date: date,
              status: DayStatus.ongoing,
              seed: 23,
            ),
          );
    }
    final days = await (db.select(
      db.days,
    )..orderBy([(d) => OrderingTerm.asc(d.date)])).get();
    expect(days.last.date, today);
  });

  test('version 1 : les tempêtes deviennent des haltes', () async {
    final raw = sqlite3.openInMemory();
    final v2 = KairnoDatabase(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    await v2.select(v2.days).get();
    await v2.close();
    raw
      ..execute(
        "INSERT INTO days (date, status, seed) VALUES ('2026-12-21', 'storm', 1)",
      )
      ..execute('ALTER TABLE habits DROP COLUMN on_day')
      ..execute('ALTER TABLE settings DROP COLUMN name')
      ..execute('PRAGMA user_version = 1');

    final upgraded = KairnoDatabase(NativeDatabase.opened(raw));
    final day = await upgraded.select(upgraded.days).getSingle();
    expect(day.status, DayStatus.halt);
    expect(await upgraded.select(upgraded.habits).get(), isEmpty);
    final settings = await upgraded.select(upgraded.settingsTable).getSingle();
    expect(settings.name, isNull);
    await upgraded.close();
  });
}
