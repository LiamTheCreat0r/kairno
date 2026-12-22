import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/scene/math.dart';
import 'package:kairno/scene/shapes.dart';
import 'package:vector_math/vector_math.dart';

/// Volume signé : positif si toutes les faces regardent vers l'extérieur.
double volume(Shape s) {
  var sum = 0.0;
  for (var i = 0; i < s.length; i += 9) {
    final a = Vector3(s[i], s[i + 1], s[i + 2]);
    final b = Vector3(s[i + 3], s[i + 4], s[i + 5]);
    final c = Vector3(s[i + 6], s[i + 7], s[i + 8]);
    sum += a.dot(b.cross(c)) / 6;
  }
  return sum;
}

void main() {
  test('les formes sont fermées et tournées vers l’extérieur', () {
    expect(volume(box(1, 2, 3)), closeTo(6, 1e-5));
    expect(volume(icosahedron(1)), closeTo(2.536, .01));
    expect(volume(icosahedron(1, fine: true)), closeTo(3.66, .05));
    final hexagon = 6 / 2 * math.sin(math.pi / 3);
    expect(volume(cylinder(1, 1, 2, 6)), closeTo(hexagon * 2, 1e-4));
    expect(volume(cone(1, 3, 6, rings: 4)), closeTo(hexagon, 1e-4));
    expect(
      volume(lathe(const [(0, 0), (1, 0), (1, 2), (0, 2)], 6)),
      closeTo(hexagon * 2, 1e-4),
    );
    expect(volume(dome(1, 8, 4, 1.6)), greaterThan(1));
  });

  test('les normales sont à plat, de longueur 1', () {
    final n = (MeshSink()..add(box(1, 1, 1), 0xffffff)).flatNormals();
    expect(n.sublist(0, 9), [1, 0, 0, 1, 0, 0, 1, 0, 0]);
  });

  test('rotations', () {
    void same(Vector3 a, Vector3 b) => expect((a - b).length, lessThan(1e-5));
    final d = Vector3(1, 2, -3).normalized();
    same(Quat.fromUp(d).rotate(Vector3(0, 1, 0)), d);

    const x = .4, y = 1.1, z = -.3;
    final m = Matrix4.identity()
      ..rotateY(y)
      ..rotateX(x)
      ..rotateZ(z);
    final v = Vector3(.3, -1, 2), q = Quat.yxz(x, y, z);
    same(q.rotate(v), m.transform3(v.clone()));
    same(
      q.at(Vector3(1, 2, 3)).transform3(v.clone()),
      q.rotate(v) + Vector3(1, 2, 3),
    );

    final half = Quat.yxz(0, 0, 0).slerp(Quat.yxz(0, 1, 0), .5);
    same(half.rotate(v), Quat.yxz(0, .5, 0).rotate(v));
  });
}
