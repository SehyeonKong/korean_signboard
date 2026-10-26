import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/adapters/content/file_pack_store.dart';
import 'package:ganpan/adapters/content/pack_reader.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/contracts/pack_store_contract.dart';

Uint8List _b(String s) => Uint8List.fromList(utf8.encode(s));

final class _MemBundle implements BundledPackFiles, PackReader {
  _MemBundle(this.files);

  final Map<String, Uint8List> files;

  @override
  Future<Map<String, String>> hashes() async => {for (final e in files.entries) e.key: Sha256.hex(e.value)};

  @override
  Future<Uint8List?> read(String relPath) async => files[relPath];

  @override
  Future<String?> readText(String path) async => files[path] == null ? null : utf8.decode(files[path]!);

  @override
  String locate(String path) => 'assets/pack/$path';
}

void main() {
  late Directory tmp;
  final bundle = _MemBundle({'entries.json': _b('E0'), 'images/a.webp': _b('A0')});

  packStoreContract(
    'FilePackStore',
    () async {
      tmp = await Directory.systemTemp.createTemp('packs');
      return FilePackStore(() async => Directory('${tmp.path}/packs'), bundle);
    },
    tearDownStore: () => tmp.delete(recursive: true),
  );

  group('FilePackStore 파일 배치', () {
    late Directory root;
    late FilePackStore store;
    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('packs');
      root = Directory('${tmp.path}/packs');
      store = FilePackStore(() async => root, bundle);
    });
    tearDown(() => tmp.delete(recursive: true));

    PackManifest m(int v, Map<String, Uint8List> f) => PackManifest(
          packId: 'core',
          version: v,
          minAppVersion: '1.0.0',
          locales: const ['en'],
          files: [for (final e in f.entries) PackFile(path: 'v$v/${e.key}', sha256: Sha256.hex(e.value), bytes: e.value.length)],
        );

    test('내장 팩과 같은 파일은 디렉터리에 쓰지 않고, 이전 버전·임시 디렉터리는 지운다', () async {
      await store.install(m(1, {'entries.json': _b('E1'), 'images/a.webp': _b('A0')}), {'entries.json': _b('E1')});
      await store.install(m(2, {'entries.json': _b('E2'), 'images/a.webp': _b('A0')}), {'entries.json': _b('E2')});
      final names = root.listSync().map((e) => e.uri.pathSegments.where((s) => s.isNotEmpty).last).toSet();
      expect(names, {'v2', 'active'});
      expect(File('${root.path}/v2/images/a.webp').existsSync(), isFalse);
      expect(File('${root.path}/active').readAsStringSync(), '2');
    });

    test('active가 없는 디렉터리를 가리키면 내장 팩으로 되돌린다', () async {
      root.createSync(recursive: true);
      File('${root.path}/active').writeAsStringSync('7');
      expect(await store.activeVersion(), 0);
      expect(await store.read('entries.json'), _b('E0'));
    });

    test('OverlayPackReader: 디렉터리에 있으면 파일, 없으면 내장 팩', () async {
      await store.install(m(1, {'entries.json': _b('E1'), 'images/a.webp': _b('A0')}), {'entries.json': _b('E1')});
      final r = OverlayPackReader((await store.activeDir())!, bundle);
      expect(await r.readText('entries.json'), 'E1');
      expect(r.locate('entries.json'), endsWith('/v1/entries.json'));
      expect(r.locate('images/a.webp'), 'assets/pack/images/a.webp');
    });

    test('상대 경로 밖으로 나가는 경로는 거부', () async {
      expect(() => store.read('../x'), throwsArgumentError);
    });
  });
}
