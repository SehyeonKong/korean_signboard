import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../../builders/builders.dart';

final _yakguk = SignEntryBuilder()
    .id('yakguk')
    .keyword('약국')
    .category('medical')
    .translations(const {
      'en': Translation(label: 'Pharmacy', meaning: 'Pharmacy.', sentence: '-'),
      'zh-Hans': Translation(label: '药店', meaning: '药店。', sentence: '-'),
    })
    .build();
final _bunsik = SignEntryBuilder().id('bunsik').keyword('분식').category('food').build();

MatchResult res(SignEntry e, MatchKind kind, String matched, (int, int) span) =>
    MatchResult(entry: e, kind: kind, matchedText: matched, span: span);

PlatePlan plan(String raw, {MatchResult? r, String? mt, bool quiz = false, String locale = 'en'}) =>
    OverlayPlanner.plan(raw: raw, match: r, translation: mt, quiz: quiz, locale: locale);

void main() {
  group('설계서 3.5 표(AC-37)', () {
    test('정확 일치 "약국" → 사전 label, 📖, 카테고리 밑줄, 탭하면 상세', () {
      final p = plan('약국', r: res(_yakguk, MatchKind.exact, '약국', (0, 2)), mt: 'pharmacy') as TextPlate;
      expect(p.text, 'Pharmacy');
      expect(p.source, PlateSource.dictionary);
      expect(p.bookmark, isTrue);
      expect(p.underlineCategory, 'medical');
      expect(p.tap, PlateTap.detail);
      expect(p.entry, _yakguk);
    });

    test('정확 일치는 로케일 label(zh-Hans)', () {
      final p = plan('약국', r: res(_yakguk, MatchKind.exact, '약국', (0, 2)), locale: 'zh-Hans') as TextPlate;
      expect(p.text, '药店');
    });

    test('브랜드·자모 오차 일치도 정확 일치처럼 label', () {
      for (final k in [MatchKind.brand, MatchKind.fuzzy]) {
        expect((plan('약굮', r: res(_yakguk, k, '약굮', (0, 2))) as TextPlate).text, 'Pharmacy', reason: k.name);
      }
    });

    test('부분 포함 "행복분식" + 기계 번역 → 줄 전체 기계 번역, 📖, 밑줄, 상세', () {
      final p = plan('행복분식', r: res(_bunsik, MatchKind.partial, '분식', (2, 4)), mt: 'Happy Snack Bar') as TextPlate;
      expect(p.text, 'Happy Snack Bar');
      expect(p.source, PlateSource.machine);
      expect(p.bookmark, isTrue);
      expect(p.underlineCategory, 'food');
      expect(p.tap, PlateTap.detail);
    });

    test('부분 포함 + 번역 없음 → "원문 나머지 · label", 📖만(밑줄 없음)', () {
      final p = plan('행복 분식!', r: res(_bunsik, MatchKind.partial, '분식', (3, 5))) as TextPlate;
      expect(p.text, '행복 · Snack bar');
      expect(p.source, PlateSource.dictionary);
      expect(p.bookmark, isTrue);
      expect(p.underlineCategory, isNull);
      expect(p.tap, PlateTap.detail);
    });

    test('사전 없음 "루나헤어" + 기계 번역 → 번역 판, 📖 없음, 간단 시트', () {
      final p = plan('루나헤어', mt: 'Luna Hair') as TextPlate;
      expect(p.text, 'Luna Hair');
      expect(p.source, PlateSource.machine);
      expect(p.bookmark, isFalse);
      expect(p.underlineCategory, isNull);
      expect(p.tap, PlateTap.simple);
      expect(p.entry, isNull);
    });

    test('사전도 번역도 없으면 덮지 않는다', () => expect(plan('루나헤어'), isA<NoPlate>()));

    test('번역문이 원문과 같으면(고유명사 그대로) 번역이 없는 것으로 본다', () {
      expect(plan('ABC마트', mt: 'ABC마트'), isA<NoPlate>());
      final p = plan('행복분식', r: res(_bunsik, MatchKind.partial, '분식', (2, 4)), mt: '행복 분식') as TextPlate;
      expect(p.text, '행복 · Snack bar');
    });

    test('빈 번역문도 없는 것으로 본다', () => expect(plan('루나헤어', mt: '  '), isA<NoPlate>()));
  });

  group('퀴즈 모드', () {
    test('학습 간판은 덮지 않고 "?" 표시', () {
      final p = plan('약국', r: res(_yakguk, MatchKind.exact, '약국', (0, 2)), mt: 'pharmacy', quiz: true);
      expect(p, isA<QuizMarker>().having((q) => q.entry, 'entry', _yakguk));
    });

    test('사전에 없는 간판은 아무것도 안 그린다', () => expect(plan('루나헤어', mt: 'Luna Hair', quiz: true), isA<NoPlate>()));
  });
}
