import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Les vraies polices : sans elles, chaque lettre est un carré et les textes
/// n'ont pas la largeur qu'ils auront sur un téléphone.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (family, file) in const [
    ('IBM Plex Sans', 'IBMPlexSans.ttf'),
    ('DotGothic16', 'DotGothic16-Regular.ttf'),
  ]) {
    await (FontLoader(
      family,
    )..addFont(rootBundle.load('assets/fonts/$file'))).load();
  }
  await testMain();
}
