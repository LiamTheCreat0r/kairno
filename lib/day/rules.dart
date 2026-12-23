import '../data/database.dart';

/// Mètres gagnés par habitude tenue.
const metersPerHabit = 30;

/// Au-delà, on n'en tient plus aucune.
const maxHabits = 5;

/// Tâches ajoutées à un même jour, en plus des habitudes.
const maxTasks = 3;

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
  final onDay = habit.onDay;
  return (onDay == null
          ? habit.weekdays.contains(date.weekday)
          : onDay == date) &&
      !date.isBefore(habit.createdOn) &&
      (archived == null || date.isBefore(archived));
}

bool isHeld(Habit habit, int value) => value >= habit.target;

/// Temps déjà passé, pauses déduites. Se calcule avec l'heure de départ : juste
/// même si l'appli a été fermée entre-temps.
Duration elapsed(TimerRun run, DateTime now) {
  final time =
      (run.pausedAt ?? now).difference(run.startedAt) -
      Duration(seconds: run.pausedSeconds);
  return time.isNegative ? Duration.zero : time;
}

/// L'instant où le minuteur sonne, ou null s'il est en pause.
DateTime? timerEnd(TimerRun run, Habit habit) => run.pausedAt != null
    ? null
    : run.startedAt.add(
        Duration(minutes: habit.target, seconds: run.pausedSeconds),
      );

/// L'instant d'un rappel, pour la journée [date]. Après minuit et avant 4 h,
/// c'est encore la même journée.
DateTime reminderTime(DateTime date, int minutes) => DateTime(
  date.year,
  date.month,
  date.day + (minutes < dayEndHour * 60 ? 1 : 0),
  0,
  minutes,
);

/// Le résultat d'une journée terminée. On garde toujours les mètres gagnés : une
/// journée incomplète arrête le randonneur, elle ne le fait jamais redescendre.
/// Un jour sans habitude prévue est neutre.
({DayStatus status, int meters}) outcome(
  Iterable<Habit> planned,
  int Function(Habit) valueOf,
) {
  if (planned.isEmpty) return (status: DayStatus.neutral, meters: 0);
  final held = planned.where((h) => isHeld(h, valueOf(h))).length;
  return (
    status: held == planned.length ? DayStatus.bivouac : DayStatus.halt,
    meters: held * metersPerHabit,
  );
}

/// Un jour de repos par semaine, remis à zéro le lundi.
bool sameWeek(DateTime a, DateTime b) => _monday(a) == _monday(b);

DateTime _monday(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day - (date.weekday - 1));

/// L'altitude se recalcule toujours à partir de l'historique.
int altitudeAfter(Iterable<Day> history) =>
    history.fold(villageAltitude, (sum, day) => sum + day.meters);
