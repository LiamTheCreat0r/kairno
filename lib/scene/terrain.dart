import 'dart:math' as math;

import 'package:vector_math/vector_math.dart';

import 'math.dart';
import 'shapes.dart';

/// Pente moyenne du sentier.
const grade = .6;

/// Longueur du replat d'un bivouac.
const campLength = 4.8;

const _chunkLength = 6.0, _cells = 10, _step = _chunkLength / _cells;
const _behind = 16.0, _ahead = 20.0;

/// Largeurs des bandes du sol, de l'amont vers la vallée. Le sentier est
/// entre -0,42 et 0,42.
final _rows = [
  for (var i = 0; i < 12; i++) -15 + i * 1.1,
  -1.75, -1.05, -.42, .42, 1.0, 1.6, //
  for (var i = 0; i < 30; i++) 2.3 + i * .85,
];

/// Un tronçon de 6 m : le sol, puis les arbres et rochers, en un maillage.
class Chunk {
  Chunk._(this.index);

  final int index;
  final mesh = MeshSink();

  double get start => index * _chunkLength;

  /// Hauteur du sol sous ([x], [z]), ou null hors du tronçon.
  double? groundAt(double x, double z) {
    final p = mesh.positions;
    final cell = ((x - start) / _step).floor();
    double? best;
    for (
      var i = math.max(0, cell - 1);
      i <= math.min(_cells - 1, cell + 1);
      i++
    ) {
      for (var j = 0; j < _rows.length - 1; j++) {
        for (var t = 0; t < 2; t++) {
          final k = ((j * _cells + i) * 2 + t) * 9;
          final ax = p[k], az = p[k + 2];
          final bx = p[k + 3] - ax, bz = p[k + 5] - az;
          final cx = p[k + 6] - ax, cz = p[k + 8] - az;
          final det = bx * cz - cx * bz;
          if (det.abs() < 1e-9) continue;
          final u = ((x - ax) * cz - cx * (z - az)) / det;
          final v = (bx * (z - az) - (x - ax) * bz) / det;
          if (u < -1e-6 || v < -1e-6 || u + v > 1 + 1e-6) continue;
          final ay = p[k + 1];
          final y = ay + u * (p[k + 4] - ay) + v * (p[k + 7] - ay);
          if (best == null || y > best) best = y;
        }
      }
    }
    return best;
  }
}

/// Terrain infini : x suit le sentier, z vient vers la caméra. Les tronçons
/// sont créés devant le randonneur et effacés derrière lui.
class Terrain {
  Terrain({required this.onAdd, required this.onDrop});

  final void Function(Chunk) onAdd, onDrop;

  final chunks = <int, Chunk>{};
  final _camps = <double>[];
  final _groundCache = <int, double>{};
  Noise _noise = const Noise(0);

  void reset(int seed) {
    chunks.keys.toList().forEach(_drop);
    _camps.clear();
    _groundCache.clear();
    _noise = Noise(seed.toDouble());
  }

  /// Écart latéral du sentier.
  double trail(double x) =>
      .75 * math.sin(x * .42 + _noise.seed) +
      .3 * math.sin(x * .9 + _noise.seed * 2.3);

  double _plateau(double x) => _camps.fold(
    0,
    (m, c) => math.max(
      m,
      smooth(c - .7, c + .1, x) *
          (1 - smooth(c + campLength - .4, c + campLength + .6, x)),
    ),
  );

  /// Pente constante, ondulations, et un replat à chaque bivouac.
  double profile(double x) {
    var u = x;
    for (final c in _camps) {
      u -= clamp(x - c, 0, campLength);
    }
    return grade * u +
        .34 * math.sin(u * .62 + _noise.seed * 1.7) +
        .1 * math.sin(u * 1.6 + _noise.seed);
  }

  double _height(double x, double w) {
    final c = _plateau(x), a = mix(.5, 2.1, c), b = mix(.8, 1.7, c);
    final cross = w > a
        ? -.36 * (w - a) - .004 * (w - a) * (w - a)
        : w < -b
        ? -.62 * (-w - b)
        : 0;
    final far = smooth(.4, 3.5, w > 0 ? w - a : -w - b);
    return profile(x) +
        cross +
        far *
            ((_noise.at(x * .38 + 20, w * .38 + 9) - .5) * 2.3 +
                (_noise.at(x * .95, w * .95 + 30) - .5) * .9);
  }

  Vector3 _vertex(int i, int j) {
    final w = _rows[j], rough = w.abs() > 1.7, k = rough ? .5 : .08;
    final x = i * _step + (_noise.hash(i, j) - .5) * k;
    final side = w + (_noise.hash(i + 70, j) - .5) * k;
    final y =
        _height(x, side) +
        (_noise.hash(i + 9, j + 77) - .5) * (rough ? .22 : .05);
    return Vector3(x, y, trail(x) + side);
  }

  double groundY(double x, double z) {
    final n = (x / _chunkLength).floor();
    for (final d in const [0, -1, 1]) {
      final y = _chunk(n + d).groundAt(x, z);
      if (y != null) return y;
    }
    return _height(x, z - trail(x));
  }

  double _pathAt(int i) => _groundCache[i] ??= groundY(i * .2, trail(i * .2));

  /// Hauteur du sentier, lissée entre deux mesures.
  double pathY(double x) {
    final i = (x / .2).floor();
    return mix(_pathAt(i), _pathAt(i + 1), x / .2 - i);
  }

  /// Prépare le sol autour de [x], un tronçon par appel sauf si [all].
  void stream(double x, {bool all = false}) {
    final a = ((x - _behind) / _chunkLength).floor();
    final b = ((x + _ahead) / _chunkLength).floor();
    chunks.keys.where((n) => n < a - 1 || n > b + 1).toList().forEach(_drop);
    for (var n = a; n <= b; n++) {
      if (chunks.containsKey(n)) continue;
      _chunk(n);
      if (!all) break;
    }
    _groundCache.removeWhere((k, _) => (k * .2 - x).abs() > 12);
  }

  /// Aplanit la place d'un bivouac plus haut que [from], hors champ, et
  /// renvoie sa position sur le sentier.
  double addCamp(double from) {
    final edge = ((from + 9) / _chunkLength).ceil() * _chunkLength;
    final camp = edge + .75;
    _camps.add(camp);
    if (_camps.length > 400) _camps.removeAt(0);
    chunks.keys
        .where((n) => n * _chunkLength >= edge - .01)
        .toList()
        .forEach(_drop);
    _groundCache.removeWhere((k, _) => (k + 1) * .2 >= edge - .5);
    return camp + 1;
  }

  void _drop(int n) {
    final chunk = chunks.remove(n);
    if (chunk != null) onDrop(chunk);
  }

  Chunk _chunk(int n) {
    final known = chunks[n];
    if (known != null) return known;
    final chunk = Chunk._(n);
    chunks[n] = chunk;
    _addGround(chunk);
    _addTrees(chunk);
    _addRocks(chunk);
    onAdd(chunk);
    return chunk;
  }

  void _addGround(Chunk chunk) {
    final i0 = chunk.index * _cells;
    final grid = [
      for (var j = 0; j < _rows.length; j++)
        [for (var i = 0; i <= _cells; i++) _vertex(i0 + i, j)],
    ];
    void face(Vector3 a, Vector3 b, Vector3 c, int k, bool path) {
      final normal = (b - a).cross(c - a)..normalize();
      final mx = (a.x + b.x + c.x) / 3;
      final cold = .05 + _noise.at(mx * .05 + 7, 3) * .75;
      final near = smooth(.8, 2.6, ((a.z + b.z + c.z) / 3 - trail(mx)).abs());
      if (!path && normal.y > .72 && _noise.hash(k, 3) < cold * near) {
        chunk.mesh.triangle(a, b, c, .95, .97, 1); // neige
      } else if (path) {
        final v = .8 + .1 * _noise.hash(k, 1);
        chunk.mesh.triangle(a, b, c, v * .96, v, v * 1.02);
      } else {
        final v =
            .25 +
            .17 * _noise.hash(k, 1) +
            .14 * _noise.at(a.x * .4, a.z * .4 + 80);
        chunk.mesh.triangle(a, b, c, v * .9, v, v * 1.08);
      }
    }

    for (var j = 0; j < _rows.length - 1; j++) {
      final path = _rows[j] == -.42;
      for (var i = 0; i < _cells; i++) {
        final a = grid[j][i], b = grid[j][i + 1];
        final d = grid[j + 1][i + 1], f = grid[j + 1][i];
        final k = j * 7919 + (i0 + i) * 2;
        if (_noise.hash(i0 + i, j + 500) > .5) {
          face(a, f, d, k, path);
          face(a, d, b, k + 1, path);
        } else {
          face(a, f, b, k, path);
          face(b, f, d, k + 1, path);
        }
      }
    }
  }

  double _on(Chunk chunk, double x, double z) =>
      chunk.groundAt(x, z) ?? _height(x, z - trail(x));

  void _addTrees(Chunk chunk) {
    double r(int i, int k) => _noise.hash(i + chunk.index * 31, k);
    final wood = _noise.at(chunk.start * .045 + 50, 8);
    for (var i = 0; i < 26; i++) {
      final x = chunk.start + _chunkLength * r(i, 41), front = r(i, 42) > .2;
      final h = 1.1 + r(i, 43) * 1.6;
      final w = front ? h * 2 + .9 + r(i, 44) * 13 : -1.9 - r(i, 44) * 4;
      if (r(i, 45) > wood * 1.1 - .12) continue;
      if (!front && _camps.any((c) => x > c - 2 && x < c + 7)) continue;
      final z = trail(x) + w;
      final at = place(
        x,
        _on(chunk, x, z) - .08,
        z,
        ry: _noise.hash(x * 9, z) * 6,
      );
      chunk.mesh.add(
        cylinder(.05 * h, .07 * h, .3 * h, 5),
        0x2a2f36,
        at: at * place(0, .12 * h, 0),
      );
      for (var k = 0; k < 3; k++) {
        chunk.mesh.add(
          cone((.3 - k * .075) * h, .46 * h, 6),
          const [0x23404a, 0x2b4c56, 0x3a5f69][k],
          at:
              at *
              place(
                0,
                (.42 + k * .24) * h,
                0,
                ry: k.toDouble(),
                rz: (_noise.hash(x, k) - .5) * .08,
              ),
        );
      }
    }
  }

  void _addRocks(Chunk chunk) {
    double r(int i, int k) => _noise.hash(i + chunk.index * 31, k);
    for (var i = 0; i < 17; i++) {
      final x = chunk.start + _chunkLength * r(i, 51);
      final w = r(i, 52) > .3 ? 1.3 + r(i, 53) * 9 : -1.2 - r(i, 53) * 2;
      final size = .1 + math.pow(r(i, 54), 3) * .75;
      if (w < 2.6 && _plateau(x) > 0) continue;
      final z = trail(x) + w + (w > 0 ? size : -size);
      chunk.mesh.add(
        icosahedron(size),
        const [0x5d6f7a, 0x7c8d97, 0x46565f][i % 3],
        at: place(
          x,
          _on(chunk, x, z) + size * .25,
          z,
          rx: i.toDouble(),
          ry: i * 2.0,
          sx: 1.2,
          sy: .75,
        ),
      );
    }
  }
}
