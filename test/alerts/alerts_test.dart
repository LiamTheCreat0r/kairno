import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/alerts/alerts.dart';
import 'package:kairno/data/database.dart';
import 'package:kairno/day/day_controller.dart';
import 'package:kairno/day/day_repository.dart';

import '../support.dart';

void main() {
  late KairnoDatabase db;
  late DateTime now;
  late DayController day;
  late FakeAlerts alerts;
  late AlertSync sync;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = KairnoDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 22, 9, 30); // un mardi
    day = await DayController.open(DayRepository(db), now: () => now);
    alerts = FakeAlerts();
    sync = AlertSync(day, alerts);
  });

  tearDown(() async {
    await sync.done;
    sync.dispose();
    await day.saved;
    day.dispose();
    await db.close();
  });

  Future<List<Alert>> planned() async {
    await sync.done;
    return alerts.planned.values.toList();
  }

  void remind(Habit habit, int? minutes, {Set<int>? weekdays}) =>
      day.editHabit(habit, (
        name: habit.name,
        type: habit.type,
        target: habit.target,
        unit: habit.unit,
        weekdays: weekdays ?? habit.weekdays,
        onDay: habit.onDay,
        reminder: minutes,
      ));

  test('un rappel les jours prévus, pendant deux semaines', () async {
    remind(day.planned.last, 22 * 60, weekdays: {2, 4});
    final all = await planned();
    expect(all.map((a) => a.at), [
      DateTime(2026, 12, 22, 22),
      DateTime(2026, 12, 24, 22),
      DateTime(2026, 12, 29, 22),
      DateTime(2026, 12, 31, 22),
    ]);
    expect(all.first.title, 'Lire 10 pages');
    expect(all.first.body, '10 pages, et tu dors 30 m plus haut.');
  });

  test('rien pour ce qui est fait, passé ou un jour de repos', () async {
    final today = DateTime(2026, 12, 22, 22);
    remind(day.planned.first, 22 * 60);
    expect((await planned()).first.at, today);
    day.toggle(day.planned.first);
    expect((await planned()).first.at, DateTime(2026, 12, 23, 22));
    day.toggle(day.planned.first);
    expect(await planned(), contains(predicate<Alert>((a) => a.at == today)));
    day.rest();
    expect(
      await planned(),
      isNot(contains(predicate<Alert>((a) => a.at == today))),
    );
    day.walkAnyway();
    remind(day.planned.first, 8 * 60); // déjà passé aujourd'hui
    expect((await planned()).first.at, DateTime(2026, 12, 23, 8));
    remind(day.planned.first, null);
    expect(await planned(), isEmpty);
  });

  test('un rappel à 1 h appartient encore à la journée', () async {
    remind(day.planned.first, 60, weekdays: {2});
    expect((await planned()).first.at, DateTime(2026, 12, 23, 1));
  });

  test('le minuteur sonne à la fin, sauf en pause', () async {
    final walk = day.planned[2];
    day.startTimer(walk);
    final alert = (await planned()).single;
    expect(alert.kind, AlertKind.timer);
    expect(alert.at, now.add(const Duration(minutes: 20)));

    now = now.add(const Duration(minutes: 5));
    day.pauseTimer(walk);
    expect(await planned(), isEmpty);
    expect(alerts.rung, isEmpty);
    day.startTimer(walk);
    expect((await planned()).single.at, now.add(const Duration(minutes: 15)));

    // Au bout, on ne coupe pas la sonnerie.
    now = now.add(const Duration(minutes: 15));
    await day.catchUp();
    await sync.done;
    expect(day.isDone(walk), isTrue);
    expect(alerts.rung, hasLength(1));
  });

  test('jamais plus que ce qu’un iPhone peut garder', () async {
    for (final habit in day.planned) {
      remind(habit, 22 * 60);
    }
    expect(await planned(), hasLength(50));
  });

  test('autorisées après coup, tout est reprogrammé', () async {
    alerts.allowed.value = false;
    remind(day.planned.first, 22 * 60);
    await sync.done;
    alerts.planned.clear();
    alerts.allowed.value = true;
    expect(await planned(), hasLength(14));
  });
}
