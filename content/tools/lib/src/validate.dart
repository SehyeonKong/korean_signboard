import 'package:ganpan_core/ganpan_core.dart' as core;

import 'pack_models.dart';
import 'schema.dart';

/// 검증할 원본: categories.yaml과 entries/*.yaml을 파싱한 값(yaml 노드 그대로).
final class ContentSource {
  const ContentSource({
    required this.categoriesFile,
    required this.categories,
    required this.entryFiles,
    this.imagesFile = 'images/images.yaml',
    this.images,
    this.imageFiles,
    this.stopsFile = 'stops.yaml',
    this.stops,
    this.stopFiles,
  });

  final String categoriesFile;
  final Object? categories;

  /// 파일 경로 → 그 파일의 항목 목록.
  final Map<String, Object?> entryFiles;
  final String imagesFile;

  /// images.yaml을 파싱한 값. null이면 사진 검사를 건너뛴다.
  final Object? images;

  /// content/images/ 안에 실제로 있는 파일 이름. null이면 파일 존재 검사를 건너뛴다.
  final Set<String>? imageFiles;
  final String stopsFile;

  /// stops.yaml을 파싱한 값({regions, stops}). null이면 정거장 없음.
  final Object? stops;

  /// content/stops/ 안의 그림 파일 이름. null이면 존재 검사를 건너뛴다.
  final Set<String>? stopFiles;
}

final class Issue {
  const Issue(this.file, this.message, {this.entryId, this.warning = false});

  final String file;
  final String? entryId;
  final String message;

  /// 경고는 빌드를 막지 않는다.
  final bool warning;

  @override
  String toString() => entryId == null ? '$file: $message' : '$file [$entryId]: $message';
}

/// 원본 YAML의 스키마와 항목 사이 규칙을 검사한다. 문제가 없으면 빈 목록.
/// 의미 규칙(색 대비, 정거장, 이미지 라이선스)은 core `PackValidator`가 맡는다(D21).
List<Issue> validateContent(ContentSource src) {
  final issues = <Issue>[];
  final categoryIds = _validateCategories(src.categoriesFile, src.categories, issues);

  final imageIds = src.images == null ? null : _validateImages(src, issues);

  final seenIds = <String, String>{}; // id → 파일
  final words = <String, String>{}; // 키워드·별칭 → 항목 id
  final related = <(String file, String id, List<Object?> refs)>[];

  for (final MapEntry(key: file, value: doc) in src.entryFiles.entries) {
    if (doc == null) continue; // 빈 파일
    if (doc is! List) {
      issues.add(Issue(file, '최상위는 항목 목록(- id: …)이어야 한다'));
      continue;
    }
    for (final (i, raw) in doc.indexed) {
      if (raw is! Map) {
        issues.add(Issue(file, '${i + 1}번째 항목이 맵이 아니다'));
        continue;
      }
      final id = raw['id'] is String ? raw['id'] as String : '#${i + 1}';
      void add(String m) => issues.add(Issue(file, m, entryId: id));

      _checkKeys(raw, Schema.entryRequired, Schema.entryOptional, add);

      if (raw['id'] is String) {
        if (!Schema.slug.hasMatch(id)) add("id '$id'는 영문 소문자·숫자·밑줄 슬러그여야 한다");
        final prev = seenIds[id];
        if (prev != null) {
          add("id 중복 (먼저 나온 곳: $prev)");
        } else {
          seenIds[id] = file;
        }
      }

      _string(raw, 'keyword', add);
      _string(raw, 'romanization', add);
      _string(raw, 'sentenceKo', add);
      _string(raw, 'pronunciation', add, optional: true);
      _string(raw, 'stop', add, optional: true);
      _string(raw, 'speechText', add, optional: true);
      _oneOf(raw, 'matchType', Schema.matchTypes, add);
      _oneOf(raw, 'reviewStatus', Schema.reviewStatuses, add);
      _oneOf(raw, 'source', Schema.sources, add, optional: true);
      _stringList(raw, 'aliases', add);
      _stringList(raw, 'images', add);
      _stringList(raw, 'related', add, optional: true);
      if (raw.containsKey('basic') && raw['basic'] is! bool) add("'basic'은 true/false여야 한다");

      final cat = raw['category'];
      if (cat is String && categoryIds != null && !categoryIds.contains(cat)) {
        add("카테고리 '$cat'가 categories.yaml에 없다");
      } else if (raw.containsKey('category') && cat is! String) {
        add("'category'는 문자열이어야 한다");
      }

      _checkTranslations(raw['translations'], add);

      // 키워드·별칭 충돌(서로 다른 항목이 같은 문자열을 가짐)
      final own = <String>{
        if (raw['keyword'] is String) raw['keyword'] as String,
        if (raw['aliases'] is List) ...(raw['aliases'] as List).whereType<String>(),
      };
      for (final w in own) {
        final owner = words[w];
        if (owner != null && owner != id) {
          add("키워드·별칭 '$w'가 항목 '$owner'와 겹친다");
        } else {
          words[w] = id;
        }
      }

      if (raw['related'] is List) related.add((file, id, raw['related'] as List));
      if (imageIds != null && raw['images'] is List) {
        for (final img in (raw['images'] as List).whereType<String>()) {
          if (!imageIds.contains(img)) add("사진 '$img'가 images.yaml에 없다");
        }
      }
    }
  }

  _validateStops(src, issues);

  for (final (file, id, refs) in related) {
    for (final r in refs.whereType<String>()) {
      if (r == id) {
        issues.add(Issue(file, "related에 자기 자신 '$r'이 있다", entryId: id));
      } else if (!seenIds.containsKey(r)) {
        issues.add(Issue(file, "related의 '$r'는 없는 항목이다", entryId: id));
      }
    }
  }
  // 형식이 맞으면 core 의미 규칙(색 대비, 정거장, 참조)
  if (issues.isEmpty) {
    try {
      final m = parseModels(src);
      for (final i in core.PackValidator.validate(
        entries: m.entries,
        categories: m.categories,
        regions: m.regions,
        stops: m.stops,
        locales: Schema.locales,
        imageIds: src.images == null ? null : m.imageIds,
      )) {
        issues.add(Issue('pack', i.message, entryId: i.where, warning: i.level == core.IssueLevel.warning));
      }
    } on FormatException catch (e) {
      issues.add(Issue('pack', '모델로 읽지 못했다: ${e.message}'));
    }
  }
  return issues;
}

void _validateStops(ContentSource src, List<Issue> issues) {
  final doc = src.stops;
  if (doc == null) return;
  final file = src.stopsFile;
  if (doc is! Map || doc['regions'] is! List || doc['stops'] is! List) {
    issues.add(Issue(file, '최상위는 {regions: [...], stops: [...]}이어야 한다'));
    return;
  }
  for (final raw in doc['stops'] as List) {
    if (raw is! Map) {
      issues.add(Issue(file, '정거장 항목이 맵이 아니다'));
      continue;
    }
    final id = '${raw['id']}';
    for (final k in ['id', 'order', 'region', 'name']) {
      if (!raw.containsKey(k)) issues.add(Issue(file, "필수 필드 '$k'가 없다", entryId: id));
    }
    final ill = raw['illustration'];
    if (ill is String && src.stopFiles != null) {
      final name = ill.startsWith('stops/') ? ill.substring(6) : ill;
      if (!src.stopFiles!.contains(name)) issues.add(Issue(file, "그림 파일 '$ill'이 없다", entryId: id));
    }
  }
}

Set<String> _validateImages(ContentSource src, List<Issue> issues) {
  final file = src.imagesFile;
  final doc = src.images;
  final ids = <String>{};
  if (doc is! List) {
    issues.add(Issue(file, '최상위는 사진 목록(- id: …)이어야 한다'));
    return ids;
  }
  for (final (i, raw) in doc.indexed) {
    if (raw is! Map) {
      issues.add(Issue(file, '${i + 1}번째 사진이 맵이 아니다'));
      continue;
    }
    final id = raw['id'] is String ? raw['id'] as String : '#${i + 1}';
    void add(String m) => issues.add(Issue(file, m, entryId: id));
    _checkKeys(raw, Schema.imageRequired, Schema.imageOptional, add);
    if (raw['id'] is String && !ids.add(id)) add('사진 id 중복');
    _oneOf(raw, 'source', Schema.imageSources, add);
    final license = raw['license'];
    if (raw.containsKey('license') && !Schema.licenses.containsKey(license)) {
      add("라이선스 '$license'는 허용 목록(${Schema.licenses.keys.join(', ')})에 없다");
    }
    final author = raw['author'];
    if (author is String && RegExp(r'^(myself\b|by )', caseSensitive: false).hasMatch(author)) {
      add("저자 '$author'에 위키미디어 문구가 남아 있다('myself (User:X)' → X, 'by X' → X)");
    }
    if (raw['source'] == 'cc') {
      for (final k in ['author', 'sourceUrl']) {
        if (raw[k] is! String || (raw[k] as String).isEmpty) add("cc 사진은 '$k'가 있어야 한다");
      }
    }
    final f = raw['file'];
    if (f is String && src.imageFiles != null && !src.imageFiles!.contains(f)) add("원본 파일 '$f'가 없다");
    final box = raw['keywordBox'];
    if (box != null) {
      final v = box is Map ? [for (final k in ['x', 'y', 'w', 'h']) box[k]] : const <Object?>[];
      final ok = v.length == 4 &&
          v.every((n) => n is num) &&
          (v[0]! as num) >= 0 &&
          (v[1]! as num) >= 0 &&
          (v[2]! as num) > 0 &&
          (v[3]! as num) > 0 &&
          (v[0]! as num) + (v[2]! as num) <= 1 + 1e-9 &&
          (v[1]! as num) + (v[3]! as num) <= 1 + 1e-9;
      if (!ok) add('keywordBox는 {x, y, w, h}이고 0~1 안에 있어야 한다');
    }
  }
  return ids;
}

/// 카테고리를 검사하고 id 집합을 돌려준다. 파일 자체가 잘못됐으면 null(항목의 카테고리 검사 생략).
Set<String>? _validateCategories(String file, Object? doc, List<Issue> issues) {
  if (doc is! List) {
    issues.add(Issue(file, '최상위는 카테고리 목록(- id: …)이어야 한다'));
    return null;
  }
  final ids = <String>{};
  final orders = <int>{};
  for (final (i, raw) in doc.indexed) {
    if (raw is! Map) {
      issues.add(Issue(file, '${i + 1}번째 카테고리가 맵이 아니다'));
      continue;
    }
    final id = raw['id'] is String ? raw['id'] as String : '#${i + 1}';
    void add(String m) => issues.add(Issue(file, m, entryId: id));

    _checkKeys(raw, Schema.categoryRequired, Schema.categoryOptional, add);
    if (raw.containsKey('brand') && raw['brand'] is! bool) add("'brand'는 true/false");
    if (raw['id'] is String) {
      if (!Schema.slug.hasMatch(id)) add("id '$id'는 영문 소문자·숫자·밑줄 슬러그여야 한다");
      if (!ids.add(id)) add("카테고리 id '$id' 중복");
    }
    final order = raw['order'];
    if (order is int) {
      if (!orders.add(order)) add('order $order 중복');
    } else if (raw.containsKey('order')) {
      add("'order'는 정수여야 한다");
    }
    _oneOf(raw, 'kind', Schema.categoryKinds, add);
    if (raw.containsKey('essential') && raw['essential'] is! bool) add("'essential'은 true/false여야 한다");

    final name = raw['name'];
    if (name is Map) {
      for (final loc in Schema.locales) {
        final v = name[loc];
        if (v is! String || v.trim().isEmpty) add("name에 '$loc' 이름이 없다");
      }
    } else if (raw.containsKey('name')) {
      add("'name'은 로케일 → 이름 맵이어야 한다");
    }

    final color = raw['color'];
    if (color is Map) {
      for (final mode in ['light', 'dark']) {
        final v = color[mode];
        if (v is! String || !Schema.hexColor.hasMatch(v)) add('color.$mode는 #RRGGBB여야 한다 (지금: $v)');
      }
    } else if (raw.containsKey('color')) {
      add("'color'는 {light, dark} 맵이어야 한다");
    }
  }
  return ids;
}

void _checkTranslations(Object? t, void Function(String) add) {
  if (t == null) return; // 필수 누락은 _checkKeys가 알림
  if (t is! Map) {
    add("'translations'는 로케일 → {label, meaning, sentence} 맵이어야 한다");
    return;
  }
  for (final loc in Schema.locales) {
    final tr = t[loc];
    if (tr is! Map) {
      add("'$loc' 번역이 없다");
      continue;
    }
    for (final f in Schema.translationFields) {
      final v = tr[f];
      if (v is! String || v.trim().isEmpty) add("'$loc' 번역의 $f가 비었다");
    }
    final label = tr['label'];
    if (label is String && label.trim().split(RegExp(r'\s+')).length > Schema.labelMaxWords) {
      add("'$loc' label '$label'은 ${Schema.labelMaxWords}단어 이내여야 한다");
    }
    // 카드에서 label 바로 아래에 나오므로 'Pharmacy. …'처럼 되풀이하지 않는다(QA L5)
    final meaning = tr['meaning'];
    if (label is String && meaning is String && label.trim().isNotEmpty) {
      final l = label.trim().toLowerCase(), m = meaning.trim().toLowerCase();
      if (m.startsWith('$l.') || m.startsWith('$l。')) add("'$loc' meaning이 label '$label'을 되풀이하며 시작한다");
    }
  }
}

void _checkKeys(Map<dynamic, dynamic> raw, Set<String> required, Set<String> optional,
    void Function(String) add) {
  for (final k in required) {
    if (!raw.containsKey(k)) add("필수 필드 '$k'가 없다");
  }
  for (final k in raw.keys) {
    if (!required.contains(k) && !optional.contains(k)) add("알 수 없는 필드 '$k' (오타인지 확인)");
  }
}

void _string(Map<dynamic, dynamic> raw, String key, void Function(String) add, {bool optional = false}) {
  if (!raw.containsKey(key)) return;
  final v = raw[key];
  if (optional && v == null) return;
  if (v is! String || v.trim().isEmpty) add("'$key'는 비어 있지 않은 문자열이어야 한다");
}

void _oneOf(Map<dynamic, dynamic> raw, String key, Set<String> allowed, void Function(String) add,
    {bool optional = false}) {
  if (!raw.containsKey(key)) return;
  final v = raw[key];
  if (optional && v == null) return;
  if (!allowed.contains(v)) add("'$key'는 ${allowed.join('·')} 중 하나여야 한다 (지금: $v)");
}

void _stringList(Map<dynamic, dynamic> raw, String key, void Function(String) add, {bool optional = false}) {
  if (!raw.containsKey(key)) return;
  final v = raw[key];
  if (optional && v == null) return;
  if (v is! List || v.any((e) => e is! String)) add("'$key'는 문자열 목록이어야 한다");
}
