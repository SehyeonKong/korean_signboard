import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../builders/builders.dart';
import '../fakes/fakes.dart';

void main() {
  final miyongsil = SignEntryBuilder()
      .id('miyongsil')
      .keyword('미용실')
      .category('services')
      .translations(const {'en': Translation(label: 'Hair salon', meaning: '-', sentence: '-')})
      .build();

  test('en: 받은 번역으로 바로 대조', () async {
    final mt = TableTranslator(models: {'en'});
    final find = FindSimilarSigns(InMemoryDictionary(entries: [miyongsil]), TranslateLine(mt));
    final out = await find(raw: '루나', translation: 'Luna Hair', lang: 'en');
    expect(out.single.entry.id, 'miyongsil');
    expect(mt.calls, isEmpty);
  });

  test('zh: ko → en을 한 번 더 번역해 대조', () async {
    final mt = TableTranslator(table: {('루나', 'en'): 'Luna Hair'}, models: {'en', 'zh'});
    final find = FindSimilarSigns(InMemoryDictionary(entries: [miyongsil]), TranslateLine(mt));
    final out = await find(raw: '루나', translation: '露娜美发', lang: 'zh');
    expect(out.single.entry.id, 'miyongsil');
    expect(mt.calls, ['루나']);
  });

  test('번역 모델이 없으면 ④ 생략(예외 없음)', () async {
    final find = FindSimilarSigns(InMemoryDictionary(entries: [miyongsil]), TranslateLine(TableTranslator()));
    expect(await find(raw: '루나', lang: 'zh'), isEmpty);
  });

  test('팩이 바뀌면 색인을 다시 만든다', () async {
    final dict = InMemoryDictionary(entries: [miyongsil]);
    final find = FindSimilarSigns(dict, TranslateLine(TableTranslator()));
    expect(await find(raw: '세탁소', lang: 'en'), isEmpty);
    dict.replace(entries: [miyongsil, SignEntryBuilder().id('setakso').keyword('세탁소').build()]);
    await Future<void>.delayed(Duration.zero);
    expect((await find(raw: '코인세탁소', lang: 'en')).single.entry.id, 'setakso');
  });
}
