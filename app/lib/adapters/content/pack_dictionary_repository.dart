import 'dart:async';
import 'dart:convert';

import 'package:ganpan_core/ganpan_core.dart';

import 'pack_reader.dart';

/// 활성 팩의 JSON을 메모리에 올린 사전(설계서 6.3: 사전은 DB에 넣지 않는다).
final class PackDictionaryRepository implements DictionaryRepository {
  PackDictionaryRepository(PackReader reader) : _reader = reader;

  PackReader _reader;
  Future<_Pack>? _pack;
  final _changes = StreamController<int>.broadcast();

  /// 팩 교체(M3 SyncContentPack 뒤). 다음 읽기부터 새 팩을 쓴다.
  void switchTo(PackReader reader, int version) {
    _reader = reader;
    _pack = null;
    _changes.add(version);
  }

  Future<_Pack> get _loaded => _pack ??= _load(_reader);

  static Future<_Pack> _load(PackReader r) async {
    Map<String, Object?>? json(String? s) => s == null ? null : jsonDecode(s) as Map<String, Object?>;
    final entriesJson = json(await r.readText('entries.json'));
    if (entriesJson == null) throw StateError('팩에 entries.json이 없다');
    final entries = [
      for (final e in entriesJson['entries']! as List<Object?>) SignEntry.fromJson(e! as Map<String, Object?>),
    ];
    final categories = json(await r.readText('categories.json'));
    final stops = json(await r.readText('stops.json'));
    final images = json(await r.readText('images.json'));
    return _Pack(
      entries: entries,
      byId: {for (final e in entries) e.id: e},
      categories: categories == null ? CategoryCatalog(const []) : CategoryCatalog.fromJson(categories),
      stops: stops == null ? StopCatalog(regions: const [], stops: const []) : StopCatalog.fromJson(stops),
      images: {
        if (images != null)
          for (final i in images['images']! as List<Object?>)
            for (final a in [ImageAsset.fromJson(i! as Map<String, Object?>)])
              // 화면에서 바로 쓸 수 있게 팩 상대 경로를 실제 위치로 바꾼다
              a.id: ImageAsset(
                id: a.id,
                source: a.source,
                license: a.license,
                author: a.author,
                sourceUrl: a.sourceUrl,
                attribution: a.attribution,
                keywordBox: a.keywordBox,
                path: r.locate(a.path),
              ),
      },
    );
  }

  /// 팩 상대 경로(음성 등)를 실제 위치로.
  String locate(String packPath) => _reader.locate(packPath);

  /// 팩 안의 텍스트 파일(정거장 그림 SVG 등).
  Future<String?> readText(String packPath) => _reader.readText(packPath);

  @override
  Future<List<SignEntry>> all() async => (await _loaded).entries;

  @override
  Future<SignEntry?> byId(String id) async => (await _loaded).byId[id];

  @override
  Future<CategoryCatalog> categories() async => (await _loaded).categories;

  @override
  Future<StopCatalog> stops() async => (await _loaded).stops;

  @override
  Future<ImageAsset?> image(String id) async => (await _loaded).images[id];

  @override
  Stream<int> packVersionChanges() => _changes.stream;
}

final class _Pack {
  const _Pack({
    required this.entries,
    required this.byId,
    required this.categories,
    required this.stops,
    required this.images,
  });

  final List<SignEntry> entries;
  final Map<String, SignEntry> byId;
  final CategoryCatalog categories;
  final StopCatalog stops;
  final Map<String, ImageAsset> images;
}
