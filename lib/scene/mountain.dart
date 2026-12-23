import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_scene/gpu.dart' as gpu;
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart';

import '../day/day_state.dart';
import 'hiker.dart';
import 'math.dart';
import 'shapes.dart';
import 'terrain.dart';

/// Distance à l'écran entre le bas gauche et le haut droit.
const _span = 6.6;

/// Cap de la caméra.
const _heading = -.785;
const _fov = 24 * math.pi / 180;
const _elevation = .035;
const _maxFlakes = 700;

class _Cairn {
  _Cairn(this.root, this.stones, this.x, this.habit);

  final Node root;
  final List<({Node node, double size, double y, double turn})> stones;
  final double x;

  /// Objectif qui l'a fait naître, ou null pour un cairn de la veille.
  int? habit;
  double grown = 0;
  bool leaving = false;
}

/// La montagne : montre un [DayState], sans jamais décider des règles.
class Mountain {
  Mountain._(this._material, this._snow, this._sky, gpu.Shader dither) {
    _terrain = Terrain(
      onAdd: (chunk) =>
          scene.add(_chunkNodes[chunk] = meshNode(chunk.mesh, _material)),
      onDrop: (chunk) {
        final node = _chunkNodes.remove(chunk);
        if (node != null) scene.remove(node);
      },
    );
    _hiker = Hiker(_terrain, _material);
    scene
      ..environment = EnvironmentMap.empty()
      ..skybox = Skybox(_sky)
      ..directionalLight = _sun
      ..antiAliasingMode = AntiAliasingMode.none
      ..toneMapping = ToneMappingMode.linear
      ..filterQuality = SamplingQuality.none
      ..add(_hiker.root)
      ..add(_far)
      ..add(_camp)
      ..add(_snowNode);
    scene.postProcess.customEffects.add(
      PostEffect(fragmentShader: dither, useFrameInfo: true),
    );
    _buildCamp();
    _buildFar();
  }

  static Future<Mountain> load() async {
    await Scene.initializeStaticResources();
    final (material, snow, sky, key) = await (
      loadFmatMaterial('assets/scene/mountain.fmat'),
      loadFmatMaterial('assets/scene/snow.fmat'),
      loadFmatSky('assets/scene/sky.fmat'),
      gpu.resolveShaderBundleKey('post', package: 'kairno'),
    ).wait;
    final library = await gpu.loadShaderLibraryAsync(key);
    final dither = library?['DitherFragment'];
    if (dither == null) throw StateError('Shader de tramage introuvable');
    return Mountain._(material, snow, sky, dither);
  }

  final scene = Scene();
  final camera = PerspectiveCamera(fovRadiansY: _fov, fovNear: 3, fovFar: 1000);

  final FmatMaterial _material, _snow;
  final PreprocessedSky _sky;
  late final Terrain _terrain;
  late final Hiker _hiker;

  /// Prévenu quand le randonneur s'est assis au bivouac.
  void Function()? onArrived;

  /// Vrai quand l'utilisateur a demandé moins d'animations.
  bool still = false;

  /// 0 en plein jour, 1 en pleine nuit : suit l'heure du téléphone.
  double darkness = 0;

  /// Un minuteur tourne : le randonneur reste au milieu de l'image.
  bool centered = false;

  DayState? _state;
  final _chunkNodes = <Chunk, Node>{};
  final _cairns = <_Cairn>[];

  final _sun = DirectionalLight(
    direction: Vector3(19, -24, -3).normalized(),
    castsShadow: true,
    shadowCascadeCount: 1,
    shadowMapResolution: 2048,
    shadowFilter: DirectionalShadowFilter.bilinearPcf,
    shadowSoftness: 0,
  );

  final _camp = Node()..visible = false;
  final _tent = Node();
  final _flames = <Node>[];
  double _seatX = 0;
  Vector3 _seat = Vector3.zero();

  final _far = Node();
  late final _snowNode = _buildSnow();

  double _time = 0, _x = 0, _speed = 0, _face = 1;

  /// 0 debout, 1 assis.
  double _sitting = 0;

  /// Feu de camp, de 0 à 1.
  double _fire = 0;
  double _night = 0, _storm = 0, _progress = 0;
  double _turn = 0, _turnGoal = 0, _windX = 0, _windY = 0;
  double _fit = 28, _pixelAngle = .001;
  bool _arrived = false;
  Vector3? _look;

  double get _share {
    final s = _state!;
    if (s.isResting) return .6;
    if (centered) return .5;
    return s.isStorm || s.done.isEmpty ? 0 : s.doneCount / s.done.length;
  }

  /// Le feu attend le bivouac, ou la nuit d'un jour de repos.
  bool get _wantsFire {
    final s = _state!;
    if (!s.isComplete && !(s.isResting && _night > .5)) return false;
    return _camp.visible && (_seatX - _x).abs() < 4;
  }

  // ---------- Pilotage ----------

  /// Le premier état s'affiche tel quel. Les suivants s'animent.
  void show(DayState next) {
    final old = _state;
    if (identical(old, next)) return;
    _state = next;
    if (old == null || old.seed != next.seed) {
      _newLand();
      return;
    }
    // Recoché aussitôt : l'arrivée au bivouac sera annoncée de nouveau.
    if (next.mode == DayMode.walk && !next.isComplete) _arrived = false;
    if (old.day != next.day) {
      for (final cairn in _cairns) {
        cairn.habit = null;
      }
      return;
    }
    for (var i = 0; i < next.done.length; i++) {
      final before = i < old.done.length && old.done[i];
      if (next.done[i] == before) continue;
      if (!next.done[i]) {
        _cairns.where((c) => c.habit == i).forEach((c) => c.leaving = true);
      } else if (!next.isComplete) {
        _addCairn(i); // le dernier objectif, lui, fait apparaître le bivouac
      }
    }
  }

  /// Tourne autour du randonneur, en suivant le doigt.
  void turn(double dx) => _turnGoal = clamp(_turnGoal - dx * .004, -.55, .6);

  /// Cadre la pente entière dans une vue de [width] × [height] pixels tramés.
  void resize(double width, double height) {
    final k = 2 * math.tan(_fov / 2);
    _fit = math.max(
      _span * .707 / .64 / (k * width / height),
      _span * .57 / .42 / k,
    );
    _pixelAngle = k / height;
    _sun.shadowMaxDistance = _fit + 18;
  }

  void _newLand() {
    final state = _state!;
    _cairns.toList().forEach(_dropCairn);
    _camp.visible = false;
    _terrain.reset(state.seed);
    _hiker.reset();
    _x = _speed = _sitting = 0;
    _arrived = false;
    _look = null;
    _night = darkness;
    _fire = 0;
    _storm = state.isStorm ? 1 : 0;
    _progress = _share;
    _terrain.stream(0, all: true);
    if (state.isComplete || state.isResting) {
      _pitchCamp(0);
      _x = _seatX;
      _sitting = 1;
      _fire = _wantsFire ? 1 : 0;
      _terrain.stream(_x, all: true);
    }
  }

  // ---------- Cairns ----------

  static final _stoneMeshes = [
    for (final color in const [0xdfe8ec, 0xb9c8d0, 0xe9eff1, 0xff6a20])
      MeshSink()..add(
        icosahedron(1, fine: true),
        color,
        at: place(0, 0, 0, sx: 1.15, sy: .55),
      ),
  ];

  void _addCairn(int habit) {
    final last = _cairns.lastOrNull;
    final x = math.max(
      _x + 2.4,
      last != null && last.x < _x + 12 ? last.x + 1.3 : double.negativeInfinity,
    );
    final z = _terrain.trail(x) + .74;
    final root = Node(localTransform: place(x, _terrain.groundY(x, z), z));
    var y = 0.0;
    final stones = [
      for (final (k, size) in const [.3, .24, .18, .13].indexed)
        () {
          y += size * .5;
          final at = y;
          y += size * .46;
          final node = meshNode(_stoneMeshes[k], _material)..visible = false;
          root.add(node);
          return (node: node, size: size, y: at, turn: k * 2 + x);
        }(),
    ];
    scene.add(root);
    _cairns.add(_Cairn(root, stones, x, habit));
  }

  void _dropCairn(_Cairn cairn) {
    scene.remove(cairn.root);
    _cairns.remove(cairn);
  }

  void _updateCairns(double dt) {
    for (final cairn in _cairns.toList()) {
      if (cairn.leaving) {
        cairn.grown = still ? 0 : cairn.grown - dt * 1.4;
      } else if (_x > cairn.x - 1.5) {
        cairn.grown = still ? 1 : math.min(1, cairn.grown + dt * .9);
      }
      if ((cairn.leaving && cairn.grown <= 0) || (cairn.x - _x).abs() > 25) {
        _dropCairn(cairn);
        continue;
      }
      for (final (k, s) in cairn.stones.indexed) {
        final v = s.size * smooth(k * .2, k * .2 + .36, cairn.grown);
        s.node
          ..visible = v > .001
          ..localTransform = place(0, s.y, 0, ry: s.turn, sx: v, sy: v, sz: v);
      }
    }
  }

  // ---------- Bivouac ----------

  void _buildCamp() {
    const w = .85, h = 1.15, d = 1.15;
    final p = [
      [-w, 0.0, d], [w, 0.0, d], [0.0, h, d * .75], //
      [-w, 0.0, -d], [w, 0.0, -d], [0.0, h, -d * .75],
    ];
    final tent = MeshSink()
      ..add([
        for (final i in const [
          0, 1, 2, 4, 3, 5, 1, 4, 5, 1, 5, 2, 3, 0, 2, 3, 2, 5, //
        ])
          ...p[i],
      ], 0xe0622a)
      ..add(const [
        -.32,
        0,
        d + .02,
        .32,
        0,
        d + .02,
        0,
        .85,
        d * .82 + .02,
      ], 0x1a1410);
    _tent.add(meshNode(tent, _material));

    final hearth = place(-.2, .02, 1.15);
    final ground = MeshSink()
      ..add(
        icosahedron(.36),
        0x6d7f8a,
        at: place(.1, .16, -.12, sx: 1.1, sy: .62, sz: .9),
      );
    for (var i = 0; i < 3; i++) {
      final turn = Quat.yxz(math.pi / 2, i * 1.05, 0);
      ground.add(
        cylinder(.04, .045, .5, 5),
        0x3a2a22,
        at: hearth * turn.at(Vector3(0, .06, 0)),
      );
    }
    for (var i = 0; i < 7; i++) {
      ground.add(
        icosahedron(.085),
        0x59666f,
        at: hearth * place(math.cos(i * .9) * .31, .03, math.sin(i * .9) * .31),
      );
    }
    _camp
      ..add(meshNode(ground, _material))
      ..add(_tent);
    for (final (i, color) in const [0xff5a14, 0xff9a3c, 0xffe0a0].indexed) {
      final flame = meshNode(
        MeshSink()
          ..add(cone(.19 - i * .05, .6 - i * .14, 5), color, glows: true),
        _material,
        castsShadow: false,
      );
      _flames.add(flame);
      _camp.add(flame);
    }
  }

  void _pitchCamp(double from) {
    _seatX = _terrain.addCamp(from);
    final z = _terrain.trail(_seatX);
    _seat = Vector3(_seatX, _terrain.profile(_seatX), z);
    _camp
      ..position = _seat
      ..visible = true;
    _tent.localTransform = place(
      2.05,
      0,
      _terrain.trail(_seatX + 2.05) - z - .7,
      ry: -.95,
      sx: 1.05,
      sy: 1.05,
      sz: 1.05,
    );
  }

  // ---------- Lointains ----------

  static const _still = Noise(5);

  void _buildFar() {
    final sink = MeshSink();
    for (var i = 0; i < 56; i++) {
      final angle = i / 56 * 6.2832 + (_still.hash(i, 1) - .5) * .08;
      final distance = 120 + _still.hash(i, 2) * 170;
      final h = 44 + _still.hash(i, 3) * 46;
      final shape = cone(h * (.8 + _still.hash(i, 4) * .4), h, 13, rings: 8);
      for (var k = 0; k < shape.length; k += 3) {
        final x = shape[k], y = shape[k + 1], z = shape[k + 2];
        final side = (math.atan2(z, x) * 13).round();
        final r = 1 + (_still.hash(side + i * 7, y.round()) - .5) * .62;
        shape[k] = x * r;
        if (1 - (y / h + .5) > .02) {
          shape[k + 1] += (_still.hash(side, i + y.round()) - .5) * h * .12;
        }
        shape[k + 2] = z * r;
      }
      final at = place(
        -math.sin(angle) * distance,
        h / 2 - 60,
        -math.cos(angle) * distance,
        ry: _still.hash(i, 6) * 6,
      );
      Vector3 point(int k) =>
          at.transform3(Vector3(shape[k], shape[k + 1], shape[k + 2]));
      for (var k = 0; k < shape.length; k += 9) {
        final n = k ~/ 3;
        final y = (shape[k + 1] + shape[k + 4] + shape[k + 7]) / 3 / h;
        final s = y > .2 + (_still.hash(n, i) - .5) * .34
            ? .74
            : .3 + _still.hash(n + 1, i) * .1;
        sink.triangle(
          point(k),
          point(k + 3),
          point(k + 6),
          s * .95,
          s,
          s * 1.05,
        );
      }
    }
    // mer de nuages
    const cells = 56, size = 900.0;
    Vector3 cloud(int i, int j) {
      final x = i / cells * size - size / 2, z = j / cells * size - size / 2;
      return Vector3(x, _still.at(x * .03 + 50, z * .03 + 50) * 16 - 46, z);
    }

    for (var j = 0; j < cells; j++) {
      for (var i = 0; i < cells; i++) {
        final a = cloud(i, j), b = cloud(i, j + 1);
        final c = cloud(i + 1, j + 1), d = cloud(i + 1, j);
        sink
          ..triangle(a, b, d, 0xe8 / 255, 0xee / 255, 0xf2 / 255)
          ..triangle(b, c, d, 0xe8 / 255, 0xee / 255, 0xf2 / 255);
      }
    }
    _far.add(
      meshNode(sink, _material, castsShadow: false)..receivesShadows = false,
    );
  }

  Node _buildSnow() {
    final seeds = <double>[], corners = <double>[], traits = <double>[];
    for (var i = 0; i < _maxFlakes; i++) {
      const quad = [
        (-.5, -.5), (.5, -.5), (.5, .5), (-.5, -.5), (.5, .5), (-.5, .5), //
      ];
      for (final (u, v) in quad) {
        seeds.addAll([
          _still.hash(i, 21),
          _still.hash(i, 22),
          _still.hash(i, 23),
        ]);
        corners.addAll([u, v]);
        traits.addAll([.6 + _still.hash(i, 24), (i + .5) / _maxFlakes]);
      }
    }
    return Node(
        mesh: Mesh(
          MeshGeometry.fromArrays(
            positions: Float32List.fromList(seeds),
            normals: Float32List(seeds.length),
            texCoords: Float32List.fromList(corners),
            texCoords1: Float32List.fromList(traits),
            retainCpuData: false,
          ),
          _snow,
        ),
      )
      ..frustumCulled = false
      ..raycastable = false
      ..shadowCastingMode = ShadowCastingMode.off;
  }

  // ---------- Animation ----------

  /// Avance de [dt] secondes.
  void update(double dt) {
    if (_state == null) return;
    _time += dt;
    _walk(dt);
    double ease(double a, double b, double rate) =>
        still ? b : a + (b - a) * math.min(1, dt * rate);
    final state = _state!;
    _night = ease(_night, darkness, .9);
    _fire = ease(_fire, _wantsFire ? 1 : 0, .9);
    _storm = ease(_storm, state.isStorm ? 1 : 0, 1.6);
    _progress = ease(_progress, _share, .55);
    _turn = ease(_turn, _turnGoal, 5);
    _hiker.update((
      x: _x,
      face: _face,
      sitting: _sitting,
      storm: _storm,
      time: _time,
      still: still,
      seat: _seat,
    ));
    _updateCairns(dt);
    if (_camp.visible && _x - _seatX > 16) _camp.visible = false;
    _updateCamera(dt);
    _updateLight();
    _updateSnow(dt);
  }

  /// Il marche sans arrêt ; seul le bivouac l'arrête.
  void _walk(double dt) {
    final done = _state!.isComplete || _state!.isResting;
    final bad = _state!.isStorm;
    if (done && (!_camp.visible || _seatX < _x - .01)) _pitchCamp(_x);
    final home = bad && _camp.visible && _seatX <= _x + .05;
    final rest = done || home;
    if (!rest && _sitting > 0) {
      _sitting = still ? 0 : math.max(0, _sitting - dt / 1.2);
    } else if (rest && still) {
      _x = _seatX;
      _sitting = 1;
      _terrain.stream(_x, all: true);
    } else {
      final d = _seatX - _x;
      final want = home
          ? -math.min(1.35, -d * 2.2 + .12)
          : rest
          ? math.min(math.max(1.15, math.min(2.1, d / 4)), d * 2.2 + .12)
          : bad
          ? -1.35
          : 1.05;
      _speed = still ? 0 : _speed + clamp(want - _speed, -dt * 2.4, dt * 2.4);
      if (rest && d.abs() <= (_speed * dt).abs() + .004) {
        _x = _seatX;
        _speed = 0;
        _sitting = math.min(1, _sitting + dt / 1.8);
      } else {
        // l'élan vient par à-coups : il transfère son poids, puis pousse
        final push = math.pow(math.sin(math.pi * 2 * (_x / 1.2 + .1)), 2);
        _x += _speed * dt * (.3 + 1.5 * push);
      }
      final f = bad ? -1.0 : 1.0;
      _face = still ? f : _face + clamp(f - _face, -dt * 2.6, dt * 2.6);
    }
    _terrain.stream(_x);
    if ((_sitting == 1) != _arrived) {
      _arrived = _sitting == 1;
      if (_arrived) onArrived?.call();
    }
  }

  void _updateCamera(double dt) {
    final angle = _heading + _turn + (still ? 0 : math.sin(_time * .14) * .02);
    final u = mix(-_span * .5, _span * .38, _progress);
    final y =
        (_terrain.profile(_x - 1.2) +
            _terrain.profile(_x) * 2 +
            _terrain.profile(_x + 1.2)) /
        4;
    final goal = Vector3(
      _x - u,
      y - u * grade + 1.25 - .035 * _hiker.heavy,
      _terrain.trail(_x) * .4,
    );
    final last = _look;
    if (last != null && !still) {
      goal.y = last.y + (goal.y - last.y) * math.min(1, dt * 3);
    }
    _look = goal;
    final flat = math.cos(_elevation) * _fit;
    camera
      ..target = goal
      ..position = Vector3(
        goal.x + math.sin(angle) * flat,
        goal.y + math.sin(_elevation) * _fit,
        goal.z + math.cos(angle) * flat,
      );
    _far.localTransform = place(goal.x, goal.y - 3, goal.z, ry: -_x * .0016);
  }

  void _updateLight() {
    final n = _night, f = _fire, s = _storm, dim = mix(1, .8, s);
    final hemisphere = mix(mix(.62, .66, s), .25, n);
    _sun.intensity = mix(mix(1.02, .35, s), .34, n);
    final flicker = still
        ? 0.0
        : math.sin(_time * 11) * .1 + math.sin(_time * 17.3) * .08;
    // Une seule lumière chaude : sa lampe quand il marche de nuit, puis le feu.
    final lamp = Vector3(
      _x + .5 * _face,
      _terrain.profile(_x) + 1.7,
      _terrain.trail(_x) + .5,
    );
    final hearth = _seat + Vector3(-.35, .75, 1.3);
    final warmth =
        f * mix(.45, 1.15, n) + f * flicker + (1 - f) * n * (1 - s) * .6;
    _material.parameters
      ..setVec3('sky_light', _rgb(0xcfe2f0) * hemisphere)
      ..setVec3('ground_light', _rgb(0x4a5a68) * hemisphere)
      ..setVec3('fire_position', lamp + (hearth - lamp) * f)
      ..setVec3('fire_light', _rgb(0xff7a2a) * warmth)
      ..setVec3(
        'fog_color',
        Vector3(mix(.76, .1, n), mix(.81, .12, n), mix(.86, .16, n)) * dim,
      )
      ..setFloat('fog_near', mix(34, _fit * .6, s))
      ..setFloat('fog_far', mix(330, _fit * 2.6, s));

    for (final (i, flame) in _flames.indexed) {
      final h = still ? 1 : 1 + math.sin(_time * (9 + i * 3) + i) * .14;
      flame
        ..visible = f > .03
        ..localTransform = place(
          -.2,
          .35 - i * .06,
          1.15,
          ry: _time * (1 + i),
          sx: f + .01,
          sy: h * f + .01,
          sz: f + .01,
        );
    }

    // Le soleil se couche derrière les sommets, puis la lune se lève.
    final moon = n > .5;
    final height = moon
        ? mix(-45, 20, smooth(.5, 1, n))
        : mix(3, -45, smooth(0, .5, n));
    const angle = _heading + .02;
    final disc = Vector3(
      -math.sin(angle) * 330,
      height,
      -math.cos(angle) * 330,
    );
    _sky.parameters
      ..setVec3('disc_direction', disc.normalized())
      ..setFloat(
        'disc_edge',
        s < .4 ? math.cos(math.atan(24 * (moon ? .42 : 1) / disc.length)) : 2,
      )
      ..setFloat('night', n)
      ..setFloat('storm', s)
      ..setFloat('star_size', .8 * _pixelAngle);
  }

  void _updateSnow(double dt) {
    if (!still) {
      _windX +=
          dt *
          (mix(.03, .07, _hiker.gust) + _storm * .12) *
          (1 - .7 * _sitting);
      _windY += dt * mix(.03, .08, _storm);
    }
    final forward = (camera.target - camera.position)..normalize();
    final right = forward.cross(Vector3(0, 1, 0))..normalize();
    _snow.parameters
      ..setVec3('center', _look!)
      ..setFloat('radius', _fit * .62)
      ..setVec3('right', right)
      ..setVec3('up', right.cross(forward))
      ..setFloat('size', 1.6 * _pixelAngle)
      ..setFloat('share', mix(230 / _maxFlakes, 1, _storm) * (1 - .5 * _night))
      ..setVec2('wind', Vector2(_windX, _windY));
  }

  static Vector3 _rgb(int color) => Vector3(
    (color >> 16 & 255) / 255,
    (color >> 8 & 255) / 255,
    (color & 255) / 255,
  );
}
