import 'package:flutter/foundation.dart';

import 'rules.dart';

enum DayMode {
  /// Le randonneur monte.
  walk,

  /// Jour de repos : assis devant la tente, en plein jour.
  rest,

  /// Il redescend. La scène sait le montrer, mais les règles ne s'en servent
  /// plus : on ne perd jamais de mètres.
  storm,
}

/// L'état d'une journée. C'est aussi ce que la scène reçoit pour se dessiner.
@immutable
class DayState {
  DayState({
    required List<bool> done,
    required this.day,
    required this.base,
    required this.seed,
    this.mode = DayMode.walk,
  }) : done = List.unmodifiable(done);

  /// Objectifs cochés, dans l'ordre d'affichage.
  final List<bool> done;

  /// Numéro de la journée : change quand on passe au lendemain.
  final int day;

  /// Altitude du dernier bivouac.
  final int base;

  /// Graine du terrain.
  final int seed;
  final DayMode mode;

  int get doneCount => done.where((d) => d).length;
  int get remaining => done.length - doneCount;
  bool get isStorm => mode == DayMode.storm;
  bool get isResting => mode == DayMode.rest;
  bool get isComplete =>
      mode == DayMode.walk && done.isNotEmpty && remaining == 0;
  int get altitude => base + (isStorm ? 0 : doneCount * metersPerHabit);
}
