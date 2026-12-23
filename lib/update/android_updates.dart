import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'apk_file.dart';
import 'release.dart';
import 'updater.dart';

/// GitHub pour les fichiers, Android pour l'installation (`UpdateChannel.kt`).
class AndroidUpdates implements Updates {
  AndroidUpdates._(this.abi);

  /// Null si aucun APK n'est fait pour ce téléphone.
  static AndroidUpdates? forThisPhone() {
    final abi = switch (Abi.current()) {
      Abi.androidArm64 => 'arm64-v8a',
      Abi.androidArm => 'armeabi-v7a',
      Abi.androidX64 => 'x86_64',
      _ => null,
    };
    return abi == null ? null : AndroidUpdates._(abi);
  }

  static const _channel = MethodChannel('kairno/update');
  static const _timeout = Duration(seconds: 20);

  @override
  final String abi;

  /// Dans le cache : Android peut tout y effacer sans rien casser.
  late final Future<Directory> _folder = () async {
    final cache = await getTemporaryDirectory();
    return Directory('${cache.path}/update').create(recursive: true);
  }();

  Future<File> get _answer async => File('${(await _folder).path}/latest.json');

  Future<File> _apk(Release release) async =>
      File('${(await _folder).path}/kairno-${release.build}.apk');

  @override
  Future<(String, DateTime)?> remembered() async {
    final file = await _answer;
    if (!file.existsSync()) return null;
    return (await file.readAsString(), file.lastModifiedSync());
  }

  @override
  Future<String> fetch() async {
    final body = await _get(
      latestReleaseUrl,
      (bytes) => utf8.decodeStream(bytes),
    );
    await (await _answer).writeAsString(body, flush: true);
    return body;
  }

  @override
  Future<void> clean({Release? keep}) async {
    final kept = keep == null ? null : (await _apk(keep)).path;
    await for (final file in (await _folder).list()) {
      final old =
          file.path.endsWith('.part') ||
          file.path.endsWith('.apk') && file.path != kept;
      if (old) await file.delete();
    }
  }

  @override
  Future<bool> canInstall() async =>
      await _channel.invokeMethod<bool>('canInstall') ?? false;

  @override
  Future<void> openSettings() => _channel.invokeMethod('openSettings');

  @override
  Future<void> download(
    Release release, {
    required void Function(double progress) onProgress,
  }) async {
    final file = await _apk(release);
    // Déjà là, si on avait renoncé à la dernière étape.
    if (await isApk(file, release)) return;
    await _get(
      release.apk,
      (bytes) => saveApk(bytes, file, release, onProgress: onProgress),
    );
  }

  @override
  Future<bool> install(Release release) async =>
      await _channel.invokeMethod<bool>(
        'install',
        (await _apk(release)).path,
      ) ??
      false;

  /// Rien d'autre que l'adresse : ni compte, ni identifiant.
  Future<T> _get<T>(
    Uri url,
    Future<T> Function(Stream<List<int>> bytes) read,
  ) async {
    final client = HttpClient()
      ..userAgent = 'Kairno'
      ..connectionTimeout = _timeout;
    try {
      final request = await client.getUrl(url);
      final response = await request.close().timeout(_timeout);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('${response.statusCode}', uri: url);
      }
      return await read(response.timeout(_timeout));
    } finally {
      client.close(force: true);
    }
  }
}
