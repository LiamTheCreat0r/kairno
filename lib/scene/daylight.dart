import 'dart:math' as math;

import 'math.dart';

/// Latitude du milieu de la France.
const _latitude = 47 * math.pi / 180;

/// 0 en plein jour, 1 en pleine nuit, à l'heure du téléphone.
///
/// Le lever et le coucher suivent la saison, à la latitude de la France et à un
/// quart d'heure près environ : pas besoin de demander sa position.
double nightAt(DateTime now) {
  final dayOfYear = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(now.year)).inDays;
  final tilt =
      -23.44 *
      math.pi /
      180 *
      math.cos(2 * math.pi * (dayOfYear + 10) / 365.25);
  // Du midi solaire au coucher, en heures.
  final half = math.acos(-math.tan(_latitude) * math.tan(tilt)) * 12 / math.pi;
  final summerTime = now.timeZoneOffset > DateTime(now.year).timeZoneOffset
      ? 1
      : 0;
  final noon = 12.85 + summerTime;
  final fromNoon = ((now.hour + now.minute / 60 - noon + 12) % 24 - 12).abs();
  return smooth(half - .4, half + .8, fromNoon);
}
