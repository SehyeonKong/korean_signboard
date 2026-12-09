import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

/// 실제 사전 문구 품질(QA L5): 같은 한국어 예문은 같은 영어 번역, 영어는 미국식 철자.
void main() {
  final entries = [
    for (final f in Directory('../entries').listSync().whereType<File>().where((f) => f.path.endsWith('.yaml')))
      ...(loadYaml(f.readAsStringSync()) as List).cast<Map<dynamic, dynamic>>(),
  ];
  Map<dynamic, dynamic> en(Map<dynamic, dynamic> e) => (e['translations'] as Map)['en'] as Map<dynamic, dynamic>;

  test('같은 한국어 예문은 영어 번역도 같다', () {
    final by = <String, Set<String>>{};
    for (final e in entries) {
      (by[e['sentenceKo'] as String] ??= {}).add(en(e)['sentence'] as String);
    }
    expect({for (final MapEntry(:key, :value) in by.entries) if (value.length > 1) key: value}, isEmpty);
  });

  test('영어는 미국식 철자', () {
    final british = RegExp(r'\b(centre|favourite|colour|theatre|metre|harbour|neighbour|jewellery|licence)', caseSensitive: false);
    final bad = [
      for (final e in entries)
        for (final v in en(e).values)
          if (british.hasMatch('$v')) '${e['id']}: $v',
    ];
    expect(bad, isEmpty);
  });
}
