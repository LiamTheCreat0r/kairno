import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../ui/bottom_panel.dart';
import '../ui/stair_border.dart';
import 'altitude_text.dart';
import 'day_controller.dart';
import 'day_panel.dart';
import 'french.dart';

/// L'onglet Montagne : faire sa journée.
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
            resizeToAvoidBottomInset: false,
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
                        child: _Hud(day: day),
                      ),
                    ),
                  ),
                  if (!kReleaseMode)
                    Positioned(left: 8, bottom: 16, child: _SkipDay(day: day)),
                ],
              ),
              child: DayPanel(day: day),
            ),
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
    final camping =
        day.phase == DayPhase.bivouac || day.phase == DayPhase.finished;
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
                  camping ? 'Bivouac atteint' : formatDate(day.date),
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

/// Passe au lendemain sans attendre 4 h, pour essayer l'appli. Absent en
/// release.
class _SkipDay extends StatelessWidget {
  const _SkipDay({required this.day});

  final DayController day;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: day.phase == DayPhase.storm ? null : day.skipToTomorrow,
    style: TextButton.styleFrom(
      backgroundColor: KairnoColors.ink,
      textStyle: const TextStyle(fontFamily: 'IBM Plex Sans', fontSize: 13),
    ),
    child: const Text('Test : jour suivant'),
  );
}
