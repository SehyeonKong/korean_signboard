import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

/// PRD 7.1 예시 그대로.
Map<String, Object?> _prdExample() => {
      'id': 'bunsik',
      'keyword': '분식',
      'aliases': ['분식집'],
      'matchType': 'category',
      'category': 'food',
      'romanization': 'bunsik',
      'pronunciation': null,
      'stop': null,
      'basic': false,
      'sentenceKo': '떡볶이 1인분 포장해 주세요.',
      'translations': {
        'en': {
          'label': 'Snack bar',
          'meaning': 'Snack bar serving tteokbokki, gimbap and other quick Korean food',
          'sentence': 'One serving of tteokbokki to go, please.',
        },
        'zh-Hans': {'label': '小吃店', 'meaning': '小吃店：卖炒年糕、紫菜包饭等简餐', 'sentence': '请给我打包一份炒年糕。'},
      },
      'imageIds': ['img_bunsik_01', 'img_bunsik_02'],
      'related': ['gimbap', 'tteokbokki'],
      'audio': {'keyword': 'audio/bunsik_kw.m4a', 'sentence': 'audio/bunsik_ko.m4a'},
      'source': 'curated',
      'reviewStatus': 'reviewed',
      'updatedInPack': 3,
    };

void main() {
  test('PRD 7.1 예시를 읽는다', () {
    final e = SignEntry.fromJson(_prdExample());
    expect(e.id, 'bunsik');
    expect(e.keyword, '분식');
    expect(e.aliases, ['분식집']);
    expect(e.matchType, MatchType.category);
    expect(e.categoryId, 'food');
    expect(e.pronunciation, isNull);
    expect(e.stopId, isNull);
    expect(e.basic, isFalse);
    expect(e.translations['en']!.label, 'Snack bar');
    expect(e.imageIds, hasLength(2));
    expect(e.related, ['gimbap', 'tteokbokki']);
    expect(e.audio, const EntryAudio(keyword: 'audio/bunsik_kw.m4a', sentence: 'audio/bunsik_ko.m4a'));
    expect(e.source, EntrySource.curated);
    expect(e.reviewStatus, ReviewStatus.reviewed);
    expect(e.updatedInPack, 3);
  });

  test('선택 필드가 없으면 기본값', () {
    final json = _prdExample()
      ..remove('pronunciation')
      ..remove('stop')
      ..remove('basic')
      ..remove('related')
      ..remove('audio')
      ..remove('source')
      ..remove('updatedInPack');
    final e = SignEntry.fromJson(json);
    expect(e.basic, isFalse);
    expect(e.related, isEmpty);
    expect(e.audio, isNull);
    expect(e.source, EntrySource.curated);
    expect(e.speechText, isNull);
  });

  test('지역 카드·실제 발음·speechText를 읽는다', () {
    final e = SignEntry.fromJson(_prdExample()
      ..['stop'] = 'myeongdong'
      ..['pronunciation'] = '분씩'
      ..['speechText'] = '분식'
      ..['basic'] = true);
    expect(e.stopId, 'myeongdong');
    expect(e.pronunciation, '분씩');
    expect(e.speechText, '분식');
    expect(e.basic, isTrue);
  });

  test('toJson → fromJson 왕복이 같다', () {
    final e = SignEntry.fromJson(_prdExample()..['stop'] = 'myeongdong');
    expect(SignEntry.fromJson(e.toJson()).toJson(), e.toJson());
  });

  test('필수 필드가 없으면 필드 이름을 담은 FormatException', () {
    expect(
      () => SignEntry.fromJson(_prdExample()..remove('keyword')),
      throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('keyword'))),
    );
  });

  test('모르는 matchType이면 FormatException', () {
    expect(() => SignEntry.fromJson(_prdExample()..['matchType'] = 'fuzzy'), throwsFormatException);
  });

  test('번역 필드 형식이 틀리면 FormatException', () {
    expect(
      () => SignEntry.fromJson(_prdExample()..['translations'] = {'en': {'label': 'x'}}),
      throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('meaning'))),
    );
  });
}
