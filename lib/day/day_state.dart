import 'package:flutter/foundation.dart';

/// Mètres gagnés par objectif coché.
const metersPerHabit = 30;

/// Le randonneur monte, ou redescend dans la tempête.
enum DayMode { walk, storm }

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
  final int day;

  /// Altitude du dernier bivouac.
  final int base;

  /// Graine du terrain.
  final int seed;
  final DayMode mode;

  int get doneCount => done.where((d) => d).length;
  int get remaining => done.length - doneCount;
  bool get isStorm => mode == DayMode.storm;
  bool get isComplete => !isStorm && done.isNotEmpty && remaining == 0;
  int get altitude => base + (isStorm ? 0 : doneCount * metersPerHabit);

  DayState copyWith({List<bool>? done, int? day, int? base, DayMode? mode}) =>
      DayState(
        done: done ?? this.done,
        day: day ?? this.day,
        base: base ?? this.base,
        seed: seed,
        mode: mode ?? this.mode,
      );
}
