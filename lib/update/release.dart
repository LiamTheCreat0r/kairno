import 'dart:convert';

/// Une version publiée sur GitHub, avec l'APK fait pour ce téléphone.
typedef Release = ({int build, Uri apk, int size, String sha256});

const _repository = 'LiamTheCreat0r/kairno';

final latestReleaseUrl = Uri.https(
  'api.github.com',
  '/repos/$_repository/releases/latest',
);

/// Lit la réponse de GitHub. Null si elle est illisible, ou si rien n'y est fait
/// pour cette architecture : dans le doute, on ne propose rien.
Release? readRelease(String body, {required String abi}) {
  try {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final tag = RegExp(r'^build-(\d+)$').firstMatch(json['tag_name'] as String);
    if (tag == null) return null;
    for (final asset in json['assets'] as List) {
      if (asset
          case {
            'name': final String name,
            'size': final int size,
            'digest': final String digest,
            'browser_download_url': final String url,
          }
          when name == 'kairno-$abi.apk') {
        final apk = Uri.parse(url);
        final sha256 = RegExp(r'^sha256:([0-9a-f]{64})$').firstMatch(digest);
        final ours =
            apk.isScheme('https') &&
            apk.host == 'github.com' &&
            apk.path.startsWith('/$_repository/releases/download/');
        if (sha256 == null || !ours || size <= 0) return null;
        return (
          build: int.parse(tag[1]!),
          apk: apk,
          size: size,
          sha256: sha256[1]!,
        );
      }
    }
    return null;
  } on FormatException {
    return null;
  } on TypeError {
    return null;
  }
}
