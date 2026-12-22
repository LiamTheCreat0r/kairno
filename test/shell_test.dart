import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/day/day_screen.dart';
import 'package:kairno/main.dart';
import 'package:kairno/scene/mountain_view.dart';

void main() {
  final scene = find.byType(MountainView, skipOffstage: false);

  Future<void> pump(WidgetTester tester, {Size size = const Size(390, 844)}) {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(const ProviderScope(child: KairnoApp()));
  }

  Future<void> open(WidgetTester tester, String tab) async {
    await tester.tap(find.text(tab).last);
    await tester.pump();
  }

  bool running(WidgetTester tester) =>
      TickerMode.valuesOf(tester.element(scene)).enabled;

  testWidgets('la scène survit aux onglets, en pause quand elle est cachée', (
    tester,
  ) async {
    await pump(tester);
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
    await pump(tester);
    await tester.tap(find.text('Lire 10 pages'));
    await tester.pump();
    expect(find.text('1/4'), findsOneWidget);
    await open(tester, 'Sac');
    await open(tester, 'Montagne');
    expect(find.text('1/4'), findsOneWidget);
  });

  testWidgets('le bouton retour ramène à la montagne', (tester) async {
    await pump(tester);
    await open(tester, 'Carnet');
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(DayScreen), findsOneWidget);
  });

  testWidgets('petit écran et texte doublé : rien ne déborde', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester, size: const Size(320, 568));
    for (final tab in ['Carnet', 'Sac', 'Montagne']) {
      await open(tester, tab);
      expect(tester.takeException(), isNull);
    }
  });
}
