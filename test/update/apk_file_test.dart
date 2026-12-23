import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kairno/update/apk_file.dart';
import 'package:kairno/update/release.dart';

import 'fake_updates.dart';

void main() {
  late Directory folder;
  late File file;
  final release = readRelease(answer(build: 2), abi: 'arm64-v8a')!;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('kairno_update');
    file = File('${folder.path}/kairno-2.apk');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<List<double>> save(List<List<int>> chunks) async {
    final progress = <double>[];
    await saveApk(
      Stream.fromIterable(chunks),
      file,
      release,
      onProgress: progress.add,
    );
    return progress;
  }

  test('garde un fichier complet', () async {
    expect(await save([apkBytes.sublist(0, 250), apkBytes.sublist(250)]), [
      0.25,
      1,
    ]);
    expect(file.readAsBytesSync(), apkBytes);
    expect(await isApk(file, release), isTrue);
  });

  test('refuse et efface tout le reste', () async {
    final wrong = [...apkBytes]..[500] ^= 1;
    for (final bytes in [
      wrong,
      apkBytes.sublist(1),
      [...apkBytes, 0],
    ]) {
      await expectLater(save([bytes]), throwsA(isA<BadApk>()));
      expect(folder.listSync(), isEmpty);
    }
  });

  test('coupure en plein téléchargement', () async {
    Stream<List<int>> cut() async* {
      yield apkBytes.sublist(0, 100);
      throw const SocketException('coupé');
    }

    await expectLater(
      saveApk(cut(), file, release, onProgress: (_) {}),
      throwsA(isA<SocketException>()),
    );
    expect(folder.listSync(), isEmpty);
  });
}
