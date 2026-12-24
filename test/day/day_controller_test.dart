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
  });

  test('le prénom et les totaux survivent à un redémarrage', () async {
    var day = await launch();
    expect(day.name, isEmpty);
    day.rename('  Camille ');
    holdAll(day);
    now = DateTime(2026, 12, 24, 9);
    day = await launch();
    expect(day.name, 'Camille');
    expect(day.dayCount, 3);
    expect(day.heldCount, 4);

    day.rename('');
    day = await launch();
    expect(day.name, isEmpty);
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

    test('tout tenu, avec un mot, puis effacé', () async {
      var day = await launch();
      holdAll(day);
      day.write('Content d’y être allé.');
      day = await launch();
      expect(day.state.isComplete, isTrue);
      expect(day.note, 'Content d’y être allé.');
      day.write('');
      day = await launch();
      expect(day.note, '');

      day.toggle(day.planned.first); // corrigeable jusqu'à 4 h
      day = await launch();
      expect(day.state.altitude, 270);
    });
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
      expect(day.date, DateTime.utc(2026, 12, 23));
      expect(day.state.altitude, 300);
      expect(day.state.done, everyElement(isFalse));
      final [yesterday, today] = await history();
      expect(yesterday.status, DayStatus.bivouac);
      expect(yesterday.meters, 120);
      expect(today.status, DayStatus.ongoing);
    });

    test('journée incomplète : on garde ce qu’on a gagné', () async {
      var day = await launch();
      day.toggle(day.planned.first);
      now = DateTime(2026, 12, 23, 8);
      day = await launch();
      expect(day.state.altitude, 210);
      expect(day.state.done, everyElement(isFalse));

      now = DateTime(2026, 12, 24, 8); // rien fait la veille
      day = await launch();
      expect(day.state.altitude, 210);
      expect((await history()).map((d) => (d.status, d.meters)), [
        (DayStatus.halt, 30),
        (DayStatus.halt, 0),
        (DayStatus.ongoing, 0),
      ]);
      expect(day.history.map((h) => h.altitude), [210, 210]);
    });

    test('plusieurs jours sans ouvrir l’appli', () async {
      var day = await launch();
      holdAll(day);
      now = DateTime(2026, 12, 25, 8);
      day = await launch();
      expect(day.state.altitude, 300);
      expect((await history()).map((d) => d.status), [
        DayStatus.bivouac,
        DayStatus.halt,
        DayStatus.halt,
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
    expect(day.atCamp, isFalse);
    day.campReached();
    expect(day.atCamp, isTrue);
  });

  test('une arrivée annoncée trop tard est ignorée', () async {
    final day = await launch(arrive: false);
    holdAll(day);
    day.toggle(day.planned.first);
    day.campReached();
    day.toggle(day.planned.first);
    expect(day.atCamp, isFalse);
  });

  group('jour de repos', () {
    test('un par semaine, sans rien perdre', () async {
      var day = await launch();
      day.toggle(day.planned.first);
      day.rest();
      expect(day.isResting, isTrue);
      expect(day.state.altitude, 210);
      day.toggle(day.planned[1]); // sans effet
      expect(day.state.altitude, 210);

      day = await launch();
      expect(day.isResting, isTrue);
      now = DateTime(2026, 12, 23, 8);
      day = await launch();
      expect(day.state.altitude, 210);
      expect(day.hasRest, isFalse);
      day.rest();
      expect(day.isResting, isFalse);
      expect((await history()).first.status, DayStatus.refuge);

      now = DateTime(2026, 12, 28, 8); // lundi
      day = await launch();
      expect(day.hasRest, isTrue);
    });

    test('on peut changer d’avis', () async {
      final day = await launch();
      day.rest();
      day.walkAnyway();
      expect(day.isResting, isFalse);
      expect(day.hasRest, isTrue);
    });
  });

  group('les habitudes', () {
    const stretch = (
      name: 'Étirements',
      type: HabitType.check,
      target: 1,
      unit: null,
      weekdays: {1, 2, 3, 4, 5, 6, 7},
      onDay: null,
      reminder: null,
    );

    test('en ajouter une, jusqu’à cinq', () async {
      var day = await launch();
      await day.addHabit(stretch);
      expect(day.planned.last.name, 'Étirements');
      expect(day.isFull, isTrue);
      await day.addHabit(stretch);
      day = await launch();
      expect(day.habits, hasLength(5));
    });

    test('changer la cible garde une habitude déjà tenue', () async {
      var day = await launch();
      final read = day.planned.last;
      day.toggle(read);
      day.editHabit(read, (
        name: 'Lire',
        type: HabitType.count,
        target: 20,
        unit: 'pages',
        weekdays: read.weekdays,
        onDay: null,
        reminder: null,
      ));
      day = await launch();
      expect(day.planned.last.name, 'Lire');
      expect(day.valueOf(day.planned.last), 20);
      expect(day.state.altitude, 210);
    });

    test('un autre jour : elle reste, sans compter aujourd’hui', () async {
      final day = await launch();
      final read = day.planned.last;
      day.editHabit(read, (
        name: read.name,
        type: read.type,
        target: read.target,
        unit: read.unit,
        weekdays: {6, 7},
        onDay: null,
        reminder: null,
      ));
      expect(day.planned, hasLength(3));
      expect(day.habits, hasLength(4));
    });

    test('retirer, annuler, et garder le carnet juste', () async {
      var day = await launch();
      holdAll(day);
      now = DateTime(2026, 12, 23, 8);
      day = await launch();
      final first = day.planned.first;
      day.archive(first);
      expect(day.habits, hasLength(3));
      expect(day.state.altitude, 300); // hier n'a pas changé
      day.restore(first.id);
      expect(day.habits.first.name, first.name);
      day.archive(first);
      day = await launch();
      expect(day.habits, hasLength(3));
      expect(day.climbed, 120);
    });
  });

  group('les tâches d’un seul jour', () {
    final tomorrow = DateTime.utc(2026, 12, 23);
    HabitDraft task(DateTime onDay, [String name = 'Appeler']) => (
      name: name,
      type: HabitType.check,
      target: 1,
      unit: null,
      weekdays: {1, 2, 3, 4, 5, 6, 7},
      onDay: onDay,
      reminder: null,
    );

    test('prévue demain, elle compte demain et pas après', () async {
      var day = await launch();
      await day.addHabit(task(tomorrow));
      expect(day.planned, hasLength(4));
      expect(day.habits, hasLength(4));
      expect(day.tasksOn(tomorrow), 1);
      expect(day.plannedOn(tomorrow), hasLength(5));

      now = DateTime(2026, 12, 23, 8);
      day = await launch();
      expect(day.planned.last.name, 'Appeler');
      day.toggle(day.planned.last);
      expect(day.state.altitude, 210);

      now = DateTime(2026, 12, 24, 8);
      day = await launch();
      expect(day.planned, hasLength(4));
      expect(day.state.altitude, 210);
    });

    test('pas faite, elle passe au jour suivant', () async {
      var day = await launch();
      await day.addHabit(task(day.date));
      now = DateTime(2026, 12, 25, 8); // deux jours sans ouvrir l'appli
      day = await launch();
      expect(day.planned.last.onDay, DateTime.utc(2026, 12, 25));
      expect(day.tasksOn(day.date), 1);
      day = await launch();
      expect(day.tasksOn(day.date), 1);
    });

    test('trois par jour, même avec cinq habitudes', () async {
      final day = await launch();
      await day.addHabit((
        name: 'Étirements',
        type: HabitType.check,
        target: 1,
        unit: null,
        weekdays: {1, 2, 3, 4, 5, 6, 7},
        onDay: null,
        reminder: null,
      ));
      for (var i = 0; i < 4; i++) {
        await day.addHabit(task(tomorrow));
      }
      expect(day.tasksOn(tomorrow), 3);
      expect(day.plannedOn(tomorrow), hasLength(8));
    });

    test('reporter, retirer et annuler', () async {
      var day = await launch();
      await day.addHabit(task(day.date));
      final id = day.planned.last.id;
      day.moveTask(id, tomorrow);
      expect(day.planned, hasLength(4));
      day.archive(day.habit(id)!);
      expect(day.tasksOn(tomorrow), 0);
      expect(day.habit(id), isNull);
      day.restore(id);
      day = await launch();
      expect(day.tasksOn(tomorrow), 1);
    });
  });

  group('le minuteur', () {
    void later(Duration duration) => now = now.add(duration);

    test('la pause ne compte pas', () async {
      final day = await launch();
      final walk = day.planned[2];
      day.startTimer(walk);
      later(const Duration(minutes: 5));
      expect(day.timeLeft(walk), const Duration(minutes: 15));
      day.pauseTimer(walk);
      later(const Duration(hours: 1));
      expect(day.timeLeft(walk), const Duration(minutes: 15));
      expect(day.timerEndOf(walk), isNull);
      day.startTimer(walk);
      expect(day.timerEndOf(walk), now.add(const Duration(minutes: 15)));
      expect(day.isDone(walk), isFalse);
    });

    test('finit même appli fermée, à l’heure où il a sonné', () async {
      var day = await launch();
      day.startTimer(day.planned[2]);
      final end = now.add(const Duration(minutes: 20));
      later(const Duration(minutes: 8));
      day = await launch();
      expect(day.timeLeft(day.planned[2]), const Duration(minutes: 12));
      later(const Duration(hours: 3));
      day = await launch();
      expect(day.isDone(day.planned[2]), isTrue);
      expect(day.completedAt(day.planned[2]), end);
      expect(day.walking, isNull);
      expect(day.state.altitude, 210);
    });

    test('fini hier, il compte pour hier', () async {
      var day = await launch();
      day.startTimer(day.planned[2]);
      now = DateTime(2026, 12, 23, 9);
      day = await launch();
      expect(day.state.altitude, 210);
      expect(day.isDone(day.planned[2]), isFalse);
      expect((await history()).first.meters, 30);
    });

    test('à cheval sur 4 h, il compte pour la nouvelle journée', () async {
      now = DateTime(2026, 12, 23, 3, 50);
      var day = await launch();
      day.startTimer(day.planned[2]);
      now = DateTime(2026, 12, 23, 4, 1);
      day = await launch();
      expect(day.isRunning(day.planned[2]), isTrue);
      now = DateTime(2026, 12, 23, 4, 10);
      await day.catchUp();
      expect(day.isDone(day.planned[2]), isTrue);
      expect((await history()).map((d) => d.meters), [0, 0]);
    });

    test('en pause, il ne passe pas la nuit', () async {
      var day = await launch();
      day.startTimer(day.planned[2]);
      day.pauseTimer(day.planned[2]);
      now = DateTime(2026, 12, 23, 9);
      day = await launch();
      expect(day.walking, isNull);
      day = await launch();
      expect(day.walking, isNull);
    });

    test('terminer plus tôt, arrêter, se reposer', () async {
      final day = await launch();
      final walk = day.planned[2];
      day.startTimer(walk);
      day.stopTimer(walk);
      expect(day.walking, isNull);
      expect(day.isDone(walk), isFalse);
      day.startTimer(walk);
      day.toggle(walk);
      expect(day.walking, isNull);
      expect(day.isDone(walk), isTrue);
      day.toggle(walk);
      day.startTimer(walk);
      day.rest();
      expect(day.walking, isNull);
      day.startTimer(walk);
      expect(day.walking, isNull);
    });

    test('un seul marche à la fois', () async {
      final day = await launch();
      await day.addHabit((
        name: 'Méditer',
        type: HabitType.timer,
        target: 10,
        unit: null,
        weekdays: {1, 2, 3, 4, 5, 6, 7},
        onDay: null,
        reminder: null,
      ));
      day.startTimer(day.planned[2]);
      day.startTimer(day.planned.last);
      expect(day.isRunning(day.planned[2]), isFalse);
      expect(day.hasTimer(day.planned[2]), isTrue);
      expect(day.walking!.name, 'Méditer');
    });
  });

  test('les sept derniers jours d’une habitude', () async {
    var day = await launch();
    day.toggle(day.planned.first);
    now = DateTime(2026, 12, 23, 8);
    day = await launch(); // rien fait
    now = DateTime(2026, 12, 24, 8);
    day = await launch();
    day.rest();
    now = DateTime(2026, 12, 25, 8);
    day = await launch();
    expect(day.lastDays(day.planned.first), [
      DayMark.unplanned,
      DayMark.unplanned,
      DayMark.unplanned,
      DayMark.held,
      DayMark.missed,
      DayMark.rest,
      DayMark.pending,
    ]);
  });
}
