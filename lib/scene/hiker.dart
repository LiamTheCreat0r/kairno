import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart';

import 'math.dart';
import 'shapes.dart';
import 'terrain.dart';

const _jacket = 0xe84d14, _pants = 0x26343f, _boot = 0x161d25;
const _glove = 0x1b242d, _skin = 0xc98a63, _hat = 0x1c2832;
const _pack = 0xffc163, _packDark = 0xd9822e, _strap = 0x141b22;

const _stride = 1.2;
const _scarfPoints = 11;
const _maxPrints = 44;

/// Ce que le randonneur est en train de faire, pour une image.
typedef Pose = ({
  double x,

  /// 1 vers le sommet, -1 en redescendant.
  double face,

  /// 0 debout, 1 assis au bivouac.
  double sitting,
  double storm,
  double time,
  bool still,

  /// Pierre où il s'assoit.
  Vector3 seat,
});

/// Maillage à facettes prêt à être ajouté à la scène.
Node meshNode(MeshSink sink, Material material, {bool castsShadow = true}) =>
    Node(
        mesh: Mesh(
          MeshGeometry.fromArrays(
            positions: Float32List.fromList(sink.positions),
            normals: sink.flatNormals(),
            colors: Float32List.fromList(sink.colors),
            retainCpuData: false,
          ),
          material,
        ),
      )
      ..raycastable = false
      ..shadowCastingMode = castsShadow
          ? ShadowCastingMode.doubleSided
          : ShadowCastingMode.off;

class _Limb {
  _Limb(
    this.side,
    this.root,
    this.lengths,
    this.upper,
    this.lower,
    this.end, {
    this.pole,
  });

  final int side;
  final Vector3 root;
  final (double, double) lengths;
  final Node upper, lower, end;

  /// Bâton de marche, pour un bras.
  final Node? pole;
}

/// Le randonneur : marche lourde, penché, par à-coups. Chaque pied et chaque
/// bâton reste planté, puis avance ; les membres suivent.
class Hiker {
  Hiker(this._terrain, this._material) {
    _buildBody();
    for (final arm in const [true, false]) {
      for (final side in const [-1, 1]) {
        _limbs.add(_buildLimb(arm, side));
      }
    }
    _buildScarf();
    root.add(
      Node()
        ..addComponent(InstancedMeshComponent(_prints))
        ..raycastable = false,
    );
  }

  final Terrain _terrain;
  final Material _material;

  final root = Node();
  final _body = Node(), _head = Node();
  final _limbs = <_Limb>[];
  final _planted = <(int, int), Vector3>{};

  late final MeshGeometry _scarf;
  final _scarfPositions = Float32List(_scarfPoints * 6);
  late final _prints = InstancedMesh(
    geometry: _geometry(MeshSink()..add(box(.3, .02, .13), 0x587484)),
    material: _material,
  );
  final _lastStep = [0, 0];
  var _printCount = 0;

  /// Balancement vertical du pas, que la caméra suit un peu.
  double heavy = 0;

  /// Force du vent, de 0 à 1.
  double gust = 0;

  static MeshGeometry _geometry(MeshSink sink) => MeshGeometry.fromArrays(
    positions: Float32List.fromList(sink.positions),
    normals: sink.flatNormals(),
    colors: Float32List.fromList(sink.colors),
  );

  /// Nouveau terrain : les pas plantés n'ont plus de sens.
  void reset() => _planted.clear();

  void _buildBody() {
    final body = MeshSink(), flat = place(0, 0, 0, sz: .7);
    body
      ..add(
        lathe(const [(0, -.1), (.13, -.08), (.165, .02), (.155, .1)], 8),
        _pants,
        at: flat,
      )
      ..add(
        lathe(const [
          (.172, 0), (.17, .12), (.165, .2), (.195, .38), //
          (.205, .46), (.16, .53), (.07, .58), (0, .58),
        ], 8),
        _jacket,
        at: flat,
      )
      ..add(
        lathe(const [(.06, .54), (.1, .59), (.09, .65), (0, .65)], 8),
        _jacket,
        at: flat,
      )
      // sac à dos, couvercle, poche et tapis roulés
      ..add(cylinder(.175, .2, .56, 7), _pack, at: place(0, .33, -.28, sz: .85))
      ..add(
        cylinder(.12, .19, .12, 7),
        _packDark,
        at: place(0, .67, -.28, sz: .85),
      )
      ..add(box(.25, .2, .09), _packDark, at: place(0, .2, -.46))
      ..add(
        cylinder(.085, .085, .5, 8),
        0xe6edf0,
        at: place(0, .82, -.28, rz: math.pi / 2),
      )
      ..add(
        cylinder(.07, .07, .42, 8),
        0x3b5568,
        at: place(0, -.02, -.28, rz: math.pi / 2),
      );
    for (final s in const [-1, 1]) {
      body
        ..add(box(.045, .42, .035), _strap, at: place(s * .11, .34, .13))
        ..add(box(.045, .04, .26), _strap, at: place(s * .11, .55, .01));
    }
    final head = MeshSink()
      ..add(
        icosahedron(.1, fine: true),
        _skin,
        at: place(0, .09, 0, sx: .92, sy: 1.16),
      )
      ..add(
        dome(.125, 8, 4, 1.6),
        _hat,
        at: place(0, .12, -.012, rx: -.1, sx: .95, sy: 1.05, sz: 1.05),
      );
    _head.add(meshNode(head, _material));
    _body
      ..add(meshNode(body, _material))
      ..add(_head);
    root.add(_body);
  }

  Node _part(void Function(MeshSink) build) {
    final sink = MeshSink();
    build(sink);
    final node = meshNode(sink, _material);
    root.add(node);
    return node;
  }

  _Limb _buildLimb(bool arm, int side) {
    final (l1, l2) = arm ? (.31, .29) : (.45, .45);
    final color = arm ? _jacket : _pants;
    Node segment(double from, double to, double length, double joint) => _part(
      (s) => s
        ..add(cylinder(to, from, length, 6), color, at: place(0, length / 2, 0))
        ..add(icosahedron(joint), color),
    );
    return _Limb(
      side,
      arm ? Vector3(side * .2, .46, 0) : Vector3(side * .095, -.03, 0),
      (l1, l2),
      arm ? segment(.07, .055, l1, .082) : segment(.092, .068, l1, .096),
      arm ? segment(.056, .04, l2, .057) : segment(.068, .05, l2, .072),
      _part((s) {
        if (arm) {
          s.add(icosahedron(.052), _glove);
        } else {
          s
            ..add(box(.105, .09, .26), _boot, at: place(0, -.015, .05))
            ..add(cylinder(.06, .058, .12, 6), _boot, at: place(0, .06, 0));
        }
      }),
      pole: arm
          ? _part(
              (s) => s.add(
                cylinder(.017, .014, 1, 4),
                0xf2f5f6,
                at: place(0, .5, 0),
              ),
            )
          : null,
    );
  }

  void _buildScarf() {
    final colors = <double>[];
    final indices = <int>[];
    for (var i = 0; i < _scarfPoints * 2; i++) {
      colors.addAll(const [0xf0 / 255, 0x56 / 255, 0x1a / 255, 0]);
    }
    for (var i = 0; i < _scarfPoints - 1; i++) {
      final k = i * 2;
      indices.addAll([k, k + 1, k + 2, k + 1, k + 3, k + 2]);
    }
    _scarf = MeshGeometry.fromArrays(
      positions: _scarfPositions,
      normals: Float32List.fromList([
        for (var i = 0; i < _scarfPoints * 2; i++) ...const [0.0, 0.0, 1.0],
      ]),
      colors: Float32List.fromList(colors),
      indices: indices,
      storage: GeometryStorage.updatable,
    );
    root.add(
      Node(mesh: Mesh(_scarf, _material))
        ..frustumCulled = false
        ..raycastable = false
        ..shadowCastingMode = ShadowCastingMode.off,
    );
  }

  Vector3 _plant(int limb, int k, double phase, double side) =>
      _planted[(limb, k)] ??= () {
        final x = (k - phase) * _stride + _stride / 4;
        final z = _terrain.trail(x) + side;
        return Vector3(x, _terrain.groundY(x, z), z);
      }();

  Vector3 _step(int limb, double x, double phase, double side, double lift) {
    final u = x / _stride + phase, k = u.floor(), e = smooth(.5, .95, u - k);
    final from = _plant(limb, k, phase, side);
    final to = _plant(limb, k + 1, phase, side);
    return from + (to - from) * e
      ..y += math.sin(math.pi * e) * lift;
  }

  /// Plie un membre pour que son bout atteigne [target]. Renvoie ce bout.
  Vector3 _solve(
    _Limb limb,
    Vector3 target,
    Quat q,
    Vector3 hip,
    Vector3 bend,
  ) {
    final a = q.rotate(limb.root) + hip, d = target - a;
    final (l1, l2) = limb.lengths;
    final length = clamp(d.length, .12, l1 + l2 - .004);
    d.normalize();
    final end = a + d * length;
    final pole = q.rotate(bend);
    pole
      ..sub(d * pole.dot(d))
      ..normalize();
    final c = (l1 * l1 + length * length - l2 * l2) / (2 * length);
    final joint = a + d * c + pole * math.sqrt(math.max(0, l1 * l1 - c * c));
    limb.upper.localTransform = Quat.fromUp((joint - a).normalized()).at(a);
    limb.lower.localTransform = Quat.fromUp((end - joint).normalized())
        .at(joint);
    return end;
  }

  void update(Pose p) {
    _planted.removeWhere((_, v) => (v.x - p.x).abs() > 12);
    final x = p.x, face = p.face, m = p.sitting, t = p.time;
    final feet = [_step(2, x, .1, .12, .3), _step(3, x, .6, -.12, .3)];
    final tips = [_step(0, x, .62, .42, .16), _step(1, x, .12, -.42, .16)];
    final cycle = (x / _stride + .1) * math.pi * 2;
    heavy = math.pow(math.cos(cycle), 2) * (1 - m);
    final sway = math.sin(cycle) * (1 - m), up = smooth(-.2, 1, face);
    final glance = smooth(.72, .95, math.sin(t * .55)) * (1 - m);
    final w = smooth(0, 1, m);

    final hip = Vector3(
      x,
      math.min(_terrain.pathY(x) + .85, math.min(feet[0].y, feet[1].y) + .98) -
          .1 * heavy +
          .02,
      _terrain.trail(x) + .055 * sway * face,
    );
    final yaw = math.pi / 2 * face;
    var q = Quat.yxz(
      mix(.14, .52, up) + .14 * heavy - .1 * glance + .05 * p.storm,
      yaw + .13 * sway,
      .085 * sway,
    );
    Vector3 tipOf(int i) => tips[face > 0 ? i : 1 - i];
    final hands = [
      for (var i = 0; i < 2; i++)
        () {
          final reach = clamp(
            (tipOf(i).x - hip.x) * (face < 0 ? -1 : 1) * .62,
            -.24,
            .4,
          );
          return q.rotate(
                Vector3((i == 0 ? -1 : 1) * .31, .2 + reach * .42, .2 + reach),
              ) +
              hip;
        }(),
    ];
    var ankles = [for (final f in feet) f + Vector3(0, .07, 0)];
    if (face < 0) ankles = ankles.reversed.toList();

    if (w > 0) {
      // assis sur la pierre, face à la vallée
      final seat = p.seat + Vector3(.02, .44 + math.sin(t * 1.5) * .005, -.04);
      hip.setFrom(hip + (seat - hip) * w);
      q = q.slerp(Quat.yxz(.16, mix(yaw, -.5, w), 0), w);
      final turn = Quat.yxz(0, mix(yaw, -.5, w), 0);
      for (var i = 0; i < 2; i++) {
        final lap = q.rotate(Vector3(i == 0 ? -.13 : .13, .1, .4)) + hip;
        hands[i] += (lap - hands[i]) * w;
        final foot =
            turn.rotate(i == 0 ? Vector3(-.13, 0, .5) : Vector3(.14, 0, .56)) +
                  seat
              ..y = p.seat.y + .08;
        ankles[i] += (foot - ankles[i]) * w;
      }
    }

    _body.localTransform = q.at(hip);
    _head.localTransform = place(
      0,
      .66,
      .02,
      rx: mix(.02 - .8 * glance + .1 * heavy, -.05, w),
      ry: m > .9 ? math.sin(t * .35) * .35 : -.1 * sway,
      rz: -.06 * sway,
    );
    for (final (i, limb) in _limbs.indexed) {
      final pole = limb.pole;
      if (pole != null) {
        final hand = _solve(
          limb,
          hands[i],
          q,
          hip,
          Vector3(limb.side * .7, -.6, -.7),
        );
        limb.end.localTransform = Matrix4.translation(hand);
        final d = tipOf(i) - hand, length = d.length;
        d.normalize();
        pole
          ..visible = w < .5
          ..localTransform = Quat.fromUp(d)
              .at(hand - d * .12, stretchY: length + .12);
      } else {
        final foot = _solve(
          limb,
          ankles[i - 2],
          q,
          hip,
          Vector3(limb.side * .12, .1, 1),
        );
        limb.end.localTransform = Quat.yxz(0, mix(yaw, -.5, w), 0).at(foot);
      }
    }
    _updateScarf(p, q.rotate(Vector3(0, .6, -.05)) + hip, w);
    _updatePrints(x);
  }

  /// L'écharpe dans le vent, venu du sommet.
  void _updateScarf(Pose p, Vector3 neck, double w) {
    final t = p.time;
    gust = p.still ? 0 : .5 + .5 * math.sin(t * .7) * math.sin(t * .31 + 1);
    final blow = mix(mix(.62, 1, gust), .25, w) + p.storm * .2;
    for (var i = 0; i < _scarfPoints; i++) {
      final l = i * .155, a = i / _scarfPoints * .2;
      final wave = p.still ? 0.0 : math.sin(t * (6 + 3 * gust) - i * .85) * a;
      final x = neck.x - l * blow * .95;
      final y = neck.y + .05 - l * (1.05 - blow) * .55 + wave;
      final z =
          neck.z +
          .3 * smooth(0, 2, i.toDouble()) +
          math.cos(t * 4.3 - i * .7) * a * .7;
      _scarfPositions.setAll(i * 6, [x, y + .06, z, x, y - .06, z + .03]);
    }
    _scarf.updatePositions(_scarfPositions);
  }

  void _updatePrints(double x) {
    for (var n = 0; n < 2; n++) {
      final phase = n == 0 ? .1 : .6, k = (x / _stride + phase).floor();
      if (k == _lastStep[n]) continue;
      _lastStep[n] = k;
      final f = _plant(n + 2, k, phase, n == 0 ? .12 : -.12);
      final slope =
          (_terrain.profile(f.x + .15) - _terrain.profile(f.x - .15)) / .3;
      final at = place(f.x, f.y + .015, f.z, rz: math.atan(slope));
      if (_printCount < _maxPrints) {
        _prints.addInstance(at);
      } else {
        _prints.setInstanceTransform(_printCount % _maxPrints, at);
      }
      _printCount++;
    }
  }
}
