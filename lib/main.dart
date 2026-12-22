import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'day/day_controller.dart';
import 'day/day_screen.dart';
import 'day/day_state.dart';
import 'scene/mountain_view.dart';
import 'theme.dart';

/// En dur jusqu'à l'étape 4 (création et modification des objectifs).
const _habits = [
  'Se lever à 7 h',
  'Une heure sans téléphone',
  'Marcher 20 minutes',
  'Lire 10 pages',
];

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const KairnoApp());
}

class KairnoApp extends StatefulWidget {
  const KairnoApp({super.key});

  @override
  State<KairnoApp> createState() => _KairnoAppState();
}

class _KairnoAppState extends State<KairnoApp> {
  // Pas encore sauvegardé (étape 3) : chaque lancement repart du jour 1.
  final _day = DayController(
    _habits,
    DayState(
      done: List.filled(_habits.length, false),
      day: 1,
      base: 0,
      seed: 23,
    ),
  );

  @override
  void dispose() {
    _day.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kairno',
      debugShowCheckedModeBanner: false,
      theme: kairnoTheme(),
      home: DayScreen(
        day: _day,
        scene: MountainView(day: _day),
      ),
    );
  }
}
