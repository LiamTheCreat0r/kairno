import 'dart:math' as math;

import 'package:vector_math/vector_math.dart';

export 'package:vector_math/vector_math.dart' show mix;

double clamp(double v, [double a = 0, double b = 1]) =>
    math.min(b, math.max(a, v));

/// Transition douce de 0 à 1 quand [x] va de [a] à [b].
double smooth(double a, double b, double x) {
  final t = clamp((x - a) / (b - a));
  return t * t * (3 - 2 * t);
}

/// Hasard reproductible : même graine, même montagne.
class Noise {
  const Noise(this.seed);

  final double seed;

  /// Entre 0 et 1.
  double hash(num i, num j) {
    final s = math.sin(i * 127.1 + j * 311.7 + seed * 17.3) * 43758.5453;
    return s - s.floorToDouble();
  }

  /// Comme [hash], mais continu.
  double at(double x, double y) {
    final i = x.floor(), j = y.floor();
    final u = smooth(0, 1, x - i), v = smooth(0, 1, y - j);
    return mix(
      mix(hash(i, j), hash(i + 1, j), u),
      mix(hash(i, j + 1), hash(i + 1, j + 1), u),
      v,
    );
  }
}

/// Position, puis rotations X, Y, Z, puis échelle.
Matrix4 place(
  double x,
  double y,
  double z, {
  double rx = 0,
  double ry = 0,
  double rz = 0,
  double sx = 1,
  double sy = 1,
  double sz = 1,
}) => Matrix4.translationValues(x, y, z)
  ..rotateX(rx)
  ..rotateY(ry)
  ..rotateZ(rz)
  ..scaleByDouble(sx, sy, sz, 1);

/// Rotation, avec les conventions du prototype.
class Quat {
  const Quat(this.x, this.y, this.z, this.w);

  /// Rotation Y, puis X, puis Z.
  factory Quat.yxz(double x, double y, double z) {
    final cx = math.cos(x / 2), cy = math.cos(y / 2), cz = math.cos(z / 2);
    final sx = math.sin(x / 2), sy = math.sin(y / 2), sz = math.sin(z / 2);
    return Quat(
      sx * cy * cz + cx * sy * sz,
      cx * sy * cz - sx * cy * sz,
      cx * cy * sz - sx * sy * cz,
      cx * cy * cz + sx * sy * sz,
    );
  }

  /// Amène l'axe vertical sur [d], de longueur 1.
  factory Quat.fromUp(Vector3 d) {
    final w = d.y + 1;
    if (w < 1e-6) return const Quat(1, 0, 0, 0);
    final n = math.sqrt(d.z * d.z + d.x * d.x + w * w);
    return Quat(d.z / n, 0, -d.x / n, w / n);
  }

  final double x, y, z, w;

  Quat slerp(Quat to, double t) {
    var dot = x * to.x + y * to.y + z * to.z + w * to.w;
    final sign = dot < 0 ? -1.0 : 1.0;
    dot = dot.abs();
    var a = 1 - t, b = t;
    if (dot < .9995) {
      final angle = math.acos(dot), s = math.sin(angle);
      a = math.sin(a * angle) / s;
      b = math.sin(b * angle) / s;
    }
    b *= sign;
    final q = [
      x * a + to.x * b,
      y * a + to.y * b,
      z * a + to.z * b,
      w * a + to.w * b,
    ];
    final n = math.sqrt(q.fold(0.0, (sum, v) => sum + v * v));
    return Quat(q[0] / n, q[1] / n, q[2] / n, q[3] / n);
  }

  Vector3 rotate(Vector3 v) {
    final tx = 2 * (y * v.z - z * v.y);
    final ty = 2 * (z * v.x - x * v.z);
    final tz = 2 * (x * v.y - y * v.x);
    return Vector3(
      v.x + w * tx + y * tz - z * ty,
      v.y + w * ty + z * tx - x * tz,
      v.z + w * tz + x * ty - y * tx,
    );
  }

  Matrix4 at(Vector3 position, {double stretchY = 1}) {
    final a = rotate(Vector3(1, 0, 0));
    final b = rotate(Vector3(0, stretchY, 0));
    final c = rotate(Vector3(0, 0, 1));
    return Matrix4(
      a.x,
      a.y,
      a.z,
      0, //
      b.x,
      b.y,
      b.z,
      0, //
      c.x,
      c.y,
      c.z,
      0, //
      position.x,
      position.y,
      position.z,
      1,
    );
  }
}
