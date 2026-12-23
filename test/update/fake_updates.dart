import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:kairno/update/release.dart';
import 'package:kairno/update/updater.dart';

final apkBytes = List.generate(1000, (i) => i % 251);
final apkDigest = '${sha256.convert(apkBytes)}';

/// Une réponse de GitHub, réduite à ce qui sert.
String answer({
  required int build,
  String? digest = '',
  String host = 'github.com',
  String repository = 'LiamTheCreat0r/kairno',
}) => jsonEncode({
  'tag_name': 'build-$build',
  'assets': [
    for (final abi in ['armeabi-v7a', 'arm64-v8a', 'x86_64'])
      {
        'name': 'kairno-$abi.apk',
        'size': apkBytes.length,
        'digest': digest == '' ? 'sha256:$apkDigest' : digest,
        'browser_download_url':
            'https://$host/$repository/releases/download/build-$build/'
            'kairno-$abi.apk',
      },
  ],
});

/// Un téléphone et un GitHub de papier.
class FakeUpdates implements Updates {
  FakeUpdates({this.latest, required this.now});

  /// Null : pas de réseau.
  String? latest;
  DateTime Function() now;
  (String, DateTime)? memory;
  int fetched = 0;

  bool allowed = true;
  int settingsOpened = 0;
  Object? downloadError;

  /// Laisse le téléchargement en suspens.
  Completer<void>? downloading;
  void Function(double progress)? onProgress;
  var installs = <Completer<bool>>[];
  Release? kept;

  @override
  String get abi => 'arm64-v8a';

  @override
  Future<(String, DateTime)?> remembered() async => memory;

  @override
  Future<String> fetch() async {
    fetched++;
    final body = latest;
    if (body == null) throw const SocketException('hors ligne');
    memory = (body, now());
    return body;
  }

  @override
  Future<void> clean({Release? keep}) async => kept = keep;

  @override
  Future<bool> canInstall() async => allowed;

  @override
  Future<void> openSettings() async => settingsOpened++;

  @override
  Future<void> download(
    Release release, {
    required void Function(double progress) onProgress,
  }) async {
    this.onProgress = onProgress;
    if (downloadError case final error?) throw error;
    await downloading?.future;
  }

  @override
  Future<bool> install(Release release) {
    final install = Completer<bool>();
    installs.add(install);
    return install.future;
  }
}
