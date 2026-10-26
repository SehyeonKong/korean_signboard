import 'dart:convert';
import 'dart:io';

import 'package:ganpan_content/ganpan_content.dart';
import 'package:ganpan_core/ganpan_core.dart' show PackManifest, Sha256;
import 'package:test/test.dart';

void main() {
  late Directory dir;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('pack_index');
    File('${dir.path}/entries.json').writeAsStringSync('{"entries":[]}');
    File('${dir.path}/images/a.webp')
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3]);
    File('${dir.path}/.DS_Store').writeAsStringSync('x');
    File('${dir.path}/$packIndexFile').writeAsStringSync('old');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('상대 경로·해시·크기, 숨김 파일과 색인 자신은 뺀다', () {
    final files = hashPackDir(dir);
    expect(files.keys, ['entries.json', 'images/a.webp']);
    expect(files['images/a.webp']!.sha256, Sha256.hex([1, 2, 3]));
    expect(files['entries.json']!.bytes, 14);
    final j = packIndexJson(0, files);
    expect((j['files']! as Map)['images/a.webp'], {'sha256': Sha256.hex([1, 2, 3]), 'bytes': 3});
  });

  test('manifest는 앱 파서를 통과한다(경로 v{n}/)', () {
    final m = manifestJson(
      version: 2,
      minAppVersion: '1.0.0',
      locales: const ['en'],
      files: hashPackDir(dir),
      publishedAt: DateTime.utc(2026, 11),
    );
    final parsed = PackManifest.parse(jsonDecode(jsonEncode(m)) as Map<String, Object?>);
    expect(parsed.files.map((f) => f.path), ['v2/entries.json', 'v2/images/a.webp']);
    expect(parsed.publishedAt, DateTime.utc(2026, 11));
  });
}
