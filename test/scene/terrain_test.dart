import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/scene/terrain.dart';

void main() {
  late Terrain terrain;
  late Set<int> shown;

  setUp(() {
    shown = {};
    terrain = Terrain(
      onAdd: (c) => shown.add(c.index),
      onDrop: (c) => shown.remove(c.index),
    )..reset(23);
  });

  test('le sentier monte, sans trou ni marche entre deux tronçons', () {
    terrain.stream(0, all: true);
    for (var x = -10.0; x < 18; x += .1) {
      expect((terrain.pathY(x + .1) - terrain.pathY(x)).abs(), lessThan(.3));
      expect(terrain.pathY(x), closeTo(terrain.profile(x), .2));
    }
    expect(terrain.profile(100) - terrain.profile(0), closeTo(60, 1));
  });

  test('le sol est créé devant et effacé derrière', () {
    for (var x = 0.0; x < 300; x += 1) {
      terrain.stream(x);
    }
    expect(shown, terrain.chunks.keys.toSet());
    expect(shown.length, lessThan(12));
    expect(shown, contains((299 / 6).floor()));
  });

  test('même graine, même montagne', () {
    terrain.stream(0, all: true);
    final before = [...terrain.chunks[1]!.mesh.positions];
    terrain
      ..reset(23)
      ..stream(0, all: true);
    expect(terrain.chunks[1]!.mesh.positions, before);
    terrain
      ..reset(24)
      ..stream(0, all: true);
    expect(terrain.chunks[1]!.mesh.positions, isNot(before));
  });

  test('un bivouac aplanit le sentier, hors champ', () {
    terrain.stream(0, all: true);
    final seat = terrain.addCamp(0);
    expect(seat, greaterThan(9));
    expect(terrain.profile(seat + 2), closeTo(terrain.profile(seat), .01));
    expect(terrain.profile(seat + 20), greaterThan(terrain.profile(seat) + 5));
  });
}
