import 'package:drift/drift.dart';

/// Trois façons de valider une habitude.
enum HabitType { check, timer, count }

/// Résultat d'une journée.
enum DayStatus {
  ongoing,

  /// Tout est tenu.
  bivouac,

  /// Une partie, ou rien : il s'arrête là où il est.
  halt,

  /// Jour de repos.
  refuge,

  /// Aucune habitude prévue ce jour-là.
  neutral,
}

/// Une journée logique (elle se termine à 4 h), sans heure ni fuseau :
/// `DateTime.utc(2026, 12, 22)` <-> « 2026-12-22 ». Reste juste en voyage et
/// se trie comme du texte.
class DateConverter extends TypeConverter<DateTime, String> {
  const DateConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse('${fromDb}T00:00:00Z');

  @override
  String toSql(DateTime value) => DateTime.utc(
    value.year,
    value.month,
    value.day,
  ).toIso8601String().substring(0, 10);
}

/// Jours de la semaine, de 1 (lundi) à 7 (dimanche), rangés dans un entier.
class WeekdaysConverter extends TypeConverter<Set<int>, int> {
  const WeekdaysConverter();

  static const everyDay = 0x7F;

  @override
  Set<int> fromSql(int fromDb) => {
    for (var day = 1; day <= 7; day++)
      if (fromDb & 1 << day - 1 != 0) day,
  };

  @override
  int toSql(Set<int> value) =>
      value.fold(0, (bits, day) => bits | 1 << day - 1);
}

class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1)();
  TextColumn get type => textEnum<HabitType>()();

  /// Minutes pour un minuteur, quantité pour un compteur, 1 pour une case.
  IntColumn get target => integer().withDefault(const Constant(1))();

  /// « pages », « verres »…
  TextColumn get unit => text().nullable()();
  IntColumn get weekdays => integer()
      .map(const WeekdaysConverter())
      .withDefault(const Constant(WeekdaysConverter.everyDay))();

  /// Une tâche à faire une seule fois, ce jour-là : [weekdays] ne compte pas.
  /// Null pour une habitude.
  TextColumn get onDay => text().map(const DateConverter()).nullable()();

  /// Heure du rappel, en minutes depuis minuit.
  IntColumn get reminder => integer().nullable()();

  /// Ordre d'affichage.
  IntColumn get position => integer()();
  TextColumn get createdOn => text().map(const DateConverter())();

  /// On archive au lieu de supprimer, pour garder le carnet juste.
  TextColumn get archivedOn => text().map(const DateConverter()).nullable()();
}

/// Ce qui a été fait pour une habitude, un jour donné.
class HabitLogs extends Table {
  IntColumn get habitId => integer().references(Habits, #id)();
  TextColumn get date => text().map(const DateConverter())();
  IntColumn get value => integer().withDefault(const Constant(0))();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {habitId, date};
}

/// L'historique. L'altitude se recalcule à partir de lui : elle n'est
/// enregistrée nulle part.
class Days extends Table {
  TextColumn get date => text().map(const DateConverter())();
  TextColumn get status => textEnum<DayStatus>()();

  /// Mètres acquis ce jour-là.
  IntColumn get meters => integer().withDefault(const Constant(0))();

  /// Le mot laissé au bivouac.
  TextColumn get note => text().nullable()();

  /// Ce qui a coincé, un jour de halte. Pas encore demandé.
  TextColumn get reason => text().nullable()();

  /// Graine du terrain.
  IntColumn get seed => integer()();

  @override
  Set<Column> get primaryKey => {date};
}

/// Minuteur en cours. Le temps écoulé se calcule avec [startedAt], jamais avec
/// un compteur en mémoire : il survit à la fermeture de l'appli.
class TimerRuns extends Table {
  IntColumn get habitId => integer().references(Habits, #id)();
  DateTimeColumn get startedAt => dateTime()();
  IntColumn get pausedSeconds => integer().withDefault(const Constant(0))();
  DateTimeColumn get pausedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {habitId};
}

/// Réglages : une seule ligne, créée avec la base.
@DataClassName('Settings')
class SettingsTable extends Table {
  @override
  String get tableName => 'settings';

  // ignore: recursive_getters, c'est ainsi que drift écrit un CHECK
  IntColumn get id => integer().check(id.equals(1))();
  BoolColumn get firstLaunch => boolean().withDefault(const Constant(true))();
  BoolColumn get reminders => boolean().withDefault(const Constant(false))();

  /// Pixels logiques par pixel tramé.
  RealColumn get grain => real().withDefault(const Constant(1.25))();
  BoolColumn get sound => boolean().withDefault(const Constant(true))();

  /// Le prénom écrit dans le profil. Null tant qu'il est vide.
  TextColumn get name => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
