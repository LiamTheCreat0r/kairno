import 'dart:io';

import 'package:crypto/crypto.dart';

import 'release.dart';

/// Le fichier reçu n'est pas celui que GitHub annonce.
class BadApk implements Exception {
  const BadApk();
}

/// Écrit l'APK dans [file], seulement si sa taille et son empreinte sont celles
/// annoncées. Avant cela, rien ne porte son nom.
Future<void> saveApk(
  Stream<List<int>> bytes,
  File file,
  Release release, {
  required void Function(double progress) onProgress,
}) async {
  final part = File('${file.path}.part');
  try {
    final out = await part.open(mode: FileMode.write);
    try {
      var received = 0;
      await for (final chunk in bytes) {
        received += chunk.length;
        if (received > release.size) throw const BadApk();
        await out.writeFrom(chunk);
        onProgress(received / release.size);
      }
    } finally {
      await out.close();
    }
    if (!await isApk(part, release)) throw const BadApk();
    await part.rename(file.path);
  } catch (_) {
    if (part.existsSync()) part.deleteSync();
    rethrow;
  }
}

/// Vrai si [file] est bien l'APK de [release], en entier.
Future<bool> isApk(File file, Release release) async =>
    file.existsSync() &&
    file.lengthSync() == release.size &&
    '${await sha256.bind(file.openRead()).first}' == release.sha256;
