import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/update/release.dart';

import 'fake_updates.dart';

void main() {
  Release? read(String body) => readRelease(body, abi: 'arm64-v8a');

  test('choisit l’APK de ce téléphone', () {
    final release = read(answer(build: 12))!;
    expect(release.build, 12);
    expect(release.apk.pathSegments.last, 'kairno-arm64-v8a.apk');
    expect(release.size, apkBytes.length);
    expect(release.sha256, apkDigest);
  });

  test('rien pour cette architecture', () {
    expect(readRelease(answer(build: 12), abi: 'x86'), isNull);
  });

  test('réponse illisible', () {
    for (final body in ['', '<html>', '[]', '{}', '{"tag_name": 3}']) {
      expect(read(body), isNull, reason: body);
    }
    expect(read(answer(build: 12).replaceFirst('build-12', 'v12')), isNull);
  });

  test('sans empreinte, ou depuis un autre dépôt', () {
    expect(read(answer(build: 12, digest: null)), isNull);
    expect(read(answer(build: 12, digest: 'md5:abc')), isNull);
    expect(read(answer(build: 12, host: 'example.com')), isNull);
    expect(read(answer(build: 12, repository: 'un/autre')), isNull);
  });

  test('ignore ce qu’il ne connaît pas', () {
    final json = jsonDecode(answer(build: 12)) as Map<String, dynamic>;
    (json['assets'] as List).insert(0, {'name': 'notes.txt'});
    json['author'] = {'login': 'x'};
    expect(read(jsonEncode(json))?.build, 12);
  });
}
