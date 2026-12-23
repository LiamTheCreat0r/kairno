import 'dart:async';

import 'package:flutter/widgets.dart';

import '../data/database.dart';
import 'day_controller.dart';

/// Se redessine chaque seconde tant que le minuteur de [habit] tourne et que
/// l'écran est visible. Le temps vient toujours de [DayController.timeLeft].
class Countdown extends StatefulWidget {
  const Countdown({
    super.key,
    required this.day,
    required this.habit,
    required this.builder,
  });

  final DayController day;
  final Habit habit;
  final Widget Function(BuildContext context, Duration left) builder;

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  Timer? _tick;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _schedule();
  }

  @override
  void didUpdateWidget(Countdown old) {
    super.didUpdateWidget(old);
    _schedule();
  }

  void _schedule() {
    _tick?.cancel();
    if (!TickerMode.valuesOf(context).enabled) return;
    if (!widget.day.isRunning(widget.habit)) return;
    // Pile au changement de seconde, pour ne jamais en sauter une.
    final left = widget.day.timeLeft(widget.habit).inMilliseconds;
    _tick = Timer(Duration(milliseconds: (left - 1) % 1000 + 1), () {
      setState(() {});
      _schedule();
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, widget.day.timeLeft(widget.habit));
}
