import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/alerts/alerts.dart';
import 'package:kairno/data/database.dart';
import 'package:kairno/day/day_controller.dart';
import 'package:kairno/main.dart';
import 'package:kairno/update/updater.dart';

/// Retient ce que le téléphone aurait à montrer.
class FakeAlerts extends Alerts {
  final planned = <int, Alert>{};
  final rung = <Alert>[];
  int asked = 0;

  @override
  Future<bool> ask() async {
    asked++;
    return allowed.value;
  }

  @override
  Future<void> clear() async => planned.clear();

  @override
  Future<void> schedule(Alert alert) async => planned[alert.id] = alert;

  @override
  Future<void> cancel(Alert alert, {required bool rung}) async {
    planned.remove(alert.id);
    if (rung) this.rung.add(alert);
  }
}

/// Lance l'appli entière sur une base vide, un mardi à 9 h 30. Dans les tests,
/// la scène 3D ne charge pas : le bivouac est donc atteint aussitôt.
Future<void> pumpKairno(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  FakeAlerts? alerts,
  Updater? updater,
  DateTime Function()? now,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWith((ref) {
          final db = KairnoDatabase(NativeDatabase.memory());
          ref.onDispose(db.close);
          return db;
        }),
        clockProvider.overrideWithValue(
          now ?? () => DateTime(2026, 12, 22, 9, 30),
        ),
        alertsProvider.overrideWithValue(alerts ?? FakeAlerts()),
        updaterProvider.overrideWithValue(updater),
      ],
      child: const KairnoApp(),
    ),
  );
  await tester.pumpAndSettle();
}
