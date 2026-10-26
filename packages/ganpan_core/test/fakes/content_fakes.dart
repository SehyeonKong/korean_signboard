import 'dart:convert';
import 'dart:typed_data';

import 'package:ganpan_core/ganpan_core.dart';

/// 내장 팩 [bundled](상대 경로 → 바이트) 위에 설치한 팩을 얹는 인메모리 PackStore.
final class InMemoryPackStore implements PackStore {
  InMemoryPackStore({Map<String, Uint8List>? bundled}) : _bundled = bundled ?? {};

  final Map<String, Uint8List> _bundled;
  int _version = 0;
  Map<String, Uint8List> _active = {};
  DateTime? _checked;
  int installs = 0;

  Map<String, Uint8List> get _current => _version == 0 ? _bundled : _active;

  @override
  Future<int> activeVersion() async => _version;

  @override
  Future<bool> has(String relPath, String sha256) async {
    final b = _current[relPath] ?? _bundled[relPath];
    return b != null && Sha256.hex(b) == sha256;
  }

  @override
  Future<Uint8List?> read(String relPath) async => _current[relPath] ?? _bundled[relPath];

  @override
  Future<void> install(PackManifest m, Map<String, Uint8List> files) async {
    final next = <String, Uint8List>{};
    for (final f in m.files) {
      final rel = m.relative(f);
      final b = files[rel] ?? ((await has(rel, f.sha256)) ? (_current[rel] ?? _bundled[rel]) : null);
      if (b != null) next[rel] = b;
    }
    _active = next;
    _version = m.version;
    installs++;
  }

  @override
  Future<void> rollbackToBundled() async {
    _version = 0;
    _active = {};
  }

  @override
  Future<DateTime?> lastChecked() async => _checked;

  @override
  Future<void> setLastChecked(DateTime at) async => _checked = at;

  Set<String> get activeFiles => _current.keys.toSet();
}

/// 서버 흉내: [files](manifest 경로 → 바이트)로 manifest를 만든다. [corrupt] 경로는 다른 바이트를 준다.
final class FakePackSource implements ContentPackSource {
  FakePackSource({required this.version, required this.files, this.minAppVersion = '1.0.0'});

  int version;
  String minAppVersion;
  Map<String, Uint8List> files;
  final corrupt = <String>{};
  bool offline = false;
  final fetched = <String>[];

  @override
  Future<PackManifest> fetchManifest() async {
    if (offline) throw StateError('network');
    return PackManifest.parse({
      'packId': 'core',
      'version': version,
      'minAppVersion': minAppVersion,
      'locales': ['en'],
      'files': [
        for (final MapEntry(:key, :value) in files.entries)
          {'path': 'v$version/$key', 'sha256': Sha256.hex(value), 'bytes': value.length},
      ],
    });
  }

  @override
  Future<Uint8List> fetchFile(String path) async {
    fetched.add(path);
    final rel = path.substring('v$version/'.length);
    final b = files[rel]!;
    return corrupt.contains(rel) ? Uint8List.fromList([...b, 0]) : b;
  }
}

final class FixedNetwork implements NetworkStatus {
  FixedNetwork(this.kind);

  NetworkKind kind;

  @override
  Future<NetworkKind> current() async => kind;
}

Uint8List bytesOf(Object json) => Uint8List.fromList(utf8.encode(json is String ? json : jsonEncode(json)));
