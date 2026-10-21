import 'schema.dart';
import 'validate.dart';

/// 팩 빌드 결과: 쓸 JSON 파일과 복사할 파일(팩 상대 경로 → content 상대 경로).
final class PackOutput {
  const PackOutput(this.json, this.copies);

  final Map<String, Object?> json;
  final Map<String, String> copies;
}

/// 개발용 내장 팩 빌드(설계서 12장의 1·2·7·8단계만). 이미지 변환·음성 생성·해시는 D57.
/// [audioFiles]는 content/audio/ 안의 파일 이름. 검사에 실패하면 StateError.
PackOutput buildPack(ContentSource src, {required Set<String> audioFiles, required int version}) {
  final issues = validateContent(src);
  if (issues.isNotEmpty) throw StateError('검사 실패:\n${issues.join('\n')}');

  final copies = <String, String>{};
  final entries = <Object?>[];
  for (final doc in src.entryFiles.values) {
    for (final raw in (doc as List?) ?? const []) {
      final e = _plain(raw)! as Map<String, Object?>;
      final id = e['id']! as String;
      String? clip(String kind) {
        final name = '${id}_$kind.m4a';
        if (!audioFiles.contains(name)) return null;
        copies['audio/$name'] = 'audio/$name';
        return 'audio/$name';
      }

      entries.add({
        'id': id,
        'keyword': e['keyword'],
        'aliases': e['aliases'],
        'matchType': e['matchType'],
        'category': e['category'],
        'romanization': e['romanization'],
        'pronunciation': e['pronunciation'],
        'stop': e['stop'],
        'basic': e['basic'] ?? false,
        'sentenceKo': e['sentenceKo'],
        'translations': e['translations'],
        'imageIds': e['images'],
        'related': e['related'] ?? const <String>[],
        'speechText': e['speechText'],
        'audio': {'keyword': clip('kw'), 'sentence': clip('ko')},
        'source': e['source'] ?? 'curated',
        'reviewStatus': e['reviewStatus'],
        'updatedInPack': version,
      });
    }
  }

  final images = <Object?>[];
  for (final raw in (src.images as List?) ?? const []) {
    final m = _plain(raw)! as Map<String, Object?>;
    final file = m['file']! as String;
    copies['images/$file'] = 'images/$file';
    final license = Schema.licenses[m['license']]!;
    final author = m['author'] as String?;
    images.add({
      'id': m['id'],
      'source': m['source'],
      'license': m['license'],
      'author': author,
      'sourceUrl': m['sourceUrl'],
      'attribution': m['attribution'] ?? (author == null ? license : 'Photo by $author, $license'),
      'keywordBox': m['keywordBox'],
      'path': 'images/$file',
    });
  }

  return PackOutput({
    'entries.json': {'version': version, 'entries': entries},
    'categories.json': {'categories': _plain(src.categories)},
    'images.json': {'images': images},
  }, copies);
}

/// yaml 노드 → 일반 Map·List.
Object? _plain(Object? v) => switch (v) {
      final Map<dynamic, dynamic> m => {for (final e in m.entries) '${e.key}': _plain(e.value)},
      final List<dynamic> l => [for (final x in l) _plain(x)],
      _ => v,
    };
