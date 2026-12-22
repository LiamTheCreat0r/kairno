import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/scene/daylight.dart';

void main() {
  test('la nuit suit l’heure et la saison', () {
    for (final (month, day) in const [(12, 22), (6, 21), (3, 20)]) {
      expect(nightAt(DateTime(2026, month, day, 13)), 0);
      expect(nightAt(DateTime(2026, month, day, 1)), 1);
    }
    // À 19 h, il fait nuit en décembre et grand jour en juin.
    expect(nightAt(DateTime(2026, 12, 22, 19)), 1);
    expect(nightAt(DateTime(2026, 6, 21, 19)), 0);
    // Le crépuscule est progressif.
    expect(nightAt(DateTime(2026, 12, 22, 17, 15)), inExclusiveRange(0, 1));
  });
}
