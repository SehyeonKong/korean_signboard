import 'dart:io';
import 'dart:typed_data';

import 'package:ganpan_core/ganpan_core.dart';

/// 사용자 사진 파일(설계서 3.8·6.2). `<root>/backup/<id>.jpg`(백업 포함)와 `<root>/local/<id>.jpg`(백업 제외).
/// 추가 시각은 파일 수정 시각이다.
final class FileImageStore implements ImageStore {
  FileImageStore(this._root, this._ids);

  final Future<Directory> Function() _root;
  final IdGenerator _ids;

  Future<Directory> _dir(String name) async {
    final d = Directory('${(await _root()).path}/$name');
    await d.create(recursive: true);
    return d;
  }

  Future<File?> _find(String id) async {
    for (final name in const ['backup', 'local']) {
      final f = File('${(await _dir(name)).path}/$id.jpg');
      if (await f.exists()) return f;
    }
    return null;
  }

  @override
  Future<ImageAsset> saveUserCrop(Uint8List jpegBytes) async {
    final id = _ids.newId();
    await File('${(await _dir('backup')).path}/$id.jpg').writeAsBytes(jpegBytes, flush: true);
    return ImageAsset(id: id, source: ImageSource.user, path: 'user_images/$id.jpg');
  }

  @override
  Future<Uint8List?> read(String id) async => (await _find(id))?.readAsBytes();

  @override
  Future<List<StoredFile>> userFiles() async => [
        for (final name in const ['backup', 'local'])
          for (final f in (await _dir(name)).listSync().whereType<File>())
            if (f.path.endsWith('.jpg'))
              StoredFile(
                id: f.uri.pathSegments.last.replaceAll('.jpg', ''),
                sizeBytes: f.lengthSync(),
                addedAt: f.lastModifiedSync().toUtc(),
                inBackup: name == 'backup',
              ),
      ];

  @override
  Future<void> moveToLocal(List<String> ids) async {
    final backup = await _dir('backup'), local = await _dir('local');
    for (final id in ids) {
      final f = File('${backup.path}/$id.jpg');
      if (await f.exists()) {
        final mtime = await f.lastModified();
        final moved = await f.rename('${local.path}/$id.jpg');
        await moved.setLastModified(mtime);
      }
    }
  }

  @override
  Future<void> delete(String id) async => (await _find(id))?.delete();
}
