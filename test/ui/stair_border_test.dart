import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/ui/stair_border.dart';

void main() {
  const rect = Rect.fromLTWH(10, 20, 100, 50);

  test('deux marches de 3 px, aux quatre coins', () {
    final path = const StairBorder().getOuterPath(rect);
    expect(path.getBounds(), rect);
    for (final (x, y) in [
      (1, 1), (4, 1), (1, 4), // dans le coin taillé
    ]) {
      expect(path.contains(rect.topLeft + Offset(x + .5, y + .5)), isFalse);
      expect(path.contains(rect.bottomRight - Offset(x + .5, y + .5)), isFalse);
    }
    for (final (x, y) in [(6, 1), (4, 4), (1, 6)]) {
      expect(path.contains(rect.topLeft + Offset(x + .5, y + .5)), isTrue);
      expect(path.contains(rect.bottomRight - Offset(x + .5, y + .5)), isTrue);
    }
  });

  test('le panneau garde ses coins du bas', () {
    final path = const StairBorder.panel().getOuterPath(rect);
    expect(path.contains(rect.topRight + const Offset(-1, 1)), isFalse);
    expect(path.contains(rect.bottomRight - const Offset(1, 1)), isTrue);
    expect(path.contains(rect.bottomLeft + const Offset(1, -1)), isTrue);
  });

  test('une forme minuscule reste dans ses limites', () {
    const tiny = Rect.fromLTWH(0, 0, 6, 6);
    expect(const StairBorder().getOuterPath(tiny).getBounds(), tiny);
  });
}
