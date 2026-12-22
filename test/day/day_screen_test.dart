import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/day/altitude_text.dart';
import 'package:kairno/day/day_controller.dart';
import 'package:kairno/day/day_screen.dart';
import 'package:kairno/day/day_state.dart';
import 'package:kairno/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const sceneKey = Key('scène');

  Future<DayController> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final day = DayController([
      'Lire',
      'Marcher',
      'Dormir',
    ], DayState(done: [false, false, false], day: 1, base: 1860, seed: 1));
    await tester.pumpWidget(
      MaterialApp(
        theme: mountainTheme,
        home: DayScreen(
          day: day,
          scene: const SizedBox(key: sceneKey),
        ),
      ),
    );
    return day;
  }

  testWidgets('cocher tout, arriver, puis enchaîner', (tester) async {
    final day = await pump(tester);
    final size = tester.getSize(find.byKey(sceneKey));
    expect(
      find.text('Encore 90 m avant la nuit').hitTestable(),
      findsOneWidget,
    );

    for (final habit in day.habits) {
      await tester.tap(find.text(habit));
    }
    await tester.pumpAndSettle();
    expect(find.text('Cap sur le bivouac'), findsOneWidget);
    expect(find.text('Commencer le jour suivant'), findsNothing);
    expect(tester.getSize(find.byKey(sceneKey)), size);

    day.campReached();
    await tester.pump();
    expect(tester.getSize(find.byKey(sceneKey)), size);
    await tester.tap(find.text('Commencer le jour suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Jour 2'), findsOneWidget);
  });

  testWidgets('la tempête ne redimensionne pas la scène', (tester) async {
    await pump(tester);
    final size = tester.getSize(find.byKey(sceneKey));
    await tester.tap(find.text('Jour raté'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Le temps a tourné'), findsOneWidget);
    expect(tester.getSize(find.byKey(sceneKey)), size);
    await tester.tap(find.text('Repartir demain'));
    await tester.pumpAndSettle();
    expect(find.text('Jour 2'), findsOneWidget);
  });

  test('formatMeters', () {
    expect(formatMeters(0), '0');
    expect(formatMeters(960), '960');
    expect(formatMeters(1860), '1\u00A0860');
  });
}
