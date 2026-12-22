import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../ui/bottom_panel.dart';
import '../ui/kairno_icon.dart';
import '../ui/stair_border.dart';
import 'altitude_text.dart';
import 'day_controller.dart';
import 'day_state.dart';

/// L'onglet Montagne. La journée est encore pilotée à la main (« Jour raté »,
/// « Commencer le jour suivant ») : l'étape 2 la reliera au calendrier.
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
            body: BottomPanel(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  scene!,
                  SafeArea(
                    bottom: false,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: _Hud(state: day.state),
                      ),
                    ),
                  ),
                ],
              ),
              child: _DayPanel(day: day),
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
      child: DecoratedBox(
        decoration: const ShapeDecoration(
          color: KairnoColors.ink,
          shape: StairBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jour ${state.day}',
                style: const TextStyle(fontSize: 14, color: KairnoColors.soft),
              ),
              const SizedBox(height: 4),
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
class _DayPanel extends StatelessWidget {
  const _DayPanel({required this.day});

  final DayController day;

  String get _title {
    final state = day.state;
    if (state.isComplete) {
      return day.atCamp ? 'Bivouac atteint' : 'Cap sur le bivouac';
    }
    return _remaining(state.remaining);
  }

  static String _remaining(int habits) =>
      'Encore ${habits * metersPerHabit} m avant la nuit';

  static const _titleStyle = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w600,
  );

  @override
  Widget build(BuildContext context) {
    final state = day.state;
    return Column(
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            // Le plus long des titres réserve la hauteur.
                            Visibility(
                              visible: false,
                              maintainSize: true,
                              maintainAnimation: true,
                              maintainState: true,
                              child: Text(
                                _remaining(state.done.length),
                                style: _titleStyle,
                              ),
                            ),
                            Semantics(
                              liveRegion: true,
                              child: Text(_title, style: _titleStyle),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${state.doneCount}/${state.done.length}',
                        semanticsLabel:
                            '${state.doneCount} sur ${state.done.length}',
                        style: const TextStyle(
                          fontFamily: altitudeFont,
                          fontSize: 20,
                          color: KairnoColors.soft,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < day.habits.length; i++) ...[
                    const Divider(),
                    _HabitRow(
                      label: day.habits[i],
                      done: state.done[i],
                      onTap: () => day.toggle(i),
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
                  style: const TextStyle(fontSize: 18, height: 1.4),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 58),
          child: day.canStartNextDay
              ? FilledButton(
                  onPressed: day.startNextDay,
                  child: Text(
                    state.isStorm
                        ? 'Repartir demain'
                        : 'Commencer le jour suivant',
                  ),
                )
              : state.isComplete
              ? null
              : Center(
                  child: TextButton(
                    onPressed: day.miss,
                    child: const Text('Jour raté'),
                  ),
                ),
        ),
      ],
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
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
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      color: done ? KairnoColors.fire : KairnoColors.deep,
                      shape: StairBorder.small(
                        side: done
                            ? BorderSide.none
                            : const BorderSide(
                                width: 3,
                                color: KairnoColors.steel,
                              ),
                      ),
                    ),
                    child: done
                        ? const KairnoIcon(
                            KairnoIcons.check,
                            color: KairnoColors.ink,
                            size: 20,
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.25,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
