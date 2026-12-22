import 'dart:ui' show CheckedState;

import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/day/altitude_text.dart';
import 'package:kairno/day/french.dart';
import 'package:kairno/scene/mountain_view.dart';
import 'package:kairno/ui/kairno_icon.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  final scene = find.byType(MountainView);
  Finder shown(String text) => find.text(text).hitTestable();
  final plus = find.byWidgetPredicate(
    (w) => w is KairnoIcon && w.icon == KairnoIcons.plus,
  );

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(shown(text));
    await tester.pumpAndSettle();
  }

  testWidgets('une journée complète, sans jamais redimensionner la scène', (
    tester,
  ) async {
    await pumpKairno(tester);
    final size = tester.getSize(scene);
    void sameSize() => expect(tester.getSize(scene), size);
    expect(find.text('Mardi 22 décembre'), findsOneWidget);
    expect(shown('Encore 120 m avant la nuit'), findsOneWidget);

    await tap(tester, 'Se lever à 7 h');
    expect(shown('Fait à 9\u00A0h\u00A030'), findsOneWidget);
    sameSize();
    await tap(tester, 'Une heure sans téléphone');
    await tap(tester, 'Marcher 20 minutes');
    for (var i = 0; i < 10; i++) {
      await tester.tap(plus);
      await tester.pumpAndSettle();
    }
    sameSize();
    expect(shown('Quatre sur quatre, 120 m de plus'), findsOneWidget);
    expect(find.text('Bivouac atteint'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Beau temps.');
    await tap(tester, 'Finir la journée');
    expect(shown('La journée est posée'), findsOneWidget);
    expect(shown('Beau temps.'), findsOneWidget);
    sameSize();

    await tap(tester, 'Corriger une habitude');
    await tap(tester, 'Se lever à 7 h');
    expect(shown('Encore 30 m avant la nuit'), findsOneWidget);
    sameSize();
  });

  testWidgets('la tempête, puis repartir', (tester) async {
    await pumpKairno(tester);
    final size = tester.getSize(scene);
    await tap(tester, 'Se lever à 7 h');
    await tap(tester, 'Test : jour suivant');
    expect(shown('La tempête est passée'), findsOneWidget);
    expect(find.textContaining('à 180\u00A0m'), findsOneWidget);
    expect(tester.getSize(scene), size);
    await tap(tester, 'Repartir');
    expect(find.text('Mercredi 23 décembre'), findsOneWidget);
    expect(shown('Encore 120 m avant la nuit'), findsOneWidget);
  });

  testWidgets('un appui long sur + retire un', (tester) async {
    await pumpKairno(tester);
    await tester.tap(plus);
    await tester.tap(plus);
    await tester.pumpAndSettle();
    expect(shown('Encore 8 pages'), findsOneWidget);
    await tester.longPress(plus);
    await tester.pumpAndSettle();
    expect(shown('Encore 9 pages'), findsOneWidget);
  });

  testWidgets('le clavier soulève le panneau, pas la montagne', (tester) async {
    await pumpKairno(tester);
    for (final habit in [
      'Se lever à 7 h',
      'Une heure sans téléphone',
      'Marcher 20 minutes',
      'Lire 10 pages',
    ]) {
      await tap(tester, habit);
    }
    final size = tester.getSize(scene);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
    await tester.pumpAndSettle();
    expect(tester.getSize(scene), size);
    expect(
      tester.getBottomLeft(shown('Finir la journée')).dy,
      lessThan(844 - 300),
    );
    expect(tester.getTopLeft(find.byType(TextField)).dy, greaterThan(0));
  });

  testWidgets('le lecteur d’écran annonce l’état d’une habitude', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpKairno(tester);
    final row = find.semantics.byLabel(RegExp('Se lever à 7 h'));
    expect(row, findsOne);
    expect(
      row.evaluate().single.flagsCollection.isChecked,
      CheckedState.isFalse,
    );
    await tap(tester, 'Se lever à 7 h');
    expect(
      row.evaluate().single.flagsCollection.isChecked,
      CheckedState.isTrue,
    );
    handle.dispose();
  });

  test('formatMeters', () {
    expect(formatMeters(0), '0');
    expect(formatMeters(960), '960');
    expect(formatMeters(1860), '1\u00A0860');
  });

  test('dates et heures en français', () {
    expect(formatDate(DateTime.utc(2027)), 'Vendredi 1er janvier');
    expect(formatTime(DateTime(2026, 1, 1, 6, 5)), '6\u00A0h\u00A005');
    expect(formatTime(DateTime(2026, 1, 1, 21)), '21\u00A0h');
    expect(formatWeekdays({1, 2, 3, 4, 5, 6, 7}), 'Tous les jours');
    expect(formatWeekdays({4, 1}), 'Lundi, jeudi');
  });
}
