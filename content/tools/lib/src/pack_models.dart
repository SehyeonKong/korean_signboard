import 'package:ganpan_core/ganpan_core.dart';

import 'validate.dart';

/// yaml 노드 → 일반 Map·List.
Object? plain(Object? v) => switch (v) {
      final Map<dynamic, dynamic> m => {for (final e in m.entries) '${e.key}': plain(e.value)},
      final List<dynamic> l => [for (final x in l) plain(x)],
      _ => v,
    };

/// 원본을 팩 JSON 모양으로 바꾼 항목 하나(PRD 7.1).
Map<String, Object?> entryJson(Map<String, Object?> e, {required int version, EntryAudio? audio}) => {
      'id': e['id'],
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
      'audio': audio?.toJson() ?? const {'keyword': null, 'sentence': null},
      'source': e['source'] ?? 'curated',
      'reviewStatus': e['reviewStatus'],
      'updatedInPack': version,
    };

/// core 모델로 읽은 원본(PackValidator 입력).
final class PackModels {
  const PackModels(this.entries, this.categories, this.regions, this.stops, this.imageIds);

  final List<SignEntry> entries;
  final List<Category> categories;
  final List<Region> regions;
  final List<Stop> stops;
  final Set<String> imageIds;
}

PackModels parseModels(ContentSource src) {
  final entries = <SignEntry>[
    for (final doc in src.entryFiles.values)
      for (final raw in (doc as List?) ?? const [])
        SignEntry.fromJson(entryJson(plain(raw)! as Map<String, Object?>, version: 0)),
  ];
  final categories = [
    for (final raw in (src.categories as List?) ?? const []) Category.fromJson(plain(raw)! as Map<String, Object?>),
  ];
  final stopsDoc = plain(src.stops) as Map<String, Object?>?;
  return PackModels(
    entries,
    categories,
    [for (final r in (stopsDoc?['regions'] as List?) ?? const []) Region.fromJson(r! as Map<String, Object?>)],
    [for (final s in (stopsDoc?['stops'] as List?) ?? const []) Stop.fromJson(s! as Map<String, Object?>)],
    {for (final raw in (src.images as List?) ?? const []) '${(raw as Map)['id']}'},
  );
}
