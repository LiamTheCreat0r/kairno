import 'package:flutter/widgets.dart';

/// Icônes au trait, à angles vifs, dessinées sur une grille de 24.
enum KairnoIcons {
  mountain([
    [(1.5, 19), (8.5, 6), (12, 12), (15, 8), (22.5, 19), (1.5, 19)],
  ]),
  book([
    [(12, 5.5), (10, 3.5), (3, 3.5), (3, 19), (10, 19), (12, 21)],
    [(12, 5.5), (14, 3.5), (21, 3.5), (21, 19), (14, 19), (12, 21)],
    [(12, 5.5), (12, 21)],
  ]),
  bag([
    [(6, 21), (6, 9.5), (18, 9.5), (18, 21), (6, 21)],
    [(8, 9.5), (8, 6), (16, 6), (16, 9.5)],
    [(10, 6), (10, 2.5), (14, 2.5), (14, 6)],
    [(9, 14.5), (15, 14.5)],
  ]),
  check([
    [(5, 12.5), (10, 17.5), (19.5, 7)],
  ]),
  plus([
    [(12, 4), (12, 20)],
    [(4, 12), (20, 12)],
  ]);

  const KairnoIcons(this.strokes);

  final List<List<(double, double)>> strokes;
}

/// Décorative : le libellé voisin porte le sens pour le lecteur d'écran.
class KairnoIcon extends StatelessWidget {
  const KairnoIcon(this.icon, {super.key, required this.color, this.size = 24});

  final KairnoIcons icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _IconPainter(icon, color));
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon, this.color);

  final KairnoIcons icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * unit;
    for (final stroke in icon.strokes) {
      final closed = stroke.first == stroke.last;
      canvas.drawPath(
        Path()..addPolygon([
          for (final (x, y) in closed ? stroke.skip(1) : stroke)
            Offset(x, y) * unit,
        ], closed),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon || old.color != color;
}
