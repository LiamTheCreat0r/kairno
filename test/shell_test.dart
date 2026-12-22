import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/day/day_screen.dart';
import 'package:kairno/scene/mountain_view.dart';

import 'support.dart';

void main() {
  final scene = find.byType(MountainView, skipOffstage: false);

  Future<void> open(WidgetTester tester, String tab) async {
    await tester.tap(find.text(tab).last);
    await tester.pump();
  }

  bool running(WidgetTester tester) =>
      TickerMode.valuesOf(tester.element(scene)).enabled;

  testWidgets('la scène survit aux onglets, en pause quand elle est cachée', (
    tester,
  ) async {
    await pumpKairno(tester);
    final state = tester.state(scene);
    final size = tester.getSize(scene);
    expect(running(tester), isTrue);

    for (final (tab, content) in [
      ('Carnet', 'Ton chemin se dessinera ici'),
      ('Sac', 'Tes habitudes'),
    ]) {
      await open(tester, tab);
      expect(find.text(content), findsOneWidget);
      expect(find.byType(DayScreen), findsNothing);
      expect(running(tester), isFalse);
      expect(tester.state(scene), same(state));
    }

    await open(tester, 'Montagne');
    expect(tester.state(scene), same(state));
    expect(tester.getSize(scene), size);
    expect(running(tester), isTrue);
  });

  testWidgets('une habitude cochée le reste après un tour des onglets', (
    tester,
  ) async {
    await pumpKairno(tester);
    await tester.tap(find.text('Lire 10 pages'));
    await tester.pump();
    expect(find.text('1/4').hitTestable(), findsOneWidget);
    await open(tester, 'Sac');
    await open(tester, 'Montagne');
    expect(find.text('1/4').hitTestable(), findsOneWidget);
  });

  testWidgets('le bouton retour ramène à la montagne', (tester) async {
    await pumpKairno(tester);
    await open(tester, 'Carnet');
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(DayScreen), findsOneWidget);
  });

  testWidgets('petit écran et texte doublé : rien ne déborde', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpKairno(tester, size: const Size(320, 568));
    for (final tab in ['Carnet', 'Sac', 'Montagne']) {
      await open(tester, tab);
      expect(tester.takeException(), isNull);
    }
  });
}
