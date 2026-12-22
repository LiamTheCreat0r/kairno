import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/data/database.dart';
import 'package:kairno/day/day_controller.dart';
import 'package:kairno/day/day_repository.dart';

void main() {
  late KairnoDatabase db;
  late DateTime now;
  final opened = <DayController>[];

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = KairnoDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 22, 9, 30); // un mardi
  });

  tearDown(() async {
    for (final day in opened) {
      await day.saved;
      day.dispose();
    }
    opened.clear();
    await db.close();
  });

  /// Lance l'appli. Une appli déjà ouverte est d'abord fermée.
  Future<DayController> launch({bool arrive = true}) async {
    if (opened.isNotEmpty) {
      await opened.last.saved;
      opened.removeLast().dispose();
    }
    final day = await DayController.open(DayRepository(db), now: () => now);
    if (arrive) day.sceneLost(); // personne à attendre au bivouac
    opened.add(day);
    return day;
  }

  void holdAll(DayController day) {
    for (final (i, habit) in day.planned.indexed) {
      if (!day.state.done[i]) day.toggle(habit);
    }
  }

  Future<List<Day>> history() async {
    await opened.last.saved;
    return db.select(db.days).get();
  }

  test('premier lancement : quatre habitudes, au village', () async {
    final day = await launch();
    expect(day.planned, hasLength(4));
    expect(day.state.altitude, 180);
    expect(day.date, DateTime.utc(2026, 12, 22));
    expect(day.phase, DayPhase.walking);
  });

  test('chaque habitude tenue ajoute 30 m, décocher annule', () async {
    final day = await launch();
    day.toggle(day.planned.first);
    expect(day.state.altitude, 210);
    expect(day.completedAt(day.planned.first), now);
    day.toggle(day.planned.first);
    expect(day.state.altitude, 180);
    expect(day.completedAt(day.planned.first), isNull);
  });

  test('compter jusqu’à la cible, et corriger', () async {
    final day = await launch();
    final read = day.planned.last;
    for (var i = 0; i < 9; i++) {
      day.count(read);
    }
    expect(day.state.altitude, 180);
    day.count(read, -1);
    expect(day.valueOf(read), 8);

    // Coché d'un coup par erreur : on retrouve le compte.
    day.toggle(read);
    expect(day.valueOf(read), 10);
    expect(day.state.altitude, 210);
    day.toggle(read);
    expect(day.valueOf(read), 8);
  });

  group('fermer et rouvrir', () {
    test('en pleine journée', () async {
      var day = await launch();
      day.toggle(day.planned.first);
      day.count(day.planned.last, 4);
      day.toggle(day.planned[1]);
      day.toggle(day.planned[1]); // décochée

      now = now.add(const Duration(hours: 3));
      day = await launch();
      expect(day.state.done, [true, false, false, false]);
      expect(day.valueOf(day.planned.last), 4);
      expect(day.completedAt(day.planned.first), DateTime(2026, 12, 22, 9, 30));
      expect(day.completedAt(day.planned[1]), isNull);
    });

    test('au bivouac, avec un mot, puis effacé', () async {
      var day = await launch();
      holdAll(day);
      expect(day.phase, DayPhase.bivouac);
      day.write('Content d’y être allé.');
      day = await launch();
      expect(day.phase, DayPhase.bivouac);
      expect(day.note, 'Content d’y être allé.');
      day.write('');
      day = await launch();
      expect(day.note, '');
    });

    test('la journée posée, toujours corrigeable', () async {
      var day = await launch();
      holdAll(day);
      day.finish();
      day = await launch();
      expect(day.phase, DayPhase.finished);
      expect(day.state.altitude, 300);

      day.correct();
      expect(day.phase, DayPhase.walking);
      day.toggle(day.planned.first);
      day = await launch();
      expect(day.phase, DayPhase.walking);
      expect(day.state.altitude, 270);
    });
  });

  test('corriger, puis revenir au feu sans rien changer', () async {
    final day = await launch();
    holdAll(day);
    day.correct();
    expect(day.phase, DayPhase.walking);
    day.backToCamp();
    expect(day.phase, DayPhase.bivouac);
  });

  group('le lendemain', () {
    test('après un bivouac, même sans avoir fini la journée', () async {
      var day = await launch();
      holdAll(day);
      now = DateTime(2026, 12, 23, 3, 59);
      day = await launch();
      expect(day.date, DateTime.utc(2026, 12, 22));

      now = DateTime(2026, 12, 23, 4);
      day = await launch();
      expect(day.phase, DayPhase.walking);
      expect(day.date, DateTime.utc(2026, 12, 23));
      expect(day.state.altitude, 300);
      expect(day.state.done, everyElement(isFalse));
      final [yesterday, today] = await history();
      expect(yesterday.status, DayStatus.bivouac);
      expect(yesterday.meters, 120);
      expect(today.status, DayStatus.ongoing);
    });

    test('la tempête attend d’avoir été annoncée', () async {
      var day = await launch();
      holdAll(day);
      now = DateTime(2026, 12, 23, 8);
      day = await launch();
      day.toggle(day.planned.first);

      now = DateTime(2026, 12, 24, 8);
      day = await launch();
      expect(day.phase, DayPhase.storm);
      expect(day.state.altitude, 300);
      expect(day.date, DateTime.utc(2026, 12, 24));
      day = await launch(); // refermée sans avoir répondu
      expect(day.phase, DayPhase.storm);

      day.setOut();
      expect(day.phase, DayPhase.walking);
      expect(day.state.altitude, 300);
      expect(day.state.done, everyElement(isFalse));
      day = await launch();
      expect(day.phase, DayPhase.walking);
      expect((await history()).map((d) => d.status), [
        DayStatus.bivouac,
        DayStatus.storm,
        DayStatus.ongoing,
      ]);
    });

    test('plusieurs jours sans ouvrir l’appli', () async {
      var day = await launch();
      holdAll(day);
      day.finish();
      now = DateTime(2026, 12, 25, 8);
      day = await launch();
      expect(day.phase, DayPhase.storm);
      expect(day.state.altitude, 300);
      day.setOut();
      expect((await history()).map((d) => d.status), [
        DayStatus.bivouac,
        DayStatus.storm,
        DayStatus.storm,
        DayStatus.ongoing,
      ]);
    });

    test('un jour sans habitude prévue ne coûte rien', () async {
      var day = await launch();
      await db
          .update(db.habits)
          .write(const HabitsCompanion(weekdays: Value({2, 4})));
      day = await launch();
      holdAll(day);
      now = DateTime(2026, 12, 24, 8); // jeudi, le mercredi est libre
      day = await launch();
      expect(day.phase, DayPhase.walking);
      expect(day.state.altitude, 300);
      expect((await history())[1].status, DayStatus.neutral);
    });

    test('l’appli restée ouverte passe seule au lendemain', () async {
      final day = await launch();
      holdAll(day);
      await day.catchUp(); // toujours le même jour
      expect(day.date, DateTime.utc(2026, 12, 22));
      now = DateTime(2026, 12, 23, 7);
      await day.catchUp();
      expect(day.date, DateTime.utc(2026, 12, 23));
      expect(day.state.altitude, 300);
      expect(day.phase, DayPhase.walking);
    });

    test('voyager vers l’ouest ne fait pas revenir à la veille', () async {
      now = DateTime(2026, 12, 23, 5);
      var day = await launch();
      day.toggle(day.planned.first);
      now = DateTime(2026, 12, 22, 23);
      day = await launch();
      expect(day.date, DateTime.utc(2026, 12, 23));
      expect(day.state.altitude, 210);
    });
  });

  test('le bivouac attend l’arrivée du randonneur', () async {
    final day = await launch(arrive: false);
    holdAll(day);
    expect(day.phase, DayPhase.walking);
    day.campReached();
    expect(day.phase, DayPhase.bivouac);
  });

  test('une arrivée annoncée trop tard est ignorée', () async {
    final day = await launch(arrive: false);
    holdAll(day);
    day.toggle(day.planned.first);
    day.campReached();
    day.toggle(day.planned.first);
    expect(day.atCamp, isFalse);
  });
}
