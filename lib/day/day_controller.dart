import 'package:flutter/foundation.dart';

import 'day_state.dart';

/// Applique les règles du jeu. Source de vérité : la scène ne fait que suivre.
class DayController extends ChangeNotifier {
  DayController(this.habits, DayState initial)
    : assert(habits.length == initial.done.length),
      _state = initial;

  final List<String> habits;

  DayState _state;
  DayState get state => _state;

  bool _atCamp = false;

  /// Le randonneur est assis au bivouac (annoncé par la scène).
  bool get atCamp => _atCamp;

  /// Une journée ratée peut toujours repartir ; une journée réussie attend
  /// que le randonneur soit arrivé.
  bool get canStartNextDay => _state.isStorm || (_state.isComplete && _atCamp);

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

  void _set(DayState next) {
    _state = next;
    _atCamp = false;
    notifyListeners();
  }
}
