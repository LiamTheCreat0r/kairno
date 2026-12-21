import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../day/day_controller.dart';
import '../day/day_state.dart';

/// Mesures envoyées par la scène toutes les deux secondes.
typedef SceneStats = ({double fps, double cpuMs});

/// Relie l'état Flutter à la page `assets/scene/index.html`.
///
/// Ne connaît pas la WebView : [_run] exécute du JavaScript dans la page, et
/// [handleMessage] reçoit ce qu'elle poste sur le canal [channel].
class SceneBridge {
  SceneBridge(this._day, this._run, {this.measure = false}) {
    _day.addListener(_pushState);
  }

  static const channel = 'KairnoBridge';

  final DayController _day;
  final Future<void> Function(String js) _run;

  /// Demande à la scène de publier ses [stats].
  final bool measure;

  final stats = ValueNotifier<SceneStats?>(null);

  /// Dernière erreur signalée par la scène.
  final error = ValueNotifier<String?>(null);

  bool _ready = false;
  bool _paused = false;
  DayState? _sent;

  void handleMessage(String raw) {
    final Map<String, dynamic> message;
    try {
      message = jsonDecode(raw) as Map<String, dynamic>;
    } on Object {
      debugPrint('Scène : message illisible : $raw');
      return;
    }
    switch (message['type']) {
      case 'ready':
        // Peut revenir si la page est rechargée : on renvoie tout.
        _ready = true;
        _sent = null;
        error.value = null;
        if (measure) _run('kairno.stats(true)');
        if (_paused) _run('kairno.pause()');
        _pushState();
      case 'arrivedAtCamp':
        _day.campReached();
      case 'stats':
        stats.value = (
          fps: (message['fps'] as num).toDouble(),
          cpuMs: (message['cpuMs'] as num).toDouble(),
        );
      case 'error':
        debugPrint('Scène : ${message['message']}');
        error.value = '${message['message']}';
    }
  }

  void pause() => _setPaused(true);
  void resume() => _setPaused(false);

  void _setPaused(bool value) {
    if (_paused == value) return;
    _paused = value;
    if (_ready) _run(value ? 'kairno.pause()' : 'kairno.resume()');
  }

  void _pushState() {
    final state = _day.state;
    if (!_ready || identical(state, _sent)) return;
    _sent = state;
    final json = jsonEncode({
      'done': state.done,
      'day': state.day,
      'base': state.base,
      'seed': state.seed,
      'mode': state.mode.name,
    });
    _run('kairno.setState($json)');
  }

  void dispose() {
    _day.removeListener(_pushState);
    stats.dispose();
    error.dispose();
  }
}
