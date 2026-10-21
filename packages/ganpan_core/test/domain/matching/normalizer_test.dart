import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

void main() {
  group('Normalizer.hangul (매칭용 한글 문자열)', () {
    test('완성형은 그대로', () => expect(Normalizer.hangul('분식'), '분식'));

    test('NFD 자모(초성+중성+종성)를 완성형으로 결합', () {
      // 분 = ᄇ ᅮ ᆫ, 식 = ᄉ ᅵ ᆨ
      expect(Normalizer.hangul('분식'), '분식');
    });

    test('초성+중성만 있는 NFD 결합(가)', () => expect(Normalizer.hangul('가'), '가'));

    test('완성형 LV 글자 + 조합형 종성도 결합(가 + ᆨ = 각)', () {
      expect(Normalizer.hangul('각'), '각');
    });

    test('공백·기호 제거', () => expect(Normalizer.hangul(' 행복 · 분식! '), '행복분식'));

    test('라틴·숫자 제거', () => expect(Normalizer.hangul('GS25 편의점 24h'), '편의점'));

    test('홀로 쓴 호환 자모(ㅇㅇ)는 제거', () => expect(Normalizer.hangul('ㅇㅇ약국'), '약국'));

    test('한자·가나도 제거', () => expect(Normalizer.hangul('藥局 약국 くすり'), '약국'));

    test('빈 문자열과 한글 없는 문자열은 빈 문자열', () {
      expect(Normalizer.hangul(''), '');
      expect(Normalizer.hangul('OPEN 24'), '');
    });
  });

  group('Normalizer.brandKey (브랜드 대조용)', () {
    test('대소문자 무시, 공백·기호 제거, 숫자·한글 유지', () {
      expect(Normalizer.brandKey('GS 25'), 'gs25');
      expect(Normalizer.brandKey('7-Eleven 세븐일레븐'), '7eleven세븐일레븐');
    });
  });

  group('Normalizer 원문 위치 추적(강조 표시용)', () {
    test('hangulMapped는 정규화 글자마다 원문 범위를 안다', () {
      final m = Normalizer.hangulMapped('행복 분식!');
      expect(m.text, '행복분식');
      expect(m.rawSpan(2, 4), (3, 5)); // '분식'
    });

    test('NFD 결합 글자는 원문 자모 범위 전체를 가리킨다', () {
      final m = Normalizer.hangulMapped('A\u1107\u116E\u11AB');
      expect(m.text, '분');
      expect(m.rawSpan(0, 1), (1, 4));
    });

    test('brandMapped도 같다', () {
      final m = Normalizer.brandMapped('my GS 25!');
      expect(m.text, 'mygs25');
      expect(m.rawSpan(2, 6), (3, 8));
    });
  });
}
