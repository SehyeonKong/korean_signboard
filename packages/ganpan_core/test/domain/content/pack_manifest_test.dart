import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

final _h = 'a' * 64;

Map<String, Object?> _m({
  Object? version = 3,
  Object? min = '1.0.0',
  List<Object?>? files,
  Object? packId = 'core',
}) =>
    {
      'packId': packId,
      'version': version,
      'minAppVersion': min,
      'locales': ['en', 'zh-Hans'],
      'files': files ??
          [
            {'path': 'v3/entries.json', 'sha256': _h, 'bytes': 98213},
            {'path': 'v3/images/img_bunsik_01.webp', 'sha256': 'b' * 64, 'bytes': 61022},
          ],
      'publishedAt': '2026-12-01T00:00:00Z',
    };

Map<String, Object?> _f(String path, {String? sha, Object bytes = 1}) => {'path': path, 'sha256': sha ?? _h, 'bytes': bytes};

void main() {
  test('정상 manifest', () {
    final m = PackManifest.parse(_m());
    expect((m.packId, m.version, m.minAppVersion), ('core', 3, '1.0.0'));
    expect(m.locales, ['en', 'zh-Hans']);
    expect(m.files, hasLength(2));
    expect(m.relative(m.files[1]), 'images/img_bunsik_01.webp');
    expect(m.publishedAt, DateTime.utc(2026, 12));
  });

  group('거부', () {
    void bad(Map<String, Object?> j, [String? why]) => expect(() => PackManifest.parse(j), throwsFormatException, reason: why);

    test('version 0·음수·소수·문자', () {
      for (final v in [0, -1, 1.5, '3']) {
        bad(_m(version: v), '$v');
      }
    });
    test('minAppVersion 형식', () {
      for (final v in ['1.0', 'v1.0.0', '1.0.0-beta', '']) {
        bad(_m(min: v), v);
      }
    });
    test('files 없음·빈 목록', () {
      bad(_m(files: []));
      bad({..._m()}..remove('files'));
    });
    test('entries.json이 없다', () => bad(_m(files: [_f('v3/images/a.webp')])));
    test('경로 순회·절대 경로·역슬래시·다른 버전', () {
      for (final p in [
        'v3/../v2/entries.json',
        'v3/images/../../etc/passwd',
        '/v3/entries.json',
        'v3\\entries.json',
        'v2/entries.json',
        'entries.json',
        'v3/./entries.json',
        'v3//entries.json',
        'v3/.hidden',
        'v3/images/a b.webp',
      ]) {
        bad(_m(files: [_f('v3/entries.json'), _f(p)]), p);
      }
    });
    test('sha256 형식(대문자·길이)', () {
      bad(_m(files: [_f('v3/entries.json', sha: 'A' * 64)]));
      bad(_m(files: [_f('v3/entries.json', sha: 'a' * 63)]));
    });
    test('bytes 음수·소수, 경로 중복', () {
      bad(_m(files: [_f('v3/entries.json', bytes: -1)]));
      bad(_m(files: [_f('v3/entries.json', bytes: 1.5)]));
      bad(_m(files: [_f('v3/entries.json'), _f('v3/entries.json')]));
    });
    test('packId 형식', () => bad(_m(packId: '../x')));
  });

  test('isMedia: images·audio만', () {
    expect(PackManifest.isMedia('images/a.webp'), isTrue);
    expect(PackManifest.isMedia('audio/a_kw.m4a'), isTrue);
    expect(PackManifest.isMedia('entries.json'), isFalse);
    expect(PackManifest.isMedia('stops/seoul.svg'), isFalse);
  });

  test('compareSemver', () {
    expect(compareSemver('1.0.0', '1.0.0'), 0);
    expect(compareSemver('1.0.9', '1.0.10'), lessThan(0));
    expect(compareSemver('2.0.0', '1.9.9'), greaterThan(0));
  });
}
