import 'dart:io';

import 'package:ganpan_core/ganpan_core.dart' show Sha256;

/// 빌드한 팩 디렉터리의 파일 목록과 해시(설계서 6.5). 앱은 내장 팩의 `pack_index.json`으로 이미 가진 파일을 알아
/// 원격 팩에서 바뀐 것만 받는다. 서버 manifest(PRD 7.4)도 같은 목록으로 만든다.
const packIndexFile = 'pack_index.json';

Map<String, ({String sha256, int bytes})> hashPackDir(Directory dir) {
  final out = <String, ({String sha256, int bytes})>{};
  final base = dir.absolute.path;
  for (final f in dir.listSync(recursive: true).whereType<File>()) {
    final rel = f.absolute.path.substring(base.length + 1).replaceAll(Platform.pathSeparator, '/');
    if (rel == packIndexFile || rel.split('/').any((p) => p.startsWith('.'))) continue;
    final bytes = f.readAsBytesSync();
    out[rel] = (sha256: Sha256.hex(bytes), bytes: bytes.length);
  }
  return Map.fromEntries(out.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
}

Map<String, Object?> packIndexJson(int version, Map<String, ({String sha256, int bytes})> files) => {
      'version': version,
      'files': {for (final MapEntry(:key, :value) in files.entries) key: {'sha256': value.sha256, 'bytes': value.bytes}},
    };

/// 서버 manifest.json(PRD 7.4). 경로는 `v{version}/…`.
Map<String, Object?> manifestJson({
  required int version,
  required String minAppVersion,
  required List<String> locales,
  required Map<String, ({String sha256, int bytes})> files,
  required DateTime publishedAt,
}) =>
    {
      'packId': 'core',
      'version': version,
      'minAppVersion': minAppVersion,
      'locales': locales,
      'files': [
        for (final MapEntry(:key, :value) in files.entries)
          {'path': 'v$version/$key', 'sha256': value.sha256, 'bytes': value.bytes},
      ],
      'publishedAt': publishedAt.toUtc().toIso8601String(),
    };
