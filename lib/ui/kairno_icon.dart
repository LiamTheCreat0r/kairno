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
  person([
    [
      (10, 3), (14, 3), (16.5, 5.5), (16.5, 8.5), (14, 11), //
      (10, 11), (7.5, 8.5), (7.5, 5.5), (10, 3),
    ],
    [(3, 21.5), (3, 18.5), (6.5, 15), (17.5, 15), (21, 18.5), (21, 21.5)],
  ]),
  list([
    [(2, 5), (4, 7), (8, 3)],
    [(2, 12), (4, 14), (8, 10)],
    [(2, 19), (4, 21), (8, 17)],
    [(11, 5.5), (22, 5.5)],
    [(11, 12.5), (22, 12.5)],
    [(11, 19.5), (22, 19.5)],
  ]),
  tent([
    [(12, 4), (22, 20), (2, 20), (12, 4)],
    [(12, 12), (16.5, 20)],
    [(12, 12), (7.5, 20)],
  ]),
  cairn([
    [(4, 19), (20, 19)],
    [(6.5, 14), (17.5, 14)],
    [(9, 9), (15, 9)],
  ]),
  check([
    [(5, 12.5), (10, 17.5), (19.5, 7)],
  ]),
  plus([
    [(12, 4), (12, 20)],
    [(4, 12), (20, 12)],
  ]),
  minus([
    [(4, 12), (20, 12)],
  ]),
  play([
    [(7, 4), (19, 12), (7, 20), (7, 4)],
  ]),
  pause([
    [(8, 4), (8, 20)],
    [(16, 4), (16, 20)],
  ]),
  back([
    [(15, 4), (7, 12), (15, 20)],
  ]),
  next([
    [(9, 4), (17, 12), (9, 20)],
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
