import 'dart:convert';
import 'dart:typed_data';

import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

Uint8List _b(String s) => Uint8List.fromList(utf8.encode(s));

PackManifest _m(int v, Map<String, Uint8List> files) => PackManifest(
      packId: 'core',
      version: v,
      minAppVersion: '1.0.0',
      locales: const ['en'],
      files: [
        for (final MapEntry(:key, :value) in files.entries)
          PackFile(path: 'v$v/$key', sha256: Sha256.hex(value), bytes: value.length),
      ],
    );

/// PackStore 계약. [create]는 내장 팩으로 `entries.json`=E0, `images/a.webp`=A0 를 가진 저장소를 만든다.
void packStoreContract(String name, Future<PackStore> Function() create, {Future<void> Function()? tearDownStore}) {
  group('PackStore 계약: $name', () {
    late PackStore s;
    setUp(() async => s = await create());
    if (tearDownStore != null) tearDown(tearDownStore);
    final e0 = _b('E0'), a0 = _b('A0'), e1 = _b('E1'), b1 = _b('B1');

    test('처음엔 내장 팩(버전 0)', () async {
      expect(await s.activeVersion(), 0);
      expect(await s.has('entries.json', Sha256.hex(e0)), isTrue);
      expect(await s.has('entries.json', Sha256.hex(e1)), isFalse);
      expect(await s.read('images/a.webp'), a0);
      expect(await s.read('nope.json'), isNull);
    });

    test('설치: 새 파일은 쓰고, 같은 파일은 이어받는다', () async {
      final m = _m(1, {'entries.json': e1, 'images/a.webp': a0, 'images/b.webp': b1});
      await s.install(m, {'entries.json': e1, 'images/b.webp': b1});
      expect(await s.activeVersion(), 1);
      expect(await s.read('entries.json'), e1);
      expect(await s.read('images/a.webp'), a0);
      expect(await s.read('images/b.webp'), b1);
      expect(await s.has('images/b.webp', Sha256.hex(b1)), isTrue);
      expect(await s.has('entries.json', Sha256.hex(e0)), isFalse);
    });

    test('못 받은 파일은 비워 두고, 같은 버전으로 다시 설치하면 채운다', () async {
      final m = _m(2, {'entries.json': e1, 'images/b.webp': b1});
      await s.install(m, {'entries.json': e1});
      expect(await s.activeVersion(), 2);
      expect(await s.has('images/b.webp', Sha256.hex(b1)), isFalse);
      expect(await s.read('images/b.webp'), isNull);
      await s.install(m, {'images/b.webp': b1});
      expect(await s.read('images/b.webp'), b1);
      expect(await s.read('entries.json'), e1);
    });

    test('다음 버전은 이전 설치 파일을 이어받는다', () async {
      await s.install(_m(1, {'entries.json': e1, 'images/b.webp': b1}), {'entries.json': e1, 'images/b.webp': b1});
      final e2 = _b('E2');
      await s.install(_m(2, {'entries.json': e2, 'images/b.webp': b1}), {'entries.json': e2});
      expect(await s.activeVersion(), 2);
      expect(await s.read('images/b.webp'), b1);
      expect(await s.read('entries.json'), e2);
    });

    test('내장 팩으로 되돌리기', () async {
      await s.install(_m(1, {'entries.json': e1}), {'entries.json': e1});
      await s.rollbackToBundled();
      expect(await s.activeVersion(), 0);
      expect(await s.read('entries.json'), e0);
    });

    test('확인 시각', () async {
      expect(await s.lastChecked(), isNull);
      final t = DateTime.utc(2026, 11, 1, 9, 30);
      await s.setLastChecked(t);
      expect(await s.lastChecked(), t);
    });
  });
}
