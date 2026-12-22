import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/data/database.dart';
import 'package:kairno/day/rules.dart';

Habit habit({
  int id = 1,
  int target = 1,
  Set<int> weekdays = const {1, 2, 3, 4, 5, 6, 7},
  DateTime? createdOn,
  DateTime? archivedOn,
}) => Habit(
  id: id,
  name: 'Habitude $id',
  type: HabitType.check,
  target: target,
  weekdays: weekdays,
  position: id,
  createdOn: createdOn ?? DateTime.utc(2026),
  archivedOn: archivedOn,
);

Day day(DayStatus status, int meters) =>
    Day(date: DateTime.utc(2026), status: status, meters: meters, seed: 1);

void main() {
  final tuesday = DateTime.utc(2026, 12, 22);

  group('règle 1 : une habitude tenue = 30 m, tout tenu = bivouac', () {
    test('tout tenu', () {
      final habits = [habit(), habit(id: 2, target: 10)];
      expect(outcome(habits, (h) => h.target), (
        status: DayStatus.bivouac,
        meters: 60,
      ));
    });

    test('un compteur est tenu une fois la cible atteinte', () {
      expect(isHeld(habit(target: 10), 9), isFalse);
      expect(isHeld(habit(target: 10), 10), isTrue);
    });
  });

  group('règle 2 : journée incomplète = halte', () {
    test('on garde les mètres gagnés', () {
      final habits = [habit(), habit(id: 2)];
      expect(outcome(habits, (h) => h.id == 1 ? 1 : 0), (
        status: DayStatus.halt,
        meters: 30,
      ));
    });

    test('rien de tenu : on reste où on est', () {
      expect(outcome([habit()], (_) => 0), (status: DayStatus.halt, meters: 0));
      final history = [day(DayStatus.bivouac, 120), day(DayStatus.halt, 0)];
      expect(altitudeAfter(history), 300);
    });

    test('sans histoire, on est au village', () {
      expect(altitudeAfter([]), 180);
    });
  });

  test('règle 3 : la semaine commence le lundi', () {
    final sunday = DateTime.utc(2026, 12, 27);
    expect(sameWeek(tuesday, sunday), isTrue);
    expect(sameWeek(sunday, DateTime.utc(2026, 12, 28)), isFalse);
    expect(sameWeek(DateTime.utc(2026, 12, 31), DateTime.utc(2027)), isTrue);
  });

  group('règle 5 : seules les habitudes prévues comptent', () {
    test('selon le jour de la semaine', () {
      expect(isPlanned(habit(weekdays: {2}), tuesday), isTrue);
      expect(isPlanned(habit(weekdays: {1, 3}), tuesday), isFalse);
    });

    test('ni avant sa création, ni une fois archivée', () {
      final before = tuesday.subtract(const Duration(days: 1));
      expect(isPlanned(habit(createdOn: tuesday), tuesday), isTrue);
      expect(isPlanned(habit(createdOn: tuesday), before), isFalse);
      expect(isPlanned(habit(archivedOn: tuesday), before), isTrue);
      expect(isPlanned(habit(archivedOn: tuesday), tuesday), isFalse);
    });

    test('un jour sans habitude prévue est neutre', () {
      expect(outcome([], (_) => 0), (status: DayStatus.neutral, meters: 0));
    });
  });

  group('règle 6 : la journée se termine à 4 h', () {
    test('avant 4 h, on est encore la veille', () {
      expect(logicalDate(DateTime(2026, 12, 23, 3, 59)), tuesday);
      expect(
        logicalDate(DateTime(2026, 12, 23, 4)),
        DateTime.utc(2026, 12, 23),
      );
      expect(logicalDate(DateTime(2026, 12, 22, 23, 59)), tuesday);
    });

    test('au changement de mois et d’année', () {
      expect(logicalDate(DateTime(2027, 1, 1, 2)), DateTime.utc(2026, 12, 31));
      expect(endOfDay(DateTime.utc(2026, 12, 31)), DateTime(2027, 1, 1, 4));
    });
  });
}
