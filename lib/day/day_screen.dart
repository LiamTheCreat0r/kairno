import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'altitude_text.dart';
import 'day_controller.dart';
import 'day_state.dart';

/// Écran provisoire (étape 2) : de quoi piloter la scène sur un téléphone.
class DayScreen extends StatelessWidget {
  const DayScreen({super.key, required this.day, required this.scene});

  final DayController day;
  final Widget scene;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: day,
      // La scène n'est pas reconstruite à chaque changement d'état.
      child: scene,
      builder: (context, scene) {
        // La nuit tombe avant l'arrivée au bivouac.
        final night = day.state.isComplete;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: night ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      scene!,
                      SafeArea(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: _Hud(state: day.state),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SafeArea(top: false, child: _Panel(day: day)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({required this.state});

  final DayState state;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ColoredBox(
        color: KairnoColors.ink,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jour ${state.day}',
                style: const TextStyle(fontSize: 15, color: KairnoColors.soft),
              ),
              const SizedBox(height: 2),
              AltitudeText(state.altitude),
            ],
          ),
        ),
      ),
    );
  }
}

/// Garde la même hauteur dans tous les états, pour que la scène ne soit
/// jamais redimensionnée en pleine marche.
class _Panel extends StatelessWidget {
  const _Panel({required this.day});

  final DayController day;

  String get _message {
    final state = day.state;
    if (state.isComplete) {
      return day.atCamp
          ? 'Bivouac atteint. La journée est posée.'
          : 'Objectifs remplis. Cap sur le bivouac.';
    }
    return 'Encore ${state.remaining * metersPerHabit} m avant le bivouac';
  }

  @override
  Widget build(BuildContext context) {
    final state = day.state;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Visibility(
                visible: !state.isStorm,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _message,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < day.habits.length; i += 2) ...[
                      if (i > 0) const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: _tile(i)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: i + 1 < day.habits.length
                                ? _tile(i + 1)
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (state.isStorm)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    'Le temps a tourné. Retour au dernier bivouac, '
                    'à ${formatMeters(state.base)} m.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 58,
            child: day.canStartNextDay
                ? FilledButton(
                    onPressed: day.startNextDay,
                    style: FilledButton.styleFrom(
                      shape: const RoundedRectangleBorder(),
                      textStyle: const TextStyle(
                        fontFamily: 'IBM Plex Sans',
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(
                      state.isStorm
                          ? 'Repartir demain'
                          : 'Commencer le jour suivant',
                    ),
                  )
                : state.isComplete
                ? null
                : Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: day.miss,
                      style: TextButton.styleFrom(
                        foregroundColor: KairnoColors.soft,
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text('Jour raté'),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tile(int i) => _HabitTile(
    label: day.habits[i],
    done: day.state.done[i],
    onTap: () => day.toggle(i),
  );
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    required this.label,
    required this.done,
    required this.onTap,
  });

  final String label;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        checked: done,
        child: Material(
          color: done ? KairnoColors.snow : KairnoColors.deep,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 58),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: done ? KairnoColors.fire : null,
                        border: Border.all(
                          width: 3,
                          color: done ? KairnoColors.ink : KairnoColors.mid,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: done ? KairnoColors.ink : KairnoColors.snow,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
