import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ganpan_core/ganpan_core.dart';

import 'pack_reader.dart';

/// 앱에 든 팩 파일(설계서 6.5). 해시는 빌드 도구가 만든 `pack_index.json`에서.
abstract interface class BundledPackFiles {
  Future<Map<String, String>> hashes();
  Future<Uint8List?> read(String relPath);
}

final class AssetBundledPackFiles implements BundledPackFiles {
  AssetBundledPackFiles({AssetBundle? bundle, this.root = 'assets/pack'}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String root;
  Future<Map<String, String>>? _hashes;

  @override
  Future<Map<String, String>> hashes() => _hashes ??= () async {
        final j = jsonDecode(await _bundle.loadString('$root/pack_index.json')) as Map<String, Object?>;
        return {
          for (final MapEntry(:key, :value) in (j['files']! as Map<String, Object?>).entries)
            key: (value! as Map<String, Object?>)['sha256']! as String,
        };
      }();

  @override
  Future<Uint8List?> read(String relPath) async {
    try {
      return (await _bundle.load('$root/$relPath')).buffer.asUint8List();
    } on FlutterError {
      return null;
    }
  }
}

/// 내려받은 팩(설계서 6.5). `<root>/v{n}/`에는 내장 팩과 다른 파일만 두고, 같은 파일은 내장 팩에서 읽는다.
/// `v{n}/.index.json`(상대 경로 → sha256)이 그 버전이 가진 파일 목록이다(내장 팩이 대신하는 것 포함).
/// 설치는 `.staging-…`에 만든 뒤 rename, `active` 파일도 임시 파일 + rename으로 바꾼다.
final class FilePackStore implements PackStore {
  FilePackStore(this._root, this._bundled);

  final Future<Directory> Function() _root;
  final BundledPackFiles _bundled;

  Future<Directory> _dir() async => (await _root())..createSync(recursive: true);

  Future<File> _file(String name) async => File('${(await _dir()).path}/$name');

  static void _checkRel(String rel) {
    if (rel.isEmpty || rel.startsWith('/') || rel.split('/').any((p) => p.isEmpty || p == '..' || p == '.')) {
      throw ArgumentError.value(rel, 'relPath');
    }
  }

  @override
  Future<int> activeVersion() async {
    final f = await _file('active');
    if (!f.existsSync()) return 0;
    final v = int.tryParse(f.readAsStringSync().trim()) ?? 0;
    if (v > 0 && !Directory('${(await _dir()).path}/v$v').existsSync()) {
      await _writeActive(0); // 가리키는 디렉터리가 없으면 내장 팩으로(설계서 6.5)
      return 0;
    }
    return v;
  }

  /// 활성 팩 디렉터리(내장 팩이면 null).
  Future<Directory?> activeDir() async {
    final v = await activeVersion();
    return v == 0 ? null : Directory('${(await _dir()).path}/v$v');
  }

  Future<Map<String, String>> _index() async {
    final d = await activeDir();
    if (d == null) return _bundled.hashes();
    final f = File('${d.path}/.index.json');
    if (!f.existsSync()) return const {};
    return (jsonDecode(f.readAsStringSync()) as Map<String, Object?>).cast<String, String>();
  }

  @override
  Future<bool> has(String relPath, String sha256) async => (await _index())[relPath] == sha256;

  @override
  Future<Uint8List?> read(String relPath) async {
    _checkRel(relPath);
    final d = await activeDir();
    if (d == null) return _bundled.read(relPath);
    if (!(await _index()).containsKey(relPath)) return null;
    final f = File('${d.path}/$relPath');
    return f.existsSync() ? f.readAsBytesSync() : _bundled.read(relPath);
  }

  @override
  Future<void> install(PackManifest m, Map<String, Uint8List> files) async {
    final root = await _dir();
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final staging = Directory('${root.path}/.staging-v${m.version}-$stamp')..createSync();
    final current = await activeDir();
    final bundled = await _bundled.hashes();
    final index = <String, String>{};
    try {
      for (final f in m.files) {
        final rel = m.relative(f);
        _checkRel(rel);
        final bytes = files[rel];
        final out = File('${staging.path}/$rel');
        if (bytes != null) {
          out.parent.createSync(recursive: true);
          out.writeAsBytesSync(bytes, flush: true);
          index[rel] = f.sha256;
        } else if (await has(rel, f.sha256)) {
          final old = current == null ? null : File('${current.path}/$rel');
          if (old != null && old.existsSync()) {
            out.parent.createSync(recursive: true);
            old.copySync(out.path);
          } else if (bundled[rel] != f.sha256) {
            continue; // 가졌다던 파일이 사라졌다 → 못 가진 것으로
          }
          index[rel] = f.sha256;
        } else if (bundled[rel] == f.sha256) {
          index[rel] = f.sha256;
        }
      }
      File('${staging.path}/.index.json').writeAsStringSync(jsonEncode(index), flush: true);
      final target = Directory('${root.path}/v${m.version}');
      if (target.existsSync()) target.renameSync('${root.path}/.old-v${m.version}-$stamp');
      staging.renameSync(target.path);
      await _writeActive(m.version);
    } catch (_) {
      if (staging.existsSync()) staging.deleteSync(recursive: true);
      rethrow;
    }
    _cleanup(root, keep: 'v${m.version}');
  }

  @override
  Future<void> rollbackToBundled() async {
    await _writeActive(0);
    _cleanup(await _dir(), keep: null);
  }

  Future<void> _writeActive(int v) async {
    final root = await _dir();
    final tmp = File('${root.path}/active.tmp')..writeAsStringSync('$v', flush: true);
    tmp.renameSync('${root.path}/active');
  }

  /// 활성 버전이 아닌 v*·.staging·.old 디렉터리를 지운다.
  static void _cleanup(Directory root, {required String? keep}) {
    for (final d in root.listSync().whereType<Directory>()) {
      final name = d.uri.pathSegments.where((s) => s.isNotEmpty).last;
      final versioned = RegExp(r'^v\d+$').hasMatch(name) || name.startsWith('.staging-') || name.startsWith('.old-');
      if (versioned && name != keep) d.deleteSync(recursive: true);
    }
  }

  @override
  Future<DateTime?> lastChecked() async {
    final f = await _file('checked');
    return f.existsSync() ? DateTime.tryParse(f.readAsStringSync().trim())?.toUtc() : null;
  }

  @override
  Future<void> setLastChecked(DateTime at) async =>
      (await _file('checked')).writeAsStringSync(at.toUtc().toIso8601String(), flush: true);
}

/// 내려받은 팩 위에 내장 팩을 겹쳐 읽는다(디렉터리에 없는 파일은 내장 팩에서).
final class OverlayPackReader implements PackReader {
  OverlayPackReader(this.dir, this.bundled);

  final Directory dir;
  final PackReader bundled;

  File _f(String path) => File('${dir.path}/$path');

  @override
  Future<String?> readText(String path) async {
    final f = _f(path);
    return f.existsSync() ? f.readAsString() : bundled.readText(path);
  }

  @override
  String locate(String path) {
    final f = _f(path);
    return f.existsSync() ? f.path : bundled.locate(path);
  }
}
