import 'dart:math' as math;
import 'dart:typed_data';

import 'package:vector_math/vector_math.dart';

/// Une forme : ses triangles à la suite, neuf nombres chacun, vus de
/// l'extérieur dans le sens inverse des aiguilles d'une montre.
typedef Shape = List<double>;

Shape _faces(List<Vector3> points, List<int> indices) => [
  for (final i in indices) ...[points[i].x, points[i].y, points[i].z],
];

Shape icosahedron(double radius, {bool fine = false}) {
  final t = (1 + math.sqrt(5)) / 2;
  final p = [
    Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), //
    Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t),
    Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1),
    Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1),
  ];
  const faces = [
    0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, //
    1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8,
    3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9,
    4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1,
  ];
  final out = <Vector3>[];
  for (var i = 0; i < faces.length; i += 3) {
    final a = p[faces[i]], b = p[faces[i + 1]], c = p[faces[i + 2]];
    if (!fine) {
      out.addAll([a, b, c]);
      continue;
    }
    final ab = (a + b) / 2, bc = (b + c) / 2, ca = (c + a) / 2;
    out.addAll([a, ab, ca, ab, b, bc, ca, bc, c, ab, bc, ca]);
  }
  return [
    for (final v in out.map((v) => v.normalized() * radius)) ...[v.x, v.y, v.z],
  ];
}

/// Cylindre fermé, centré. Un rayon nul en haut donne un cône.
Shape cylinder(
  double top,
  double bottom,
  double height,
  int sides, {
  int rings = 1,
}) {
  final out = <double>[];
  List<double> point(int side, int ring) {
    final v = ring / rings, r = v * (bottom - top) + top;
    final a = side / sides * math.pi * 2;
    return [r * math.sin(a), height / 2 - v * height, r * math.cos(a)];
  }

  for (var s = 0; s < sides; s++) {
    for (var r = 0; r < rings; r++) {
      final a = point(s, r), b = point(s, r + 1);
      final c = point(s + 1, r + 1), d = point(s + 1, r);
      if (r > 0 || top > 0) out.addAll([...a, ...b, ...d]);
      if (r < rings - 1 || bottom > 0) out.addAll([...b, ...c, ...d]);
    }
  }
  for (var s = 0; s < sides; s++) {
    if (top > 0) {
      out.addAll([0, height / 2, 0, ...point(s, 0), ...point(s + 1, 0)]);
    }
    if (bottom > 0) {
      out.addAll([
        0,
        -height / 2,
        0,
        ...point(s + 1, rings),
        ...point(s, rings),
      ]);
    }
  }
  return out;
}

Shape cone(double radius, double height, int sides, {int rings = 1}) =>
    cylinder(0, radius, height, sides, rings: rings);

Shape box(double w, double h, double d) => _faces(
  [
    for (final x in [-w / 2, w / 2])
      for (final y in [-h / 2, h / 2])
        for (final z in [-d / 2, d / 2]) Vector3(x, y, z),
  ],
  const [
    4, 6, 5, 5, 6, 7, 0, 1, 2, 1, 3, 2, // droite, gauche
    2, 3, 6, 3, 7, 6, 0, 4, 1, 1, 4, 5, // dessus, dessous
    1, 5, 3, 3, 5, 7, 0, 2, 4, 2, 6, 4, // devant, derrière
  ],
);

/// Profil (rayon, hauteur), de bas en haut, tourné autour de l'axe vertical.
Shape lathe(List<(double, double)> profile, int sides) {
  final out = <double>[];
  List<double> point(int side, int i) {
    final a = side / sides * math.pi * 2;
    final (r, y) = profile[i];
    return [r * math.sin(a), y, r * math.cos(a)];
  }

  for (var s = 0; s < sides; s++) {
    for (var i = 0; i < profile.length - 1; i++) {
      final a = point(s, i), b = point(s + 1, i);
      final c = point(s + 1, i + 1), d = point(s, i + 1);
      if (profile[i].$1 > 0) out.addAll([...a, ...b, ...d]);
      if (profile[i + 1].$1 > 0) out.addAll([...b, ...c, ...d]);
    }
  }
  return out;
}

/// Calotte de sphère, du pôle jusqu'à l'angle [until].
Shape dome(double radius, int sides, int rings, double until) => lathe([
  for (var i = rings; i > 0; i--)
    (
      radius * math.sin(until * i / rings),
      radius * math.cos(until * i / rings),
    ),
  (0, radius),
], sides);

/// Assemble des formes en un seul maillage à facettes, bien plus léger à
/// dessiner que des objets séparés.
///
/// L'alpha d'un sommet dit s'il reçoit la lumière (1) ou s'il brille (0).
class MeshSink {
  final positions = <double>[];
  final colors = <double>[];

  int get triangles => positions.length ~/ 9;

  void add(Shape shape, int color, {Matrix4? at, bool glows = false}) {
    final v = Vector3.zero();
    for (var i = 0; i < shape.length; i += 3) {
      v.setValues(shape[i], shape[i + 1], shape[i + 2]);
      at?.transform3(v);
      positions.addAll([v.x, v.y, v.z]);
      colors.addAll([
        (color >> 16 & 255) / 255,
        (color >> 8 & 255) / 255,
        (color & 255) / 255,
        glows ? 0 : 1,
      ]);
    }
  }

  void triangle(
    Vector3 a,
    Vector3 b,
    Vector3 c,
    double r,
    double g,
    double bl,
  ) {
    for (final p in [a, b, c]) {
      positions.addAll([p.x, p.y, p.z]);
      colors.addAll([r, g, bl, 1]);
    }
  }

  /// Une normale par facette, pour l'aspect taillé.
  Float32List flatNormals() {
    final out = Float32List(positions.length);
    for (var i = 0; i < positions.length; i += 9) {
      final p = positions;
      final ux = p[i + 3] - p[i],
          uy = p[i + 4] - p[i + 1],
          uz = p[i + 5] - p[i + 2];
      final vx = p[i + 6] - p[i],
          vy = p[i + 7] - p[i + 1],
          vz = p[i + 8] - p[i + 2];
      final x = uy * vz - uz * vy, y = uz * vx - ux * vz, z = ux * vy - uy * vx;
      final n = math.max(1e-12, math.sqrt(x * x + y * y + z * z));
      for (var k = i; k < i + 9; k += 3) {
        out[k] = x / n;
        out[k + 1] = y / n;
        out[k + 2] = z / n;
      }
    }
    return out;
  }
}
