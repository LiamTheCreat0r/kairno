import 'package:flutter/widgets.dart';

/// Coins en escalier au lieu d'arrondis : la signature de Kairno, qui rappelle
/// le tramage. S'utilise partout où Flutter attend une forme : boutons,
/// `ShapeDecoration`, `ClipPath.shape`…
class StairBorder extends OutlinedBorder {
  const StairBorder({
    super.side,
    this.step = 3,
    this.steps = 2,
    this.bottom = true,
  });

  /// Cases à cocher et petits carrés.
  const StairBorder.small({super.side}) : step = 2, steps = 2, bottom = true;

  /// Panneau posé en bas de l'écran : seuls les coins du haut sont taillés.
  const StairBorder.panel({super.side}) : step = 4, steps = 3, bottom = false;

  /// Taille d'une marche, en pixels logiques.
  final double step;

  /// Nombre de marches par coin.
  final int steps;

  /// Taille aussi les coins du bas.
  final bool bottom;

  /// Largeur et hauteur d'un coin.
  double get corner => step * steps;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    // Un coin ne dépasse jamais la moitié de la forme.
    final s = [
      step,
      rect.shortestSide / 2 / steps,
    ].reduce((a, b) => a < b ? a : b);
    // Le coin haut gauche, de bas en haut ; les autres sont ses reflets.
    final stairs = [
      for (var i = 0; i < steps; i++) ...[
        Offset(i * s, (steps - i) * s),
        Offset((i + 1) * s, (steps - i) * s),
      ],
      Offset(steps * s, 0),
    ];
    final below = bottom ? stairs : const [Offset.zero];
    return Path()..addPolygon([
      for (final p in stairs) Offset(rect.left + p.dx, rect.top + p.dy),
      for (final p in stairs.reversed)
        Offset(rect.right - p.dx, rect.top + p.dy),
      for (final p in below) Offset(rect.right - p.dx, rect.bottom - p.dy),
      for (final p in below.reversed)
        Offset(rect.left + p.dx, rect.bottom - p.dy),
    ], true);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        getOuterPath(rect),
        getInnerPath(rect),
      ),
      Paint()..color = side.color,
    );
  }

  @override
  StairBorder copyWith({BorderSide? side}) => StairBorder(
    side: side ?? this.side,
    step: step,
    steps: steps,
    bottom: bottom,
  );

  @override
  StairBorder scale(double t) => StairBorder(
    side: side.scale(t),
    step: step * t,
    steps: steps,
    bottom: bottom,
  );

  @override
  bool operator ==(Object other) =>
      other is StairBorder &&
      other.side == side &&
      other.step == step &&
      other.steps == steps &&
      other.bottom == bottom;

  @override
  int get hashCode => Object.hash(side, step, steps, bottom);
}
