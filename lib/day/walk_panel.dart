import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../alerts/alerts.dart';
import '../data/database.dart';
import '../theme.dart';
import '../ui/day_segments.dart';
import '../ui/kairno_icon.dart';
import 'countdown.dart';
import 'day_controller.dart';
import 'french.dart';

/// Le minuteur, sous la montagne.
class WalkPanel extends StatelessWidget {
  const WalkPanel({
    super.key,
    required this.day,
    required this.habit,
    required this.alerts,
  });

  final DayController day;
  final Habit habit;
  final Alerts alerts;

  static const _squares = 20;

  @override
  Widget build(BuildContext context) {
    final running = day.isRunning(habit);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            habit.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Countdown(
            day: day,
            habit: habit,
            builder: (context, left) {
              final part = 1 - left.inSeconds / (habit.target * 60);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatCountdown(left),
                      textScaler: TextScaler.noScaling,
                      semanticsLabel:
                          'encore ${(left.inSeconds / 60).ceil()} minutes',
                      style: const TextStyle(
                        fontFamily: altitudeFont,
                        fontSize: 76,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  DaySegments(done: (part * _squares).floor(), total: _squares),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          ValueListenableBuilder(
            valueListenable: alerts.allowed,
            builder: (context, allowed, _) => allowed
                ? const Text(
                    'Range ton téléphone, il grimpe sans toi. On te prévient '
                    'à la fin.',
                    style: _note,
                  )
                : GestureDetector(
                    onTap: alerts.openSettings,
                    child: const Text(
                      'Les notifications sont coupées, donc rien ne sonnera. '
                      'Touche ici pour les autoriser.',
                      style: _note,
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () =>
                      running ? day.pauseTimer(habit) : day.startTimer(habit),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      KairnoIcon(
                        running ? KairnoIcons.pause : KairnoIcons.play,
                        color: KairnoColors.snow,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          running ? 'Pause' : 'Reprendre',
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    day.toggle(habit);
                  },
                  child: const Text('Terminer', maxLines: 1, softWrap: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static const _note = TextStyle(
    fontSize: 15,
    height: 1.4,
    color: KairnoColors.soft,
  );
}
