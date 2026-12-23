import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../day/day_controller.dart';
import '../day/rules.dart';
import 'phone_alerts.dart';

enum AlertKind {
  /// À l'heure choisie pour une habitude.
  reminder,

  /// Le minuteur est au bout : sonne comme un réveil.
  timer,
}

/// Une notification prévue.
typedef Alert = ({
  int id,
  AlertKind kind,
  DateTime at,
  String title,
  String body,
});

/// Les notifications du téléphone. Cette version ne fait rien : elle sert là où
/// il n'y en a pas (ordinateur, tests).
class Alerts {
  /// Faux si l'utilisateur les a refusées ou coupées.
  final allowed = ValueNotifier(true);

  /// Demande l'autorisation, au moment où elle sert.
  Future<bool> ask() async => true;

  Future<void> openSettings() async {}

  /// Prévient quand l'appli est ouverte depuis une notification.
  void onOpen(void Function(AlertKind kind) open) {}

  /// Oublie tout ce qui était prévu.
  Future<void> clear() async {}

  Future<void> schedule(Alert alert) async {}

  /// [rung] : l'heure est passée, on laisse la notification affichée.
  Future<void> cancel(Alert alert, {required bool rung}) async {}

  void dispose() => allowed.dispose();
}

final alertsProvider = Provider<Alerts>((ref) {
  final alerts = PhoneAlerts.isSupported ? PhoneAlerts() : Alerts();
  ref.onDispose(alerts.dispose);
  return alerts;
});

/// iPhone n'en garde que 64.
const _maxAlerts = 50;

/// Tout ce qui doit sonner, d'après l'état de la journée. Pas de rappel pour ce
/// qui est déjà fait, ni un jour de repos. Au bout de deux semaines sans ouvrir
/// l'appli, les rappels se taisent d'eux-mêmes.
List<Alert> plannedAlerts(DayController day) {
  final now = day.now;
  final walking = day.walking;
  final end = walking == null ? null : day.timerEndOf(walking);
  final reminders = <Alert>[];
  for (var ahead = 0; ahead < 14; ahead++) {
    final date = day.date.add(Duration(days: ahead));
    if (ahead == 0 && day.isResting) continue;
    for (final habit in day.plannedOn(date)) {
      final minutes = habit.reminder;
      if (minutes == null) continue;
      if (ahead == 0 && (day.isDone(habit) || day.isRunning(habit))) continue;
      final at = reminderTime(date, minutes);
      if (!at.isAfter(now)) continue;
      reminders.add((
        id: habit.id * 1000 + date.difference(DateTime.utc(2026)).inDays % 900,
        kind: AlertKind.reminder,
        at: at,
        title: habit.name,
        body: _invitation(habit),
      ));
    }
  }
  reminders.sort((a, b) => a.at.compareTo(b.at));
  return [
    if (walking != null && end != null)
      (
        id: walking.id * 1000 + 998,
        kind: AlertKind.timer,
        at: end,
        title: walking.name,
        body: 'C’est fait. $metersPerHabit m plus haut.',
      ),
    ...reminders.take(_maxAlerts),
  ];
}

String _invitation(Habit habit) => switch (habit.type) {
  HabitType.timer =>
    '${habit.target} minutes, et tu dors $metersPerHabit m plus haut.',
  HabitType.count when habit.unit != null =>
    '${habit.target} ${habit.unit}, et tu dors $metersPerHabit m plus haut.',
  _ => 'Et tu dors $metersPerHabit m plus haut.',
};

/// Garde les notifications du téléphone d'accord avec la journée.
class AlertSync {
  AlertSync(this._day, this._alerts) {
    _day.addListener(_sync);
    _alerts.allowed.addListener(_restart);
    _restart();
  }

  final DayController _day;
  final Alerts _alerts;

  /// Ce que le téléphone a reçu.
  var _set = <int, Alert>{};
  Future<void> _work = Future.value();

  /// Repart de zéro : au lancement, on ne sait pas ce qui était prévu.
  void _restart() {
    _set = {};
    _do(_alerts.clear);
    _sync();
  }

  void _sync() {
    final next = {for (final alert in plannedAlerts(_day)) alert.id: alert};
    final now = _day.now;
    for (final old in _set.values) {
      if (next[old.id] == old) continue;
      _do(() => _alerts.cancel(old, rung: !old.at.isAfter(now)));
    }
    for (final alert in next.values) {
      if (_set[alert.id] != alert) _do(() => _alerts.schedule(alert));
    }
    _set = next;
  }

  /// Une notification ratée ne doit jamais gêner la journée.
  void _do(Future<void> Function() action) =>
      _work = _work.then((_) => action()).catchError((Object e, StackTrace s) {
        FlutterError.reportError(
          FlutterErrorDetails(exception: e, stack: s, library: 'kairno'),
        );
      });

  /// Attend que le téléphone soit à jour.
  @visibleForTesting
  Future<void> get done => _work;

  void dispose() {
    _day.removeListener(_sync);
    _alerts.allowed.removeListener(_restart);
  }
}
