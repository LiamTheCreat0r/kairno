import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/carnet/carnet_screen.dart';
import 'package:kairno/scene/mountain_view.dart';
import 'package:kairno/today/today_screen.dart';

import 'support.dart';

void main() {
  final scene = find.byType(MountainView, skipOffstage: false);

  Future<void> open(WidgetTester tester, String tab) async {
    await tester.tap(find.text(tab).last);
    await tester.pumpAndSettle();
  }

  /// Fait défiler jusqu'à [target], puis le touche.
  Future<void> reach(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  bool running(WidgetTester tester) =>
      TickerMode.valuesOf(tester.element(scene)).enabled;

  testWidgets('la liste s’ouvre d’abord, sans charger la 3D', (tester) async {
    await pumpKairno(tester);
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(scene, findsNothing);
  });

  testWidgets('la scène survit aux onglets, en pause quand elle est cachée', (
    tester,
  ) async {
    await pumpKairno(tester);
    await tester.tap(find.bySemanticsLabel(RegExp('Voir la montagne')));
    await tester.pumpAndSettle();
    final state = tester.state(scene);
    final size = tester.getSize(scene);
    expect(running(tester), isTrue);

    for (final (tab, screen) in [
      ('Carnet', CarnetScreen),
      ('Aujourd’hui', TodayScreen),
    ]) {
      await open(tester, tab);
      expect(find.byType(screen), findsOneWidget);
      expect(running(tester), isFalse);
      expect(tester.state(scene), same(state));
    }

    // Cocher dans la liste se voit sur la montagne.
    await tester.tap(find.bySemanticsLabel('Se lever à 7 h'));
    await open(tester, 'Montagne');
    expect(find.text('Encore 90 m avant le bivouac'), findsOneWidget);
    expect(tester.state(scene), same(state));
    expect(tester.getSize(scene), size);
    expect(running(tester), isTrue);
  });

  testWidgets('le bouton retour ramène à la liste', (tester) async {
    await pumpKairno(tester);
    await open(tester, 'Carnet');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(TodayScreen), findsOneWidget);
  });

  testWidgets('petit écran et texte doublé : rien ne déborde', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final alerts = FakeAlerts();
    await pumpKairno(tester, size: const Size(320, 568), alerts: alerts);
    for (final tab in ['Profil', 'Carnet', 'Montagne', 'Aujourd’hui']) {
      await open(tester, tab);
      expect(tester.takeException(), isNull);
    }
    // Le minuteur, avec ses boutons et son message le plus long.
    alerts.allowed.value = false;
    final walk = find.bySemanticsLabel('Lancer : Marcher 20 minutes');
    await reach(tester, walk);
    expect(find.text('20:00'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await open(tester, 'Aujourd’hui');
    final add = find.text('Ajouter une tâche');
    await reach(tester, add);
    for (final choice in ['Régulièrement', 'Minuter', 'Compter']) {
      await reach(tester, find.text(choice));
    }
    expect(tester.takeException(), isNull);
  });
}
