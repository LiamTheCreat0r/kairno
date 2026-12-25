import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../alerts/alerts.dart';
import '../data/database.dart';
import 'day_repository.dart';
import 'day_state.dart';
import 'rules.dart';

/// L'heure qu'il est. Remplacée dans les tests.
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Ouvre la base et la journée en cours.
final dayLoaderProvider = FutureProvider<DayController>(
  (ref) async {
    final day = await DayController.open(
      DayRepository(ref.watch(databaseProvider)),
      now: ref.watch(clockProvider),
    );
    // En arrière-plan, le téléphone peut dormir au passage de 4 h.
    final lifecycle = AppLifecycleListener(onResume: day.catchUp);
    final alerts = AlertSync(day, ref.watch(alertsProvider));
    ref.onDispose(() {
      lifecycle.dispose();
      alerts.dispose();
      day.dispose();
    });
    return day;
  },
  retry: (_, _) => null, // l'écran d'erreur propose de réessayer
);

/// La journée, une fois chargée.
final dayControllerProvider = Provider<DayController>(
  (ref) => ref.watch(dayLoaderProvider).requireValue,
);

/// Ce qu'une habitude a donné un jour donné.
enum DayMark { held, missed, rest, pending, unplanned }

/// Ce qu'on choisit en créant ou en modifiant une habitude.
typedef HabitDraft = ({
  String name,
  HabitType type,
  int target,
  String? unit,
  Set<int> weekdays,

  /// Pour une tâche à faire une seule fois.
  DateTime? onDay,

  /// En minutes depuis minuit.
  int? reminder,
});

/// Applique les règles du jeu. Source de vérité : les écrans et la scène ne
/// font que suivre.
///
/// Chaque changement est affiché puis enregistré aussitôt ; à l'ouverture, tout
/// se déduit de la base.
class DayController extends ChangeNotifier {
  DayController._(this._repository, this._now);

  static Future<DayController> open(
    DayRepository repository, {
    DateTime Function() now = DateTime.now,
  }) async {
    final day = DayController._(repository, now);
    await day._load();
    return day;
  }

  final DayRepository _repository;
  final DateTime Function() _now;

  List<Habit> _habits = const [];

  /// Les relevés de chaque journée, par habitude.
  Map<DateTime, Map<int, HabitLog>> _logs = {};

  /// Les minuteurs lancés, par habitude. Un seul marche à la fois.
  Map<int, TimerRun> _timers = {};

  /// Les journées terminées, de la plus ancienne à la plus récente.
  List<Day> _past = const [];
  late Day _day;
  late DayState _state;
  String? _name;

  /// Valeur d'avant, pour annuler un geste sans perdre le compte.
  final _before = <int, int>{};

  bool _campReached = false;
  bool _sceneLost = false;
  bool _saveFailed = false;
  bool _reloading = false;
  bool _disposed = false;
  Timer? _dayEnd, _timerEnd;
  Future<void> _writes = Future.value();

  /// Ce que la scène affiche.
  DayState get state => _state;

  /// La journée en cours.
  DateTime get date => _day.date;

  /// Le mot du jour.
  String get note => _day.note ?? '';

  /// Le dernier geste n'a pas pu être enregistré.
  bool get saveFailed => _saveFailed;

  // ---------- Les habitudes ----------

  /// L'heure du téléphone.
  DateTime get now => _now();

  /// Toutes les habitudes gardées, prévues aujourd'hui ou non. Sans les tâches
  /// d'un seul jour.
  List<Habit> get habits => [
    for (final habit in _habits)
      if (habit.archivedOn == null && habit.onDay == null) habit,
  ];

  /// Ce qui est prévu aujourd'hui, dans le même ordre que `state.done`.
  List<Habit> get planned => plannedOn(date);

  /// Habitudes et tâches prévues un jour donné, aujourd'hui ou plus tard.
  List<Habit> plannedOn(DateTime date) => [
    for (final habit in _habits)
      if (isPlanned(habit, date)) habit,
  ];

  int tasksOn(DateTime date) =>
      plannedOn(date).where((h) => h.onDay != null).length;

  bool get isFull => habits.length >= maxHabits;

  /// Une habitude ou une tâche, sauf si elle a été retirée.
  Habit? habit(int id) =>
      _habits.where((h) => h.id == id && h.archivedOn == null).firstOrNull;

  int valueOf(Habit habit) => _log(habit, date)?.value ?? 0;
  bool isDone(Habit habit) => isHeld(habit, valueOf(habit));
  DateTime? completedAt(Habit habit) => _log(habit, date)?.completedAt;

  HabitLog? _log(Habit habit, DateTime date) => _logs[date]?[habit.id];

  /// Les sept derniers jours, aujourd'hui compris.
  List<DayMark> lastDays(Habit habit) => [
    for (var ago = 6; ago >= 0; ago--)
      _mark(habit, date.subtract(Duration(days: ago))),
  ];

  DayMark _mark(Habit habit, DateTime on) {
    if (on == date) {
      if (isDone(habit)) return DayMark.held;
      if (isResting) return DayMark.rest;
      return isPlanned(habit, on) ? DayMark.pending : DayMark.unplanned;
    }
    // La cible a pu changer depuis : c'est l'heure notée ce jour-là qui compte.
    if (_log(habit, on)?.completedAt != null) return DayMark.held;
    if (!isPlanned(habit, on)) return DayMark.unplanned;
    final day = _past.where((d) => d.date == on).firstOrNull;
    return switch (day?.status) {
      null => DayMark.unplanned,
      DayStatus.refuge => DayMark.rest,
      _ => DayMark.missed,
    };
  }

  /// Tient l'habitude, ou annule et retrouve la valeur d'avant.
  void toggle(Habit habit) {
    final value = valueOf(habit);
    if (!isHeld(habit, value)) return _setValue(habit, habit.target);
    final before = _before[habit.id] ?? 0;
    _setValue(habit, isHeld(habit, before) ? 0 : before);
  }

  /// Compte un de plus, ou un de moins.
  void count(Habit habit, [int by = 1]) =>
      _setValue(habit, (valueOf(habit) + by).clamp(0, habit.target));

  void _setValue(Habit habit, int value) {
    final before = valueOf(habit);
    if (isResting || value == before) return;
    _before[habit.id] = before;
    _setLog(habit, value);
    if (isHeld(habit, value)) _dropTimer(habit.id);
    _refresh();
  }

  void _setLog(Habit habit, int value) => _saveLog(
    HabitLog(
      habitId: habit.id,
      date: date,
      value: value,
      completedAt: isHeld(habit, value) ? completedAt(habit) ?? _now() : null,
    ),
  );

  void _saveLog(HabitLog log) {
    (_logs[log.date] ??= {})[log.habitId] = log;
    _save(() => _repository.saveLog(log));
  }

  Future<void> addHabit(HabitDraft draft) async {
    final onDay = draft.onDay;
    if (onDay == null ? isFull : tasksOn(onDay) >= maxTasks) return;
    final habit = HabitsCompanion.insert(
      name: draft.name,
      type: draft.type,
      target: Value(draft.target),
      unit: Value(draft.unit),
      weekdays: Value(draft.weekdays),
      onDay: Value(onDay),
      reminder: Value(draft.reminder),
      position: _habits.isEmpty ? 0 : _habits.last.position + 1,
      createdOn: date,
    );
    await _save(() async {
      final added = await _repository.addHabit(habit);
      if (_disposed) return;
      _habits = [..._habits, added];
      _refresh();
    });
  }

  void editHabit(Habit habit, HabitDraft draft) {
    final edited = habit.copyWith(
      name: draft.name,
      type: draft.type,
      target: draft.target,
      unit: Value(draft.unit),
      weekdays: draft.weekdays,
      onDay: Value(draft.onDay),
      reminder: Value(draft.reminder),
    );
    // Une case cochée le reste, même si l'habitude se compte désormais.
    final held = isDone(habit);
    final value = held ? edited.target : valueOf(habit);
    _replace(edited);
    if (_log(habit, date) != null) {
      _setLog(edited, value.clamp(0, edited.target));
    }
    _before.remove(habit.id);
    if (edited.type != HabitType.timer) _dropTimer(habit.id);
    _settleTimers();
    _refresh();
  }

  /// Déplace une tâche à un autre jour.
  void moveTask(int id, DateTime onDay) {
    _replace(
      _habits.firstWhere((h) => h.id == id).copyWith(onDay: Value(onDay)),
    );
    _refresh();
  }

  /// Archivée et non supprimée : le carnet reste juste.
  void archive(Habit habit) {
    _dropTimer(habit.id);
    _replace(habit.copyWith(archivedOn: Value(date)));
    _refresh();
  }

  void restore(int id) {
    final habit = _habits.firstWhere((h) => h.id == id);
    if (habit.onDay == null && isFull) return;
    _replace(habit.copyWith(archivedOn: const Value(null)));
    _refresh();
  }

  void _replace(Habit habit) {
    _habits = [for (final h in _habits) h.id == habit.id ? habit : h];
    _save(() => _repository.saveHabit(habit));
  }

  // ---------- Le minuteur ----------

  /// L'habitude minutée en ce moment, en marche ou en pause.
  Habit? get walking {
    final run =
        _timers.values.where((t) => t.pausedAt == null).firstOrNull ??
        _timers.values.lastOrNull;
    return run == null ? null : habit(run.habitId);
  }

  bool hasTimer(Habit habit) => _timers.containsKey(habit.id);
  bool isRunning(Habit habit) => timerEndOf(habit) != null;

  /// L'instant où il sonne, ou null s'il ne tourne pas.
  DateTime? timerEndOf(Habit habit) {
    final run = _timers[habit.id];
    return run == null ? null : timerEnd(run, habit);
  }

  Duration timeLeft(Habit habit) {
    final run = _timers[habit.id];
    final whole = Duration(minutes: habit.target);
    if (run == null) return whole;
    final left = whole - elapsed(run, _now());
    return left.isNegative ? Duration.zero : left;
  }

  /// Lance le minuteur, ou le reprend. Un autre qui tournait passe en pause.
  void startTimer(Habit habit) {
    if (habit.type != HabitType.timer || isResting || isDone(habit)) return;
    if (isRunning(habit)) return;
    for (final other in _timers.values.toList()) {
      if (other.pausedAt == null) _pause(other);
    }
    final run = _timers[habit.id];
    final now = _now();
    _setTimer(
      run == null
          ? TimerRun(habitId: habit.id, startedAt: now, pausedSeconds: 0)
          : run.copyWith(
              pausedSeconds:
                  run.pausedSeconds + now.difference(run.pausedAt!).inSeconds,
              pausedAt: const Value(null),
            ),
    );
    _refresh();
  }

  void pauseTimer(Habit habit) {
    final run = _timers[habit.id];
    if (run == null || run.pausedAt != null) return;
    _pause(run);
    _refresh();
  }

  /// Oublie le minuteur, sans rien valider.
  void stopTimer(Habit habit) {
    _dropTimer(habit.id);
    _refresh();
  }

  void _pause(TimerRun run) => _setTimer(run.copyWith(pausedAt: Value(_now())));

  void _setTimer(TimerRun run) {
    _timers[run.habitId] = run;
    _save(() => _repository.saveTimer(run));
  }

  void _dropTimer(int habitId) {
    if (_timers.remove(habitId) == null) return;
    _save(() => _repository.deleteTimer(habitId));
  }

  /// Valide ceux qui sont arrivés au bout, même pendant que l'appli dormait.
  /// Ils comptent pour la journée où ils ont sonné, entre [from] et [to].
  void _settleTimers({DateTime? from, DateTime? to}) {
    for (final run in _timers.values.toList()) {
      final habit = this.habit(run.habitId);
      final end = habit == null ? null : timerEnd(run, habit);
      if (habit == null || end == null || end.isAfter(_now())) continue;
      _dropTimer(habit.id);
      var on = logicalDate(end);
      final first = from ?? date, last = to ?? date;
      if (on.isBefore(first)) on = first;
      if (on.isAfter(last)) on = last;
      _saveLog(
        HabitLog(
          habitId: habit.id,
          date: on,
          value: habit.target,
          completedAt: end,
        ),
      );
    }
  }

  void _watchTimers() {
    _timerEnd?.cancel();
    final habit = walking;
    final end = habit == null ? null : timerEndOf(habit);
    if (end == null) return;
    final wait = end.difference(_now());
    _timerEnd = Timer(wait.isNegative ? Duration.zero : wait, () {
      _settleTimers();
      _refresh();
    });
  }

  // ---------- La journée ----------

  void write(String note) =>
      _setDay(_day.copyWith(note: Value(note.trim().isEmpty ? null : note)));

  bool get isResting => _day.status == DayStatus.refuge;

  /// Le jour de repos de la semaine n'a pas encore été pris.
  bool get hasRest =>
      !_past.any((d) => d.status == DayStatus.refuge && sameWeek(d.date, date));

  /// Un jour de repos : rien à faire, rien à perdre.
  void rest() {
    if (isResting || !hasRest || _state.isComplete) return;
    _timers.keys.toList().forEach(_dropTimer);
    _setDay(
      _day.copyWith(
        status: DayStatus.refuge,
        meters: outcome(planned, valueOf).meters,
      ),
    );
  }

  void walkAnyway() {
    if (!isResting) return;
    _setDay(_day.copyWith(status: DayStatus.ongoing, meters: 0));
  }

  // ---------- Le carnet ----------

  DateTime get startedOn => _past.firstOrNull?.date ?? date;

  /// Mètres gagnés depuis le départ, aujourd'hui compris.
  int get climbed => _state.altitude - villageAltitude;

  /// Les journées terminées, de la plus récente à la plus ancienne, avec
  /// l'altitude du soir.
  List<({Day day, int altitude})> get history {
    var altitude = villageAltitude;
    return [
      for (final day in _past) (day: day, altitude: altitude += day.meters),
    ].reversed.toList();
  }

  // ---------- Le profil ----------

  /// Le prénom, ou vide.
  String get name => _name ?? '';

  void rename(String name) {
    final trimmed = name.trim();
    if (trimmed == this.name) return;
    _name = trimmed.isEmpty ? null : trimmed;
    _save(() => _repository.saveName(_name));
    notifyListeners();
  }

  /// Les journées depuis le départ, aujourd'hui compris.
  int get dayCount => _past.length + 1;

  /// Habitudes et tâches tenues depuis le départ, même retirées depuis.
  int get heldCount => _logs.values
      .expand((logs) => logs.values)
      .where((log) => log.completedAt != null)
      .length;

  // ---------- La scène ----------

  /// Le randonneur est assis au bivouac (annoncé par la scène). Sans scène,
  /// personne à attendre : il y est dès que tout est tenu.
  bool get atCamp => _state.isComplete && (_campReached || _sceneLost);

  /// La scène peut l'annoncer juste après une habitude décochée : on l'ignore.
  void campReached() {
    if (_campReached || !_state.isComplete) return;
    _campReached = true;
    notifyListeners();
  }

  /// La scène ne s'affiche pas : la journée continue sans elle.
  void sceneLost() {
    if (_sceneLost) return;
    _sceneLost = true;
    notifyListeners();
  }

  // ---------- Le passage au lendemain ----------

  /// Passe à la journée en cours si la précédente est finie.
  Future<void> catchUp() async {
    if (logicalDate(_now()).isAfter(date)) {
      await _reload();
    } else {
      _settleTimers();
      _refresh();
    }
  }

  /// Pour essayer l'appli sans attendre 4 h. La vraie date rattrapera.
  Future<void> skipToTomorrow() =>
      _reload(DateTime.utc(date.year, date.month, date.day + 1));

  Future<void> _reload([DateTime? today]) async {
    if (_reloading) return;
    _reloading = true;
    try {
      await _writes;
      if (!_disposed) await _load(today);
    } on Object catch (error, stack) {
      _report(error, stack);
    } finally {
      _reloading = false;
    }
  }

  Future<void> _load([DateTime? onDate]) async {
    var journal = await _repository.read();
    var today = onDate ?? logicalDate(_now());
    if (journal.habits.isEmpty && journal.days.isEmpty) {
      await _repository.addFirstHabits(today);
      journal = await _repository.read();
    }
    if (_disposed) return;
    _name = journal.name;
    _habits = journal.habits;
    _logs = {};
    for (final log in journal.logs) {
      (_logs[log.date] ??= {})[log.habitId] = log;
    }
    _timers = {for (final run in journal.timers) run.habitId: run};
    final last = journal.days.lastOrNull;
    // Un voyage vers l'ouest ne fait pas revenir à la veille.
    if (last != null && last.date.isAfter(today)) today = last.date;
    if (last != null) _settleTimers(from: last.date, to: today);
    _before.clear();
    _campReached = false;

    if (last?.date == today) {
      _past = journal.days.sublist(0, journal.days.length - 1);
      // Une journée posée avant l'heure reste ouverte jusqu'à 4 h.
      _day = last!.status == DayStatus.refuge
          ? last
          : last.copyWith(status: DayStatus.ongoing, meters: 0);
      _carryOver();
      _refresh();
      return;
    }
    final closed = [
      if (last != null) ...[
        if (last.status == DayStatus.ongoing) _close(last),
        for (
          var date = last.date.add(const Duration(days: 1));
          date.isBefore(today);
          date = date.add(const Duration(days: 1))
        )
          _close(_newDay(date, last.seed)),
      ],
    ];
    _past = [
      for (final day in journal.days)
        if (day.status != DayStatus.ongoing) day,
      ...closed,
    ];
    _day = _newDay(today, last?.seed ?? _firstSeed);
    // Une pause ne dure pas jusqu'au lendemain ; une marche en cours, si.
    for (final run in _timers.values.toList()) {
      final habit = this.habit(run.habitId);
      if (run.pausedAt == null && habit != null && isPlanned(habit, today)) {
        continue;
      }
      _dropTimer(run.habitId);
    }
    final opened = [...closed, _day];
    _save(() => _repository.saveDays(opened));
    _carryOver();
    _refresh();
  }

  /// Une tâche pas faite n'est pas perdue : elle passe à aujourd'hui.
  void _carryOver() {
    for (final task in _habits) {
      final onDay = task.onDay;
      if (onDay == null || !onDay.isBefore(date)) continue;
      if (task.archivedOn != null) continue;
      if (_log(task, onDay)?.completedAt != null) continue;
      _replace(task.copyWith(onDay: Value(date)));
    }
  }

  static const _firstSeed = 23;

  Day _newDay(DateTime date, int seed) =>
      Day(date: date, status: DayStatus.ongoing, meters: 0, seed: seed);

  Day _close(Day day) {
    final result = outcome(
      _habits.where((h) => isPlanned(h, day.date)),
      (h) => _log(h, day.date)?.value ?? 0,
    );
    return day.copyWith(status: result.status, meters: result.meters);
  }

  // ---------- Affichage et sauvegarde ----------

  void _setDay(Day day) {
    _day = day;
    _save(() => _repository.saveDays([day]));
    _refresh();
  }

  void _refresh() {
    final next = DayState(
      done: [for (final h in planned) isDone(h)],
      // Un numéro par journée : la scène voit ainsi qu'on a changé de jour.
      day: date.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay,
      base: altitudeAfter(_past),
      seed: _day.seed,
      mode: isResting ? DayMode.rest : DayMode.walk,
    );
    if (!next.isComplete) _campReached = false;
    _state = next;
    _watchDayEnd();
    _watchTimers();
    notifyListeners();
  }

  void _watchDayEnd() {
    _dayEnd?.cancel();
    final wait = endOfDay(date).difference(_now());
    // Une seconde de marge : jamais réveillé juste avant l'heure.
    _dayEnd = Timer(wait + const Duration(seconds: 1), catchUp);
  }

  /// Les écritures se suivent dans l'ordre des gestes.
  Future<void> _save(Future<void> Function() write) {
    _saveFailed = false;
    return _writes = _writes.then((_) => write()).catchError((
      Object e,
      StackTrace s,
    ) {
      _report(e, s);
      if (_disposed) return;
      _saveFailed = true;
      notifyListeners();
    });
  }

  void _report(Object error, StackTrace stack) => FlutterError.reportError(
    FlutterErrorDetails(exception: error, stack: stack, library: 'kairno'),
  );

  /// Attend que tout soit enregistré.
  @visibleForTesting
  Future<void> get saved => _writes;

  @override
  void dispose() {
    _disposed = true;
    _dayEnd?.cancel();
    _timerEnd?.cancel();
    super.dispose();
  }
}
