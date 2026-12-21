import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/day/day_controller.dart';
import 'package:kairno/day/day_state.dart';
import 'package:kairno/scene/scene_bridge.dart';

void main() {
  late DayController day;
  late List<String> sent;
  late SceneBridge bridge;

  setUp(() {
    day = DayController([
      'a',
      'b',
    ], DayState(done: [false, false], day: 4, base: 90, seed: 7));
    sent = [];
    bridge = SceneBridge(day, (js) async => sent.add(js));
  });

  String state(String done) =>
      'kairno.setState({"done":$done,"day":4,"base":90,"seed":7,"mode":"walk"})';

  test('rien ne part avant « ready », puis l’état courant', () {
    day.toggle(0);
    expect(sent, isEmpty);
    bridge.handleMessage('{"type":"ready"}');
    expect(sent, [state('[true,false]')]);
  });

  test('chaque changement est envoyé une seule fois', () {
    bridge.handleMessage('{"type":"ready"}');
    sent.clear();
    day.toggle(1);
    day.toggle(0);
    // Annoncer le bivouac notifie Flutter, sans rien renvoyer à la scène.
    bridge.handleMessage('{"type":"arrivedAtCamp"}');
    expect(day.atCamp, isTrue);
    expect(sent, [state('[false,true]'), state('[true,true]')]);
  });

  test('une page rechargée reçoit de nouveau l’état', () {
    bridge.handleMessage('{"type":"ready"}');
    bridge.handleMessage('{"type":"ready"}');
    expect(sent, hasLength(2));
  });

  test('une pause demandée avant « ready » est tenue', () {
    bridge.pause();
    expect(sent, isEmpty);
    bridge.handleMessage('{"type":"ready"}');
    expect(sent.first, 'kairno.pause()');
    bridge.resume();
    expect(sent.last, 'kairno.resume()');
  });

  test('mesures, erreurs et messages illisibles', () {
    bridge.handleMessage('{"type":"stats","fps":30,"cpuMs":4.5}');
    expect(bridge.stats.value, (fps: 30.0, cpuMs: 4.5));
    bridge.handleMessage('{"type":"error","message":"webgl"}');
    expect(bridge.error.value, 'webgl');
    bridge.handleMessage('pas du json');
  });
}
