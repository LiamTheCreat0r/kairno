import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/update/updater.dart';

import '../support.dart';
import 'fake_updates.dart';

void main() {
  var now = DateTime(2026, 12, 23, 20);
  late FakeUpdates phone;
  late Updater updater;

  setUp(() {
    now = DateTime(2026, 12, 23, 20);
    phone = FakeUpdates(latest: answer(build: 12), now: () => now);
    updater = Updater(phone, build: 11, now: () => now);
  });
  tearDown(() => updater.dispose());

  Future<void> settle() => pumpEventQueue();

  Future<void> comeBack() async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(state);
    }
    await settle();
  }

  test('propose seulement une version plus récente', () async {
    for (final (build, step) in [
      (12, UpdateStep.ready),
      (11, UpdateStep.none),
      (10, UpdateStep.none),
    ]) {
      phone
        ..latest = answer(build: build)
        ..memory = null;
      await updater.check();
      expect(updater.step, step, reason: '$build');
      expect(phone.kept?.build, step == UpdateStep.ready ? build : null);
    }
  });

  test('se tait hors ligne ou sans comprendre la réponse', () async {
    phone.latest = null;
    await updater.check();
    expect(updater.step, UpdateStep.none);
    phone.latest = 'illisible';
    await updater.check();
    expect(updater.step, UpdateStep.none);
  });

  test('demande au plus une fois toutes les six heures', () async {
    await updater.check();
    now = now.add(const Duration(hours: 5));
    await comeBack();
    expect(phone.fetched, 1);
    expect(updater.step, UpdateStep.ready);
    now = now.add(const Duration(hours: 1));
    await comeBack();
    expect(phone.fetched, 2);
  });

  test('après un échec du réseau, réessaie dès le retour', () async {
    phone.latest = null;
    await updater.check();
    phone.latest = answer(build: 12);
    await comeBack();
    expect(updater.step, UpdateStep.ready);
  });

  test('télécharge, puis laisse Android confirmer', () async {
    phone.downloading = Completer();
    await updater.check();
    unawaited(updater.start());
    await settle();
    expect(updater.step, UpdateStep.downloading);
    phone.onProgress!(0.42);
    expect(updater.progress, 0.42);
    phone.downloading!.complete();
    await settle();
    expect(updater.step, UpdateStep.confirming);

    phone.installs.single.complete(false);
    await settle();
    expect(updater.step, UpdateStep.ready);
  });

  test('un échec se réessaie', () async {
    phone.downloadError = const SocketException('coupé');
    await updater.check();
    await updater.start();
    expect(updater.step, UpdateStep.downloadFailed);

    phone.downloadError = null;
    unawaited(updater.start());
    await settle();
    phone.installs.single.completeError(StateError('refusé'));
    await settle();
    expect(updater.step, UpdateStep.installFailed);
    unawaited(updater.start());
    await settle();
    expect(updater.step, UpdateStep.confirming);
  });

  test('redemander oublie la demande d’avant', () async {
    await updater.check();
    unawaited(updater.start());
    await settle();
    unawaited(updater.start());
    await settle();
    phone.installs.first.complete(false);
    await settle();
    expect(updater.step, UpdateStep.confirming);
  });

  test('sans l’accord d’Android, attend le retour des réglages', () async {
    phone.allowed = false;
    await updater.check();
    await updater.start();
    expect(updater.step, UpdateStep.needsPermission);
    await updater.openSettings();
    expect(phone.settingsOpened, 1);

    await comeBack();
    expect(updater.step, UpdateStep.needsPermission);
    phone.allowed = true;
    await comeBack();
    expect(updater.step, UpdateStep.confirming);
  });

  test('sans numéro de build, rien', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(updaterProvider), isNull);
  });

  testWidgets('la ligne de l’accueil', (tester) async {
    final semantics = tester.ensureSemantics();
    phone.downloading = Completer();
    await updater.check();
    await pumpKairno(tester, updater: updater);
    expect(find.text('Une nouvelle version est prête'), findsOneWidget);

    await tester.tap(find.text('Mettre à jour'));
    await tester.pump();
    await tester.pump();
    phone.onProgress!(0.5);
    await tester.pump();
    expect(find.text('50\u00A0%'), findsOneWidget);

    // Seulement sur la liste du jour.
    await tester.tap(find.bySemanticsLabel('Jeudi 24 décembre'));
    await tester.pumpAndSettle();
    expect(find.text('50\u00A0%'), findsNothing);
    semantics.dispose();
  });

  testWidgets('la ligne tient en grands caractères', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    phone.allowed = false;
    await updater.check();
    await updater.start();
    await pumpKairno(tester, updater: updater, size: const Size(320, 640));
    expect(find.text('Ouvrir le réglage'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
