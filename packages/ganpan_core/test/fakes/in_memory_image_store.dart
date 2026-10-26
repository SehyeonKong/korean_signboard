import 'dart:typed_data';

import 'package:ganpan_core/ganpan_core.dart';

/// ImageStore 인메모리 구현. id는 `img-1`, `img-2` … 순서.
final class InMemoryImageStore implements ImageStore {
  InMemoryImageStore({DateTime Function()? now}) : _now = now ?? (() => DateTime.utc(2026));

  final DateTime Function() _now;
  final _files = <String, (Uint8List, DateTime, bool)>{};
  int _n = 0;

  /// 다음 저장을 실패시킨다(되돌리기 시험).
  bool failNextSave = false;

  @override
  Future<ImageAsset> saveUserCrop(Uint8List jpegBytes) async {
    if (failNextSave) {
      failNextSave = false;
      throw StateError('disk full');
    }
    final id = 'img-${++_n}';
    _files[id] = (jpegBytes, _now(), true);
    return ImageAsset(id: id, source: ImageSource.user, path: 'user/$id.jpg');
  }

  @override
  Future<Uint8List?> read(String id) async => _files[id]?.$1;

  @override
  Future<List<StoredFile>> userFiles() async => [
        for (final MapEntry(:key, :value) in _files.entries)
          StoredFile(id: key, sizeBytes: value.$1.length, addedAt: value.$2, inBackup: value.$3),
      ];

  @override
  Future<void> moveToLocal(List<String> ids) async {
    for (final id in ids) {
      final f = _files[id];
      if (f != null) _files[id] = (f.$1, f.$2, false);
    }
  }

  @override
  Future<void> delete(String id) async => _files.remove(id);

  Set<String> get ids => _files.keys.toSet();
}
