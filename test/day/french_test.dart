import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/day/altitude_text.dart';
import 'package:kairno/day/french.dart';

void main() {
  test('altitudes', () {
    expect(formatMeters(0), '0');
    expect(formatMeters(960), '960');
    expect(formatMeters(1860), '1\u00A0860');
  });

  test('compte à rebours', () {
    expect(formatCountdown(const Duration(minutes: 20)), '20:00');
    expect(formatCountdown(const Duration(milliseconds: 61001)), '1:02');
    expect(formatCountdown(Duration.zero), '0:00');
    expect(formatCountdown(const Duration(minutes: 65)), '1:05:00');
  });

  test('dates et heures', () {
    expect(formatDate(DateTime.utc(2027)), 'Vendredi 1er janvier');
    expect(formatDate(DateTime.utc(2027), weekday: false), '1er janvier');
    expect(formatTime(DateTime(2026, 1, 1, 6, 5)), '6\u00A0h\u00A005');
    expect(formatTime(DateTime(2026, 1, 1, 21)), '21\u00A0h');
    expect(formatWeekdays({1, 2, 3, 4, 5, 6, 7}), 'Tous les jours');
    expect(formatWeekdays({4, 1}), 'Lundi, jeudi');
    expect(formatMinutes(22 * 60), '22\u00A0h');
  });
}
