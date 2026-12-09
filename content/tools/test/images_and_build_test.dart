import 'dart:io';

import 'package:ganpan_content/ganpan_content.dart';
import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

const _categories = '''
- id: food
  order: 300
  kind: place
  essential: false
  name: { en: Food, zh-Hans: 餐饮 }
  color: { light: "#E97310", dark: "#F59A4A" }
''';

const _entries = '''
- id: hotteok
  keyword: 호떡
  aliases: []
  matchType: category
  category: food
  romanization: hotteok
  pronunciation: 호떡
  sentenceKo: 호떡 두 개 주세요.
  translations:
    en: { label: Sweet pancake, meaning: A griddle pancake., sentence: "Two hotteok, please." }
    zh-Hans: { label: 糖饼, meaning: 用平底锅煎的甜饼。, sentence: 请给我两个糖饼。 }
  images: [img_hotteok_1]
  basic: true
  reviewStatus: unreviewed
''';

const _images = '''
- id: img_hotteok_1
  file: hotteok.jpg
  source: cc
  license: CC0-1.0
  author: MatthieuRicard
  sourceUrl: "https://commons.wikimedia.org/wiki/File:x.jpg"
  keywordBox: { x: 0.5, y: 0.795, w: 0.18, h: 0.065 }
''';

const _stops = '''
regions:
  - { id: seoul, order: 200, name: { en: Seoul, zh-Hans: 首尔 } }
stops:
  - id: myeongdong
    order: 300
    region: seoul
    name: { ko: 명동, en: Myeong-dong, zh-Hans: 明洞 }
    illustration: stops/myeongdong.svg
''';

ContentSource _src({
  String entries = _entries,
  String images = _images,
  Set<String> files = const {'hotteok.jpg'},
  String? stops,
  Set<String> stopFiles = const {'myeongdong.svg'},
}) =>
    ContentSource(
      stops: stops == null ? null : loadYaml(stops),
      stopFiles: stopFiles,
      categoriesFile: 'categories.yaml',
      categories: loadYaml(_categories),
      entryFiles: {'entries/food.yaml': loadYaml(entries)},
      imagesFile: 'images/images.yaml',
      images: loadYaml(images),
      imageFiles: files,
    );

List<String> _msgs(ContentSource s) => validateContent(s).map((i) => i.message).toList();

void main() {
  group('사진 메타데이터 검사', () {
    test('올바르면 문제 없음', () => expect(validateContent(_src()), isEmpty));

    test('항목이 없는 사진 id를 가리키면 알린다', () {
      expect(_msgs(_src(entries: _entries.replaceFirst('img_hotteok_1]', 'img_nope]'))), contains(contains("'img_nope'")));
    });

    test('원본 파일이 없으면 알린다', () {
      expect(_msgs(_src(files: const {})), contains(contains('hotteok.jpg')));
    });

    test('허용 목록 밖 라이선스(NC)는 거부', () {
      expect(_msgs(_src(images: _images.replaceFirst('CC0-1.0', 'CC-BY-NC-4.0'))), contains(contains('라이선스')));
    });

    test('cc 사진은 저자와 출처 주소가 있어야 한다', () {
      expect(_msgs(_src(images: _images.replaceFirst('  author: MatthieuRicard\n', ''))), contains(contains("'author'")));
    });

    test("저자 칸에 위키미디어 문구('myself (User:X)', 'by X')가 남아 있으면 알린다 (QA M4)", () {
      expect(_msgs(_src(images: _images.replaceFirst('author: MatthieuRicard', 'author: "myself (User:Piotrus)"'))),
          contains(contains('저자')));
      expect(_msgs(_src(images: _images.replaceFirst('author: MatthieuRicard', 'author: "by Nagyman"'))), contains(contains('저자')));
    });

    test('실제 images.yaml의 저자 칸은 깨끗하다 (QA M4)', () {
      final doc = loadYaml(File('../images/images.yaml').readAsStringSync()) as List;
      final bad = [
        for (final m in doc.cast<Map<dynamic, dynamic>>())
          if (m['author'] is String && RegExp(r'^(myself\b|by )', caseSensitive: false).hasMatch(m['author'] as String)) m['id'],
      ];
      expect(bad, isEmpty);
    });

    test('keywordBox가 0~1 밖이면 알린다', () {
      expect(_msgs(_src(images: _images.replaceFirst('x: 0.5', 'x: 0.95'))), contains(contains('keywordBox')));
    });
  });

  group('buildPack (개발용 내장 팩)', () {
    test('entries.json은 core SignEntry로 읽히고, 음성은 파일이 있을 때만 넣는다', () {
      final pack = buildPack(_src(), audioFiles: {'hotteok_kw.m4a'}, version: 0);
      final list = (pack.json['entries.json']! as Map<String, Object?>)['entries']! as List<Object?>;
      final e = SignEntry.fromJson(list.single! as Map<String, Object?>);
      expect(e.id, 'hotteok');
      expect(e.imageIds, ['img_hotteok_1']);
      expect(e.basic, isTrue);
      expect(e.audio, const EntryAudio(keyword: 'audio/hotteok_kw.m4a'));
      expect(e.updatedInPack, 0);
    });

    test('images.json은 core ImageAsset으로 읽히고 출처 문구를 만든다', () {
      final pack = buildPack(_src(), audioFiles: const {}, version: 0);
      final list = (pack.json['images.json']! as Map<String, Object?>)['images']! as List<Object?>;
      final a = ImageAsset.fromJson(list.single! as Map<String, Object?>);
      expect(a.path, 'images/hotteok.jpg');
      expect(a.attribution, 'Photo by MatthieuRicard, CC0 1.0');
      expect(a.keywordBox!.x, 0.5);
      expect(pack.copies, {'images/hotteok.jpg': 'images/hotteok.jpg'});
    });

    test('categories.json은 core CategoryCatalog로 읽힌다', () {
      final pack = buildPack(_src(), audioFiles: const {}, version: 0);
      final c = CategoryCatalog.fromJson(pack.json['categories.json']! as Map<String, Object?>);
      expect(c.byId('food')!.order, 300);
    });

    test('검사에 실패하면 StateError', () {
      expect(() => buildPack(_src(files: const {}), audioFiles: const {}, version: 0), throwsStateError);
    });
  });

  group('정거장', () {
    test('stops.json은 core StopCatalog로 읽히고 그림을 복사한다', () {
      final pack = buildPack(_src(stops: _stops), audioFiles: const {}, version: 0);
      final c = StopCatalog.fromJson(pack.json['stops.json']! as Map<String, Object?>);
      expect(c.byId('myeongdong')!.name['ko'], '명동');
      expect(pack.copies['stops/myeongdong.svg'], 'stops/myeongdong.svg');
    });

    test('그림 파일이 없으면 오류', () {
      expect(_msgs(_src(stops: _stops, stopFiles: const {})), contains(contains('myeongdong.svg')));
    });

    test('항목의 stop이 없는 정거장이면 오류(core PackValidator)', () {
      expect(_msgs(_src(stops: _stops, entries: _entries.replaceFirst('  basic: true', '  basic: true\n  stop: nowhere'))),
          contains(contains("'nowhere'")));
    });

    test('지역 카드 수는 경고만(빌드는 통과)', () {
      final issues = validateContent(_src(stops: _stops));
      expect(issues.where((i) => !i.warning), isEmpty);
      expect(issues.where((i) => i.warning).map((i) => i.message), contains(contains('지역 카드')));
    });
  });
}
