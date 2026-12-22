import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/data/database.dart';
import 'package:kairno/day/day_controller.dart';
import 'package:kairno/main.dart';

/// Lance l'appli entière sur une base vide, un mardi à 9 h 30. Dans les tests,
/// la scène 3D ne charge pas : le bivouac est donc atteint aussitôt.
Future<void> pumpKairno(
  WidgetTester tester, {
  Size size = const Size(390, 844),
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
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 22, 9, 30)),
      ],
      child: const KairnoApp(),
    ),
  );
  await tester.pumpAndSettle();
}
