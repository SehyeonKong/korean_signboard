import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/adapters/content/pack_dictionary_repository.dart';
import 'package:ganpan/adapters/content/pack_reader.dart';
import 'package:ganpan_core/ganpan_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('내장 팩(assets/pack)', () {
    final repo = PackDictionaryRepository(BundledPackReader());

    test('항목·카테고리를 읽는다', () async {
      expect(await repo.all(), hasLength(greaterThanOrEqualTo(20)));
      expect((await repo.categories()).ordered.map((c) => c.id).first, 'transit');
      expect((await repo.byId('yakguk'))!.pronunciation, '약꾹');
    });

    test('모든 항목의 사진이 메타데이터와 asset에 있다', () async {
      for (final e in await repo.all()) {
        for (final id in e.imageIds) {
          final img = await repo.image(id);
          expect(img, isNotNull, reason: '${e.id} → $id');
          expect((await rootBundle.load(img!.path)).lengthInBytes, greaterThan(0), reason: img.path);
          expect(img.attribution, isNotEmpty);
        }
      }
    });

    test('음성 경로가 가리키는 asset이 있다', () async {
      var clips = 0;
      for (final e in await repo.all()) {
        for (final p in [e.audio?.keyword, e.audio?.sentence].nonNulls) {
          expect((await rootBundle.load(repo.locate(p))).lengthInBytes, greaterThan(0), reason: p);
          clips++;
        }
      }
      expect(clips, 644, reason: 'D42: 팩 322항목 × 키워드·문장');
    });

    test('LocalDictionaryResolver로 실제 간판 문자열을 푼다', () async {
      final r = LocalDictionaryResolver(repo);
      expect((await r.resolve('OO약국'))!.entry.id, 'yakguk');
      expect((await r.resolve('GS25 편의점'))!.entry.id, 'gs25');
      expect((await r.resolve('김밥천국'))!.entry.id, 'gimbapcheonguk', reason: 'D41 프랜차이즈 브랜드 항목');
      expect((await r.resolve('엄마김밥'))!.entry.id, 'gimbap');
    });
  });

  test('정거장 40곳과 지역 8개, 그림 SVG를 읽는다', () async {
    final repo = PackDictionaryRepository(BundledPackReader());
    final stops = await repo.stops();
    expect(stops.ordered, hasLength(40));
    expect(stops.ordered.first.id, 'incheon');
    expect(stops.regions, hasLength(8));
    for (final s in stops.ordered) {
      expect(await repo.readText(s.illustration!), startsWith('<svg'), reason: s.id);
    }
  });
}
