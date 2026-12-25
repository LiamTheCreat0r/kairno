import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/profile/profile_screen.dart';
import 'package:material_ui/material_ui.dart' show TextField;

import '../support.dart';

class _SettingsAlerts extends FakeAlerts {
  int opened = 0;

  @override
  Future<void> openSettings() async => opened++;
}

void main() {
  Future<void> open(WidgetTester tester, String tab) async {
    await tester.tap(find.text(tab).last);
    await tester.pumpAndSettle();
  }

  testWidgets('Profil est l’onglet le plus à droite', (tester) async {
    await pumpKairno(tester);
    final profile = tester.getCenter(find.text('Profil')).dx;
    for (final tab in ['Aujourd’hui', 'Montagne', 'Carnet']) {
      expect(tester.getCenter(find.text(tab)).dx, lessThan(profile));
    }
    await open(tester, 'Profil');
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('En chemin depuis le 22 décembre'), findsOneWidget);
  });

  testWidgets('le prénom remplace le titre, les totaux suivent la liste', (
    tester,
  ) async {
    await pumpKairno(tester);
    await tester.tap(find.bySemanticsLabel('Se lever à 7 h'));
    await open(tester, 'Profil');
    expect(find.text('210 m'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2)); // un jour, une tâche

    await tester.enterText(find.byType(TextField), 'Camille');
    await tester.pumpAndSettle();
    expect(find.text('Camille'), findsNWidgets(2)); // le titre et le champ
    expect(find.text('C'), findsOneWidget);

    // Le clavier se ferme en changeant d'onglet.
    expect(tester.testTextInput.isVisible, isTrue);
    await open(tester, 'Carnet');
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('notifications coupées : demande, puis ouvre les réglages', (
    tester,
  ) async {
    final alerts = _SettingsAlerts()..allowed.value = false;
    await pumpKairno(tester, alerts: alerts);
    await open(tester, 'Profil');
    await tester.tap(find.text('coupées'));
    await tester.pumpAndSettle();
    expect(alerts.asked, 1);
    expect(alerts.opened, 1);

    alerts.allowed.value = true;
    await tester.pumpAndSettle();
    await tester.tap(find.text('autorisées'));
    await tester.pumpAndSettle();
    expect(alerts.asked, 1);
    expect(alerts.opened, 2);
  });
}
