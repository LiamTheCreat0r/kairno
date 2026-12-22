import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/day/day_controller.dart';
import 'package:kairno/day/day_state.dart';

DayController controller({
  List<bool> done = const [false, false],
  int base = 100,
}) => DayController(
  List.generate(done.length, (i) => 'Objectif $i'),
  DayState(done: done, day: 1, base: base, seed: 23),
);

void main() {
  test('chaque objectif coché ajoute 30 m, décocher annule', () {
    final day = controller();
    day.toggle(0);
    expect(day.state.altitude, 130);
    day.toggle(0);
    expect(day.state.altitude, 100);
  });

  test('le jour suivant attend l’arrivée au bivouac', () {
    final day = controller();
    day.toggle(0);
    day.toggle(1);
    day.startNextDay();
    expect(day.state.day, 1);

    day.campReached();
    day.startNextDay();
    expect(day.state.day, 2);
    expect(day.state.base, 160);
    expect(day.state.done, [false, false]);
    expect(day.atCamp, isFalse);
  });

  test('un jour raté ne perd que les mètres du jour', () {
    final day = controller();
    day.toggle(0);
    day.miss();
    expect(day.state.altitude, 100);
    day.toggle(1); // sans effet pendant la tempête
    expect(day.state.doneCount, 1);

    day.startNextDay();
    expect(day.state.day, 2);
    expect(day.state.base, 100);
    expect(day.state.isStorm, isFalse);
  });

  test('une journée complète ne peut pas être ratée', () {
    final day = controller(done: [true, true]);
    day.miss();
    expect(day.state.isStorm, isFalse);
  });

  test('une arrivée annoncée trop tard est ignorée', () {
    final day = controller(done: [true, true]);
    day.toggle(0);
    day.campReached();
    expect(day.atCamp, isFalse);
  });

  test('sans scène, la journée se termine quand même', () {
    final day = controller()..sceneLost();
    expect(day.atCamp, isFalse);
    day.toggle(0);
    day.toggle(1);
    expect(day.atCamp, isTrue);
    day.startNextDay();
    expect(day.state.day, 2);
    expect(day.atCamp, isFalse);
  });
}
