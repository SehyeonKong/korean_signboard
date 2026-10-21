import 'dart:async';

import 'package:ganpan_core/ganpan_core.dart';

final class InMemoryDictionary implements DictionaryRepository {
  InMemoryDictionary({
    List<SignEntry> entries = const [],
    CategoryCatalog? categories,
    StopCatalog? stops,
    Map<String, ImageAsset> images = const {},
  })  : _entries = entries,
        _categories = categories ?? CategoryCatalog(const []),
        _stops = stops ?? StopCatalog(regions: const [], stops: const []),
        _images = images;

  List<SignEntry> _entries;
  CategoryCatalog _categories;
  StopCatalog _stops;
  final Map<String, ImageAsset> _images;
  final _changes = StreamController<int>.broadcast();
  int _version = 0;

  /// 팩 교체 흉내.
  void replace({List<SignEntry>? entries, CategoryCatalog? categories, StopCatalog? stops}) {
    _entries = entries ?? _entries;
    _categories = categories ?? _categories;
    _stops = stops ?? _stops;
    _changes.add(++_version);
  }

  @override
  Future<List<SignEntry>> all() async => _entries;

  @override
  Future<SignEntry?> byId(String id) async {
    for (final e in _entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  Future<CategoryCatalog> categories() async => _categories;

  @override
  Future<StopCatalog> stops() async => _stops;

  @override
  Future<ImageAsset?> image(String id) async => _images[id];

  @override
  Stream<int> packVersionChanges() => _changes.stream;
}
