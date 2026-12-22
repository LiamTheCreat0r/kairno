import '../data/database.dart';

/// Mètres gagnés par habitude tenue.
const metersPerHabit = 30;

/// Altitude du village, d'où part tout le monde.
const villageAltitude = 180;

/// La journée se termine à 4 h du matin, pas à minuit.
const dayEndHour = 4;

/// La journée à laquelle appartient [now], en heure locale. Une journée est une
/// date sans heure ni fuseau (voir `DateConverter`).
DateTime logicalDate(DateTime now) => DateTime.utc(
  now.year,
  now.month,
  now.day - (now.hour < dayEndHour ? 1 : 0),
);

/// L'instant, en heure locale, où finit la journée [date].
DateTime endOfDay(DateTime date) =>
    DateTime(date.year, date.month, date.day + 1, dayEndHour);

/// Une habitude non prévue ce jour-là ne compte pas.
bool isPlanned(Habit habit, DateTime date) {
  final archived = habit.archivedOn;
  return habit.weekdays.contains(date.weekday) &&
      !date.isBefore(habit.createdOn) &&
      (archived == null || date.isBefore(archived));
}

bool isHeld(Habit habit, int value) => value >= habit.target;

/// Le résultat d'une journée terminée : tout ou rien. Un jour sans habitude
/// prévue est neutre.
({DayStatus status, int meters}) outcome(
  Iterable<Habit> planned,
  int Function(Habit) valueOf,
) {
  if (planned.isEmpty) return (status: DayStatus.neutral, meters: 0);
  return planned.every((h) => isHeld(h, valueOf(h)))
      ? (status: DayStatus.bivouac, meters: planned.length * metersPerHabit)
      : (status: DayStatus.storm, meters: 0);
}

/// L'altitude se recalcule toujours à partir de l'historique.
int altitudeAfter(Iterable<Day> history) =>
    history.fold(villageAltitude, (sum, day) => sum + day.meters);
