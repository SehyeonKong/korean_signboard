import 'package:ganpan_content/ganpan_content.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

const _categories = '''
- id: food
  order: 300
  kind: place
  essential: false
  name: { en: Food, zh-Hans: 餐饮 }
  color: { light: "#E97310", dark: "#F59A4A" }
- id: medical
  order: 400
  kind: place
  essential: true
  name: { en: Medical, zh-Hans: 医疗 }
  color: { light: "#009FD6", dark: "#3DC0EE" }
''';

const _bunsik = '''
- id: bunsik
  keyword: 분식
  aliases: [분식집]
  matchType: category
  category: food
  romanization: bunsik
  sentenceKo: 떡볶이 1인분 포장해 주세요.
  translations:
    en: { label: Snack bar, meaning: Snack bar serving quick Korean food., sentence: "One serving of tteokbokki to go, please." }
    zh-Hans: { label: 小吃店, meaning: 卖韩式小吃的店。, sentence: 请给我打包一份炒年糕。 }
  images: []
  reviewStatus: reviewed
''';

ContentSource _src({String entries = _bunsik, String categories = _categories}) => ContentSource(
      categoriesFile: 'categories.yaml',
      categories: loadYaml(categories),
      entryFiles: {'entries/food.yaml': loadYaml(entries)},
    );

/// bunsik 항목의 한 줄을 바꾼 YAML.
String _edit(String from, String to) {
  expect(_bunsik.contains(from), isTrue, reason: '테스트 준비: "$from" 없음');
  return _bunsik.replaceFirst(from, to);
}

List<String> _messages(ContentSource s) => validateContent(s).map((i) => i.message).toList();

void main() {
  test('올바른 항목과 카테고리는 문제 없음', () {
    expect(validateContent(_src()), isEmpty);
  });

  group('항목 필수 필드와 형식', () {
    test('필수 필드가 빠지면 알린다', () {
      final msgs = _messages(_src(entries: _edit('  romanization: bunsik\n', '')));
      expect(msgs, contains(contains("'romanization'")));
    });

    test('id는 영문 소문자·숫자·밑줄 슬러그', () {
      final msgs = _messages(_src(entries: _edit('id: bunsik', 'id: Bun-sik')));
      expect(msgs, contains(contains('슬러그')));
    });

    test('matchType은 category·brand·exact 중 하나', () {
      final msgs = _messages(_src(entries: _edit('matchType: category', 'matchType: fuzzy')));
      expect(msgs, contains(contains('matchType')));
    });

    test('없는 카테고리를 가리키면 알린다', () {
      final msgs = _messages(_src(entries: _edit('category: food', 'category: shopping')));
      expect(msgs, contains(contains("'shopping'")));
    });

    test('reviewStatus는 reviewed·unreviewed 중 하나', () {
      final msgs = _messages(_src(entries: _edit('reviewStatus: reviewed', 'reviewStatus: ok')));
      expect(msgs, contains(contains('reviewStatus')));
    });

    test('basic은 bool', () {
      final msgs = _messages(_src(entries: _edit('  images: []\n', '  images: []\n  basic: yes please\n')));
      expect(msgs, contains(contains("'basic'")));
    });

    test('알 수 없는 키는 오타로 보고 알린다', () {
      final msgs = _messages(_src(entries: _edit('  images: []\n', '  images: []\n  pronounciation: 분씩\n')));
      expect(msgs, contains(contains("'pronounciation'")));
    });
  });

  group('번역', () {
    test('지원 로케일 번역이 빠지면 알린다', () {
      final msgs = _messages(_src(
        entries: _edit(RegExp(r'    zh-Hans: .*\n').firstMatch(_bunsik)![0]!, ''),
      ));
      expect(msgs, contains(contains("'zh-Hans'")));
    });

    test('label·meaning·sentence 중 빈 값이 있으면 알린다', () {
      final msgs = _messages(_src(entries: _edit('meaning: 卖韩式小吃的店。', 'meaning: ""')));
      expect(msgs, contains(contains('meaning')));
    });

    test("meaning이 label을 되풀이하며 시작하면 알린다('Snack bar. …', QA L5)", () {
      final msgs = _messages(_src(entries: _edit('meaning: Snack bar serving quick Korean food.', 'meaning: Snack bar. Quick Korean food.')));
      expect(msgs, contains(contains('되풀이')));
    });

    test('label은 3단어 이내', () {
      final msgs = _messages(_src(entries: _edit('label: Snack bar,', 'label: Small Korean snack bar,')));
      expect(msgs, contains(contains('3단어')));
    });
  });

  group('항목 사이 규칙', () {
    const other = '''
- id: bunsikjip
  keyword: 분식집
  aliases: []
  matchType: category
  category: food
  romanization: bunsikjip
  sentenceKo: 여기 분식집이에요.
  translations:
    en: { label: Snack bar, meaning: Quick Korean food., sentence: This is a snack bar. }
    zh-Hans: { label: 小吃店, meaning: 卖韩式小吃的店。, sentence: 这是小吃店。 }
  images: []
  reviewStatus: reviewed
''';

    test('id가 겹치면 알린다', () {
      final msgs = _messages(_src(entries: _bunsik + _bunsik));
      expect(msgs, contains(contains('중복')));
    });

    test('다른 항목끼리 키워드·별칭이 겹치면 알린다', () {
      final msgs = _messages(_src(entries: _bunsik + other));
      expect(msgs, contains(contains('분식집')));
    });

    test('related가 없는 id를 가리키면 알린다', () {
      final msgs = _messages(_src(entries: _edit('  images: []\n', '  images: []\n  related: [gimbap]\n')));
      expect(msgs, contains(contains("'gimbap'")));
    });

    test('related가 자기 자신이면 알린다', () {
      final msgs = _messages(_src(entries: _edit('  images: []\n', '  images: []\n  related: [bunsik]\n')));
      expect(msgs, contains(contains('자기 자신')));
    });
  });

  group('카테고리', () {
    test('id·order가 겹치면 알린다', () {
      final dup = _categories.replaceFirst('id: medical\n  order: 400', 'id: food\n  order: 300');
      final msgs = _messages(_src(categories: dup));
      expect(msgs, contains(contains("id 'food'")));
      expect(msgs, contains(contains('order 300')));
    });

    test('색은 #RRGGBB', () {
      final bad = _categories.replaceFirst('"#009FD6"', 'blue');
      expect(_messages(_src(categories: bad)), contains(contains('color.light')));
    });

    test('kind는 place·sign 중 하나', () {
      final bad = _categories.replaceFirst('kind: place\n  essential: true', 'kind: shop\n  essential: true');
      expect(_messages(_src(categories: bad)), contains(contains('kind')));
    });

    test('지원 로케일 이름이 빠지면 알린다', () {
      final bad = _categories.replaceFirst('name: { en: Medical, zh-Hans: 医疗 }', 'name: { en: Medical }');
      expect(_messages(_src(categories: bad)), contains(contains("'zh-Hans'")));
    });
  });

  test('문제마다 파일과 항목 id를 붙인다', () {
    final issue = validateContent(_src(entries: _edit('matchType: category', 'matchType: x'))).single;
    expect(issue.file, 'entries/food.yaml');
    expect(issue.entryId, 'bunsik');
    expect(issue.toString(), startsWith('entries/food.yaml [bunsik]'));
  });
}
