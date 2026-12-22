import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    ref.onDispose(() {
      lifecycle.dispose();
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

/// Où en est la journée, pour l'écran.
enum DayPhase {
  /// Il marche : la liste des habitudes.
  walking,

  /// Tout est tenu, il est assis au bivouac.
  bivouac,

  /// La journée est posée : à demain.
  finished,

  /// La journée d'avant n'a pas été tenue. On l'annonce avant de repartir.
  storm,
}

/// Applique les règles du jeu. Source de vérité : la scène ne fait que suivre.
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
  Map<int, HabitLog> _logs = {};
  late Day _day;
  late int _base;
  late DayState _state;

  /// Journées terminées pas encore enregistrées : une tempête attend d'avoir
  /// été annoncée.
  List<Day> _closing = const [];

  /// Valeur d'avant, pour annuler un geste sans perdre le compte.
  final _before = <int, int>{};

  bool _campReached = false;
  bool _sceneLost = false;
  bool _correcting = false;
  bool _saveFailed = false;
  bool _reloading = false;
  bool _disposed = false;
  Timer? _dayEnd;
  Future<void> _writes = Future.value();

  /// Ce que la scène affiche.
  DayState get state => _state;

  /// La journée en cours.
  DateTime get date => _day.date;

  /// Le mot laissé au bivouac.
  String get note => _day.note ?? '';

  /// Toutes les habitudes du sac.
  Iterable<Habit> get habits => _habits.where((h) => h.archivedOn == null);

  /// Les habitudes prévues aujourd'hui, dans le même ordre que `state.done`.
  List<Habit> get planned => _plannedOn(_day.date);

  int valueOf(Habit habit) => _logs[habit.id]?.value ?? 0;
  DateTime? completedAt(Habit habit) => _logs[habit.id]?.completedAt;

  /// Le dernier geste n'a pas pu être enregistré.
  bool get saveFailed => _saveFailed;

  /// Le randonneur est assis au bivouac (annoncé par la scène). Sans scène,
  /// personne à attendre : il y est dès que tout est tenu.
  bool get atCamp => _state.isComplete && (_campReached || _sceneLost);

  DayPhase get phase {
    if (_state.isStorm) return DayPhase.storm;
    if (_day.status == DayStatus.bivouac) return DayPhase.finished;
    return atCamp && !_correcting ? DayPhase.bivouac : DayPhase.walking;
  }

  // ---------- Les gestes ----------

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
    if (phase != DayPhase.walking || value == before) return;
    _before[habit.id] = before;
    final log = HabitLog(
      habitId: habit.id,
      date: _day.date,
      value: value,
      completedAt: isHeld(habit, value) ? _now() : null,
    );
    _logs[habit.id] = log;
    _correcting = false;
    _save(() => _repository.saveLog(log));
    _refresh();
  }

  void write(String note) =>
      _setDay(_day.copyWith(note: Value(note.trim().isEmpty ? null : note)));

  /// Pose la journée : l'altitude est acquise.
  void finish() {
    if (phase != DayPhase.bivouac) return;
    final result = outcome(planned, valueOf);
    _setDay(_day.copyWith(status: result.status, meters: result.meters));
  }

  /// Une erreur se corrige jusqu'à la fin de la journée.
  void correct() {
    if (phase != DayPhase.bivouac && phase != DayPhase.finished) return;
    _correcting = true;
    _setDay(_day.copyWith(status: DayStatus.ongoing, meters: 0));
  }

  /// Rien à corriger, finalement.
  void backToCamp() {
    _correcting = false;
    notifyListeners();
  }

  /// Après une tempête : la nouvelle journée commence.
  void setOut() {
    if (phase != DayPhase.storm) return;
    _openToday();
  }

  // ---------- La scène ----------

  /// La scène peut l'annoncer juste après une habitude décochée : on l'ignore.
  void campReached() {
    if (_campReached || !(_state.isComplete || _state.isStorm)) return;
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
    if (logicalDate(_now()).isAfter(_day.date)) {
      await _reload();
    } else {
      _watchDayEnd();
    }
  }

  /// Pour essayer l'appli sans attendre 4 h. La vraie date rattrapera.
  Future<void> skipToTomorrow() async {
    if (phase == DayPhase.storm) return;
    await _reload(DateTime.utc(date.year, date.month, date.day + 1));
  }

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
    _habits = journal.habits;
    _logs = {...journal.logs};
    final last = journal.days.lastOrNull;
    // Un voyage vers l'ouest ne fait pas revenir à la veille.
    if (last != null && last.date.isAfter(today)) today = last.date;

    final resumes = last?.date == today;
    _closing = [
      if (last != null && !resumes) ...[
        if (last.status == DayStatus.ongoing) _close(last, valueOf),
        for (
          var date = last.date.add(const Duration(days: 1));
          date.isBefore(today);
          date = date.add(const Duration(days: 1))
        )
          _close(_newDay(date, last.seed), (_) => 0),
      ],
    ];
    _day = resumes ? last! : _newDay(today, last?.seed ?? _firstSeed);
    _base = altitudeAfter([
      ...journal.days.where((d) => d.date.isBefore(today)),
      ..._closing.where((d) => d.status == DayStatus.bivouac),
    ]);
    _before.clear();
    _campReached = _correcting = false;

    if (_closing.any((d) => d.status == DayStatus.storm)) {
      // La journée d'hier reste à l'écran, sous la tempête.
      final planned = _plannedOn(last!.date);
      _state = DayState(
        done: [for (final h in planned) isHeld(h, valueOf(h))],
        day: _number(last.date),
        base: _base,
        seed: last.seed,
        mode: DayMode.storm,
      );
      _watchDayEnd();
      notifyListeners();
    } else if (resumes) {
      _refresh();
    } else {
      _openToday();
    }
  }

  void _openToday() {
    final days = [..._closing, _day];
    _closing = const [];
    _logs = {};
    _campReached = false;
    _save(() => _repository.saveDays(days));
    _refresh();
  }

  static const _firstSeed = 23;

  Day _newDay(DateTime date, int seed) =>
      Day(date: date, status: DayStatus.ongoing, meters: 0, seed: seed);

  Day _close(Day day, int Function(Habit) valueOf) {
    final result = outcome(_plannedOn(day.date), valueOf);
    return day.copyWith(status: result.status, meters: result.meters);
  }

  List<Habit> _plannedOn(DateTime date) => [
    for (final habit in _habits)
      if (isPlanned(habit, date)) habit,
  ];

  /// Un numéro par journée : la scène voit ainsi qu'on a changé de jour.
  static int _number(DateTime date) =>
      date.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  // ---------- Affichage et sauvegarde ----------

  void _setDay(Day day) {
    _day = day;
    _save(() => _repository.saveDays([day]));
    _refresh();
  }

  void _refresh() {
    final next = DayState(
      done: [for (final h in planned) isHeld(h, valueOf(h))],
      day: _number(_day.date),
      base: _base,
      seed: _day.seed,
    );
    if (!next.isComplete) _campReached = false;
    _state = next;
    _watchDayEnd();
    notifyListeners();
  }

  void _watchDayEnd() {
    _dayEnd?.cancel();
    final wait = endOfDay(_day.date).difference(_now());
    // Une seconde de marge : jamais réveillé juste avant l'heure.
    _dayEnd = Timer(wait + const Duration(seconds: 1), catchUp);
  }

  /// Les écritures se suivent dans l'ordre des gestes.
  void _save(Future<void> Function() write) {
    _saveFailed = false;
    _writes = _writes.then((_) => write()).catchError((Object e, StackTrace s) {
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
    super.dispose();
  }
}
