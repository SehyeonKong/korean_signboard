import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../../builders/builders.dart';

void main() {
  const en = Translation(label: 'Pharmacy', meaning: 'Pharmacy.', sentence: 'Do you have headache medicine?');
  const zh = Translation(label: '药店', meaning: '药店。', sentence: '有头疼药吗？');
  final entry = SignEntryBuilder().translations({'en': en, 'zh-Hans': zh}).build();

  group('translationFor 대체 순서 (zh-Hans-CN → zh-Hans → zh → en)', () {
    test('정확한 태그', () => expect(entry.translationFor('zh-Hans'), zh));

    test('지역 태그를 떼고 찾는다', () => expect(entry.translationFor('zh-Hans-CN'), zh));

    test('밑줄 태그(zh_Hans_CN)도 같게 본다', () => expect(entry.translationFor('zh_Hans_CN'), zh));

    test('언어 부분만 있는 번역(zh)으로 내려간다', () {
      final e = SignEntryBuilder().translations({'en': en, 'zh': zh}).build();
      expect(e.translationFor('zh-Hans-CN'), zh);
    });

    test('없는 언어는 en', () => expect(entry.translationFor('fr-FR'), en));

    test('번체(zh-Hant)는 간체로 바꾸지 않고 en (PRD FR-I18N-03)', () {
      expect(entry.translationFor('zh-Hant-TW'), en);
    });

    test('en조차 없으면 아무 번역이나 돌려줘 죽지 않는다', () {
      final e = SignEntryBuilder().translations({'zh-Hans': zh}).build();
      expect(e.translationFor('fr'), zh);
    });
  });

  test('Translation 값 비교', () {
    expect(const Translation(label: 'a', meaning: 'b', sentence: 'c'),
        const Translation(label: 'a', meaning: 'b', sentence: 'c'));
  });
}
