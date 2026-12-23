import 'package:material_ui/material_ui.dart';

import '../alerts/alerts.dart';
import '../theme.dart';
import '../ui/bottom_panel.dart';
import '../ui/day_segments.dart';
import '../ui/stair_border.dart';
import 'altitude_text.dart';
import 'day_controller.dart';
import 'french.dart';
import 'rules.dart';
import 'walk_panel.dart';

/// L'onglet Montagne : voir sa progression, et marcher avec un minuteur. Le
/// reste se coche dans la liste.
class MountainScreen extends StatelessWidget {
  const MountainScreen({
    super.key,
    required this.day,
    required this.scene,
    required this.alerts,
  });

  final DayController day;
  final Alerts alerts;
  final Widget scene;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: day,
      // La scène n'est pas reconstruite à chaque changement d'état.
      child: scene,
      builder: (context, scene) {
        final walking = day.walking;
        return Scaffold(
          body: BottomPanel(
            background: Stack(
              fit: StackFit.expand,
              children: [
                scene!,
                // Le panneau du minuteur est plus haut : on laisse la place
                // au randonneur.
                if (walking == null)
                  SafeArea(
                    bottom: false,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: _Hud(day: day),
                      ),
                    ),
                  ),
              ],
            ),
            child: walking == null
                ? _Progress(day: day)
                : WalkPanel(day: day, habit: walking, alerts: alerts),
          ),
        );
      },
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({required this.day});

  final DayController day;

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
          // Déjà très grand : agrandi sans limite, il cacherait la montagne.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatDate(day.date),
                  style: const TextStyle(
                    fontSize: 14,
                    color: KairnoColors.soft,
                  ),
                ),
                const SizedBox(height: 4),
                AltitudeText(day.state.altitude),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Toujours une ligne et des segments : la scène n'est redimensionnée que quand
/// un minuteur commence ou finit.
class _Progress extends StatelessWidget {
  const _Progress({required this.day});

  final DayController day;

  String get _title {
    final state = day.state;
    if (state.isResting) return 'Jour de repos';
    if (state.done.isEmpty) return 'Rien de prévu aujourd’hui';
    if (state.isComplete) {
      return day.atCamp ? 'Bivouac atteint' : 'Cap sur le bivouac';
    }
    return 'Encore ${state.remaining * metersPerHabit} m avant le bivouac';
  }

  @override
  Widget build(BuildContext context) {
    final state = day.state;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.6,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                state.done.isEmpty
                    ? ''
                    : '${state.doneCount}/${state.done.length}',
                semanticsLabel: '${state.doneCount} sur ${state.done.length}',
                style: const TextStyle(
                  fontFamily: altitudeFont,
                  fontSize: 20,
                  color: KairnoColors.soft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 8,
            child: DaySegments(done: state.doneCount, total: state.done.length),
          ),
        ],
      ),
    );
  }
}
