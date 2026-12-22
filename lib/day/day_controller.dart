import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'day_state.dart';

/// En dur jusqu'à l'étape 3 (créer et modifier ses habitudes).
const _habits = [
  'Se lever à 7 h',
  'Une heure sans téléphone',
  'Marcher 20 minutes',
  'Lire 10 pages',
];

/// Altitude du village, d'où part tout le monde.
const villageAltitude = 180;

/// Pas encore sauvegardé (étape 2) : chaque lancement repart du jour 1.
final dayControllerProvider = Provider<DayController>((ref) {
  final day = DayController(
    _habits,
    DayState(
      done: List.filled(_habits.length, false),
      day: 1,
      base: villageAltitude,
      seed: 23,
    ),
  );
  ref.onDispose(day.dispose);
  return day;
});

/// Applique les règles du jeu. Source de vérité : la scène ne fait que suivre.
class DayController extends ChangeNotifier {
  DayController(this.habits, DayState initial)
    : assert(habits.length == initial.done.length),
      _state = initial;

  final List<String> habits;

  DayState _state;
  DayState get state => _state;

  bool _atCamp = false;
  bool _sceneLost = false;

  /// Le randonneur est assis au bivouac (annoncé par la scène). Sans scène,
  /// personne à attendre : il y est dès que tout est coché.
  bool get atCamp => _atCamp || (_sceneLost && _state.isComplete);

  /// Une journée ratée peut toujours repartir ; une journée réussie attend
  /// que le randonneur soit arrivé.
  bool get canStartNextDay => _state.isStorm || (_state.isComplete && atCamp);

  void toggle(int index) {
    if (_state.isStorm) return;
    final done = [..._state.done];
    done[index] = !done[index];
    _set(_state.copyWith(done: done));
  }

  /// Jour raté : retour au dernier bivouac, on ne perd que les mètres du jour.
  void miss() {
    if (_state.isStorm || _state.isComplete) return;
    _set(_state.copyWith(mode: DayMode.storm));
  }

  void startNextDay() {
    if (!canStartNextDay) return;
    _set(
      _state.copyWith(
        done: List.filled(habits.length, false),
        day: _state.day + 1,
        base: _state.altitude,
        mode: DayMode.walk,
      ),
    );
  }

  /// La scène peut l'annoncer juste après un objectif décoché : on l'ignore.
  void campReached() {
    if (_atCamp || !(_state.isComplete || _state.isStorm)) return;
    _atCamp = true;
    notifyListeners();
  }

  /// La scène ne s'affiche pas : la journée continue sans elle.
  void sceneLost() {
    if (_sceneLost) return;
    _sceneLost = true;
    notifyListeners();
  }

  void _set(DayState next) {
    _state = next;
    _atCamp = false;
    notifyListeners();
  }
}
