import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/ui/kairno_icon.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  Finder icon(KairnoIcons icon) =>
      find.byWidgetPredicate((w) => w is KairnoIcon && w.icon == icon);
  Finder box(String habit) => find.bySemanticsLabel(habit);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('une journée complète, avec un mot', (tester) async {
    await pumpKairno(tester);
    expect(find.text('Mardi 22 décembre'), findsOneWidget);
    expect(find.text('0 sur 4'), findsOneWidget);

    await tap(tester, box('Se lever à 7 h'));
    expect(find.text('1 sur 4'), findsOneWidget);
    expect(find.text('210 m'), findsOneWidget);
    expect(find.text('Fait à 9\u00A0h\u00A030'), findsOneWidget);
    await tap(tester, box('Une heure sans téléphone'));
    await tap(tester, box('Marcher 20 minutes'));
    for (var i = 0; i < 10; i++) {
      await tap(tester, box('Ajouter un : Lire 10 pages'));
    }
    expect(find.text('4 sur 4'), findsOneWidget);
    expect(find.text('Bivouac atteint, 120 m de plus'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Beau temps.');
    await tap(tester, find.text('Test : jour suivant'));
    expect(find.text('Mercredi 23 décembre'), findsOneWidget);
    expect(find.text('0 sur 4'), findsOneWidget);
    expect(find.text('300 m'), findsOneWidget);

    await tap(tester, find.text('Carnet'));
    expect(find.text('Depuis le 22 décembre'), findsOneWidget);
    expect(find.text('Beau temps.'), findsOneWidget);
  });

  testWidgets('compter et corriger dans la feuille', (tester) async {
    await pumpKairno(tester);
    await tap(tester, find.text('Lire 10 pages'));
    await tap(tester, icon(KairnoIcons.plus).last);
    await tap(tester, icon(KairnoIcons.plus).last);
    expect(find.text('2 sur 10 pages'), findsOneWidget);
    await tap(tester, icon(KairnoIcons.minus));
    expect(find.text('1 sur 10 pages'), findsOneWidget);
  });

  testWidgets('ajouter une habitude avec juste un nom', (tester) async {
    await pumpKairno(tester);
    await tap(tester, find.text('Ajouter une tâche'));
    await tap(tester, find.text('Régulièrement'));
    final save = find.widgetWithText(FilledButton, 'Ajouter');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Étirements');
    await tester.pumpAndSettle();
    await tap(tester, save);
    expect(find.text('Étirements'), findsOneWidget);
    expect(find.text('0 sur 5'), findsOneWidget);

    await tap(tester, find.text('Ajouter une tâche'));
    expect(find.textContaining('c’est le maximum'), findsNothing);
    await tap(tester, find.text('Régulièrement'));
    expect(find.textContaining('c’est le maximum'), findsOneWidget);
  });

  testWidgets('prévoir une tâche, la reporter, la retrouver', (tester) async {
    await pumpKairno(tester);
    await tap(tester, find.bySemanticsLabel('Mercredi 23 décembre'));
    expect(find.text('Demain, 23 décembre'), findsOneWidget);
    expect(find.text('4 prévues'), findsOneWidget);
    await tap(tester, find.text('Ajouter une tâche'));
    await tester.enterText(find.byType(TextField), 'Appeler le dentiste');
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(FilledButton, 'Ajouter'));
    expect(find.text('5 prévues'), findsOneWidget);
    expect(find.text('Appeler le dentiste'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Mercredi 23 décembre, une tâche'),
      findsOneWidget,
    );

    await tap(tester, find.text('Appeler le dentiste'));
    await tap(tester, find.text('Reporter d’un jour'));
    expect(find.text('4 prévues'), findsOneWidget);
    await tap(tester, find.text('Annuler'));
    expect(find.text('5 prévues'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel('Mardi 22 décembre'));
    expect(find.text('Appeler le dentiste'), findsNothing);
    await tap(tester, find.text('Test : jour suivant'));
    expect(find.text('Juste aujourd’hui'), findsOneWidget);
    await tap(tester, box('Appeler le dentiste'));
    expect(find.text('1 sur 5'), findsOneWidget);
  });

  testWidgets('modifier les jours, puis retirer et annuler', (tester) async {
    await pumpKairno(tester);
    await tap(tester, find.text('Se lever à 7 h'));
    await tap(tester, find.text('Modifier'));
    await tap(tester, find.bySemanticsLabel('Mardi'));
    await tap(tester, find.text('Enregistrer'));
    expect(find.text('Pas prévues aujourd’hui'), findsOneWidget);
    expect(find.text('0 sur 3'), findsOneWidget);

    await tap(tester, find.text('Lire 10 pages'));
    await tap(tester, find.text('Retirer de ma liste'));
    expect(find.text('Lire 10 pages'), findsNothing);
    await tap(tester, find.text('Annuler'));
    expect(find.text('Lire 10 pages'), findsOneWidget);
  });

  testWidgets('jour de repos, puis marcher quand même', (tester) async {
    await pumpKairno(tester);
    await tap(tester, find.text('Jour de repos cette semaine'));
    expect(find.text('Repos'), findsOneWidget);
    await tap(tester, box('Se lever à 7 h'));
    expect(find.text('180 m'), findsOneWidget);
    await tap(tester, find.text('Marcher quand même'));
    expect(find.text('0 sur 4'), findsOneWidget);
  });
}
