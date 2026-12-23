// Dessine l'icône de l'appli : le cairn de la scène, tramé comme elle.
//
//   dart run tool/icon.dart
//
// Écrit les images Android et iPhone. À relancer après un changement ici.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:kairno/scene/math.dart';
import 'package:kairno/scene/shapes.dart';
import 'package:vector_math/vector_math.dart';

/// Pixels tramés d'un bord à l'autre. L'icône adaptative d'Android fait 108 dp,
/// dont 72 visibles : chaque pixel fait 2 dp, un nombre entier de vrais pixels
/// à toutes les densités.
const _cells = 54;
const _visible = 36;

const _cold = [0x0d1620, 0x22384a, 0x4c6c80, 0x8fabb8, 0xc9d8dc, 0xf1f3ee];
const _warm = [0x1d1016, 0x5e2418, 0xb8421a, 0xff7a35, 0xffb870, 0xfff0cf];

/// Taille de chaque pierre, de bas en haut. La dernière est orange.
const _stones = [.31, .245, .185, .14];

void main() {
  final cairn = _drawCairn();
  final sky = _drawSky();

  const res = 'android/app/src/main/res';
  for (final (density, scale) in const [
    ('mdpi', 1.0), ('hdpi', 1.5), ('xhdpi', 2.0), //
    ('xxhdpi', 3.0), ('xxxhdpi', 4.0),
  ]) {
    final size = (108 * scale).round();
    _write('$res/mipmap-$density/ic_launcher_foreground.png', size, cairn.at);
    _write('$res/mipmap-$density/ic_launcher_background.png', size, sky.at);
    _write(
      '$res/mipmap-$density/ic_launcher_monochrome.png',
      size,
      _outline(cairn).at,
    );
    // Avant Android 8 : pas de découpe, l'icône porte ses propres coins.
    _write('$res/mipmap-$density/ic_launcher.png', (48 * scale).round(), (
      x,
      y,
    ) {
      final edge = math.min(x, 1 - x), side = math.min(y, 1 - y);
      if (edge + side < .12) return 0;
      return _full(cairn, sky, x, y);
    });
  }

  const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
  final images =
      (jsonDecode(File('$ios/Contents.json').readAsStringSync())
              as Map)['images']
          as List;
  for (final image in images.cast<Map>()) {
    final points = double.parse((image['size'] as String).split('x').first);
    final scale = int.parse((image['scale'] as String).replaceAll('x', ''));
    _write(
      '$ios/${image['filename']}',
      (points * scale).round(),
      (x, y) => _full(cairn, sky, x, y),
      opaque: true, // l'App Store refuse la transparence
    );
  }
}

/// La partie visible, cairn et ciel réunis.
int _full(_Grid cairn, _Grid sky, double x, double y) {
  const margin = (1 - _visible / _cells) / 2;
  double inside(double v) => margin + v * _visible / _cells;
  final front = cairn.at(inside(x), inside(y));
  return front == 0 ? sky.at(inside(x), inside(y)) : front;
}

/// Le cairn en une couleur, pour les icônes à thème d'Android. Un vide sépare les
/// pierres, sinon elles ne feraient qu'une masse.
_Grid _outline(_Grid cairn) {
  final out = _Grid();
  for (var i = 0; i < _cells * (_cells - 1); i++) {
    final stone = cairn.stones[i], below = cairn.stones[i + _cells];
    if (stone >= 0 && (below < 0 || below == stone)) {
      out.pixels[i] = 0xffffffff;
    }
  }
  return out;
}

/// Des couleurs ARGB ; 0 est transparent.
class _Grid {
  final pixels = List.filled(_cells * _cells, 0);

  /// Numéro de la pierre, ou -1.
  final stones = List.filled(_cells * _cells, -1);

  int at(double x, double y) =>
      pixels[(y * _cells).floor() * _cells + (x * _cells).floor()];
}

int _dither(List<int> ramp, double light, int x, int y, [double grain = 1]) {
  double bayer2(double a, double b) =>
      (a.floor() * .5 + b.floor() * b.floor() * .75) % 1;
  final threshold = bayer2(x / 2, y / 2) * .25 + bayer2(x + .0, y + .0);
  return 0xff000000 |
      ramp[clamp(light * 5 + (threshold - .5) * grain + .5, 0, 5).floor()];
}

_Grid _drawSky() {
  final sky = _Grid();
  for (var y = 0; y < _cells; y++) {
    for (var x = 0; x < _cells; x++) {
      sky.pixels[y * _cells + x] = _dither(
        _cold,
        mix(.02, .3, smooth(.2, .9, y / _cells)),
        x,
        y,
      );
    }
  }
  return sky;
}

_Grid _drawCairn() {
  final grid = _Grid();
  final depth = List.filled(_cells * _cells, double.negativeInfinity);
  final sun = Vector3(-.55, .75, .6).normalized();
  final view = Matrix4.rotationX(.2);
  const scale = 31.5, bottom = 40.0;

  var height = 0.0;
  for (final (i, size) in _stones.indexed) {
    height += size * .5;
    final at =
        view *
                place(
                  const [0.0, .025, -.02, .015][i],
                  height,
                  0,
                  ry: i * 2 + .4,
                  sx: 1.15 * size,
                  sy: .56 * size,
                  sz: 1.15 * size,
                )
            as Matrix4;
    height += size * .48;
    final shape = icosahedron(1, fine: true);
    for (var k = 0; k < shape.length; k += 9) {
      final [a, b, c] = [
        for (var j = 0; j < 9; j += 3)
          at.transform3(
            Vector3(shape[k + j], shape[k + j + 1], shape[k + j + 2]),
          ),
      ];
      final normal = (b - a).cross(c - a)..normalize();
      if (normal.z <= 0) continue;
      final light = .36 + .66 * math.max(0, normal.dot(sun));
      for (var y = 0; y < _cells; y++) {
        for (var x = 0; x < _cells; x++) {
          final p = Vector3(
            (x + .5 - _cells / 2) / scale,
            (bottom - y - .5) / scale,
            0,
          );
          final area = _side(a, b, c);
          final u = _side(b, c, p) / area, v = _side(c, a, p) / area;
          final w = 1 - u - v;
          if (u < 0 || v < 0 || w < 0) continue;
          final z = a.z * u + b.z * v + c.z * w;
          final cell = y * _cells + x;
          if (z <= depth[cell]) continue;
          depth[cell] = z;
          grid.stones[cell] = i;
          grid.pixels[cell] = _dither(
            i == _stones.length - 1 ? _warm : _cold,
            i == _stones.length - 1 ? light * .82 : light,
            x,
            y,
            .55,
          );
        }
      }
    }
  }
  return grid;
}

double _side(Vector3 a, Vector3 b, Vector3 p) =>
    (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x);

/// Écrit un PNG carré. Chaque pixel est une moyenne : les tailles qui ne tombent
/// pas juste restent propres.
void _write(
  String path,
  int size,
  int Function(double x, double y) color, {
  bool opaque = false,
}) {
  const samples = 4;
  final channels = opaque ? 3 : 4;
  final raw = BytesBuilder();
  for (var y = 0; y < size; y++) {
    raw.addByte(0);
    for (var x = 0; x < size; x++) {
      var a = 0, r = 0, g = 0, b = 0;
      for (var j = 0; j < samples; j++) {
        for (var i = 0; i < samples; i++) {
          final c = color(
            (x + (i + .5) / samples) / size,
            (y + (j + .5) / samples) / size,
          );
          if (c == 0) continue;
          a++;
          r += c >> 16 & 255;
          g += c >> 8 & 255;
          b += c & 255;
        }
      }
      final n = math.max(1, a);
      raw.add(
        [
          (r / n).round(),
          (g / n).round(),
          (b / n).round(),
          (a * 255 / samples / samples).round(),
        ].sublist(0, channels),
      );
    }
  }
  final header = ByteData(13)
    ..setUint32(0, size)
    ..setUint32(4, size)
    ..setUint8(8, 8)
    ..setUint8(9, opaque ? 2 : 6);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync([
      0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, //
      ..._chunk('IHDR', header.buffer.asUint8List()),
      ..._chunk('IDAT', zlib.encode(raw.takeBytes())),
      ..._chunk('IEND', const []),
    ]);
}

List<int> _chunk(String type, List<int> data) {
  final body = [...ascii.encode(type), ...data];
  var crc = 0xffffffff;
  for (final byte in body) {
    crc ^= byte;
    for (var k = 0; k < 8; k++) {
      crc = crc & 1 == 0 ? crc >> 1 : crc >> 1 ^ 0xedb88320;
    }
  }
  List<int> word(int v) => [
    v >> 24 & 255,
    v >> 16 & 255,
    v >> 8 & 255,
    v & 255,
  ];
  return [...word(data.length), ...body, ...word(crc ^ 0xffffffff)];
}
